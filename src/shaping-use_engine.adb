with Interfaces;
with Shaping.Errors;
with Shaping.Joining;
with Shaping.Unicode;
with Shaping.OpenType_Engine; use Shaping.OpenType_Engine;
with Shaping.Universal_Data; use Shaping.Universal_Data;

--  The syllables, masks, feature stages and reordering follow HarfBuzz's
--  Universal Shaping Engine (hb-ot-shaper-use), its grammar evaluated as
--  sets of reachable positions.
package body Shaping.USE_Engine is
   use type Interfaces.Unsigned_32;

   Global_Mask : constant Mask_Type := 1;
   Rphf_Mask : constant Mask_Type := 2;
   Isol_Mask : constant Mask_Type := 4;
   Init_Mask : constant Mask_Type := 8;
   Medi_Mask : constant Mask_Type := 16;
   Fina_Mask : constant Mask_Type := 32;

   type Syllable_Type is
     (Virama_Terminated, Sakot_Terminated, Standard, Number_Joiner_Terminated, Numeral, Symbol, Hieroglyph,
      Non_Cluster, Broken);

   function Lookup (Value : Code_Point) return Range_Entry;
   function Lookup (Value : Code_Point) return Range_Entry is
      Low : Positive := Entries'First;
      High : Natural := Entries'Last;
      Middle : Positive;
      V : constant Natural := Natural (Value);
   begin
      while Low <= High loop
         Middle := (Low + High) / 2;
         if V < Entries (Middle).First then
            High := Middle - 1;
         elsif V > Entries (Middle).Last then
            Low := Middle + 1;
         else
            return Entries (Middle);
         end if;
      end loop;
      return (V, V, O, 0, False);
   end Lookup;

   function Combining_Class (Value : Code_Point) return Natural;
   function Combining_Class (Value : Code_Point) return Natural is
      Low : Positive := Classes'First;
      High : Natural := Classes'Last;
      Middle : Positive;
      V : constant Natural := Natural (Value);
   begin
      while Low <= High loop
         Middle := (Low + High) / 2;
         if V < Classes (Middle).First then
            High := Middle - 1;
         elsif V > Classes (Middle).Last then
            Low := Middle + 1;
         else
            return Classes (Middle).Class;
         end if;
      end loop;
      return 0;
   end Combining_Class;

   --  The canonical decomposition of a scalar, one step; 0 for none.
   function Decomposition_Of (Value : Code_Point) return Natural;
   function Decomposition_Of (Value : Code_Point) return Natural is
      Low : Positive := Decompositions'First;
      High : Natural := Decompositions'Last;
      Middle : Positive;
      V : constant Natural := Natural (Value);
   begin
      while Low <= High loop
         Middle := (Low + High) / 2;
         if V < Decompositions (Middle).Value then
            High := Middle - 1;
         elsif V > Decompositions (Middle).Value then
            Low := Middle + 1;
         else
            return Middle;
         end if;
      end loop;
      return 0;
   end Decomposition_Of;

   function Compose (First, Second : Code_Point; Composed : out Code_Point) return Boolean;
   function Compose (First, Second : Code_Point; Composed : out Code_Point) return Boolean is
   begin
      for D of Decompositions loop
         if D.Composes and then D.First = Natural (First) and then D.Second = Natural (Second) then
            Composed := Code_Point (D.Value);
            return True;
         end if;
      end loop;
      Composed := 0;
      return False;
   end Compose;

   function Script_Tag (Value : Code_Point) return String is
      E : constant Range_Entry := Lookup (Value);
   begin
      return (if E.Script = 0 then "" else Tags (4 * E.Script - 3 .. 4 * E.Script));
   end Script_Tag;

   function Continues (Value : Code_Point) return Boolean is
      E : constant Range_Entry := Lookup (Value);
   begin
      return E.Script = 0 and then E.Category /= O;
   end Continues;

   --  The combining class HarfBuzz sorts marks by: Tibetan's vowel sign u
   --  before sign i, and sakot, padma and tsa-phru where its shapers want them.
   function Sort_Class (Value : Code_Point) return Natural is
     (case Value is
         when 16#1A60# | 16#0FC6# => 254,
         when 16#0F39# => 127,
         when others =>
           (case Combining_Class (Value) is
               when 130 => 132,
               when 132 => 131,
               when others => Combining_Class (Value)));

   function Joins (Script_Tag : String) return Boolean;
   function Joins (Script_Tag : String) return Boolean is
   begin
      for I in 1 .. Tag_Count loop
         if Tags (4 * I - 3 .. 4 * I) = Script_Tag then
            return Joining_Scripts (I);
         end if;
      end loop;
      return False;
   end Joins;

   --  Whether HarfBuzz gives the font's run of the script its default
   --  shaper: when the font's GSUB has a DFLT record but none of its own.
   function Default_Shaper (L : Layout) return Boolean is (L.Has_Table and then not L.Own_Script and then L.Lang /= 0);

   function Marks (Font : Fonts.Font; Script_Tag : String) return Positioning.Mark_Widths is
      Budget : aliased Counter;
      L : Layout;
   begin
      L.Budget := Budget'Unchecked_Access;
      Open (L, Font, Script_Tag);
      return (if Default_Shaper (L) then Positioning.Zeroed_Last else Positioning.Zeroed_First);
   exception
      when Malformed | Exhausted =>
         return Positioning.Zeroed_First;
   end Marks;

   function Shape
     (Font       : Fonts.Font;
      Text       : Code_Point_Array;
      Script_Tag : String;
      Output     : out Indic.Shaped_Glyph_Array;
      Count      : out Natural) return Results.Status
   is
      Budget : aliased Counter;
      L : Layout;
      Buffer : Run;
      Circle : Natural := 0;
      Syllables : Natural := 0;
      Types : array (1 .. Max_Items) of Syllable_Type := [others => Non_Cluster];
      Starts : array (1 .. Max_Items) of Positive := [others => 1];

      function Cat (I : Positive) return USE_Category is (USE_Category'Val (Buffer.Items (I).Kind));
      procedure Set_Cat (I : Positive; C : USE_Category);
      procedure Set_Cat (I : Positive; C : USE_Category) is
      begin
         Buffer.Items (I).Kind := USE_Category'Pos (C);
      end Set_Cat;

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

      procedure Insert (At_Index : Positive; Value : Item);
      procedure Insert (At_Index : Positive; Value : Item) is
      begin
         if Buffer.Length = Max_Items then
            raise Too_Long;
         end if;
         Buffer.Items (At_Index + 1 .. Buffer.Length + 1) := Buffer.Items (At_Index .. Buffer.Length);
         Buffer.Items (At_Index) := Value;
         Buffer.Length := Buffer.Length + 1;
      end Insert;

      procedure Move (From, To : Positive);
      procedure Move (From, To : Positive) is
         Moving : constant Item := Buffer.Items (From);
      begin
         if From < To then
            Buffer.Items (From .. To - 1) := Buffer.Items (From + 1 .. To);
         elsif From > To then
            Buffer.Items (To + 1 .. From) := Buffer.Items (To .. From - 1);
         end if;
         Buffer.Items (To) := Moving;
      end Move;

      --  Mark-like categories: a ZWNJ before one does not end a syllable.
      function Is_Mark (I : Positive) return Boolean is (Lookup (Buffer.Items (I).Code).Mark);

      ------------------------------------------------------------------------
      --  The syllable grammar, over the categories of the items the machine
      --  sees: sets of the positions a pattern can reach.
      ------------------------------------------------------------------------

      Seq : array (1 .. Max_Items) of USE_Category;
      Map : array (1 .. Max_Items + 1) of Positive;
      Symbols : Natural := 0;
      type Set is array (1 .. Max_Items + 1) of Boolean with Pack;
      Empty : constant Set := [others => False];
      type Cat_Set is array (USE_Category) of Boolean with Pack;
      type Step is access function (From : Set) return Set;

      function Sym (From : Set; C : Cat_Set) return Set;
      function Sym (From : Set; C : Cat_Set) return Set is
         Result : Set := Empty;
      begin
         for P in 1 .. Symbols loop
            if From (P) and then C (Seq (P)) then
               Result (P + 1) := True;
            end if;
         end loop;
         return Result;
      end Sym;
      function One (C : USE_Category) return Cat_Set is [for K in USE_Category => K = C];
      function Sym (From : Set; C : USE_Category) return Set is (Sym (From, One (C)));
      function Opt (From : Set; C : USE_Category) return Set is (From or Sym (From, C));

      function Star (From : Set; F : Step) return Set;
      function Star (From : Set; F : Step) return Set is
         Reached : Set := From;
         Frontier : Set := From;
      begin
         loop
            Frontier := F (Frontier) and not Reached;
            exit when Frontier = Empty;
            Reached := Reached or Frontier;
         end loop;
         return Reached;
      end Star;
      function Star (From : Set; C : USE_Category) return Set;
      function Star (From : Set; C : USE_Category) return Set is
         Reached : Set := From;
         Frontier : Set := From;
      begin
         loop
            Frontier := Sym (Frontier, C) and not Reached;
            exit when Frontier = Empty;
            Reached := Reached or Frontier;
         end loop;
         return Reached;
      end Star;
      function Plus (From : Set; C : USE_Category) return Set is (Star (Sym (From, C), C));

      Halants : constant Cat_Set := [H | HVM | Stacker | Sk => True, others => False];

      --  (h B | SUB) CMAbv* CMBlw*
      function Modifier_Group (From : Set) return Set is
        (Star (Star (Sym (Sym (From, Halants), B) or Sym (From, SUB), CMAbv), CMBlw));
      function Consonant_Modifiers (From : Set) return Set is
        (Star (Star (Star (From, CMAbv), CMBlw), Modifier_Group'Access));
      function Medial_Consonants (From : Set) return Set is
        (Opt (Opt (Opt (Opt (From, MPre), MAbv), MBlw), MPst));
      function Dependent_Vowels (From : Set) return Set is
        (Star (Star (Star (Star (From, VPre), VAbv), VBlw), VPst) or Sym (From, H));
      function Vowel_Modifiers (From : Set) return Set is
        (Star (Star (Star (Star (Opt (From, HVM), VMPre), VMAbv), VMBlw), VMPst));
      function Sakot_Base (From : Set) return Set is (Sym (Sym (From, Sk), B));
      function Middle (From : Set) return Set is
        (Star (Vowel_Modifiers (Dependent_Vowels (Medial_Consonants (Consonant_Modifiers (From)))),
               Sakot_Base'Access));
      function Final_Consonants (From : Set) return Set is (Star (Star (Star (From, FAbv), FBlw), FPst));
      function Final_Modifiers (From : Set) return Set is
        (Star (Star (From, FMAbv), FMBlw) or Opt (From, FMPst));
      function Tail (From : Set) return Set is (Final_Modifiers (Final_Consonants (Middle (From))));
      function Start (From : Set) return Set is
        (Sym (From or Sym (From, [R | CS => True, others => False]), [B | GB => True, others => False]));
      function Joined_Number (From : Set) return Set is (Sym (Sym (From, HN), N));
      function Number_Joiner_Tail (From : Set) return Set is (Sym (Star (From, Joined_Number'Access), HN));
      function Numeral_Tail (From : Set) return Set is (Star (Joined_Number (From), Joined_Number'Access));
      function Symbol_Tail (From : Set) return Set is (Star (Plus (From, SMAbv), SMBlw) or Plus (From, SMBlw));
      function Virama_Tail (From : Set) return Set is (Sym (Consonant_Modifiers (From), Stacker));
      function Sakot_Tail (From : Set) return Set is (Sym (Middle (From), Sk));
      --  G HR? HM? SE*
      function Hieroglyph_Group (From : Set) return Set is (Star (Opt (Opt (Sym (From, G), HR), HM), SE));
      --  J SB* (G HR? HM? SE*)?
      function Joined_Glyphs (From : Set) return Set is
        (Star (Sym (From, J), SB) or Hieroglyph_Group (Star (Sym (From, J), SB)));
      --  Any of the tails a broken or symbol cluster takes.
      function Any_Tail (From : Set) return Set is
        (Tail (From) or Sakot_Tail (From) or Symbol_Tail (From) or Virama_Tail (From));

      function Last_Of (S : Set) return Natural;
      function Last_Of (S : Set) return Natural is
      begin
         for P in reverse S'Range loop
            if S (P) then
               return P;
            end if;
         end loop;
         return 0;
      end Last_Of;

      --  Split the items into syllables, longest match first and the
      --  earlier pattern on a tie, as the Ragel machine does.
      procedure Find_Syllables;
      procedure Find_Syllables is
         P : Positive := 1;
      begin
         for I in 1 .. Buffer.Length loop
            declare
               C : constant USE_Category := Cat (I);
               Next : Natural := I + 1;
            begin
               while Next <= Buffer.Length and then Cat (Next) = CGJ loop
                  Next := Next + 1;
               end loop;
               if C /= CGJ and then not (C = ZWNJ and then Next <= Buffer.Length and then Is_Mark (Next)) then
                  Symbols := Symbols + 1;
                  Seq (Symbols) := C;
                  Map (Symbols) := I;
               end if;
            end;
         end loop;
         Map (Symbols + 1) := Buffer.Length + 1;
         while P <= Symbols loop
            declare
               From : Set := Empty;
               Best : Natural := P;
               Kind : Syllable_Type := Non_Cluster;
               procedure Try (Reached : Set; Of_Type : Syllable_Type);
               procedure Try (Reached : Set; Of_Type : Syllable_Type) is
                  E : constant Natural := Last_Of (Opt (Reached, ZWNJ));
               begin
                  if E > Best then
                     Best := E;
                     Kind := Of_Type;
                  end if;
               end Try;
               S : Set;
            begin
               From (P) := True;
               S := Start (From);
               Try (Virama_Tail (S), Virama_Terminated);
               Try (Sakot_Tail (S), Sakot_Terminated);
               Try (Tail (S), Standard);
               S := Sym (From, N);
               Try (Number_Joiner_Tail (S), Number_Joiner_Terminated);
               Try (S or Numeral_Tail (S), Numeral);
               S := Sym (From, [O | GB | SB => True, others => False]);
               Try (S or Any_Tail (S), Symbol);
               Try (Star (Hieroglyph_Group (Star (From, SB)), Joined_Glyphs'Access), Hieroglyph);
               S := From or Sym (From, R);
               Try (Any_Tail (S) or Number_Joiner_Tail (S) or Numeral_Tail (S), Broken);
               if Best = P then
                  Best := P + 1;
                  Kind := Non_Cluster;
               end if;
               Syllables := Syllables + 1;
               Types (Syllables) := Kind;
               for I in (if P = 1 then 1 else Map (P)) .. Map (Best) - 1 loop
                  Buffer.Items (I).Syllable := Syllables;
               end loop;
               Starts (Syllables) := Buffer.Items (if P = 1 then 1 else Map (P)).Cluster;
               P := Best;
            end;
         end loop;
         if Syllables = 0 then
            --  Only ignorable items: one non-cluster.
            Syllables := 1;
            Map (1) := 1;
         end if;
         for I in Map (Symbols + 1) .. Buffer.Length loop
            Buffer.Items (I).Syllable := Syllables;
         end loop;
      end Find_Syllables;

      --  A broken syllable gets a dotted circle base, after its repha.
      procedure Insert_Circles;
      procedure Insert_Circles is
         I : Positive := 1;
      begin
         if Circle = 0 then
            return;
         end if;
         while I <= Buffer.Length loop
            if Types (Buffer.Items (I).Syllable) = Broken
              and then (I = 1 or else Buffer.Items (I - 1).Syllable /= Buffer.Items (I).Syllable)
            then
               declare
                  At_Index : constant Positive := (if Cat (I) = R and then I < Buffer.Length
                                                     and then Buffer.Items (I + 1).Syllable = Buffer.Items (I).Syllable
                                                   then I + 1 else I);
               begin
                  Insert (At_Index, (Code => 16#25CC#, Glyph => Circle, Cluster => Buffer.Items (At_Index).Cluster,
                                     Mask => Global_Mask, Syllable => Buffer.Items (I).Syllable,
                                     Kind => USE_Category'Pos (B), others => <>));
               end;
            end if;
            I := I + 1;
         end loop;
      end Insert_Circles;

      --  The first and last items of syllable K, which are contiguous.
      procedure Bounds (K : Positive; From : in out Positive; First, Last : out Natural);
      procedure Bounds (K : Positive; From : in out Positive; First, Last : out Natural) is
      begin
         while From <= Buffer.Length and then Buffer.Items (From).Syllable /= K loop
            From := From + 1;
         end loop;
         First := From;
         Last := From - 1;
         while Last < Buffer.Length and then Buffer.Items (Last + 1).Syllable = K loop
            Last := Last + 1;
         end loop;
      end Bounds;

      procedure Clear_Substituted;
      procedure Clear_Substituted is
      begin
         for I in 1 .. Buffer.Length loop
            Buffer.Items (I).Substituted := False;
         end loop;
      end Clear_Substituted;

      --  The joining forms of a script that joins, as Arabic's are found.
      procedure Set_Joining_Masks;
      procedure Set_Joining_Masks is
         use Joining;
         Previous : Natural := 0;
         Previous_Type : Joining_Type := Non_Joining;
         Form : array (1 .. Max_Items) of Mask_Type := [others => 0];
      begin
         for I in 1 .. Buffer.Length loop
            declare
               T : constant Joining_Type := Type_Of (Buffer.Items (I).Code);
            begin
               if T /= Transparent then
                  if Previous /= 0 and then Previous_Type in Dual | Left | Causing and then T in Dual | Right | Causing
                  then
                     Form (Previous) := (if Form (Previous) = Fina_Mask then Medi_Mask
                                         elsif Form (Previous) = Isol_Mask then Init_Mask else Form (Previous));
                     Form (I) := Fina_Mask;
                  else
                     Form (I) := (if T = Non_Joining then 0 else Isol_Mask);
                  end if;
                  Previous := I;
                  Previous_Type := T;
               end if;
            end;
         end loop;
         for I in 1 .. Buffer.Length loop
            Buffer.Items (I).Mask := Buffer.Items (I).Mask or Form (I);
         end loop;
      end Set_Joining_Masks;

      function Is_Halant (I : Positive) return Boolean is
        (Cat (I) in H | HVM | Stacker and then not Buffer.Items (I).Ligated);
      function Is_Post_Base (I : Positive) return Boolean is
        (Cat (I) in FAbv | FBlw | FPst | FMAbv | FMBlw | FMPst | MAbv | MBlw | MPst | MPre | VAbv | VBlw | VPst
                  | VPre | VMAbv | VMBlw | VMPst | VMPre);

      procedure Reorder (S, E : Positive);
      procedure Reorder (S, E : Positive) is
         J : Positive := S;
      begin
         if Types (Buffer.Items (S).Syllable) not in Virama_Terminated | Sakot_Terminated | Standard | Symbol | Broken
         then
            return;
         end if;
         --  A repha moves forward, before the first post-base glyph.
         if Cat (S) = R and then E > S then
            for I in S + 1 .. E loop
               if Is_Post_Base (I) or else Is_Halant (I) or else I = E then
                  Move (S, (if Is_Post_Base (I) or else Is_Halant (I) then I - 1 else I));
                  exit;
               end if;
            end loop;
         end if;
         --  Pre-base vowel signs and modifiers move back, after a virama.
         for I in S .. E loop
            if Is_Halant (I) then
               J := I + 1;
            elsif Cat (I) in VPre | VMPre and then Buffer.Items (I).Component = 0 and then J < I then
               Move (I, J);
            end if;
         end loop;
      end Reorder;

      Default_Features : constant Feature_Masks :=
        [("ccmp", Global_Mask), ("locl", Global_Mask), ("rlig", Global_Mask), ("calt", Global_Mask),
         ("clig", Global_Mask), ("liga", Global_Mask), ("rclt", Global_Mask)];
      Preprocessing : constant Feature_Masks :=
        [("locl", Global_Mask), ("ccmp", Global_Mask), ("nukt", Global_Mask), ("akhn", Global_Mask)];
      Orthographic : constant Feature_Masks :=
        [("rkrf", Global_Mask), ("abvf", Global_Mask), ("blwf", Global_Mask), ("half", Global_Mask),
         ("pstf", Global_Mask), ("vatu", Global_Mask), ("cjct", Global_Mask)];
      Topographical : constant Feature_Masks :=
        [("isol", Isol_Mask), ("init", Init_Mask), ("medi", Medi_Mask), ("fina", Fina_Mask)];
      Presentation : constant Feature_Masks :=
        [("abvs", Global_Mask), ("blws", Global_Mask), ("haln", Global_Mask), ("pres", Global_Mask),
         ("psts", Global_Mask), ("rlig", Global_Mask), ("calt", Global_Mask), ("clig", Global_Mask),
         ("liga", Global_Mask), ("rclt", Global_Mask)];
      --  HarfBuzz's normalization: each scalar decomposed canonically where
      --  the font has the parts, marks sorted by Sort_Class, then a mark
      --  composed onto its starter where the font has the composite.
      procedure Normalize;
      procedure Normalize is
         procedure Add (Value : Code_Point; Cluster : Positive);
         procedure Add (Value : Code_Point; Cluster : Positive) is
         begin
            if Buffer.Length = Max_Items then
               raise Too_Long;
            end if;
            Buffer.Length := Buffer.Length + 1;
            Buffer.Items (Buffer.Length) :=
              (Code => Value, Glyph => Glyph_Of (Value), Cluster => Cluster, Mask => Global_Mask,
               Kind => USE_Category'Pos (Lookup (Value).Category), others => <>);
         end Add;
         function Decompose (Value : Code_Point; Cluster : Positive) return Natural;
         function Decompose (Value : Code_Point; Cluster : Positive) return Natural is
            At_Index : constant Natural := Decomposition_Of (Value);
            A, B : Code_Point := 0;
            Done : Natural;
         begin
            if At_Index = 0 then
               return 0;
            end if;
            A := Code_Point (Decompositions (At_Index).First);
            B := Code_Point (Decompositions (At_Index).Second);
            if B /= 0 and then Glyph_Of (B) = 0 then
               return 0;
            end if;
            Done := Decompose (A, Cluster);
            if Done = 0 then
               if Glyph_Of (A) = 0 then
                  return 0;
               end if;
               Add (A, Cluster);
               Done := 1;
            end if;
            if B /= 0 then
               Add (B, Cluster);
               Done := Done + 1;
            end if;
            return Done;
         end Decompose;
         I : Positive;
         Starter : Natural := 0;
         Kept : Natural := 0;
         Composed : Code_Point;
      begin
         for K in Text'Range loop
            if Decompose (Text (K), K - Text'First + 1) = 0 then
               Add (Text (K), K - Text'First + 1);
            end if;
         end loop;
         --  A stable sort of each run of marks, up to 32 long.
         I := 1;
         while I <= Buffer.Length loop
            if Sort_Class (Buffer.Items (I).Code) = 0 then
               I := I + 1;
            else
               declare
                  E : Positive := I;
               begin
                  while E < Buffer.Length and then Sort_Class (Buffer.Items (E + 1).Code) /= 0 loop
                     E := E + 1;
                  end loop;
                  if E - I < 32 then
                     for K in I + 1 .. E loop
                        declare
                           J : Positive := K;
                        begin
                           while J > I
                             and then Sort_Class (Buffer.Items (J - 1).Code) > Sort_Class (Buffer.Items (J).Code)
                           loop
                              Move (J, J - 1);
                              J := J - 1;
                           end loop;
                        end;
                     end loop;
                  end if;
                  I := E + 1;
               end;
            end if;
         end loop;
         --  Recompose: a mark onto the last starter, unless blocked.
         for K in 1 .. Buffer.Length loop
            declare
               It : constant Item := Buffer.Items (K);
               Class : constant Natural := Sort_Class (It.Code);
            begin
               if Kept > 0 and then Starter > 0 and then Lookup (It.Code).Mark
                 and then not Lookup (Buffer.Items (Starter).Code).Mark
                 and then (Starter = Kept or else Sort_Class (Buffer.Items (Kept).Code) < Class)
                 and then Compose (Buffer.Items (Starter).Code, It.Code, Composed)
                 and then Glyph_Of (Composed) /= 0
               then
                  Buffer.Items (Starter).Code := Composed;
                  Buffer.Items (Starter).Glyph := Glyph_Of (Composed);
                  Buffer.Items (Starter).Kind := USE_Category'Pos (Lookup (Composed).Category);
               else
                  Kept := Kept + 1;
                  Buffer.Items (Kept) := It;
                  if Class = 0 then
                     Starter := Kept;
                  end if;
               end if;
            end;
         end loop;
         Buffer.Length := Kept;
      end Normalize;

      From : Positive;
      First, Last : Natural;
      Plain : Boolean;
   begin
      Count := 0;
      Output := [others => (others => <>)];
      if Text'Length > Max_Text then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;
      L.Budget := Budget'Unchecked_Access;
      Open (L, Font, Script_Tag);
      Plain := Default_Shaper (L);
      Circle := Glyph_Of (16#25CC#);
      Normalize;
      if Plain then
         Apply_Stage (L, Buffer, Default_Features);
         for K in 1 .. Buffer.Length loop
            Buffer.Items (K).Syllable := K;
            Starts (K) := Buffer.Items (K).Cluster;
         end loop;
      else
         Find_Syllables;
         --  rphf applies to a syllable's repha, else to its first three glyphs.
         From := 1;
         for K in 1 .. Syllables loop
            Bounds (K, From, First, Last);
            for I in First .. Natural'Min (Last, First + (if Cat (First) = R then 0 else 2)) loop
               Buffer.Items (I).Mask := Buffer.Items (I).Mask or Rphf_Mask;
            end loop;
         end loop;
         if Joins (Script_Tag) then
            Set_Joining_Masks;
         end if;
         Apply_Stage (L, Buffer, Preprocessing);
         Clear_Substituted;
         Apply_Stage (L, Buffer, [("rphf", Rphf_Mask)]);
         --  What rphf substituted is the repha.
         From := 1;
         for K in 1 .. Syllables loop
            Bounds (K, From, First, Last);
            for I in First .. Last loop
               exit when (Buffer.Items (I).Mask and Rphf_Mask) = 0;
               if Buffer.Items (I).Substituted then
                  Set_Cat (I, R);
                  exit;
               end if;
            end loop;
         end loop;
         Clear_Substituted;
         Apply_Stage (L, Buffer, [("pref", Global_Mask)]);
         --  What pref substituted moves as a pre-base vowel sign does.
         From := 1;
         for K in 1 .. Syllables loop
            Bounds (K, From, First, Last);
            for I in First .. Last loop
               if Buffer.Items (I).Substituted then
                  Set_Cat (I, VPre);
                  exit;
               end if;
            end loop;
         end loop;
         Apply_Stage (L, Buffer, Orthographic);
         Insert_Circles;
         From := 1;
         for K in 1 .. Syllables loop
            Bounds (K, From, First, Last);
            if Last >= First then
               Reorder (First, Last);
            end if;
         end loop;
         Apply_Stage (L, Buffer, Topographical);
         Apply_Stage (L, Buffer, Presentation);
      end if;
      --  Joiners and other default ignorables that are still their own
      --  glyph are hidden, as HarfBuzz hides them.
      Count := 0;
      for K in 1 .. Buffer.Length loop
         if not (Unicode.Is_Default_Ignorable (Buffer.Items (K).Code)
                 and then Buffer.Items (K).Glyph = Glyph_Of (Buffer.Items (K).Code))
         then
            if Count = Output'Length then
               Count := 0;
               return Results.Failure (Errors.Capacity_Exceeded);
            end if;
            Count := Count + 1;
            Output (Output'First + Count - 1) :=
              (Glyph_ID (Buffer.Items (K).Glyph), Starts (Buffer.Items (K).Syllable));
         end if;
      end loop;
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

end Shaping.USE_Engine;
