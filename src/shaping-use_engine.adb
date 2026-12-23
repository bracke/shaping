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
   Pref_Mask : constant Mask_Type := 64;
   Blwf_Mask : constant Mask_Type := 128;
   Abvf_Mask : constant Mask_Type := 256;
   Pstf_Mask : constant Mask_Type := 512;
   Cfar_Mask : constant Mask_Type := 1024;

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

   function Indic_Lookup (Value : Code_Point) return Indic_Entry;
   function Indic_Lookup (Value : Code_Point) return Indic_Entry is
      Low : Positive := Indic_Entries'First;
      High : Natural := Indic_Entries'Last;
      Middle : Positive;
      V : constant Natural := Natural (Value);
   begin
      while Low <= High loop
         Middle := (Low + High) / 2;
         if V < Indic_Entries (Middle).First then
            High := Middle - 1;
         elsif V > Indic_Entries (Middle).Last then
            Low := Middle + 1;
         else
            return Indic_Entries (Middle);
         end if;
      end loop;
      return (V, V, I_X, False);
   end Indic_Lookup;

   --  Khmer and Myanmar, which HarfBuzz gives shapers of their own.
   function Southeast_Tag (Value : Code_Point) return String is
     (case Value is
         when 16#1780# .. 16#17FF# | 16#19E0# .. 16#19FF# => "khmr",
         when 16#1000# .. 16#109F# | 16#A9E0# .. 16#A9FF# | 16#AA60# .. 16#AA7F# => "mym2",
         when others => "");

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
      return (if E.Script = 0 then Southeast_Tag (Value) else Tags (4 * E.Script - 3 .. 4 * E.Script));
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

   --  Whether HarfBuzz gives a Myanmar run its default shaper: when the
   --  font has no mym2 record but has the older mymr or a DFLT one.
   function Myanmar_Default (Font : Fonts.Font) return Boolean;
   function Myanmar_Default (Font : Fonts.Font) return Boolean is
      Budget : aliased Counter;
      L, Old : Layout;
   begin
      L.Budget := Budget'Unchecked_Access;
      Old.Budget := Budget'Unchecked_Access;
      Open (L, Font, "mym2");
      if L.Own_Script then
         return False;
      end if;
      Open (Old, Font, "mymr");
      return Old.Own_Script or else (L.Has_Table and then L.Lang /= 0);
   end Myanmar_Default;

   function Marks (Font : Fonts.Font; Script_Tag : String) return Positioning.Mark_Widths is
      Budget : aliased Counter;
      L : Layout;
   begin
      if Script_Tag = "khmr" then
         return Positioning.Kept;
      elsif Script_Tag = "mym2" then
         return (if Myanmar_Default (Font) then Positioning.Zeroed_Last else Positioning.Zeroed_First);
      end if;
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
      Khmer : constant Boolean := Script_Tag = "khmr";
      Myanmar : constant Boolean := Script_Tag = "mym2";
      Southeast : constant Boolean := Khmer or else Myanmar;
      Budget : aliased Counter;
      L : Layout;
      Buffer : Run;
      Circle : Natural := 0;
      Syllables : Natural := 0;
      Types : array (1 .. Max_Items) of Syllable_Type := [others => Non_Cluster];
      Starts : array (1 .. Max_Items) of Positive := [others => 1];

      function Cat (I : Positive) return USE_Category is (USE_Category'Val (Buffer.Items (I).Kind));
      --  The category a scalar starts with: Indic's for Khmer and Myanmar, else USE's.
      function Kind_Of (Value : Code_Point) return Natural is
        (if Southeast then Indic_Category'Pos (Indic_Lookup (Value).Category)
         else USE_Category'Pos (Lookup (Value).Category));
      function Mark_Of (Value : Code_Point) return Boolean is
        (if Southeast then Indic_Lookup (Value).Mark else Lookup (Value).Mark);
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
                  At_Index : constant Positive := (if not Southeast and then Cat (I) = R and then I < Buffer.Length
                                                     and then Buffer.Items (I + 1).Syllable = Buffer.Items (I).Syllable
                                                   then I + 1 else I);
               begin
                  Insert (At_Index, (Code => 16#25CC#, Glyph => Circle, Cluster => Buffer.Items (At_Index).Cluster,
                                     Mask => Global_Mask, Syllable => Buffer.Items (I).Syllable,
                                     Kind => (if Southeast then Indic_Category'Pos (I_Dotted_Circle)
                                              else USE_Category'Pos (B)), others => <>));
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
               Kind => Kind_Of (Value), others => <>);
         end Add;
         function Decompose (Value : Code_Point; Cluster : Positive) return Natural;
         function Decompose (Value : Code_Point; Cluster : Positive) return Natural is
            At_Index : constant Natural := Decomposition_Of (Value);
            A, B : Code_Point := 0;
            Done : Natural;
         begin
            --  Khmer's split vowel signs without decompositions of their own.
            if Khmer and then Value in 16#17BE# .. 16#17C0# | 16#17C4# .. 16#17C5# then
               if Glyph_Of (Value) = 0 or else Glyph_Of (16#17C1#) = 0 then
                  return 0;
               end if;
               Add (16#17C1#, Cluster);
               Add (Value, Cluster);
               return 2;
            end if;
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
               if Kept > 0 and then Starter > 0 and then Mark_Of (It.Code)
                 and then not Mark_Of (Buffer.Items (Starter).Code)
                 and then (Starter = Kept or else Sort_Class (Buffer.Items (Kept).Code) < Class)
                 and then Compose (Buffer.Items (Starter).Code, It.Code, Composed)
                 and then Glyph_Of (Composed) /= 0
               then
                  Buffer.Items (Starter).Code := Composed;
                  Buffer.Items (Starter).Glyph := Glyph_Of (Composed);
                  Buffer.Items (Starter).Kind := Kind_Of (Composed);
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

      ------------------------------------------------------------------------
      --  Khmer and Myanmar, after HarfBuzz's hb-ot-shaper-khmer and
      --  hb-ot-shaper-myanmar: their grammars over Indic categories, every
      --  item seen, then their reorderings and feature stages.
      ------------------------------------------------------------------------

      Indic_Seq : array (1 .. Max_Items) of Indic_Category;
      type Indic_Set is array (Indic_Category) of Boolean with Pack;

      function Kind (I : Positive) return Indic_Category is (Indic_Category'Val (Buffer.Items (I).Kind));

      function ISym (From : Set; C : Indic_Set) return Set;
      function ISym (From : Set; C : Indic_Set) return Set is
         Result : Set := Empty;
      begin
         for P in 1 .. Symbols loop
            if From (P) and then C (Indic_Seq (P)) then
               Result (P + 1) := True;
            end if;
         end loop;
         return Result;
      end ISym;
      function In_Set (C : Indic_Category) return Indic_Set is [for K in Indic_Category => K = C];
      function ISym (From : Set; C : Indic_Category) return Set is (ISym (From, In_Set (C)));
      function IOpt (From : Set; C : Indic_Category) return Set is (From or ISym (From, C));
      function IOpt (From : Set; C : Indic_Set) return Set is (From or ISym (From, C));
      function IStar (From : Set; C : Indic_Set) return Set;
      function IStar (From : Set; C : Indic_Set) return Set is
         Reached : Set := From;
         Frontier : Set := From;
      begin
         loop
            Frontier := ISym (Frontier, C) and not Reached;
            exit when Frontier = Empty;
            Reached := Reached or Frontier;
         end loop;
         return Reached;
      end IStar;
      function IStar (From : Set; C : Indic_Category) return Set is (IStar (From, In_Set (C)));

      Joiners : constant Indic_Set := [I_ZWJ | I_ZWNJ => True, others => False];

      --  Khmer: cn = (C | Ra | V) ((ZWJ | ZWNJ)? Robatic)?
      Khmer_Consonants : constant Indic_Set := [I_C | I_Ra | I_V => True, others => False];
      function K_Cn (From : Set) return Set is
        (ISym (From, Khmer_Consonants) or ISym (IOpt (ISym (From, Khmer_Consonants), Joiners), I_Robatic));
      --  joiner* Xgroup, and xgroup = (joiner* Xgroup)*
      function K_X (From : Set) return Set is (ISym (IStar (From, Joiners), I_Xgroup));
      function K_Xgroup (From : Set) return Set is (Star (From, K_X'Access));
      --  VPre? xgroup VBlw? xgroup (joiner? VAbv)? xgroup VPst?
      function K_Matra (From : Set) return Set is
        (IOpt (K_Xgroup (K_Xgroup (IOpt (K_Xgroup (IOpt (From, I_VPre)), I_VBlw))
                         or ISym (IOpt (K_Xgroup (IOpt (K_Xgroup (IOpt (From, I_VPre)), I_VBlw)), Joiners), I_VAbv)),
               I_VPst));
      --  xgroup matra_group xgroup (H c)? ygroup
      function K_Tail (From : Set) return Set is
        (IStar (K_Xgroup (K_Matra (K_Xgroup (From)))
                or ISym (ISym (K_Xgroup (K_Matra (K_Xgroup (From))), I_H), Khmer_Consonants), I_Ygroup));
      function K_H_Cn (From : Set) return Set is (K_Cn (ISym (From, I_H)));
      --  Robatic? (H cn)* (H | syllable_tail)
      function K_Broken (From : Set) return Set is
        (ISym (Star (IOpt (From, I_Robatic), K_H_Cn'Access), I_H)
         or K_Tail (Star (IOpt (From, I_Robatic), K_H_Cn'Access)));
      function K_Consonant (From : Set) return Set is
        (K_Broken (K_Cn (From) or ISym (From, [I_Placeholder | I_Dotted_Circle => True, others => False])));

      --  Myanmar.
      --  MY? As? MR? ((MW MH? ML? | MH ML? | ML) As?)?
      function M_Medial (From : Set) return Set is
        (IOpt (IOpt (IOpt (From, I_MY), I_As), I_MR)
         or IOpt (IOpt (IOpt (ISym (IOpt (IOpt (IOpt (From, I_MY), I_As), I_MR), I_MW), I_MH), I_ML)
                  or IOpt (ISym (IOpt (IOpt (IOpt (From, I_MY), I_As), I_MR), I_MH), I_ML)
                  or ISym (IOpt (IOpt (IOpt (From, I_MY), I_As), I_MR), I_ML), I_As));
      function M_Pre_Vowel (From : Set) return Set is (IOpt (ISym (From, I_VPre), I_VS));
      --  DB As?, Myanmar's dot below being Indic's nukta.
      function M_Dot (From : Set) return Set is (From or IOpt (ISym (From, I_N), I_As));
      --  (VPre VS?)* VAbv* VBlw* A* (DB As?)?
      function M_Main_Vowel (From : Set) return Set is
        (M_Dot (IStar (IStar (IStar (Star (From, M_Pre_Vowel'Access), I_VAbv), I_VBlw), I_A)));
      --  VPst MH? ML? As* VAbv* A* (DB As?)?
      function M_Post_Vowel (From : Set) return Set is
        (M_Dot (IStar (IStar (IStar (IOpt (IOpt (ISym (From, I_VPst), I_MH), I_ML), I_As), I_VAbv), I_A)));
      --  PT A* DB? As?
      function M_Pwo (From : Set) return Set is (IOpt (IOpt (IStar (ISym (From, I_PT), I_A), I_N), I_As));
      --  As* medial_group main_vowel_group post_vowel_group* pwo_tone_group* SM* j?
      function M_Complex (From : Set) return Set is
        (IOpt (IStar (Star (Star (M_Main_Vowel (M_Medial (IStar (From, I_As))), M_Post_Vowel'Access),
                            M_Pwo'Access), I_SM), Joiners));
      function M_H_C (From : Set) return Set is
        (IOpt (ISym (ISym (From, I_H), [I_C | I_Ra | I_V => True, others => False]), I_VS));
      --  (H (c | IV) VS?)* (H | complex_syllable_tail)
      function M_Tail (From : Set) return Set is
        (ISym (Star (From, M_H_C'Access), I_H) or M_Complex (Star (From, M_H_C'Access)));
      --  Kinzi: Ra As H.
      function M_Kinzi (From : Set) return Set is (ISym (ISym (ISym (From, I_Ra), I_As), I_H));
      function M_Consonant (From : Set) return Set is
        (M_Tail (IOpt (ISym (From or M_Kinzi (From) or ISym (From, I_CS),
                             [I_C | I_Ra | I_V | I_Placeholder | I_Dotted_Circle => True, others => False]), I_VS)));
      function M_Broken (From : Set) return Set is (M_Tail (IOpt (From or M_Kinzi (From), I_VS)));

      procedure Find_Southeast_Syllables;
      procedure Find_Southeast_Syllables is
         P : Positive := 1;
      begin
         Symbols := Buffer.Length;
         for I in 1 .. Buffer.Length loop
            Indic_Seq (I) := Kind (I);
         end loop;
         while P <= Symbols loop
            declare
               From : Set := Empty;
               Best : Natural := P;
               Of_Kind : Syllable_Type := Non_Cluster;
               procedure Try (Reached : Set; Of_Type : Syllable_Type);
               procedure Try (Reached : Set; Of_Type : Syllable_Type) is
                  E : constant Natural := Last_Of (Reached);
               begin
                  if E > Best then
                     Best := E;
                     Of_Kind := Of_Type;
                  end if;
               end Try;
            begin
               From (P) := True;
               if Khmer then
                  Try (K_Consonant (From), Standard);
                  Try (K_Broken (From), Broken);
               else
                  Try (M_Consonant (From), Standard);
                  Try (ISym (From, Joiners), Non_Cluster);
                  Try (M_Broken (From), Broken);
               end if;
               if Best = P then
                  Best := P + 1;
                  Of_Kind := Non_Cluster;
               end if;
               Syllables := Syllables + 1;
               Types (Syllables) := Of_Kind;
               Starts (Syllables) := Buffer.Items (P).Cluster;
               for I in P .. Best - 1 loop
                  Buffer.Items (I).Syllable := Syllables;
               end loop;
               P := Best;
            end;
         end loop;
      end Find_Southeast_Syllables;

      --  Khmer: below, above and post-base forms after the first glyph; a
      --  coeng and ro move to the start and take pref, what follows them
      --  cfar; a pre-base vowel sign moves to the start.
      procedure Reorder_Khmer (S, E : Positive);
      procedure Reorder_Khmer (S, E : Positive) is
         Coengs : Natural := 0;
      begin
         for I in S + 1 .. E loop
            Buffer.Items (I).Mask := Buffer.Items (I).Mask or Blwf_Mask or Abvf_Mask or Pstf_Mask;
         end loop;
         for I in S + 1 .. E loop
            if Kind (I) = I_H and then Coengs <= 2 and then I < E then
               Coengs := Coengs + 1;
               if Kind (I + 1) = I_Ra then
                  Buffer.Items (I).Mask := Buffer.Items (I).Mask or Pref_Mask;
                  Buffer.Items (I + 1).Mask := Buffer.Items (I + 1).Mask or Pref_Mask;
                  Move (I, S);
                  Move (I + 1, S + 1);
                  for J in I + 2 .. E loop
                     Buffer.Items (J).Mask := Buffer.Items (J).Mask or Cfar_Mask;
                  end loop;
                  Coengs := 2;
               end if;
            elsif Kind (I) = I_VPre then
               Move (I, S);
            end if;
         end loop;
      end Reorder_Khmer;

      --  Myanmar's initial reordering: kinzi after the main consonant,
      --  medial ra and pre-base vowel signs before it, below-base signs in
      --  their order, then a stable sort by those positions.
      procedure Reorder_Myanmar (S, E : Positive);
      procedure Reorder_Myanmar (S, E : Positive) is
         function Is_Consonant (I : Positive) return Boolean is
           (not Buffer.Items (I).Ligated
            and then Kind (I) in I_C | I_CS | I_Ra | I_V | I_Placeholder | I_Dotted_Circle);
         procedure Reverse_Range (A, B : Positive);
         procedure Reverse_Range (A, B : Positive) is
            Low : Positive := A;
            High : Positive := B;
         begin
            while Low < High loop
               declare
                  T : constant Item := Buffer.Items (Low);
               begin
                  Buffer.Items (Low) := Buffer.Items (High);
                  Buffer.Items (High) := T;
               end;
               Low := Low + 1;
               High := High - 1;
            end loop;
         end Reverse_Range;
         Base : Positive := E + 1;
         Has_Reph : Boolean := False;
         Limit : Positive := S;
         I : Positive;
         Current : Position := After_Main;
         First_Left, Last_Left : Positive := E + 1;
      begin
         if S + 2 <= E and then Kind (S) = I_Ra and then Kind (S + 1) = I_As and then Kind (S + 2) = I_H then
            Limit := S + 3;
            Base := S;
            Has_Reph := True;
         end if;
         if not Has_Reph then
            Base := Limit;
         end if;
         for J in Limit .. E loop
            if Is_Consonant (J) then
               Base := J;
               exit;
            end if;
         end loop;
         I := S;
         while I < S + (if Has_Reph then 3 else 0) loop
            Buffer.Items (I).Pos := After_Main;
            I := I + 1;
         end loop;
         while I < Base loop
            Buffer.Items (I).Pos := Pre_Consonant;
            I := I + 1;
         end loop;
         if I <= E then
            Buffer.Items (I).Pos := Base_Consonant;
            I := I + 1;
         end if;
         for J in I .. E loop
            if Kind (J) = I_MR then
               Buffer.Items (J).Pos := Pre_Consonant;
            elsif Kind (J) = I_VPre then
               Buffer.Items (J).Pos := Pre_Matra;
            elsif Kind (J) = I_VS then
               Buffer.Items (J).Pos := Buffer.Items (J - 1).Pos;
            elsif Current = After_Main and then Kind (J) = I_VBlw then
               Current := Below_Consonant;
               Buffer.Items (J).Pos := Current;
            elsif Current = Below_Consonant and then Kind (J) = I_A then
               Buffer.Items (J).Pos := Before_Sub;
            elsif Current = Below_Consonant and then Kind (J) = I_VBlw then
               Buffer.Items (J).Pos := Current;
            elsif Current = Below_Consonant then
               Current := After_Sub;
               Buffer.Items (J).Pos := Current;
            else
               Buffer.Items (J).Pos := Current;
            end if;
         end loop;
         --  A stable sort by position.
         for J in S + 1 .. E loop
            declare
               K : Positive := J;
            begin
               while K > S and then Buffer.Items (K - 1).Pos > Buffer.Items (K).Pos loop
                  Move (K, K - 1);
                  K := K - 1;
               end loop;
            end;
         end loop;
         --  Several pre-base vowel signs keep their order, each with its selector.
         for J in S .. E loop
            if Buffer.Items (J).Pos = Pre_Matra then
               if First_Left = E + 1 then
                  First_Left := J;
               end if;
               Last_Left := J;
            end if;
         end loop;
         if First_Left < Last_Left then
            Reverse_Range (First_Left, Last_Left);
            I := First_Left;
            for J in First_Left .. Last_Left loop
               if Kind (J) = I_VPre then
                  Reverse_Range (I, J);
                  I := J + 1;
               end if;
            end loop;
         end if;
      end Reorder_Myanmar;

      procedure Shape_Southeast;
      procedure Shape_Southeast is
         From : Positive := 1;
         First, Last : Natural;
      begin
         Find_Southeast_Syllables;
         --  locl, ccmp and the basic features keep to their syllables.
         Buffer.Per_Syllable := True;
         if Myanmar then
            Apply_Stage (L, Buffer, [("locl", Global_Mask), ("ccmp", Global_Mask)]);
         end if;
         Insert_Circles;
         for K in 1 .. Syllables loop
            Bounds (K, From, First, Last);
            if Last >= First and then Types (K) in Standard | Broken then
               if Khmer then
                  Reorder_Khmer (First, Last);
               else
                  Reorder_Myanmar (First, Last);
               end if;
            end if;
         end loop;
         if Khmer then
            Apply_Stage (L, Buffer, [("locl", Global_Mask), ("ccmp", Global_Mask), ("pref", Pref_Mask),
                                     ("blwf", Blwf_Mask), ("abvf", Abvf_Mask), ("pstf", Pstf_Mask),
                                     ("cfar", Cfar_Mask)]);
            Buffer.Per_Syllable := False;
            Apply_Stage (L, Buffer, [("pres", Global_Mask), ("abvs", Global_Mask), ("blws", Global_Mask),
                                     ("psts", Global_Mask), ("rlig", Global_Mask), ("calt", Global_Mask),
                                     ("clig", Global_Mask), ("rclt", Global_Mask)]);
         else
            Apply_Stage (L, Buffer, [("rphf", Global_Mask)]);
            Apply_Stage (L, Buffer, [("pref", Global_Mask)]);
            Apply_Stage (L, Buffer, [("blwf", Global_Mask)]);
            Apply_Stage (L, Buffer, [("pstf", Global_Mask)]);
            Buffer.Per_Syllable := False;
            Apply_Stage (L, Buffer, [("pres", Global_Mask), ("abvs", Global_Mask), ("blws", Global_Mask),
                                     ("psts", Global_Mask), ("rlig", Global_Mask), ("calt", Global_Mask),
                                     ("clig", Global_Mask), ("liga", Global_Mask), ("rclt", Global_Mask)]);
         end if;
      end Shape_Southeast;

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
      if Myanmar and then Myanmar_Default (Font) then
         Open (L, Font, "mymr");
         Plain := True;
      else
         Open (L, Font, Script_Tag);
         Plain := not Southeast and then Default_Shaper (L);
      end if;
      Circle := Glyph_Of (16#25CC#);
      Normalize;
      if Plain then
         Apply_Stage (L, Buffer, Default_Features);
         for K in 1 .. Buffer.Length loop
            Buffer.Items (K).Syllable := K;
            Starts (K) := Buffer.Items (K).Cluster;
         end loop;
      elsif Southeast then
         Shape_Southeast;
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
              (Glyph_ID (Buffer.Items (K).Glyph), Starts (Buffer.Items (K).Syllable),
               (Buffer.Items (K).Lig_Id, Buffer.Items (K).Lig_Comps, Buffer.Items (K).Lig_Comp));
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
