with Interfaces;
with Shaping.Errors;
with Shaping.Faces;
with Shaping.Tags;

package body Shaping.Indic is
   use type Interfaces.Unsigned_32;
   use type Scripts.Script_ID;

   subtype Mask_Type is Interfaces.Unsigned_32;

   Malformed, Exhausted, Too_Long : exception;

   --  Character categories and positions in a syllable, after OpenType's
   --  Indic model. Positions are listed in the order of the initial sort.
   type Category is
     (Other, Consonant, Ra, Vowel, Matra, Halant, Nukta, Modifier, ZWJ, ZWNJ, Placeholder);
   type Position is
     (Reph_Position, Pre_Matra, Pre_Consonant, Base_Consonant, After_Main, Before_Sub, Below_Consonant,
      After_Sub, Post_Consonant, After_Post, Syllable_Modifier, End_Position);
   type Side is (Left, Right, Top, Bottom);
   type Reph_Placement is (After_Main_Reph, After_Sub_Reph, Before_Post_Reph, After_Post_Reph);
   type Syllable_Kind is (Consonant_Syllable, Vowel_Syllable, Other_Syllable);

   Global_Mask : constant Mask_Type := 1;
   Rphf_Mask : constant Mask_Type := 2;
   Half_Mask : constant Mask_Type := 4;
   Blwf_Mask : constant Mask_Type := 8;
   Abvf_Mask : constant Mask_Type := 16;
   Pstf_Mask : constant Mask_Type := 32;
   All_Masks : constant Mask_Type := Mask_Type'Last;

   type Item is record
      Code : Code_Point := 0;
      Glyph : Natural := 0;
      Cluster : Positive := 1;
      Mask : Mask_Type := 0;
      Cat : Category := Other;
      Pos : Position := End_Position;
      Ligated : Boolean := False;
      Syllable : Natural := 0;
   end record;

   Max_Items : constant := 3 * Max_Text + 16;
   type Item_Array is array (1 .. Max_Items) of Item;
   type Run is record
      Items : Item_Array;
      Length : Natural := 0;
   end record;

   --  The reads left to one call of Shape.
   type Counter is record
      Value : Natural := 4_000_000;
   end record;
   type Counter_Access is access all Counter;

   --  The font's layout tables for one script, and the read budget of one call.
   type Layout is record
      GSUB, GDEF : Faces.Table_View;
      Has_GSUB, Has_GDEF : Boolean := False;
      Lang, Features_At, Lookups_At : Natural := 0;
      Classes_At, Mark_Classes_At, Mark_Sets_At : Natural := 0;
      Budget : Counter_Access;
   end record;

   function Script_Of (Value : Code_Point) return Scripts.Script_ID is
     (if Value in 16#900# .. 16#D7F#
      then Scripts.Devanagari_Script + Scripts.Script_ID ((Natural (Value) - 16#900#) / 16#80#)
      else Scripts.Unknown_Script);

   ---------------------------------------------------------------------------
   --  Script data
   ---------------------------------------------------------------------------

   function Block (Script : Scripts.Script_ID) return Natural is
     (16#900# + (Natural (Script) - Natural (Scripts.Devanagari_Script)) * 16#80#);

   function Offset_In (Value : Code_Point; Script : Scripts.Script_ID) return Integer is
     (Integer (Value) - Block (Script));

   function Category_Of (Value : Code_Point; Script : Scripts.Script_ID) return Category;
   function Category_Of (Value : Code_Point; Script : Scripts.Script_ID) return Category is
      O : constant Integer := Offset_In (Value, Script);
      Deva : constant Boolean := Script = Scripts.Devanagari_Script;
   begin
      if Value = 16#200D# then
         return ZWJ;
      elsif Value = 16#200C# then
         return ZWNJ;
      elsif Value in 16#25CC# | 16#A0# then
         return Placeholder;
      elsif O not in 0 .. 16#7F# then
         return Other;
      end if;
      case O is
         when 16#00# .. 16#03# => return Modifier;
         when 16#04# .. 16#14# => return Vowel;
         when 16#15# .. 16#39# => return (if O = 16#30# then Ra else Consonant);
         when 16#3A# .. 16#3B# => return (if Deva then Matra else Other);
         when 16#3C# => return Nukta;
         when 16#3E# .. 16#4C# => return Matra;
         when 16#4D# => return Halant;
         when 16#4E# .. 16#4F# => return (if Deva then Matra else Other);
         when 16#51# .. 16#54# => return (if Deva then Modifier else Other);
         when 16#55# .. 16#57# => return Matra;
         when 16#58# .. 16#5F# =>
            return (if Script = Scripts.Malayalam_Script then (if O = 16#5F# then Vowel else Other)
                    else Consonant);
         when 16#60# .. 16#61# => return Vowel;
         when 16#62# .. 16#63# => return Matra;
         when 16#70# .. 16#7F# =>
            if Deva then
               return (if O in 16#72# .. 16#77# then Vowel elsif O >= 16#78# then Consonant else Other);
            elsif Script = Scripts.Bengali_Script then
               return (if O in 16#70# .. 16#71# then Consonant else Other);
            elsif Script = Scripts.Gurmukhi_Script then
               return (if O in 16#70# .. 16#71# then Modifier elsif O in 16#72# .. 16#73# then Vowel
                       elsif O = 16#75# then Matra else Other);
            elsif Script = Scripts.Oriya_Script then
               return (if O = 16#71# then Consonant else Other);
            end if;
            return Other;
         when others => return Other;
      end case;
   end Category_Of;

   --  Where a matra is drawn, after Unicode's Indic_Positional_Category.
   function Side_Of (Value : Code_Point; Script : Scripts.Script_ID) return Side;
   function Side_Of (Value : Code_Point; Script : Scripts.Script_ID) return Side is
      O : constant Integer := Offset_In (Value, Script);
   begin
      case Script is
         when Scripts.Devanagari_Script =>
            return (case O is
                       when 16#3A# | 16#45# .. 16#48# | 16#55# => Top,
                       when 16#3F# | 16#4E# => Left,
                       when 16#41# .. 16#44# | 16#56# .. 16#57# | 16#62# .. 16#63# => Bottom,
                       when others => Right);
         when Scripts.Bengali_Script =>
            return (case O is
                       when 16#3F# | 16#47# .. 16#48# => Left,
                       when 16#41# .. 16#44# | 16#62# .. 16#63# => Bottom,
                       when others => Right);
         when Scripts.Gurmukhi_Script =>
            return (case O is
                       when 16#3F# => Left,
                       when 16#41# .. 16#42# | 16#75# => Bottom,
                       when 16#47# .. 16#48# | 16#4B# .. 16#4C# => Top,
                       when others => Right);
         when Scripts.Gujarati_Script =>
            return (case O is
                       when 16#3F# => Left,
                       when 16#41# .. 16#44# | 16#62# .. 16#63# => Bottom,
                       when 16#45# | 16#47# .. 16#48# => Top,
                       when others => Right);
         when Scripts.Oriya_Script =>
            return (case O is
                       when 16#3F# | 16#55# .. 16#56# => Top,
                       when 16#47# => Left,
                       when 16#41# .. 16#44# | 16#62# .. 16#63# => Bottom,
                       when others => Right);
         when Scripts.Tamil_Script =>
            return (case O is
                       when 16#40# => Top,
                       when 16#46# .. 16#48# => Left,
                       when others => Right);
         when Scripts.Telugu_Script =>
            return (case O is
                       when 16#3E# .. 16#40# | 16#46# .. 16#47# | 16#4A# .. 16#4C# | 16#55# => Top,
                       when 16#56# | 16#62# .. 16#63# => Bottom,
                       when others => Right);
         when Scripts.Kannada_Script =>
            return (case O is
                       when 16#3F# | 16#46# | 16#4C# => Top,
                       when 16#62# .. 16#63# => Bottom,
                       when others => Right);
         when others =>
            return (case O is
                       when 16#43# .. 16#44# | 16#62# .. 16#63# => Bottom,
                       when 16#46# .. 16#48# => Left,
                       when others => Right);
      end case;
   end Side_Of;

   --  A matra's position in the syllable, by the side it is drawn on.
   function Matra_Position (Value : Code_Point; Script : Scripts.Script_ID) return Position;
   function Matra_Position (Value : Code_Point; Script : Scripts.Script_ID) return Position is
      S : constant Side := Side_Of (Value, Script);
   begin
      if S = Left then
         return Pre_Matra;
      end if;
      case Script is
         when Scripts.Devanagari_Script => return After_Sub;
         when Scripts.Bengali_Script => return (if S = Bottom then After_Sub else After_Post);
         when Scripts.Gurmukhi_Script => return After_Post;
         when Scripts.Gujarati_Script => return (if S = Top then After_Sub else After_Post);
         when Scripts.Oriya_Script =>
            return (case S is when Top => After_Main, when Bottom => After_Sub, when others => After_Post);
         when Scripts.Tamil_Script => return (if S = Top then After_Sub else After_Post);
         when Scripts.Telugu_Script =>
            return (if S = Right then (if Value <= 16#C42# then Before_Sub else After_Sub) else Before_Sub);
         when Scripts.Kannada_Script =>
            return (if S = Right then (if Value < 16#CC3# or else Value > 16#CD6# then Before_Sub else After_Sub)
                    else Before_Sub);
         when others => return (if S = Top then After_Sub else After_Post);
      end case;
   end Matra_Position;

   function Reph_Of (Script : Scripts.Script_ID) return Reph_Placement is
     (case Script is
         when Scripts.Bengali_Script => After_Sub_Reph,
         when Scripts.Gurmukhi_Script => Before_Post_Reph,
         when Scripts.Oriya_Script | Scripts.Malayalam_Script => After_Main_Reph,
         when Scripts.Tamil_Script | Scripts.Telugu_Script | Scripts.Kannada_Script => After_Post_Reph,
         when others => Before_Post_Reph);

   --  Telugu and Kannada apply blwf only after the base.
   function Below_Before_Base (Script : Scripts.Script_ID) return Boolean is
     (Script not in Scripts.Telugu_Script | Scripts.Kannada_Script);

   --  Telugu forms a reph only from Ra, virama and ZWJ.
   function Explicit_Reph (Script : Scripts.Script_ID) return Boolean is (Script = Scripts.Telugu_Script);

   --  Split matras, which are shaped as their parts, and nukta forms, which
   --  Unicode decomposes. Zero ends a decomposition.
   type Parts is array (1 .. 3) of Code_Point;
   function Decomposition (Value : Code_Point) return Parts is
     (case Value is
         when 16#958# .. 16#95F# =>
           [(case Value is when 16#958# => 16#915#, when 16#959# => 16#916#, when 16#95A# => 16#917#,
                when 16#95B# => 16#91C#, when 16#95C# => 16#921#, when 16#95D# => 16#922#,
                when 16#95E# => 16#92B#, when others => 16#92F#), 16#93C#, 0],
         when 16#9DC# => [16#9A1#, 16#9BC#, 0], when 16#9DD# => [16#9A2#, 16#9BC#, 0],
         when 16#9DF# => [16#9AF#, 16#9BC#, 0],
         when 16#9CB# => [16#9C7#, 16#9BE#, 0], when 16#9CC# => [16#9C7#, 16#9D7#, 0],
         when 16#A33# => [16#A32#, 16#A3C#, 0], when 16#A36# => [16#A38#, 16#A3C#, 0],
         when 16#A59# => [16#A16#, 16#A3C#, 0], when 16#A5A# => [16#A17#, 16#A3C#, 0],
         when 16#A5B# => [16#A1C#, 16#A3C#, 0], when 16#A5E# => [16#A2B#, 16#A3C#, 0],
         when 16#B5C# => [16#B21#, 16#B3C#, 0], when 16#B5D# => [16#B22#, 16#B3C#, 0],
         when 16#B48# => [16#B47#, 16#B56#, 0], when 16#B4B# => [16#B47#, 16#B3E#, 0],
         when 16#B4C# => [16#B47#, 16#B57#, 0],
         when 16#BCA# => [16#BC6#, 16#BBE#, 0], when 16#BCB# => [16#BC7#, 16#BBE#, 0],
         when 16#BCC# => [16#BC6#, 16#BD7#, 0],
         when 16#C48# => [16#C46#, 16#C56#, 0],
         when 16#CC0# => [16#CBF#, 16#CD5#, 0], when 16#CC7# => [16#CC6#, 16#CD5#, 0],
         when 16#CC8# => [16#CC6#, 16#CD6#, 0], when 16#CCA# => [16#CC6#, 16#CC2#, 0],
         when 16#CCB# => [16#CC6#, 16#CC2#, 16#CD5#],
         when 16#D4A# => [16#D46#, 16#D3E#, 0], when 16#D4B# => [16#D47#, 16#D3E#, 0],
         when 16#D4C# => [16#D46#, 16#D57#, 0],
         when others => [Value, 0, 0]);

   ---------------------------------------------------------------------------
   --  Table reading
   ---------------------------------------------------------------------------

   function R16 (L : Layout; V : Faces.Table_View; Offset : Natural) return Natural;
   function R16 (L : Layout; V : Faces.Table_View; Offset : Natural) return Natural is
      Value : Natural;
   begin
      if L.Budget.Value = 0 then
         raise Exhausted;
      end if;
      L.Budget.Value := L.Budget.Value - 1;
      if not Results.Is_Success (Faces.Read_U16_BE (V, Table_Offset (Offset), Value)) then
         raise Malformed;
      end if;
      return Value;
   end R16;

   function G16 (L : Layout; Offset : Natural) return Natural is (R16 (L, L.GSUB, Offset));
   function G32 (L : Layout; Offset : Natural) return Natural is
     (G16 (L, Offset) * 65_536 + G16 (L, Offset + 2));

   function Tag_Is (L : Layout; V : Faces.Table_View; Offset : Natural; Tag : String) return Boolean is
     (R16 (L, V, Offset) = Character'Pos (Tag (Tag'First)) * 256 + Character'Pos (Tag (Tag'First + 1))
      and then R16 (L, V, Offset + 2) = Character'Pos (Tag (Tag'First + 2)) * 256 + Character'Pos (Tag (Tag'Last)));

   --  The coverage index of a glyph, or -1.
   function Coverage (L : Layout; V : Faces.Table_View; Base : Natural; Glyph : Natural) return Integer;
   function Coverage (L : Layout; V : Faces.Table_View; Base : Natural; Glyph : Natural) return Integer is
      Format : constant Natural := R16 (L, V, Base);
      Low : Natural := 0;
      High : Natural := R16 (L, V, Base + 2);
      Mid, P, First, Last : Natural;
   begin
      if Format not in 1 .. 2 then
         raise Malformed;
      end if;
      while Low < High loop
         Mid := (Low + High) / 2;
         P := Base + 4 + Mid * (if Format = 1 then 2 else 6);
         First := R16 (L, V, P);
         Last := (if Format = 1 then First else R16 (L, V, P + 2));
         if Glyph < First then
            High := Mid;
         elsif Glyph > Last then
            Low := Mid + 1;
         else
            return (if Format = 1 then Mid else R16 (L, V, P + 4) + Glyph - First);
         end if;
      end loop;
      return -1;
   end Coverage;

   --  The class of a glyph in a class definition table, 0 when absent.
   function Class_Of (L : Layout; V : Faces.Table_View; Base : Natural; Glyph : Natural) return Natural;
   function Class_Of (L : Layout; V : Faces.Table_View; Base : Natural; Glyph : Natural) return Natural is
      Format : constant Natural := R16 (L, V, Base);
      Low, High, Mid, P : Natural;
   begin
      if Format = 1 then
         Low := R16 (L, V, Base + 2);
         High := R16 (L, V, Base + 4);
         return (if Glyph >= Low and then Glyph - Low < High then R16 (L, V, Base + 6 + 2 * (Glyph - Low)) else 0);
      elsif Format /= 2 then
         raise Malformed;
      end if;
      Low := 0;
      High := R16 (L, V, Base + 2);
      while Low < High loop
         Mid := (Low + High) / 2;
         P := Base + 4 + 6 * Mid;
         if Glyph < R16 (L, V, P) then
            High := Mid;
         elsif Glyph > R16 (L, V, P + 2) then
            Low := Mid + 1;
         else
            return R16 (L, V, P + 4);
         end if;
      end loop;
      return 0;
   end Class_Of;

   function Glyph_Class (L : Layout; Glyph : Natural) return Natural is
     (if L.Classes_At = 0 then 0 else Class_Of (L, L.GDEF, L.Classes_At, Glyph));

   procedure Open (L : in out Layout; Font : Fonts.Font; Script : Scripts.Script_ID);
   procedure Open (L : in out Layout; Font : Fonts.Font; Script : Scripts.Script_ID) is
      Info : Faces.Table_Info;
      Face : constant Faces.Face := Fonts.Source_Face (Font);
      Number : constant Face_Index := Fonts.Face_Number (Font);
      New_Tags : constant array (Scripts.Devanagari_Script .. Scripts.Malayalam_Script) of String (1 .. 4) :=
        ["dev2", "bng2", "gur2", "gjr2", "ory2", "tml2", "tel2", "knd2", "mlm2"];
      Old_Tags : constant array (Scripts.Devanagari_Script .. Scripts.Malayalam_Script) of String (1 .. 4) :=
        ["deva", "beng", "guru", "gujr", "orya", "taml", "telu", "knda", "mlym"];
      Scripts_At, Script_At : Natural := 0;
      function Find (Tag : String) return Natural;
      function Find (Tag : String) return Natural is
      begin
         for I in 0 .. G16 (L, Scripts_At) - 1 loop
            if Tag_Is (L, L.GSUB, Scripts_At + 2 + 6 * I, Tag) then
               return Scripts_At + G16 (L, Scripts_At + 2 + 6 * I + 4);
            end if;
         end loop;
         return 0;
      end Find;
   begin
      if Results.Is_Success (Faces.Find_Table (Face, Number, Tags.Table_Tag (Tags.Make ('G', 'D', 'E', 'F')), Info))
        and then Results.Is_Success (Faces.Table_Data (Face, Info, L.GDEF))
      then
         L.Has_GDEF := True;
         declare
            Minor : constant Natural := R16 (L, L.GDEF, 2);
            Classes : constant Natural := R16 (L, L.GDEF, 4);
            Marks : constant Natural := R16 (L, L.GDEF, 10);
         begin
            L.Classes_At := Classes;
            L.Mark_Classes_At := Marks;
            L.Mark_Sets_At := (if Minor >= 2 then R16 (L, L.GDEF, 12) else 0);
         end;
      end if;
      if not Results.Is_Success (Faces.Find_Table (Face, Number, Tags.Table_Tag (Tags.Make ('G', 'S', 'U', 'B')), Info))
      then
         return;
      elsif not Results.Is_Success (Faces.Table_Data (Face, Info, L.GSUB)) then
         raise Malformed;
      end if;
      L.Has_GSUB := True;
      if G16 (L, 0) /= 1 then
         L.Has_GSUB := False;
         return;
      end if;
      Scripts_At := G16 (L, 4);
      L.Features_At := G16 (L, 6);
      L.Lookups_At := G16 (L, 8);
      Script_At := Find (New_Tags (Script));
      if Script_At = 0 then
         Script_At := Find (Old_Tags (Script));
      end if;
      if Script_At = 0 then
         Script_At := Find ("DFLT");
      end if;
      if Script_At /= 0 and then G16 (L, Script_At) /= 0 then
         L.Lang := Script_At + G16 (L, Script_At);
      end if;
   end Open;

   ---------------------------------------------------------------------------
   --  The substitution engine
   ---------------------------------------------------------------------------

   Max_Depth : constant := 8;
   Max_Context : constant := 64;
   type Positions is array (1 .. Max_Context) of Natural;

   --  A lookup's flags and mark filtering set.
   type Lookup_Info is record
      At_Offset, Kind, Flag, Subtables, Mark_Set : Natural := 0;
   end record;

   function Lookup_At (L : Layout; Index : Natural) return Lookup_Info;
   function Lookup_At (L : Layout; Index : Natural) return Lookup_Info is
      Result : Lookup_Info;
   begin
      if Index >= G16 (L, L.Lookups_At) then
         raise Malformed;
      end if;
      Result.At_Offset := L.Lookups_At + G16 (L, L.Lookups_At + 2 + 2 * Index);
      Result.Kind := G16 (L, Result.At_Offset);
      Result.Flag := G16 (L, Result.At_Offset + 2);
      Result.Subtables := G16 (L, Result.At_Offset + 4);
      if Result.Flag / 16 mod 2 = 1 then
         Result.Mark_Set := G16 (L, Result.At_Offset + 6 + 2 * Result.Subtables);
      end if;
      return Result;
   end Lookup_At;

   --  Whether the lookup's flags skip the glyph at I.
   function Skipped (L : Layout; R : Run; I : Positive; Info : Lookup_Info) return Boolean;
   function Skipped (L : Layout; R : Run; I : Positive; Info : Lookup_Info) return Boolean is
      Glyph : constant Natural := R.Items (I).Glyph;
      Class : constant Natural := Glyph_Class (L, Glyph);
   begin
      if Class = 1 then
         return Info.Flag / 2 mod 2 = 1;
      elsif Class = 2 then
         return Info.Flag / 4 mod 2 = 1;
      elsif Class /= 3 then
         return False;
      elsif Info.Flag / 8 mod 2 = 1 then
         return True;
      elsif Info.Flag / 16 mod 2 = 1 then
         if L.Mark_Sets_At = 0 or else Info.Mark_Set >= R16 (L, L.GDEF, L.Mark_Sets_At + 2) then
            return True;
         end if;
         declare
            Set : constant Natural := L.Mark_Sets_At + R16 (L, L.GDEF, L.Mark_Sets_At + 4 + 4 * Info.Mark_Set) * 65_536
              + R16 (L, L.GDEF, L.Mark_Sets_At + 6 + 4 * Info.Mark_Set);
         begin
            return Coverage (L, L.GDEF, Set, Glyph) < 0;
         end;
      elsif Info.Flag / 256 /= 0 then
         return L.Mark_Classes_At = 0 or else Class_Of (L, L.GDEF, L.Mark_Classes_At, Glyph) /= Info.Flag / 256;
      end if;
      return False;
   end Skipped;

   function Next_Of (L : Layout; R : Run; From : Natural; Info : Lookup_Info) return Natural;
   function Next_Of (L : Layout; R : Run; From : Natural; Info : Lookup_Info) return Natural is
   begin
      for I in From + 1 .. R.Length loop
         if not Skipped (L, R, I, Info) then
            return I;
         end if;
      end loop;
      return 0;
   end Next_Of;

   function Previous_Of (L : Layout; R : Run; From : Natural; Info : Lookup_Info) return Natural;
   function Previous_Of (L : Layout; R : Run; From : Natural; Info : Lookup_Info) return Natural is
   begin
      for I in reverse 1 .. From - 1 loop
         if not Skipped (L, R, I, Info) then
            return I;
         end if;
      end loop;
      return 0;
   end Previous_Of;

   --  Replace the glyph at I with Glyphs, which inherit its properties.
   procedure Replace (R : in out Run; I : Positive; Glyphs : Positions; Count : Natural);
   procedure Replace (R : in out Run; I : Positive; Glyphs : Positions; Count : Natural) is
      Model : constant Item := R.Items (I);
   begin
      if R.Length - 1 + Count > Max_Items then
         raise Too_Long;
      end if;
      R.Items (I + Count .. R.Length - 1 + Count) := R.Items (I + 1 .. R.Length);
      for K in 1 .. Count loop
         R.Items (I + K - 1) := (Model with delta Glyph => Glyphs (K));
      end loop;
      R.Length := R.Length - 1 + Count;
   end Replace;

   procedure Delete (R : in out Run; I : Positive);
   procedure Delete (R : in out Run; I : Positive) is
   begin
      R.Items (I .. R.Length - 1) := R.Items (I + 1 .. R.Length);
      R.Length := R.Length - 1;
   end Delete;

   --  How a sequence of a contextual rule is matched: glyphs, classes of a
   --  class definition, or coverage tables relative to the subtable.
   type Match_Mode is (By_Glyph, By_Class, By_Coverage);
   type Sequence is record
      Mode : Match_Mode := By_Glyph;
      Entries : Natural := 0;  --  Offset of the first entry; entries are 16-bit.
      Count : Natural := 0;
      Table : Natural := 0;    --  The class definition, or the subtable for coverage offsets.
   end record;

   function Entry_Matches (L : Layout; S : Sequence; K : Natural; Glyph : Natural) return Boolean is
     (case S.Mode is
         when By_Glyph => G16 (L, S.Entries + 2 * K) = Glyph,
         when By_Class => Class_Of (L, L.GSUB, S.Table, Glyph) = G16 (L, S.Entries + 2 * K),
         when By_Coverage => Coverage (L, L.GSUB, S.Table + G16 (L, S.Entries + 2 * K), Glyph) >= 0);

   procedure Apply_Subtable
     (L : Layout; R : in out Run; Kind, Sub : Natural; Info : Lookup_Info; Mask : Mask_Type;
      I : Positive; Depth : Natural; Applied : out Boolean; Next : out Positive);

   --  Apply one lookup at I: its first subtable that applies.
   procedure Apply_At
     (L : Layout; R : in out Run; Index : Natural; I : Positive; Mask : Mask_Type; Depth : Natural;
      Applied : out Boolean; Next : out Positive);
   procedure Apply_At
     (L : Layout; R : in out Run; Index : Natural; I : Positive; Mask : Mask_Type; Depth : Natural;
      Applied : out Boolean; Next : out Positive)
   is
      Info : constant Lookup_Info := Lookup_At (L, Index);
      Kind, Sub : Natural;
   begin
      Applied := False;
      Next := I + 1;
      if Depth > Max_Depth or else Skipped (L, R, I, Info) then
         return;
      end if;
      for S in 0 .. Info.Subtables - 1 loop
         Kind := Info.Kind;
         Sub := Info.At_Offset + G16 (L, Info.At_Offset + 6 + 2 * S);
         if Kind = 7 then
            if G16 (L, Sub) /= 1 then
               raise Malformed;
            end if;
            Kind := G16 (L, Sub + 2);
            Sub := Sub + G32 (L, Sub + 4);
         end if;
         Apply_Subtable (L, R, Kind, Sub, Info, Mask, I, Depth, Applied, Next);
         exit when Applied;
      end loop;
   end Apply_At;

   --  Match Input from I (its first entry is the glyph at I and is not
   --  listed), then Backtrack before and Lookahead after it.
   procedure Match
     (L : Layout; R : Run; Info : Lookup_Info; Mask : Mask_Type; I : Positive;
      Backtrack, Input, Lookahead : Sequence; Found : out Positions; Matched : out Boolean);
   procedure Match
     (L : Layout; R : Run; Info : Lookup_Info; Mask : Mask_Type; I : Positive;
      Backtrack, Input, Lookahead : Sequence; Found : out Positions; Matched : out Boolean)
   is
      P : Natural := I;
   begin
      Found := [others => 0];
      Found (1) := I;
      Matched := False;
      if Input.Count + 1 > Max_Context then
         return;
      end if;
      for K in 0 .. Input.Count - 1 loop
         P := Next_Of (L, R, P, Info);
         if P = 0 or else (R.Items (P).Mask and Mask) = 0 or else not Entry_Matches (L, Input, K, R.Items (P).Glyph)
         then
            return;
         end if;
         Found (K + 2) := P;
      end loop;
      for K in 0 .. Lookahead.Count - 1 loop
         P := Next_Of (L, R, P, Info);
         if P = 0 or else not Entry_Matches (L, Lookahead, K, R.Items (P).Glyph) then
            return;
         end if;
      end loop;
      P := I;
      for K in 0 .. Backtrack.Count - 1 loop
         P := Previous_Of (L, R, P, Info);
         if P = 0 or else not Entry_Matches (L, Backtrack, K, R.Items (P).Glyph) then
            return;
         end if;
      end loop;
      Matched := True;
   end Match;

   --  Apply a rule's nested lookups at the matched positions.
   procedure Apply_Records
     (L : Layout; R : in out Run; Records, Count : Natural; Found : in out Positions;
      Length : Positive; Depth : Natural; Next : out Positive);
   procedure Apply_Records
     (L : Layout; R : in out Run; Records, Count : Natural; Found : in out Positions;
      Length : Positive; Depth : Natural; Next : out Positive)
   is
      Sequence_Index, Lookup_Index, Before : Natural;
      Applied : Boolean;
      Ignored : Positive;
   begin
      for K in 0 .. Count - 1 loop
         Sequence_Index := G16 (L, Records + 4 * K);
         Lookup_Index := G16 (L, Records + 4 * K + 2);
         if Sequence_Index < Length then
            Before := R.Length;
            Apply_At (L, R, Lookup_Index, Found (Sequence_Index + 1), All_Masks, Depth + 1, Applied, Ignored);
            if Applied and then R.Length /= Before then
               for J in Sequence_Index + 2 .. Length loop
                  Found (J) := Natural'Max (Found (Sequence_Index + 1), Found (J) + R.Length - Before);
               end loop;
            end if;
         end if;
      end loop;
      Next := Natural'Min (R.Length + 1, Natural'Max (Found (1), Found (Length)) + 1);
   end Apply_Records;

   procedure Apply_Subtable
     (L : Layout; R : in out Run; Kind, Sub : Natural; Info : Lookup_Info; Mask : Mask_Type;
      I : Positive; Depth : Natural; Applied : out Boolean; Next : out Positive)
   is
      Glyph : constant Natural := R.Items (I).Glyph;
      Format : constant Natural := G16 (L, Sub);
      Index : Integer;
      Found : Positions;
      Matched : Boolean;
      None : constant Sequence := (others => <>);

      --  Try each rule of a rule set of a contextual (Chained False) or
      --  chained contextual subtable, matching by Mode.
      procedure Rules (Set : Natural; Chained : Boolean; Mode : Match_Mode; Back, Input, Ahead : Natural);
      procedure Rules (Set : Natural; Chained : Boolean; Mode : Match_Mode; Back, Input, Ahead : Natural) is
         Rule, P, Records, Record_Count : Natural;
         B, S, A : Sequence;
      begin
         for K in 0 .. G16 (L, Set) - 1 loop
            Rule := Set + G16 (L, Set + 2 + 2 * K);
            if Chained then
               B := (Mode, Rule + 2, G16 (L, Rule), Back);
               P := Rule + 2 + 2 * B.Count;
               S := (Mode, P + 2, Natural'Max (1, G16 (L, P)) - 1, Input);
               P := S.Entries + 2 * S.Count;
               A := (Mode, P + 2, G16 (L, P), Ahead);
               P := A.Entries + 2 * A.Count;
               Record_Count := G16 (L, P);
               Records := P + 2;
            else
               B := None;
               A := None;
               S := (Mode, Rule + 4, Natural'Max (1, G16 (L, Rule)) - 1, Input);
               Record_Count := G16 (L, Rule + 2);
               Records := S.Entries + 2 * S.Count;
            end if;
            Match (L, R, Info, Mask, I, B, S, A, Found, Matched);
            if Matched then
               Applied := True;
               Apply_Records (L, R, Records, Record_Count, Found, S.Count + 1, Depth, Next);
               return;
            end if;
         end loop;
      end Rules;
   begin
      Applied := False;
      Next := I + 1;
      case Kind is
         when 1 =>
            Index := Coverage (L, L.GSUB, Sub + G16 (L, Sub + 2), Glyph);
            if Index >= 0 then
               if Format = 1 then
                  R.Items (I).Glyph := (Glyph + G16 (L, Sub + 4)) mod 65_536;
               elsif Format = 2 and then Index < G16 (L, Sub + 4) then
                  R.Items (I).Glyph := G16 (L, Sub + 6 + 2 * Index);
               else
                  raise Malformed;
               end if;
               Applied := True;
            end if;
         when 2 | 3 =>
            Index := Coverage (L, L.GSUB, Sub + G16 (L, Sub + 2), Glyph);
            if Index >= 0 then
               if Format /= 1 or else Index >= G16 (L, Sub + 4) then
                  raise Malformed;
               end if;
               declare
                  Set : constant Natural := Sub + G16 (L, Sub + 6 + 2 * Index);
                  Count : constant Natural := G16 (L, Set);
                  Glyphs : Positions := [others => 0];
               begin
                  if Kind = 3 then
                     if Count > 0 then
                        R.Items (I).Glyph := G16 (L, Set + 2);
                        Applied := True;
                     end if;
                  elsif Count <= Max_Context then
                     for K in 1 .. Count loop
                        Glyphs (K) := G16 (L, Set + 2 * K);
                     end loop;
                     if Count = 0 then
                        Delete (R, I);
                        Next := I;
                     else
                        Replace (R, I, Glyphs, Count);
                        Next := I + Count;
                     end if;
                     Applied := True;
                  end if;
               end;
            end if;
         when 4 =>
            Index := Coverage (L, L.GSUB, Sub + G16 (L, Sub + 2), Glyph);
            if Index >= 0 then
               declare
                  Set : constant Natural := Sub + G16 (L, Sub + 6 + 2 * Index);
                  Ligature, Components : Natural;
               begin
                  for K in 0 .. G16 (L, Set) - 1 loop
                     Ligature := Set + G16 (L, Set + 2 + 2 * K);
                     Components := G16 (L, Ligature + 2);
                     if Components in 1 .. Max_Context then
                        Match (L, R, Info, Mask, I, None, (By_Glyph, Ligature + 4, Components - 1, 0), None,
                               Found, Matched);
                        if Matched then
                           --  Skipped marks between the components stay, after the ligature.
                           for J in reverse 2 .. Components loop
                              Delete (R, Found (J));
                           end loop;
                           R.Items (I).Glyph := G16 (L, Ligature);
                           R.Items (I).Ligated := True;
                           Applied := True;
                           exit;
                        end if;
                     end if;
                  end loop;
               end;
            end if;
         when 5 | 6 =>
            declare
               Chained : constant Boolean := Kind = 6;
            begin
               if Format = 1 then
                  Index := Coverage (L, L.GSUB, Sub + G16 (L, Sub + 2), Glyph);
                  if Index >= 0 and then Index < G16 (L, Sub + 4) and then G16 (L, Sub + 6 + 2 * Index) /= 0 then
                     Rules (Sub + G16 (L, Sub + 6 + 2 * Index), Chained, By_Glyph, 0, 0, 0);
                  end if;
               elsif Format = 2 then
                  if Coverage (L, L.GSUB, Sub + G16 (L, Sub + 2), Glyph) >= 0 then
                     declare
                        Back : constant Natural := (if Chained then Sub + G16 (L, Sub + 4) else 0);
                        Input : constant Natural := Sub + G16 (L, Sub + (if Chained then 6 else 4));
                        Ahead : constant Natural := (if Chained then Sub + G16 (L, Sub + 8) else 0);
                        Sets : constant Natural := Sub + (if Chained then 10 else 6);
                        Class : constant Natural := Class_Of (L, L.GSUB, Input, Glyph);
                     begin
                        if Class < G16 (L, Sets) and then G16 (L, Sets + 2 + 2 * Class) /= 0 then
                           Rules (Sub + G16 (L, Sets + 2 + 2 * Class), Chained, By_Class, Back, Input, Ahead);
                        end if;
                     end;
                  end if;
               elsif Format = 3 then
                  declare
                     B, S, A : Sequence;
                     P, Record_Count, Records : Natural;
                  begin
                     if Chained then
                        B := (By_Coverage, Sub + 4, G16 (L, Sub + 2), Sub);
                        P := B.Entries + 2 * B.Count;
                        S := (By_Coverage, P + 4, Natural'Max (1, G16 (L, P)) - 1, Sub);
                        P := P + 2 + 2 * G16 (L, P);
                        A := (By_Coverage, P + 2, G16 (L, P), Sub);
                        P := A.Entries + 2 * A.Count;
                        Record_Count := G16 (L, P);
                        Records := P + 2;
                     else
                        B := None;
                        A := None;
                        S := (By_Coverage, Sub + 8, Natural'Max (1, G16 (L, Sub + 2)) - 1, Sub);
                        Record_Count := G16 (L, Sub + 4);
                        Records := Sub + 6 + 2 * G16 (L, Sub + 2);
                     end if;
                     --  The first input coverage is the one entry before S.Entries.
                     if Coverage (L, L.GSUB, Sub + G16 (L, S.Entries - 2), Glyph) >= 0 then
                        Match (L, R, Info, Mask, I, B, S, A, Found, Matched);
                        if Matched then
                           Applied := True;
                           Apply_Records (L, R, Records, Record_Count, Found, S.Count + 1, Depth, Next);
                        end if;
                     end if;
                  end;
               end if;
            end;
         when others =>
            null;
      end case;
   end Apply_Subtable;

   --  Apply one lookup across the run, where a glyph's mask meets Mask.
   procedure Apply_Lookup (L : Layout; R : in out Run; Index : Natural; Mask : Mask_Type);
   procedure Apply_Lookup (L : Layout; R : in out Run; Index : Natural; Mask : Mask_Type) is
      I : Positive := 1;
      Applied : Boolean;
      Next : Positive;
   begin
      while I <= R.Length loop
         if (R.Items (I).Mask and Mask) /= 0 then
            Apply_At (L, R, Index, I, Mask, 0, Applied, Next);
            --  A deleted glyph leaves Next at I, now its successor.
            I := (if Applied then Positive'Max (Next, I) else I + 1);
         else
            I := I + 1;
         end if;
      end loop;
   end Apply_Lookup;

   --  A stage: the lookups of some features, in lookup order, each with the
   --  masks of the features naming it.
   type Feature_Mask is record
      Tag : String (1 .. 4);
      Mask : Mask_Type;
   end record;
   type Feature_Masks is array (Positive range <>) of Feature_Mask;
   Max_Stage_Lookups : constant := 512;

   procedure Apply_Stage (L : Layout; R : in out Run; Stage : Feature_Masks);
   procedure Apply_Stage (L : Layout; R : in out Run; Stage : Feature_Masks) is
      Indices : array (1 .. Max_Stage_Lookups) of Natural := [others => 0];
      Masks : array (1 .. Max_Stage_Lookups) of Mask_Type := [others => 0];
      Count : Natural := 0;
      Feature, Index, Table, Position : Natural;
   begin
      if not L.Has_GSUB or else L.Lang = 0 then
         return;
      end if;
      for J in 0 .. G16 (L, L.Lang + 4) - 1 loop
         Feature := G16 (L, L.Lang + 6 + 2 * J);
         if Feature >= G16 (L, L.Features_At) then
            raise Malformed;
         end if;
         for F of Stage loop
            if Tag_Is (L, L.GSUB, L.Features_At + 2 + 6 * Feature, F.Tag) then
               Table := L.Features_At + G16 (L, L.Features_At + 2 + 6 * Feature + 4);
               for K in 0 .. G16 (L, Table + 2) - 1 loop
                  Index := G16 (L, Table + 4 + 2 * K);
                  Position := Count + 1;
                  for P in 1 .. Count loop
                     if Indices (P) >= Index then
                        Position := P;
                        exit;
                     end if;
                  end loop;
                  if Position <= Count and then Indices (Position) = Index then
                     Masks (Position) := Masks (Position) or F.Mask;
                  elsif Count = Max_Stage_Lookups then
                     raise Exhausted;
                  else
                     Indices (Position + 1 .. Count + 1) := Indices (Position .. Count);
                     Masks (Position + 1 .. Count + 1) := Masks (Position .. Count);
                     Indices (Position) := Index;
                     Masks (Position) := F.Mask;
                     Count := Count + 1;
                  end if;
               end loop;
            end if;
         end loop;
      end loop;
      for P in 1 .. Count loop
         Apply_Lookup (L, R, Indices (P), Masks (P));
      end loop;
   end Apply_Stage;

   --  Whether a feature changes a short glyph sequence.
   function Would_Substitute (L : Layout; Glyphs : Positions; Count : Positive; Tag : String) return Boolean;
   function Would_Substitute (L : Layout; Glyphs : Positions; Count : Positive; Tag : String) return Boolean is
      Trial : Run;
   begin
      for K in 1 .. Count loop
         Trial.Items (K) := (Glyph => Glyphs (K), Mask => All_Masks, others => <>);
      end loop;
      Trial.Length := Count;
      Apply_Stage (L, Trial, [(Tag, All_Masks)]);
      return Trial.Length /= Count or else (for some K in 1 .. Count => Trial.Items (K).Glyph /= Glyphs (K));
   end Would_Substitute;

   ---------------------------------------------------------------------------
   --  Shaping
   ---------------------------------------------------------------------------

   function Shape
     (Font   : Fonts.Font;
      Text   : Code_Point_Array;
      Script : Scripts.Script_ID;
      Output : out Shaped_Glyph_Array;
      Count  : out Natural) return Results.Status
   is
      Budget : aliased Counter;
      L : Layout;
      R : Run;
      Kinds : array (1 .. Max_Items) of Syllable_Kind := [others => Other_Syllable];
      --  The index in the text of each syllable's first scalar.
      Starts : array (1 .. Max_Items) of Positive := [others => 1];
      Syllables : Natural := 0;
      Virama, Circle : Natural := 0;
      --  Consonant glyphs whose below-base or post-base form is known.
      type Known is record
         Glyph : Natural;
         Pos : Position;
      end record;
      Cache : array (1 .. 64) of Known;
      Cached : Natural := 0;

      function Glyph_Of (Value : Code_Point) return Natural;
      function Glyph_Of (Value : Code_Point) return Natural is
         Glyph : Glyph_ID;
         use type Fonts.Mapping_Status;
      begin
         if Fonts.Map_Nominal_Glyph (Font, Value, Glyph) = Fonts.Mapped and then Glyph < 65_536 then
            return Natural (Glyph);
         end if;
         return 0;
      end Glyph_Of;

      --  Below_Consonant or Post_Consonant when the font forms one for the
      --  consonant with a virama, else Base_Consonant.
      function Consonant_Position (Glyph : Natural) return Position;
      function Consonant_Position (Glyph : Natural) return Position is
         Result : Position := Base_Consonant;
         function Forms (Tag : String) return Boolean is
           (Would_Substitute (L, [1 => Virama, 2 => Glyph, others => 0], 2, Tag)
            or else Would_Substitute (L, [1 => Glyph, 2 => Virama, others => 0], 2, Tag));
      begin
         for K of Cache (1 .. Cached) loop
            if K.Glyph = Glyph then
               return K.Pos;
            end if;
         end loop;
         if Virama /= 0 and then Glyph /= 0 then
            if Forms ("blwf") then
               Result := Below_Consonant;
            elsif Forms ("pstf") then
               Result := Post_Consonant;
            end if;
         end if;
         if Cached < Cache'Length then
            Cached := Cached + 1;
            Cache (Cached) := (Glyph, Result);
         end if;
         return Result;
      end Consonant_Position;

      function Is_Consonant (I : Positive) return Boolean is (R.Items (I).Cat in Consonant | Ra | Placeholder);
      function Is_Joiner (I : Positive) return Boolean is (R.Items (I).Cat in ZWJ | ZWNJ);
      function Cat (I : Positive) return Category is (if I <= R.Length then R.Items (I).Cat else Other);

      procedure Insert (At_Index : Positive; Value : Item);
      procedure Insert (At_Index : Positive; Value : Item) is
      begin
         if R.Length = Max_Items then
            raise Too_Long;
         end if;
         R.Items (At_Index + 1 .. R.Length + 1) := R.Items (At_Index .. R.Length);
         R.Items (At_Index) := Value;
         R.Length := R.Length + 1;
      end Insert;

      --  Move the item at From to To, shifting those between.
      procedure Move (From, To : Positive);
      procedure Move (From, To : Positive) is
         Moving : constant Item := R.Items (From);
      begin
         if From < To then
            R.Items (From .. To - 1) := R.Items (From + 1 .. To);
         elsif From > To then
            R.Items (To + 1 .. From) := R.Items (To .. From - 1);
         end if;
         R.Items (To) := Moving;
      end Move;

      --  Split the run into syllables, giving each item its syllable and
      --  inserting a dotted circle before marks without a base.
      procedure Find_Syllables;
      procedure Find_Syllables is
         I : Positive := 1;
         First : Positive;
         procedure Tail;
         procedure Tail is
         begin
            while Cat (I) = Matra loop
               I := I + 1;
               if Cat (I) = Nukta then
                  I := I + 1;
               end if;
               if Cat (I) = Halant then
                  I := I + 1;
               end if;
            end loop;
            while Cat (I) = Modifier loop
               I := I + 1;
            end loop;
         end Tail;
      begin
         while I <= R.Length loop
            First := I;
            Syllables := Syllables + 1;
            if Cat (I) in Matra | Nukta | Halant | Modifier and then Circle /= 0 then
               Insert (I, (Code => 16#25CC#, Glyph => Circle, Cluster => R.Items (I).Cluster, Cat => Placeholder,
                           others => <>));
            end if;
            if Is_Consonant (I) then
               Kinds (Syllables) := Consonant_Syllable;
               loop
                  I := I + 1;
                  if Cat (I) = Nukta then
                     I := I + 1;
                  end if;
                  if Cat (I) = Halant then
                     I := I + 1;
                     if Cat (I) in ZWJ | ZWNJ then
                        I := I + 1;
                     end if;
                     exit when Cat (I) not in Consonant | Ra;
                  elsif Cat (I) = ZWJ and then Cat (I + 1) = Halant and then Cat (I + 2) in Consonant | Ra then
                     I := I + 2;
                  else
                     exit;
                  end if;
                  exit when I - First > 24;
               end loop;
               Tail;
            elsif Cat (I) = Vowel then
               Kinds (Syllables) := Vowel_Syllable;
               I := I + 1;
               if Cat (I) = Nukta then
                  I := I + 1;
               end if;
               Tail;
            else
               Kinds (Syllables) := Other_Syllable;
               I := I + 1;
            end if;
            Starts (Syllables) := R.Items (First).Cluster;
            for K in First .. I - 1 loop
               R.Items (K).Syllable := Syllables;
            end loop;
         end loop;
      end Find_Syllables;

      --  The first and last items of syllable N, which are contiguous.
      procedure Bounds (N : Positive; From : in out Positive; First, Last : out Natural);
      procedure Bounds (N : Positive; From : in out Positive; First, Last : out Natural) is
      begin
         while From <= R.Length and then R.Items (From).Syllable /= N loop
            From := From + 1;
         end loop;
         First := From;
         Last := From - 1;
         while Last < R.Length and then R.Items (Last + 1).Syllable = N loop
            Last := Last + 1;
         end loop;
      end Bounds;

      procedure Initial_Reordering (S, E : Positive);
      procedure Initial_Reordering (S, E : Positive) is
         Has_Reph : Boolean := False;
         Limit : Positive := S;
         Base : Positive := E + 1;
         Seen_Below : Boolean := False;
         I : Natural;
      begin
         if E - S >= 2 and then R.Items (S).Cat = Ra and then R.Items (S + 1).Cat = Halant
           and then (if Explicit_Reph (Script) then R.Items (S + 2).Cat = ZWJ else not Is_Joiner (S + 2))
           and then Would_Substitute (L, [1 => R.Items (S).Glyph, 2 => R.Items (S + 1).Glyph, others => 0], 2,
                                      "rphf")
         then
            Has_Reph := True;
            Limit := S + 2;
         end if;
         I := E + 1;
         loop
            I := I - 1;
            exit when I < Limit;
            if Is_Consonant (I) then
               declare
                  P : constant Position := Consonant_Position (R.Items (I).Glyph);
               begin
                  R.Items (I).Pos := P;
                  if P /= Below_Consonant and then (P /= Post_Consonant or else Seen_Below) then
                     Base := I;
                     exit;
                  end if;
                  Seen_Below := Seen_Below or else P = Below_Consonant;
                  Base := I;
               end;
            elsif I > S and then R.Items (I).Cat = ZWJ and then R.Items (I - 1).Cat = Halant then
               exit;
            end if;
         end loop;
         if Base > E then
            Has_Reph := False;
            Base := S;
         end if;
         for K in S .. E loop
            declare
               It : Item renames R.Items (K);
            begin
               case It.Cat is
                  when Consonant | Ra | Placeholder =>
                     if K < Base then
                        It.Pos := Pre_Consonant;
                     elsif K = Base then
                        It.Pos := Base_Consonant;
                     elsif It.Pos not in Below_Consonant | Post_Consonant then
                        It.Pos := After_Main;
                     end if;
                  when Matra => It.Pos := Matra_Position (It.Code, Script);
                  when Modifier => It.Pos := Syllable_Modifier;
                  when Nukta | Halant | ZWJ | ZWNJ =>
                     It.Pos := (if K = S then Base_Consonant else R.Items (K - 1).Pos);
                  when others => It.Pos := After_Main;
               end case;
            end;
         end loop;
         if Has_Reph then
            R.Items (S).Pos := Reph_Position;
            R.Items (S + 1).Pos := Reph_Position;
         end if;
         --  A stable sort by position: only pre-base matras move far.
         for K in S + 1 .. E loop
            declare
               J : Positive := K;
            begin
               while J > S and then R.Items (J - 1).Pos > R.Items (J).Pos loop
                  Move (J, J - 1);
                  J := J - 1;
               end loop;
            end;
         end loop;
         Base := E + 1;
         for K in S .. E loop
            if R.Items (K).Pos = Base_Consonant then
               Base := K;
               exit;
            end if;
         end loop;
         for K in S .. E loop
            declare
               It : Item renames R.Items (K);
            begin
               It.Mask := It.Mask or Global_Mask;
               if It.Pos = Reph_Position then
                  It.Mask := It.Mask or Rphf_Mask;
               elsif K < Base then
                  It.Mask := It.Mask or Half_Mask or (if Below_Before_Base (Script) then Blwf_Mask else 0);
               elsif K > Base then
                  It.Mask := It.Mask or Blwf_Mask or Abvf_Mask or Pstf_Mask;
               end if;
            end;
         end loop;
         --  A ZWNJ keeps the consonant before it from taking its half form.
         for K in S + 1 .. E loop
            if R.Items (K).Cat = ZWNJ then
               declare
                  J : Natural := K;
               begin
                  loop
                     J := J - 1;
                     R.Items (J).Mask := R.Items (J).Mask and not Half_Mask;
                     exit when J <= S or else Is_Consonant (J);
                  end loop;
               end;
            end if;
         end loop;
      end Initial_Reordering;

      procedure Final_Reordering (S, E : Positive);
      procedure Final_Reordering (S, E : Positive) is
         Finish : constant Positive := E + 1;
         Base : Positive := Finish;
         New_Position : Natural;
         function Is_Halant (I : Positive) return Boolean is (R.Items (I).Cat = Halant);
      begin
         for K in S .. E loop
            if R.Items (K).Pos >= Base_Consonant then
               Base := (if S < K and then R.Items (K).Pos > Base_Consonant then K - 1 else K);
               exit;
            end if;
         end loop;
         if Base = Finish and then S < Base and then R.Items (Base - 1).Cat = ZWJ then
            Base := Base - 1;
         end if;
         if Base < Finish then
            while S < Base and then R.Items (Base).Cat in Nukta | Halant loop
               Base := Base - 1;
            end loop;
         end if;
         --  The pre-base matra moves after the last virama left standing
         --  before the base, if any.
         if S + 1 < Finish and then S < Base then
            New_Position := (if Base = Finish then Base - 2 else Base - 1);
            if New_Position < S then
               New_Position := S;
            end if;
            if Script not in Scripts.Malayalam_Script | Scripts.Tamil_Script then
               while New_Position > S and then R.Items (New_Position).Cat not in Matra | Halant loop
                  New_Position := New_Position - 1;
               end loop;
               if Is_Halant (New_Position) and then R.Items (New_Position).Pos /= Pre_Matra then
                  if New_Position + 1 < Finish and then Is_Joiner (New_Position + 1) then
                     New_Position := New_Position + 1;
                  end if;
               else
                  New_Position := S;
               end if;
            end if;
            if S < New_Position and then R.Items (New_Position).Pos /= Pre_Matra then
               for K in reverse S + 1 .. New_Position loop
                  if R.Items (K - 1).Pos = Pre_Matra then
                     if K - 1 < Base and then Base <= New_Position then
                        Base := Base - 1;
                     end if;
                     Move (K - 1, New_Position);
                     New_Position := New_Position - 1;
                  end if;
               end loop;
            end if;
         end if;
         --  The reph, if the font formed one.
         if S + 1 < Finish and then R.Items (S).Pos = Reph_Position and then R.Items (S).Ligated then
            declare
               Placement : constant Reph_Placement := Reph_Of (Script);
               Target : Natural;
               Done : Boolean := False;
            begin
               --  After an explicit virama between the reph and the base.
               Target := S + 1;
               while Target < Base and then not Is_Halant (Target) loop
                  Target := Target + 1;
               end loop;
               if Target < Base and then Is_Halant (Target) then
                  if Target + 1 < Base and then Is_Joiner (Target + 1) then
                     Target := Target + 1;
                  end if;
                  Done := True;
               end if;
               if not Done and then Placement = After_Main_Reph then
                  Target := Base;
                  while Target + 1 < Finish and then R.Items (Target + 1).Pos <= After_Main loop
                     Target := Target + 1;
                  end loop;
                  Done := Target < Finish;
               end if;
               if not Done and then Placement = After_Sub_Reph then
                  Target := Base;
                  while Target + 1 < Finish and then R.Items (Target + 1).Pos not in Post_Consonant | After_Post
                    | Syllable_Modifier
                  loop
                     Target := Target + 1;
                  end loop;
                  Done := Target < Finish;
               end if;
               if not Done then
                  --  The end of the syllable, before its modifiers and before a
                  --  virama that follows a matra.
                  Target := E;
                  while Target > S and then R.Items (Target).Pos = Syllable_Modifier loop
                     Target := Target - 1;
                  end loop;
                  if Is_Halant (Target) then
                     for K in Base + 1 .. Target - 1 loop
                        if R.Items (K).Cat = Matra then
                           Target := Target - 1;
                           exit;
                        end if;
                     end loop;
                  end if;
               end if;
               Move (S, Target);
            end;
         end if;
      end Final_Reordering;

      Basic : constant array (1 .. 12) of Feature_Mask :=
        [("locl", Global_Mask), ("ccmp", Global_Mask), ("nukt", Global_Mask), ("akhn", Global_Mask),
         ("rphf", Rphf_Mask), ("rkrf", Global_Mask), ("blwf", Blwf_Mask), ("abvf", Abvf_Mask),
         ("half", Half_Mask), ("pstf", Pstf_Mask), ("vatu", Global_Mask), ("cjct", Global_Mask)];
      Presentation : constant Feature_Masks :=
        [("pres", Global_Mask), ("abvs", Global_Mask), ("blws", Global_Mask), ("psts", Global_Mask),
         ("haln", Global_Mask)];
      Common : constant Feature_Masks :=
        [("calt", Global_Mask), ("clig", Global_Mask), ("liga", Global_Mask), ("rclt", Global_Mask)];
      Parts_Of : Parts;
      From : Positive;
      First, Last : Natural;
   begin
      Count := 0;
      Output := [others => (others => <>)];
      if Text'Length > Max_Text then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;
      L.Budget := Budget'Unchecked_Access;
      Open (L, Font, Script);
      Virama := Glyph_Of (Code_Point (Block (Script) + 16#4D#));
      Circle := Glyph_Of (16#25CC#);
      for I in Text'Range loop
         Parts_Of := Decomposition (Text (I));
         for P of Parts_Of loop
            exit when P = 0;
            R.Length := R.Length + 1;
            R.Items (R.Length) :=
              (Code => P, Glyph => Glyph_Of (P), Cluster => I - Text'First + 1, Mask => Global_Mask,
               Cat => Category_Of (P, Script), others => <>);
         end loop;
      end loop;
      Find_Syllables;
      From := 1;
      for N in 1 .. Syllables loop
         Bounds (N, From, First, Last);
         if Kinds (N) = Consonant_Syllable and then Last > First then
            Initial_Reordering (First, Last);
         end if;
      end loop;
      for F of Basic loop
         Apply_Stage (L, R, [F]);
      end loop;
      From := 1;
      for N in 1 .. Syllables loop
         Bounds (N, From, First, Last);
         if Kinds (N) = Consonant_Syllable and then Last > First then
            Final_Reordering (First, Last);
         end if;
      end loop;
      Apply_Stage (L, R, Presentation);
      Apply_Stage (L, R, Common);
      if R.Length > Output'Length then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;
      --  Each syllable is one cluster, at its first scalar.
      for K in 1 .. R.Length loop
         Output (Output'First + K - 1) := (Glyph_ID (R.Items (K).Glyph), Starts (R.Items (K).Syllable));
      end loop;
      Count := R.Length;
      return Results.Success;
   exception
      when Malformed =>
         Count := 0;
         return Results.Failure (Errors.Malformed_Font);
      when Exhausted =>
         Count := 0;
         return Results.Failure (Errors.Resource_Limit_Exceeded);
      when Too_Long =>
         Count := 0;
         return Results.Failure (Errors.Capacity_Exceeded);
   end Shape;

end Shaping.Indic;
