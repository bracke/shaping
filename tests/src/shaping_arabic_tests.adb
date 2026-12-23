with Ada.Text_IO;
with AUnit.Assertions;
with Shaping.Arabic;
with Shaping.Errors;
with Shaping.Faces;
with Shaping.Fonts;
with Shaping.Internal.SFNT_Serialization;
with Shaping.Results;

--  The font maps U+0600 .. U+06FF to glyphs 1 .. 256 (beh 41, alef 40, lam
--  69, fatha 79), U+0700 .. U+074F to 500 .. 579 (Alaph 516, Beth 518,
--  Dalath 521) and U+200D to 400. Its GSUB arab script names init, medi,
--  fina and isol (beh to 300, 301, 302 and 303) and rlig (lam alef to 304);
--  its syrc script names fina, fin2, fin3 and med2 (Alaph to 603, 600, 601
--  and 602).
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
   ZWNJ : constant := 16#200C#;
   Alaph : constant := 16#710#;
   Beth : constant := 16#712#;
   Dalath : constant := 16#715#;

   L0 : constant Bytes := Lookup (1, Single (41, 300));
   L1 : constant Bytes := Lookup (1, Single (41, 301));
   L2 : constant Bytes := Lookup (1, Single (41, 302));
   L3 : constant Bytes := Lookup (1, Single (41, 303));
   L4 : constant Bytes := Lookup (4, Ligature (69, 40, 304));
   L5 : constant Bytes := Lookup (1, Single (516, 603));
   L6 : constant Bytes := Lookup (1, Single (516, 600));
   L7 : constant Bytes := Lookup (1, Single (516, 601));
   L8 : constant Bytes := Lookup (1, Single (516, 602));
   --  Every lookup is as long as L0 but L4.
   Short : constant Natural := L0'Length;
   function At_Lookup (K : Natural) return Bytes is
     (U16 (20 + K * Short + (if K > 4 then L4'Length - Short else 0)));
   Lookup_List : constant Bytes := U16 (9)
     & At_Lookup (0) & At_Lookup (1) & At_Lookup (2) & At_Lookup (3) & At_Lookup (4) & At_Lookup (5)
     & At_Lookup (6) & At_Lookup (7) & At_Lookup (8)
     & L0 & L1 & L2 & L3 & L4 & L5 & L6 & L7 & L8;
   function Feature (Index : Natural) return Bytes is (U16 (0) & U16 (1) & U16 (Index));
   Feature_List : constant Bytes := U16 (9)
     & Tag ("init") & U16 (56) & Tag ("medi") & U16 (62) & Tag ("fina") & U16 (68)
     & Tag ("isol") & U16 (74) & Tag ("rlig") & U16 (80) & Tag ("fina") & U16 (86)
     & Tag ("fin2") & U16 (92) & Tag ("fin3") & U16 (98) & Tag ("med2") & U16 (104)
     & Feature (0) & Feature (1) & Feature (2) & Feature (3) & Feature (4) & Feature (5) & Feature (6)
     & Feature (7) & Feature (8);
   Script_List : constant Bytes := U16 (2) & Tag ("arab") & U16 (14) & Tag ("syrc") & U16 (34)
     & U16 (4) & U16 (0) & U16 (0) & U16 (16#FFFF#) & U16 (5)
     & U16 (0) & U16 (1) & U16 (2) & U16 (3) & U16 (4)
     & U16 (4) & U16 (0) & U16 (0) & U16 (16#FFFF#) & U16 (4)
     & U16 (5) & U16 (6) & U16 (7) & U16 (8);
   GSUB : aliased Bytes := U16 (1) & U16 (0) & U16 (10) & U16 (10 + Script_List'Length)
     & U16 (10 + Script_List'Length + Feature_List'Length) & Script_List & Feature_List & Lookup_List;
   --  (3,1) format 4 with four segments.
   Cmap : aliased Bytes := U16 (0) & U16 (1) & U16 (3) & U16 (1) & U32 (12)
     & U16 (4) & U16 (48) & U16 (0) & U16 (8) & U16 (8) & U16 (2) & U16 (0)
     & U16 (16#6FF#) & U16 (16#74F#) & U16 (ZWJ) & U16 (16#FFFF#) & U16 (0)
     & U16 (16#600#) & U16 (16#700#) & U16 (ZWJ) & U16 (16#FFFF#)
     & U16 (65_536 - 16#5FF#) & U16 (65_536 - 16#700# + 500) & U16 (65_536 - ZWJ + 400) & U16 (1)
     & U16 (0) & U16 (0) & U16 (0) & U16 (0);
   Maxp : aliased Bytes := U32 (16#5000#) & U16 (700);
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
   Expect ([Beh, 16#6CC#], [300, 205], "beh joins Farsi yeh");
   Expect ([Beh, 16#6A9#, Beh], [300, 170, 302], "keheh joins on both sides");
   Expect ([Beh, ZWNJ, Beh], [303, 0, 303], "ZWNJ breaks the join");
   Assert (Shaping.Arabic.Script_Tag ([16#20#, Alaph]) = "syrc" and then Shaping.Arabic.Script_Tag ([Beh]) = "arab"
           and then Shaping.Arabic.Script_Tag ([16#7CA#]) = "nko " and then Shaping.Arabic.Is_Arabic (Alaph)
           and then not Shaping.Arabic.Is_Arabic (16#780#), "joining scripts");
   Expect ([1 => Alaph], [516], "a lone Alaph is isolated");
   Expect ([Beth, Alaph], [518, 603], "Alaph after a joining letter is final");
   Expect ([Alaph, Alaph], [516, 600], "Alaph after a letter that does not join is fin2");
   Expect ([Dalath, Alaph], [521, 601], "Alaph after Dalath is fin3");
   Expect ([Beth, Alaph, Beth], [518, 602, 518], "Alaph between joined letters is med2");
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
