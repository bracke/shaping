with Ada.Text_IO;
with AUnit.Assertions;
with Shaping.Faces;
with Shaping.Fonts;
with Shaping.Indic;
with Shaping.Internal.SFNT_Serialization;
with Shaping.Positioning;
with Shaping.Results;
with Shaping.USE_Engine;

--  Khmer and Myanmar. The font maps the Khmer block U+1780 .. U+17FF to
--  glyphs 1 .. 128, the Myanmar block U+1000 .. U+109F to 129 .. 288 and
--  U+25CC to 300. Its GSUB khmr script names pref (coeng ro to 400); its
--  mym2 script names rphf (U+101B asat virama, a kinzi, to 401) and blwf
--  (virama ka to 402).
procedure Shaping_Southeast_Tests is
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
   use type Shaping.Positioning.Mark_Widths;
   subtype Bytes is Shaping.Byte_Array;
   type List is array (Positive range <>) of Natural;

   function U16 (V : Natural) return Bytes is [Shaping.Byte (V / 256 mod 256), Shaping.Byte (V mod 256)];
   function U32 (V : Natural) return Bytes is (U16 (V / 65_536) & U16 (V mod 65_536));
   function Tag (S : String) return Bytes is [for C of S => Shaping.Byte (Character'Pos (C))];
   function Coverage (Glyph : Natural) return Bytes is (U16 (1) & U16 (1) & U16 (Glyph));
   function Glyphs (Items : List) return Bytes;
   function Glyphs (Items : List) return Bytes is
     (if Items'Length = 0 then [] else U16 (Items (Items'First)) & Glyphs (Items (Items'First + 1 .. Items'Last)));
   --  LigatureSubstFormat1 with one ligature of First and Rest.
   function Ligature (First : Natural; Rest : List; Result : Natural) return Bytes is
     (U16 (1) & U16 (8) & U16 (1) & U16 (14) & Coverage (First)
      & U16 (1) & U16 (4) & U16 (Result) & U16 (Rest'Length + 1) & Glyphs (Rest));
   function Lookup (Kind : Natural; Subtable : Bytes) return Bytes is
     (U16 (Kind) & U16 (0) & U16 (1) & U16 (8) & Subtable);

   L0 : constant Bytes := Lookup (4, Ligature (83, [27], 400));
   L1 : constant Bytes := Lookup (4, Ligature (156, [187, 186], 401));
   L2 : constant Bytes := Lookup (4, Ligature (186, [129], 402));
   Lookup_List : constant Bytes := U16 (3) & U16 (8) & U16 (8 + L0'Length) & U16 (8 + L0'Length + L1'Length)
     & L0 & L1 & L2;
   function Feature (Index : Natural) return Bytes is (U16 (0) & U16 (1) & U16 (Index));
   Feature_List : constant Bytes := U16 (3) & Tag ("blwf") & U16 (20) & Tag ("pref") & U16 (26)
     & Tag ("rphf") & U16 (32) & Feature (2) & Feature (0) & Feature (1);
   Script_List : constant Bytes := U16 (2) & Tag ("khmr") & U16 (14) & Tag ("mym2") & U16 (26)
     & U16 (4) & U16 (0) & U16 (0) & U16 (16#FFFF#) & U16 (1) & U16 (1)
     & U16 (4) & U16 (0) & U16 (0) & U16 (16#FFFF#) & U16 (2) & U16 (0) & U16 (2);
   GSUB : aliased Bytes := U16 (1) & U16 (0) & U16 (10) & U16 (10 + Script_List'Length)
     & U16 (10 + Script_List'Length + Feature_List'Length) & Script_List & Feature_List & Lookup_List;
   --  (3,1) format 4 with four segments.
   Cmap : aliased Bytes := U16 (0) & U16 (1) & U16 (3) & U16 (1) & U32 (12)
     & U16 (4) & U16 (48) & U16 (0) & U16 (8) & U16 (8) & U16 (2) & U16 (0)
     & U16 (16#109F#) & U16 (16#17FF#) & U16 (16#25CC#) & U16 (16#FFFF#) & U16 (0)
     & U16 (16#1000#) & U16 (16#1780#) & U16 (16#25CC#) & U16 (16#FFFF#)
     & U16 (65_536 - 16#1000# + 129) & U16 (65_536 - 16#1780# + 1) & U16 (65_536 - 16#25CC# + 300) & U16 (1)
     & U16 (0) & U16 (0) & U16 (0) & U16 (0);
   Maxp : aliased Bytes := U32 (16#5000#) & U16 (512);
   Tables : constant Shaping.Internal.SFNT_Serialization.Table_Source_Array :=
     [(Tag => 16#4753_5542#, Payload => GSUB'Unchecked_Access),
      (Tag => 16#636D_6170#, Payload => Cmap'Unchecked_Access),
      (Tag => 16#6D61_7870#, Payload => Maxp'Unchecked_Access)];
   Data : aliased Bytes := [1 .. 1_024 => 0];
   Written : Shaping.Byte_Count;
   Face : Shaping.Faces.Face;
   Font : Shaping.Fonts.Font;
   Status : Shaping.Results.Status;

   procedure Expect (Script : String; Text : Shaping.Code_Point_Array; IDs : List; Message : String);
   procedure Expect (Script : String; Text : Shaping.Code_Point_Array; IDs : List; Message : String) is
      Output : Shaping.Indic.Shaped_Glyph_Array (1 .. 16);
      Count : Natural;
   begin
      Status := Shaping.USE_Engine.Shape (Font, Text, Script, Output, Count);
      Assert (Shaping.Results.Is_Success (Status) and then Count = IDs'Length, Message & ": count" & Count'Image);
      for I in 1 .. Natural'Min (Count, IDs'Length) loop
         Assert (Natural (Output (I).ID) = IDs (IDs'First + I - 1),
                 Message & ": glyph" & I'Image & " is" & Output (I).ID'Image);
      end loop;
   end Expect;

   Kha_Ka : constant := 16#1780#;
   Kha_Kha : constant := 16#1781#;
   Kha_E : constant := 16#17C1#;
   Kha_Oo : constant := 16#17C4#;
   Coeng : constant := 16#17D2#;
   Ro : constant := 16#179A#;
   Mya_Ka : constant := 16#1000#;
   Mya_Kha : constant := 16#1001#;
   Mya_Nga : constant := 16#1004#;
   Mya_Ra : constant := 16#101B#;
   Mya_E : constant := 16#1031#;
   Asat : constant := 16#103A#;
   Virama : constant := 16#1039#;
   Medial_Ra : constant := 16#103C#;
begin
   Status := Shaping.Internal.SFNT_Serialization.Serialize_Face (Data'Unchecked_Access, Tables, Written);
   Assert (Shaping.Results.Is_Success (Status) and then Written > 0, "Khmer and Myanmar font builds");
   Status := Shaping.Faces.From_Owned_Bytes (Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Is_Success (Status), "Khmer and Myanmar face validates");
   Font := Shaping.Fonts.Create (Face);
   Assert (Shaping.USE_Engine.Script_Tag (Kha_Ka) = "khmr" and then Shaping.USE_Engine.Script_Tag (Mya_Ka) = "mym2"
           and then Shaping.USE_Engine.Script_Tag (16#AA60#) = "mym2", "Khmer and Myanmar script tags");
   Assert (Shaping.USE_Engine.Marks (Font, "khmr") = Shaping.Positioning.Kept, "Khmer keeps mark advances");
   Assert (Shaping.USE_Engine.Marks (Font, "mym2") = Shaping.Positioning.Zeroed_First,
           "with its mym2 script, Myanmar zeroes marks before GPOS");

   Expect ("khmr", [Kha_Ka, Kha_E], [66, 1], "a Khmer pre-base vowel sign moves before its base");
   Expect ("khmr", [Kha_Ka, Kha_Oo], [66, 1, 69], "a split vowel sign's first part moves before the base");
   Expect ("khmr", [Kha_Ka, Coeng, Ro], [400, 1], "coeng ro moves to the start and forms pref");
   Expect ("khmr", [Kha_Ka, Coeng, Kha_Kha], [1, 83, 2], "another coeng stays after its base");
   Expect ("khmr", [1 => Kha_E], [66, 300], "a lone Khmer vowel sign takes a dotted circle");

   Expect ("mym2", [Mya_Ka, Mya_E], [178, 129], "a Myanmar pre-base vowel sign moves before its base");
   Expect ("mym2", [Mya_Ka, Medial_Ra], [189, 129], "medial ra moves before its base");
   Expect ("mym2", [Mya_Ra, Asat, Virama, Mya_Ka], [129, 401], "a kinzi moves after its base and forms rphf");
   Expect ("mym2", [Mya_Ka, Virama, Mya_Ka], [129, 402], "a stacked consonant forms blwf");
   Expect ("mym2", [Mya_Nga, Asat, Virama, Mya_Kha, Mya_Ka], [130, 133, 187, 186, 129],
           "a kinzi's virama, moved to its syllable's end, forms nothing with the next syllable");
   Expect ("mym2", [1 => Mya_E], [178, 300], "a lone Myanmar vowel sign takes a dotted circle");
end Shaping_Southeast_Tests;
