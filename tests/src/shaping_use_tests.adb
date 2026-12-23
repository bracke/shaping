with Ada.Text_IO;
with AUnit.Assertions;
with Shaping.Errors;
with Shaping.Faces;
with Shaping.Fonts;
with Shaping.Indic;
with Shaping.Internal.SFNT_Serialization;
with Shaping.Positioning;
with Shaping.Results;
with Shaping.USE_Engine;

--  The font maps the Balinese block U+1B00 .. U+1B7F to glyphs 1 .. 128
--  (ka 20, ra 46, adeg-adeg 69, taling 63, ulu 55, akara 6, akara tedung
--  7, tedung 54) and U+25CC to 200. Its GSUB bali script names rphf (ra
--  adeg-adeg to 151) and blwf (adeg-adeg ka to 150).
procedure Shaping_USE_Tests is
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
   use type Shaping.Errors.Error_Code;
   use type Shaping.Positioning.Mark_Widths;
   subtype Bytes is Shaping.Byte_Array;
   type List is array (Positive range <>) of Natural;

   function U16 (V : Natural) return Bytes is [Shaping.Byte (V / 256 mod 256), Shaping.Byte (V mod 256)];
   function U32 (V : Natural) return Bytes is (U16 (V / 65_536) & U16 (V mod 65_536));
   function Tag (S : String) return Bytes is [for C of S => Shaping.Byte (Character'Pos (C))];
   function Coverage (Glyph : Natural) return Bytes is (U16 (1) & U16 (1) & U16 (Glyph));
   --  LigatureSubstFormat1 with one two-glyph ligature.
   function Ligature (First, Second, Result : Natural) return Bytes is
     (U16 (1) & U16 (8) & U16 (1) & U16 (14) & Coverage (First)
      & U16 (1) & U16 (4) & U16 (Result) & U16 (2) & U16 (Second));
   function Lookup (Kind : Natural; Subtable : Bytes) return Bytes is
     (U16 (Kind) & U16 (0) & U16 (1) & U16 (8) & Subtable);

   L0 : constant Bytes := Lookup (4, Ligature (46, 69, 151));
   L1 : constant Bytes := Lookup (4, Ligature (69, 20, 150));
   Lookup_List : constant Bytes := U16 (2) & U16 (6) & U16 (6 + L0'Length) & L0 & L1;
   function Feature (Index : Natural) return Bytes is (U16 (0) & U16 (1) & U16 (Index));
   Feature_List : constant Bytes := U16 (2) & Tag ("rphf") & U16 (14) & Tag ("blwf") & U16 (20)
     & Feature (0) & Feature (1);
   Script_List : constant Bytes := U16 (1) & Tag ("bali") & U16 (8)
     & U16 (4) & U16 (0) & U16 (0) & U16 (16#FFFF#) & U16 (2) & U16 (0) & U16 (1);
   GSUB : aliased Bytes := U16 (1) & U16 (0) & U16 (10) & U16 (10 + Script_List'Length)
     & U16 (10 + Script_List'Length + Feature_List'Length) & Script_List & Feature_List & Lookup_List;
   --  (3,1) format 4 with three segments.
   Cmap : aliased Bytes := U16 (0) & U16 (1) & U16 (3) & U16 (1) & U32 (12)
     & U16 (4) & U16 (40) & U16 (0) & U16 (6) & U16 (4) & U16 (1) & U16 (2)
     & U16 (16#1B7F#) & U16 (16#25CC#) & U16 (16#FFFF#) & U16 (0)
     & U16 (16#1B00#) & U16 (16#25CC#) & U16 (16#FFFF#)
     & U16 (65_536 - 16#1AFF#) & U16 (65_536 - 16#25CC# + 200) & U16 (1)
     & U16 (0) & U16 (0) & U16 (0);
   Maxp : aliased Bytes := U32 (16#5000#) & U16 (256);
   Tables : constant Shaping.Internal.SFNT_Serialization.Table_Source_Array :=
     [(Tag => 16#4753_5542#, Payload => GSUB'Unchecked_Access),
      (Tag => 16#636D_6170#, Payload => Cmap'Unchecked_Access),
      (Tag => 16#6D61_7870#, Payload => Maxp'Unchecked_Access)];
   Data : aliased Bytes := [1 .. 1_024 => 0];
   Written : Shaping.Byte_Count;
   Face : Shaping.Faces.Face;
   Font : Shaping.Fonts.Font;
   Status : Shaping.Results.Status;

   procedure Expect (Text : Shaping.Code_Point_Array; IDs : List; Message : String; Clusters : List := []);
   procedure Expect (Text : Shaping.Code_Point_Array; IDs : List; Message : String; Clusters : List := []) is
      Output : Shaping.Indic.Shaped_Glyph_Array (1 .. 16);
      Count : Natural;
   begin
      Status := Shaping.USE_Engine.Shape (Font, Text, "bali", Output, Count);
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

   Ka : constant := 16#1B13#;
   Ra : constant := 16#1B2D#;
   Adeg : constant := 16#1B44#;
   Taling : constant := 16#1B3E#;
   Ulu : constant := 16#1B36#;
begin
   Status := Shaping.Internal.SFNT_Serialization.Serialize_Face (Data'Unchecked_Access, Tables, Written);
   Assert (Shaping.Results.Is_Success (Status) and then Written > 0, "USE font builds");
   Status := Shaping.Faces.From_Owned_Bytes (Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Is_Success (Status), "USE face validates");
   Font := Shaping.Fonts.Create (Face);
   Assert (Shaping.USE_Engine.Script_Tag (Ka) = "bali" and then Shaping.USE_Engine.Script_Tag (16#F40#) = "tibt"
           and then Shaping.USE_Engine.Script_Tag (16#D9A#) = "sinh"
           and then Shaping.USE_Engine.Script_Tag (16#41#) = "", "USE script tags");
   Assert (Shaping.USE_Engine.Continues (16#200D#) and then not Shaping.USE_Engine.Continues (16#41#),
           "a joiner continues a run");
   Assert (Shaping.USE_Engine.Marks (Font, "bali") = Shaping.Positioning.Zeroed_First,
           "the engine zeroes marks before GPOS");
   Assert (Shaping.USE_Engine.Marks (Font, "java") = Shaping.Positioning.Zeroed_First,
           "without the script's record or DFLT, the engine still shapes");
   Expect ([Ka, Taling], [63, 20], "a pre-base vowel sign moves before its base");
   Expect ([Ka, Adeg, Ka, Taling], [63, 20, 150], "a below-base form is no halant, so the sign moves to the start");
   Expect ([Ra, Adeg, Ka], [20, 151], "rphf's result is a repha and moves after the base");
   Expect ([Ra, Adeg, Ka, Ulu], [20, 151, 55], "a repha moves before the first post-base glyph");
   Expect ([1 => Ulu], [200, 55], "a sign without a base takes a dotted circle");
   Expect ([Ka, Ulu, Ka], [20, 55, 20], "syllables are clusters at their first scalar", [1, 1, 3]);
   Expect ([16#1B05#, 16#1B35#], [7], "a vowel and its sign compose when the font has the composite");
   Expect ([Ka, 16#200D#], [20], "a joiner is hidden");
   Expect ([16#200C#, Ka], [200, 20], "a leading ZWNJ is a broken syllable: hidden, with its dotted circle");
   declare
      Long : constant Shaping.Code_Point_Array (1 .. Shaping.USE_Engine.Max_Text + 1) := [others => Ka];
      Output : Shaping.Indic.Shaped_Glyph_Array (1 .. 512);
      Small : Shaping.Indic.Shaped_Glyph_Array (1 .. 1);
      Count : Natural;
   begin
      Status := Shaping.USE_Engine.Shape (Font, Long, "bali", Output, Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded and then Count = 0, "too long a run");
      Status := Shaping.USE_Engine.Shape (Font, [Ka, Ka], "bali", Small, Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded, "too small an output");
   end;
end Shaping_USE_Tests;
