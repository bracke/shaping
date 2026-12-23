with Interfaces;
with Shaping.Errors;
with Shaping.OpenType_Engine; use Shaping.OpenType_Engine;
with Shaping.Unicode;

package body Shaping.Indic is
   use type Interfaces.Unsigned_32;
   use type Scripts.Script_ID;

   type Side is (Left, Right, Top, Bottom);
   type Reph_Placement is (After_Main_Reph, After_Sub_Reph, Before_Post_Reph, After_Post_Reph);
   type Syllable_Kind is (Consonant_Syllable, Vowel_Syllable, Other_Syllable);

   Global_Mask : constant Mask_Type := 1;
   Rphf_Mask : constant Mask_Type := 2;
   Half_Mask : constant Mask_Type := 4;
   Blwf_Mask : constant Mask_Type := 8;
   Abvf_Mask : constant Mask_Type := 16;
   Pstf_Mask : constant Mask_Type := 32;
   Pref_Mask : constant Mask_Type := 64;
   Init_Mask : constant Mask_Type := 128;
   function Script_Of (Value : Code_Point) return Scripts.Script_ID is
     (if Value in 16#900# .. 16#DFF#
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
      elsif Script = Scripts.Sinhala_Script then
         return (case O is
                    when 16#01# .. 16#03# => Modifier,
                    when 16#05# .. 16#16# => Vowel,
                    when 16#1A# .. 16#46# => (if O = 16#3B# then Ra else Consonant),
                    when 16#4A# => Halant,
                    when 16#4F# .. 16#5F# | 16#72# .. 16#73# => Matra,
                    when others => Other);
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
         when Scripts.Sinhala_Script =>
            return (case O is
                       when 16#52# .. 16#53# | 16#5A# => Top,
                       when 16#54# | 16#56# => Bottom,
                       when 16#59# | 16#5B# => Left,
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
         when Scripts.Sinhala_Script => return After_Sub;
         when others => return (if S = Top then After_Sub else After_Post);
      end case;
   end Matra_Position;

   function Reph_Of (Script : Scripts.Script_ID) return Reph_Placement is
     (case Script is
         when Scripts.Bengali_Script => After_Sub_Reph,
         when Scripts.Gurmukhi_Script => Before_Post_Reph,
         when Scripts.Oriya_Script | Scripts.Malayalam_Script | Scripts.Sinhala_Script => After_Main_Reph,
         when Scripts.Tamil_Script | Scripts.Telugu_Script | Scripts.Kannada_Script => After_Post_Reph,
         when others => Before_Post_Reph);

   --  Telugu and Kannada apply blwf only after the base.
   function Below_Before_Base (Script : Scripts.Script_ID) return Boolean is
     (Script not in Scripts.Telugu_Script | Scripts.Kannada_Script);

   --  Telugu and Sinhala form a reph only from Ra, virama and ZWJ.
   function Explicit_Reph (Script : Scripts.Script_ID) return Boolean is
     (Script in Scripts.Telugu_Script | Scripts.Sinhala_Script);

   --  The virama of a script: Sinhala's al-lakuna stands apart.
   function Virama_Of (Script : Scripts.Script_ID) return Code_Point is
     (if Script = Scripts.Sinhala_Script then 16#DCA# else Code_Point (Block (Script) + 16#4D#));

   --  Whether a scalar is a letter, a mark or a format character, which
   --  continue a word: init applies only at a word's start.
   function Letter_Or_Mark (Value : Code_Point) return Boolean is
     (Value in 16#200C# | 16#200D#
      or else (Value in 16#900# .. 16#DFF# and then (Natural (Value) mod 16#80#) not in 16#64# .. 16#6F#)
      or else Unicode.Category_Of (Value) in Unicode.Uppercase_Letter | Unicode.Lowercase_Letter
                                            | Unicode.Other_Letter | Unicode.Nonspacing_Mark | Unicode.Format);

   --  Sinhala's split vowel signs, whose first part is always U+0DD9.
   function Is_Sinhala_Split (Value : Code_Point) return Boolean is (Value in 16#DDA# | 16#DDC# .. 16#DDE#);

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
         when 16#DDA# => [16#DD9#, 16#DCA#, 0], when 16#DDC# => [16#DD9#, 16#DCF#, 0],
         when 16#DDD# => [16#DD9#, 16#DCF#, 16#DCA#], when 16#DDE# => [16#DD9#, 16#DDF#, 0],
         when others => [Value, 0, 0]);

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
            if Forms ("blwf") or else Forms ("vatu") then
               Result := Below_Consonant;
            elsif Forms ("pstf") or else Forms ("pref") then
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
         --  In explicit mode the ZWJ may be part of what rphf forms.
         if E - S >= 2 and then R.Items (S).Cat = Ra and then R.Items (S + 1).Cat = Halant
           and then (if Explicit_Reph (Script) then R.Items (S + 2).Cat = ZWJ else not Is_Joiner (S + 2))
           and then (Would_Substitute (L, [1 => R.Items (S).Glyph, 2 => R.Items (S + 1).Glyph, others => 0], 2,
                                       "rphf")
                     or else (Explicit_Reph (Script)
                              and then Would_Substitute (L, [1 => R.Items (S).Glyph, 2 => R.Items (S + 1).Glyph,
                                                             3 => R.Items (S + 2).Glyph, others => 0], 3, "rphf")))
         then
            Has_Reph := True;
            Limit := S + 2;
            while Limit <= E and then Is_Joiner (Limit) loop
               Limit := Limit + 1;
            end loop;
         end if;
         --  Without a reph a syllable may have no base: a ZWJ after a
         --  virama ends the search and asks for the half forms before it.
         Base := (if Has_Reph then S else E + 1);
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
         if Script = Scripts.Sinhala_Script then
            --  The last consonant not after a ZWJ, which asks for a
            --  subjoined form, is the base; those after it are below it.
            Base := (if Has_Reph then S else Limit);
            for K in Limit .. E loop
               if Is_Consonant (K) then
                  exit when Limit < K and then R.Items (K - 1).Cat = ZWJ;
                  Base := K;
               end if;
            end loop;
            for K in Base + 1 .. E loop
               if Is_Consonant (K) then
                  R.Items (K).Pos := Below_Consonant;
               end if;
            end loop;
         end if;
         --  A reph needs another consonant: else Ra is the base.
         if Has_Reph and then Base = S and then Limit - Base <= 2 then
            Has_Reph := False;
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
            for K in S .. Limit - 1 loop
               R.Items (K).Pos := Reph_Position;
            end loop;
         end if;
         --  A post-base consonant owns what stands before it since the last
         --  consonant or matra, as its virama.
         declare
            Last : Positive := Base;
         begin
            for K in Base + 1 .. E loop
               if Is_Consonant (K) then
                  for J in Last + 1 .. K - 1 loop
                     if R.Items (J).Pos < Syllable_Modifier then
                        R.Items (J).Pos := R.Items (K).Pos;
                     end if;
                  end loop;
                  Last := K;
               elsif R.Items (K).Cat = Matra then
                  Last := K;
               end if;
            end loop;
         end;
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
         --  The first virama and consonant after the base that the font's
         --  pref forms, the pre-base-reordering Ra.
         for K in Base + 1 .. E - 1 loop
            if Would_Substitute (L, [1 => R.Items (K).Glyph, 2 => R.Items (K + 1).Glyph, others => 0], 2, "pref")
            then
               R.Items (K).Mask := R.Items (K).Mask or Pref_Mask;
               R.Items (K + 1).Mask := R.Items (K + 1).Mask or Pref_Mask;
               exit;
            end if;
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
         if S + 1 < Finish and then R.Items (S).Pos = Reph_Position and then R.Items (S).Ligated
           and then not R.Items (S).Multiplied
         then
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
               if S < Base and then Base <= Target then
                  Base := Base - 1;
               end if;
            end;
         end if;
         --  The pre-base-reordering Ra, if pref formed it, goes before the
         --  base, after a virama left standing before it.
         for K in Base + 1 .. (if Base < E then E else 0) loop
            if (R.Items (K).Mask and Pref_Mask) /= 0 then
               if R.Items (K).Ligated and then not R.Items (K).Multiplied then
                  New_Position := Base;
                  if Script not in Scripts.Malayalam_Script | Scripts.Tamil_Script then
                     while New_Position > S and then R.Items (New_Position - 1).Cat not in Matra | Halant loop
                        New_Position := New_Position - 1;
                     end loop;
                  end if;
                  if New_Position > S and then Is_Halant (New_Position - 1) and then New_Position < Finish
                    and then Is_Joiner (New_Position)
                  then
                     New_Position := New_Position + 1;
                  end if;
                  Move (K, New_Position);
               end if;
               exit;
            end if;
         end loop;
         --  init applies to a pre-base matra that starts a word.
         if R.Items (S).Pos = Pre_Matra and then (S = 1 or else not Letter_Or_Mark (R.Items (S - 1).Code)) then
            R.Items (S).Mask := R.Items (S).Mask or Init_Mask;
         end if;
      end Final_Reordering;

      Basic : constant array (1 .. 13) of Feature_Mask :=
        [("locl", Global_Mask), ("ccmp", Global_Mask), ("nukt", Global_Mask), ("akhn", Global_Mask),
         ("rphf", Rphf_Mask), ("rkrf", Global_Mask), ("pref", Pref_Mask), ("blwf", Blwf_Mask),
         ("abvf", Abvf_Mask), ("half", Half_Mask), ("pstf", Pstf_Mask), ("vatu", Global_Mask),
         ("cjct", Global_Mask)];
      Presentation : constant Feature_Masks :=
        [("init", Init_Mask), ("pres", Global_Mask), ("abvs", Global_Mask), ("blws", Global_Mask),
         ("psts", Global_Mask), ("haln", Global_Mask)];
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
      Open (L, Font, (case Script is
                         when Scripts.Devanagari_Script => "dev2deva", when Scripts.Bengali_Script => "bng2beng",
                         when Scripts.Gurmukhi_Script => "gur2guru", when Scripts.Gujarati_Script => "gjr2gujr",
                         when Scripts.Oriya_Script => "ory2orya", when Scripts.Tamil_Script => "tml2taml",
                         when Scripts.Telugu_Script => "tel2telu", when Scripts.Kannada_Script => "knd2knda",
                         when Scripts.Sinhala_Script => "sinh", when others => "mlm2mlym"));
      Virama := Glyph_Of (Virama_Of (Script));
      Circle := Glyph_Of (16#25CC#);
      for I in Text'Range loop
         --  As Uniscribe does, a Sinhala split vowel sign whose glyph the
         --  font's pstf changes is shaped as U+0DD9 and itself; others decompose.
         Parts_Of := (if Is_Sinhala_Split (Text (I))
                        and then Would_Substitute (L, [1 => Glyph_Of (Text (I)), others => 0], 1, "pstf")
                      then [16#DD9#, Text (I), 0] else Decomposition (Text (I)));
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
