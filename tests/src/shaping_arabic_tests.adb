with Ada.Text_IO;
with AUnit.Assertions;
with Shaping.Arabic;
with Shaping.Errors;
with Shaping.Faces;
with Shaping.Fonts;
with Shaping.Internal.SFNT_Serialization;
with Shaping.Results;

--  The font maps U+0600 .. U+06FF to glyphs 1 .. 256 (beh 41, alef 40, lam
--  69, fatha 79) and U+200D to 400. Its GSUB arab script names init, medi,
--  fina and isol (beh to 300, 301, 302 and 303) and rlig (lam alef to 304).
procedure Shaping_Arabic_Tests is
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
   subtype Bytes is Shaping.Byte_Array;
   type List is array (Positive range <>) of Natural;

   function U16 (V : Natural) return Bytes is [Shaping.Byte (V / 256 mod 256), Shaping.Byte (V mod 256)];
   function U32 (V : Natural) return Bytes is (U16 (V / 65_536) & U16 (V mod 65_536));
   function Tag (S : String) return Bytes is [for C of S => Shaping.Byte (Character'Pos (C))];
   function Coverage (Glyph : Natural) return Bytes is (U16 (1) & U16 (1) & U16 (Glyph));
   function Ligature (First, Second, Result : Natural) return Bytes is
     (U16 (1) & U16 (8) & U16 (1) & U16 (14) & Coverage (First)
      & U16 (1) & U16 (4) & U16 (Result) & U16 (2) & U16 (Second));
   function Single (From, To : Natural) return Bytes is (U16 (2) & U16 (8) & U16 (1) & U16 (To) & Coverage (From));
   function Lookup (Kind : Natural; Subtable : Bytes) return Bytes is
     (U16 (Kind) & U16 (0) & U16 (1) & U16 (8) & Subtable);

   Beh : constant := 16#628#;
   Alef : constant := 16#627#;
   Lam : constant := 16#644#;
   Fatha : constant := 16#64E#;
   ZWJ : constant := 16#200D#;

   L0 : constant Bytes := Lookup (1, Single (41, 300));
   L1 : constant Bytes := Lookup (1, Single (41, 301));
   L2 : constant Bytes := Lookup (1, Single (41, 302));
   L3 : constant Bytes := Lookup (1, Single (41, 303));
   L4 : constant Bytes := Lookup (4, Ligature (69, 40, 304));
   Lookup_List : constant Bytes := U16 (5)
     & U16 (12) & U16 (12 + L0'Length) & U16 (12 + L0'Length + L1'Length)
     & U16 (12 + L0'Length + L1'Length + L2'Length)
     & U16 (12 + L0'Length + L1'Length + L2'Length + L3'Length)
     & L0 & L1 & L2 & L3 & L4;
   function Feature (Index : Natural) return Bytes is (U16 (0) & U16 (1) & U16 (Index));
   Feature_List : constant Bytes := U16 (5)
     & Tag ("init") & U16 (32) & Tag ("medi") & U16 (38) & Tag ("fina") & U16 (44)
     & Tag ("isol") & U16 (50) & Tag ("rlig") & U16 (56)
     & Feature (0) & Feature (1) & Feature (2) & Feature (3) & Feature (4);
   Script_List : constant Bytes := U16 (1) & Tag ("arab") & U16 (8)
     & U16 (4) & U16 (0) & U16 (0) & U16 (16#FFFF#) & U16 (5)
     & U16 (0) & U16 (1) & U16 (2) & U16 (3) & U16 (4);
   GSUB : aliased Bytes := U16 (1) & U16 (0) & U16 (10) & U16 (10 + Script_List'Length)
     & U16 (10 + Script_List'Length + Feature_List'Length) & Script_List & Feature_List & Lookup_List;
   --  (3,1) format 4 with three segments.
   Cmap : aliased Bytes := U16 (0) & U16 (1) & U16 (3) & U16 (1) & U32 (12)
     & U16 (4) & U16 (40) & U16 (0) & U16 (6) & U16 (4) & U16 (1) & U16 (2)
     & U16 (16#6FF#) & U16 (ZWJ) & U16 (16#FFFF#) & U16 (0)
     & U16 (16#600#) & U16 (ZWJ) & U16 (16#FFFF#)
     & U16 (65_536 - 16#5FF#) & U16 (65_536 - ZWJ + 400) & U16 (1)
     & U16 (0) & U16 (0) & U16 (0);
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

   procedure Expect (Text : Shaping.Code_Point_Array; IDs : List; Message : String; Clusters : List := []);
   procedure Expect (Text : Shaping.Code_Point_Array; IDs : List; Message : String; Clusters : List := []) is
      Output : Shaping.Arabic.Shaped_Glyph_Array (1 .. 16);
      Count : Natural;
   begin
      Status := Shaping.Arabic.Shape (Font, Text, Output, Count);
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
begin
   Status := Shaping.Internal.SFNT_Serialization.Serialize_Face (Data'Unchecked_Access, Tables, Written);
   Assert (Shaping.Results.Is_Success (Status) and then Written > 0, "Arabic font builds");
   Status := Shaping.Faces.From_Owned_Bytes (Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Is_Success (Status), "Arabic face validates");
   Font := Shaping.Fonts.Create (Face);
   Assert (Shaping.Arabic.Is_Arabic (Beh) and then Shaping.Arabic.Is_Arabic (16#FEFB#)
           and then not Shaping.Arabic.Is_Arabic (16#5D0#), "Arabic blocks");
   Expect ([1 => Beh], [303], "a lone letter is isolated");
   Expect ([Beh, Beh], [300, 302], "initial and final");
   Expect ([Beh, Beh, Beh], [300, 301, 302], "a medial between them");
   Expect ([Beh, Fatha, Beh], [300, 79, 302], "a transparent mark does not break the join");
   Expect ([Beh, Alef, Beh], [300, 40, 303], "alef joins only the letter before it");
   Expect ([Beh, 16#20#, Beh], [303, 0, 303], "a space breaks the join");
   Expect ([Beh, ZWJ], [300, 400], "ZWJ makes the letter before it join");
   Expect ([Lam, Alef, Beh], [304, 303], "lam alef is one ligature, at the lam", [1, 3]);
   declare
      Long : constant Shaping.Code_Point_Array (1 .. Shaping.Arabic.Max_Text + 1) := [others => Beh];
      Output : Shaping.Arabic.Shaped_Glyph_Array (1 .. 512);
      Small : Shaping.Arabic.Shaped_Glyph_Array (1 .. 1);
      Count : Natural;
   begin
      Status := Shaping.Arabic.Shape (Font, Long, Output, Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded and then Count = 0, "too long a run");
      Status := Shaping.Arabic.Shape (Font, [Beh, Beh], Small, Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded, "too small an output");
   end;
end Shaping_Arabic_Tests;
