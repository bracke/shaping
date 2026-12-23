with Shaping.Results;
with Shaping.Tags;

package body Shaping.OpenType_Engine is
   use type Interfaces.Unsigned_32;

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

   procedure Open (L : in out Layout; Font : Fonts.Font; Script_Tags : String) is
      Info : Faces.Table_Info;
      Face : constant Faces.Face := Fonts.Source_Face (Font);
      Number : constant Face_Index := Fonts.Face_Number (Font);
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
      for K in 0 .. Script_Tags'Length / 4 - 1 loop
         exit when Script_At /= 0;
         Script_At := Find (Script_Tags (Script_Tags'First + 4 * K .. Script_Tags'First + 4 * K + 3));
      end loop;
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
         R.Items (I + K - 1) :=
           (Model with delta Glyph => Glyphs (K), Multiplied => Model.Multiplied or else Count > 1);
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

   Max_Stage_Lookups : constant := 512;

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

end Shaping.OpenType_Engine;
