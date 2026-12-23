with Ada.Text_IO;
with AUnit.Assertions;
with Shaping.Errors;
with Shaping.Faces;
with Shaping.Fonts;
with Shaping.Indic;
with Shaping.Internal.SFNT_Serialization;
with Shaping.Results;
with Shaping.Scripts;

--  The font maps U+0900 .. U+097F to glyphs 1 .. 128 (ka 22, ra 49, virama
--  78, i 64, ii 65, anusvara 3, sa 57, ssa 56), U+0D80 .. U+0DFF to 300 ..
--  427 (Sinhala ka 326, e 389, aa 379) and U+25CC to 200. Its GSUB
--  dev2 script names rphf (ra virama to reph 150), half (sa virama to 151),
--  akhn (ka virama ssa to 152), blwf (virama ra to 153), pres (a chained
--  context: i before 152 takes the single substitution to 154) and abvs
--  (ii reph to 155).
procedure Shaping_Indic_Tests is
   procedure Assert (Condition : Boolean; Message : String);
   procedure Assert (Condition : Boolean; Message : String) is
   begin
      if not Condition then
         Ada.Text_IO.Put_Line ("FAIL " & Message);
      end if;
      AUnit.Assertions.Assert (Condition, Message);
   end Assert;
   use type Shaping.Byte_Count;
   use type Shaping.Byte_Array;
   use type Shaping.Scripts.Script_ID;
   use type Shaping.Errors.Error_Code;
   subtype Bytes is Shaping.Byte_Array;
   type List is array (Positive range <>) of Natural;

   function U16 (V : Natural) return Bytes is [Shaping.Byte (V / 256 mod 256), Shaping.Byte (V mod 256)];
   function U32 (V : Natural) return Bytes is (U16 (V / 65_536) & U16 (V mod 65_536));
   function Tag (S : String) return Bytes is [for C of S => Shaping.Byte (Character'Pos (C))];
   function Coverage (Glyph : Natural) return Bytes is (U16 (1) & U16 (1) & U16 (Glyph));
   function Sequence (Items : List) return Bytes;
   function Sequence (Items : List) return Bytes is
   begin
      return Result : Bytes (1 .. 2 * Items'Length) do
         for I in Items'Range loop
            Result (2 * (I - Items'First) + 1 .. 2 * (I - Items'First) + 2) := U16 (Items (I));
         end loop;
      end return;
   end Sequence;

   --  LigatureSubstFormat1 with one ligature of Components to Result.
   function Ligature (Components : List; Result : Natural) return Bytes is
     (U16 (1) & U16 (8) & U16 (1) & U16 (14) & Coverage (Components (Components'First))
      & U16 (1) & U16 (4) & U16 (Result) & U16 (Components'Length)
      & Sequence (Components (Components'First + 1 .. Components'Last)));
   --  SingleSubstFormat2 of one glyph.
   function Single (From, To : Natural) return Bytes is (U16 (2) & U16 (8) & U16 (1) & U16 (To) & Coverage (From));
   --  ChainContextSubstFormat3: Input before Ahead applies lookup Nested at Input.
   function Chain (Input, Ahead, Nested : Natural) return Bytes is
     (U16 (3) & U16 (0) & U16 (1) & U16 (18) & U16 (1) & U16 (24) & U16 (1) & U16 (0) & U16 (Nested)
      & Coverage (Input) & Coverage (Ahead));
   function Lookup (Kind : Natural; Subtable : Bytes) return Bytes is
     (U16 (Kind) & U16 (0) & U16 (1) & U16 (8) & Subtable);

   L0 : constant Bytes := Lookup (4, Ligature ([49, 78], 150));
   L1 : constant Bytes := Lookup (4, Ligature ([57, 78], 151));
   L2 : constant Bytes := Lookup (4, Ligature ([22, 78, 56], 152));
   L3 : constant Bytes := Lookup (4, Ligature ([78, 49], 153));
   L4 : constant Bytes := Lookup (6, Chain (64, 152, 5));
   L5 : constant Bytes := Lookup (1, Single (64, 154));
   L6 : constant Bytes := Lookup (4, Ligature ([65, 150], 155));
   Lookup_List : constant Bytes := U16 (7)
     & U16 (16) & U16 (16 + L0'Length) & U16 (16 + L0'Length + L1'Length)
     & U16 (16 + L0'Length + L1'Length + L2'Length)
     & U16 (16 + L0'Length + L1'Length + L2'Length + L3'Length)
     & U16 (16 + L0'Length + L1'Length + L2'Length + L3'Length + L4'Length)
     & U16 (16 + L0'Length + L1'Length + L2'Length + L3'Length + L4'Length + L5'Length)
     & L0 & L1 & L2 & L3 & L4 & L5 & L6;
   function Feature (Index : Natural) return Bytes is (U16 (0) & U16 (1) & U16 (Index));
   Feature_List : constant Bytes := U16 (6)
     & Tag ("rphf") & U16 (38) & Tag ("half") & U16 (44) & Tag ("akhn") & U16 (50)
     & Tag ("blwf") & U16 (56) & Tag ("pres") & U16 (62) & Tag ("abvs") & U16 (68)
     & Feature (0) & Feature (1) & Feature (2) & Feature (3) & Feature (4) & Feature (6);
   Script_List : constant Bytes := U16 (1) & Tag ("dev2") & U16 (8)
     & U16 (4) & U16 (0) & U16 (0) & U16 (16#FFFF#) & U16 (6) & Sequence ([0, 1, 2, 3, 4, 5]);
   GSUB : aliased Bytes := U16 (1) & U16 (0) & U16 (10) & U16 (10 + Script_List'Length)
     & U16 (10 + Script_List'Length + Feature_List'Length) & Script_List & Feature_List & Lookup_List;
   --  (3,1) format 4 with four segments.
   Cmap : aliased Bytes := U16 (0) & U16 (1) & U16 (3) & U16 (1) & U32 (12)
     & U16 (4) & U16 (48) & U16 (0) & U16 (8) & U16 (8) & U16 (2) & U16 (0)
     & U16 (16#97F#) & U16 (16#DFF#) & U16 (16#25CC#) & U16 (16#FFFF#) & U16 (0)
     & U16 (16#900#) & U16 (16#D80#) & U16 (16#25CC#) & U16 (16#FFFF#)
     & U16 (65_536 - 16#8FF#) & U16 (65_536 - 16#D80# + 300) & U16 (65_536 - 16#25CC# + 200) & U16 (1)
     & U16 (0) & U16 (0) & U16 (0) & U16 (0);
   Maxp : aliased Bytes := U32 (16#5000#) & U16 (512);
   Tables : constant Shaping.Internal.SFNT_Serialization.Table_Source_Array :=
     [(Tag => 16#4753_5542#, Payload => GSUB'Unchecked_Access),
      (Tag => 16#636D_6170#, Payload => Cmap'Unchecked_Access),
      (Tag => 16#6D61_7870#, Payload => Maxp'Unchecked_Access)];
   Data : aliased Bytes := [1 .. 2_048 => 0];
   Written : Shaping.Byte_Count;
   Face : Shaping.Faces.Face;
   Font : Shaping.Fonts.Font;
   Status : Shaping.Results.Status;
   Deva : constant Shaping.Scripts.Script_ID := Shaping.Scripts.Devanagari_Script;

   procedure Expect (Text : Shaping.Code_Point_Array; IDs : List; Message : String; Clusters : List := [];
                     Script : Shaping.Scripts.Script_ID := Shaping.Scripts.Devanagari_Script);
   procedure Expect (Text : Shaping.Code_Point_Array; IDs : List; Message : String; Clusters : List := [];
                     Script : Shaping.Scripts.Script_ID := Shaping.Scripts.Devanagari_Script) is
      Output : Shaping.Indic.Shaped_Glyph_Array (1 .. 16);
      Count : Natural;
   begin
      Status := Shaping.Indic.Shape (Font, Text, Script, Output, Count);
      Assert (Shaping.Results.Is_Success (Status) and then Count = IDs'Length, Message & ": count" & Count'Image);
      for I in 1 .. Natural'Min (Count, IDs'Length) loop
         Assert (Natural (Output (I).ID) = IDs (IDs'First + I - 1),
                 Message & ": glyph" & I'Image & " is" & Output (I).ID'Image);
         if Clusters'Length > 0 then
            Assert (Output (I).Cluster = Clusters (Clusters'First + I - 1),
                    Message & ": cluster" & I'Image & " is" & Output (I).Cluster'Image);
         end if;
      end loop;
   end Expect;

   Ka : constant := 16#915#;
   Ra : constant := 16#930#;
   Virama : constant := 16#94D#;
   I_Sign : constant := 16#93F#;
   II_Sign : constant := 16#940#;
   Sa : constant := 16#938#;
   Ssa : constant := 16#937#;
begin
   Status := Shaping.Internal.SFNT_Serialization.Serialize_Face (Data'Unchecked_Access, Tables, Written);
   Assert (Shaping.Results.Is_Success (Status) and then Written > 0, "Indic font builds");
   Status := Shaping.Faces.From_Owned_Bytes (Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Is_Success (Status), "Indic face validates");
   Font := Shaping.Fonts.Create (Face);
   Assert (Shaping.Indic.Script_Of (Ka) = Deva
           and then Shaping.Indic.Script_Of (16#D15#) = Shaping.Scripts.Malayalam_Script
           and then Shaping.Indic.Script_Of (16#41#) = Shaping.Scripts.Unknown_Script, "Indic blocks");
   Expect ([Ka, I_Sign], [64, 22], "a pre-base matra moves before its consonant");
   Expect ([Ka, Virama, Ssa, I_Sign], [154, 152], "akhn, then a chained context before the conjunct");
   Expect ([Ra, Virama, Ka], [22, 150], "the reph moves after the base");
   Expect ([Ra, Virama, Ka, II_Sign], [22, 155], "the reph ends the syllable, after a post-base matra");
   Expect ([Sa, Virama, Ka], [151, 22], "a half form before the base");
   Expect ([Ka, Virama, Ra], [22, 153], "a below-base form: the base is the consonant before it");
   Expect ([1 => I_Sign], [64, 200], "a matra without a base takes a dotted circle");
   Expect ([Ka, 16#902#], [22, 3], "a syllable modifier stays last");
   Expect ([Ka, I_Sign, Ka], [64, 22, 22], "syllables are clusters at their first scalar", [1, 1, 3]);
   Expect ([Sa, Virama, 16#200C#, Ka], [57, 78, 0, 22], "ZWNJ keeps the half form from forming");
   Expect ([Sa, Virama, 16#200D#], [151, 0], "a virama and ZWJ at the end ask for the half form");
   Expect ([Ra, Virama, Ka, I_Sign], [64, 22, 150], "a pre-base matra and a reph", [1, 1, 1]);
   Expect ([16#95B#], [29, 61], "a nukta form is decomposed");
   Assert (Shaping.Indic.Script_Of (16#DCA#) = Shaping.Scripts.Sinhala_Script
           and then Shaping.Indic.Supports (Shaping.Scripts.Sinhala_Script), "Sinhala");
   Expect ([16#D9A#, 16#DD9#], [389, 326], "a Sinhala pre-base vowel sign", Script => Shaping.Scripts.Sinhala_Script);
   Expect ([16#D9A#, 16#DDC#], [389, 326, 379], "a Sinhala split vowel sign without pstf decomposes",
           Script => Shaping.Scripts.Sinhala_Script);
   declare
      Long : constant Shaping.Code_Point_Array (1 .. Shaping.Indic.Max_Text + 1) := [others => Ka];
      Output : Shaping.Indic.Shaped_Glyph_Array (1 .. 512);
      Small : Shaping.Indic.Shaped_Glyph_Array (1 .. 1);
      Count : Natural;
   begin
      Status := Shaping.Indic.Shape (Font, Long, Deva, Output, Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded and then Count = 0, "too long a run");
      Status := Shaping.Indic.Shape (Font, [Ka, Ka], Deva, Small, Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded, "too small an output");
   end;
end Shaping_Indic_Tests;
