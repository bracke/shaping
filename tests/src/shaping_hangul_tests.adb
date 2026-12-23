with Ada.Text_IO;
with AUnit.Assertions;
with Shaping.Errors;
with Shaping.Faces;
with Shaping.Fonts;
with Shaping.Hangul;
with Shaping.Indic;
with Shaping.Internal.SFNT_Serialization;
with Shaping.Results;

--  The font maps U+1100 .. U+11FF to glyphs 1 .. 256 (kiyeok 1, ssangkiyeok
--  2, a 98, final kiyeok 169, final ssangkiyeok 170, Old Hangul final
--  pansios 236), U+A960 .. U+A97C to 400 .. 428 and the syllables ga and
--  gag (U+AC00, U+AC01) to 300 and 301, and no other syllable. Its GSUB hang
--  script names ljmo (glyph 400 to 704), vjmo (98 to 701) and tjmo (236 to
--  703 and 169 to 702), so a glyph of 700 or more shows its feature applied.
--  The tone marks U+302E and U+302F are glyphs 500 and 501, the dotted circle
--  U+25CC 502; every glyph advances 500 but 501, which has no advance.
procedure Shaping_Hangul_Tests is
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
   function Single (From, To : Natural) return Bytes is (U16 (2) & U16 (8) & U16 (1) & U16 (To) & Coverage (From));
   function Lookup (Subtable : Bytes) return Bytes is (U16 (1) & U16 (0) & U16 (1) & U16 (8) & Subtable);
   --  The idDelta that maps a segment starting at First to glyph Glyph.
   function Delta_Of (First, Glyph : Natural) return Natural is ((65_536 + Glyph - First) mod 65_536);

   L0 : constant Bytes := Lookup (Single (400, 704));
   L1 : constant Bytes := Lookup (Single (98, 701));
   L2 : constant Bytes := Lookup (Single (236, 703));
   L3 : constant Bytes := Lookup (Single (169, 702));
   Lookup_List : constant Bytes := U16 (4)
     & U16 (10) & U16 (10 + L0'Length) & U16 (10 + 2 * L0'Length) & U16 (10 + 3 * L0'Length)
     & L0 & L1 & L2 & L3;
   Feature_List : constant Bytes := U16 (3)
     & Tag ("ljmo") & U16 (20) & Tag ("vjmo") & U16 (26) & Tag ("tjmo") & U16 (32)
     & U16 (0) & U16 (1) & U16 (0) & U16 (0) & U16 (1) & U16 (1) & U16 (0) & U16 (2) & U16 (2) & U16 (3);
   Script_List : constant Bytes := U16 (1) & Tag ("hang") & U16 (8)
     & U16 (4) & U16 (0) & U16 (0) & U16 (16#FFFF#) & U16 (3) & U16 (0) & U16 (1) & U16 (2);
   GSUB : aliased Bytes := U16 (1) & U16 (0) & U16 (10) & U16 (10 + Script_List'Length)
     & U16 (10 + Script_List'Length + Feature_List'Length) & Script_List & Feature_List & Lookup_List;
   --  (3,1) format 4 with six segments.
   Cmap : aliased Bytes := U16 (0) & U16 (1) & U16 (3) & U16 (1) & U32 (12)
     & U16 (4) & U16 (64) & U16 (0) & U16 (12) & U16 (8) & U16 (2) & U16 (4)
     & U16 (16#11FF#) & U16 (16#25CC#) & U16 (16#302F#) & U16 (16#A97C#) & U16 (16#AC01#) & U16 (16#FFFF#) & U16 (0)
     & U16 (16#1100#) & U16 (16#25CC#) & U16 (16#302E#) & U16 (16#A960#) & U16 (16#AC00#) & U16 (16#FFFF#)
     & U16 (Delta_Of (16#1100#, 1)) & U16 (Delta_Of (16#25CC#, 502)) & U16 (Delta_Of (16#302E#, 500))
     & U16 (Delta_Of (16#A960#, 400)) & U16 (Delta_Of (16#AC00#, 300)) & U16 (1)
     & U16 (0) & U16 (0) & U16 (0) & U16 (0) & U16 (0) & U16 (0);
   Maxp : aliased Bytes := U32 (16#5000#) & U16 (800);
   Glyphs : constant := 800;
   Head : aliased Bytes := U32 (16#0001_0000#) & U32 (0) & U32 (0) & U32 (16#5F0F_3CF5#) & U16 (0) & U16 (1_000)
     & U32 (0) & U32 (0) & U32 (0) & U32 (0) & U16 (0) & U16 (0) & U16 (1_000) & U16 (1_000)
     & U16 (0) & U16 (8) & U16 (2) & U16 (0) & U16 (0);
   Hhea : aliased Bytes := U32 (16#0001_0000#) & U16 (800) & U16 (16#FF38#) & U16 (0) & U16 (500)
     & U16 (0) & U16 (0) & U16 (500) & U16 (1) & U16 (0) & U16 (0)
     & U16 (0) & U16 (0) & U16 (0) & U16 (0) & U16 (0) & U16 (Glyphs);
   --  Advance and left side bearing of each glyph: 500 but glyph 501's 0.
   Hmtx : aliased Bytes := [for I in 1 .. 4 * Glyphs =>
                              (if (I - 1) mod 4 = 0 and then (I - 1) / 4 /= 501 then 1
                               elsif (I - 1) mod 4 = 1 and then (I - 1) / 4 /= 501 then 16#F4# else 0)];
   Tables : constant Shaping.Internal.SFNT_Serialization.Table_Source_Array :=
     [(Tag => 16#4753_5542#, Payload => GSUB'Unchecked_Access),
      (Tag => 16#636D_6170#, Payload => Cmap'Unchecked_Access),
      (Tag => 16#6865_6164#, Payload => Head'Unchecked_Access),
      (Tag => 16#6868_6561#, Payload => Hhea'Unchecked_Access),
      (Tag => 16#686D_7478#, Payload => Hmtx'Unchecked_Access),
      (Tag => 16#6D61_7870#, Payload => Maxp'Unchecked_Access)];
   Data : aliased Bytes := [1 .. 8_192 => 0];
   Written : Shaping.Byte_Count;
   Face : Shaping.Faces.Face;
   Font : Shaping.Fonts.Font;
   Status : Shaping.Results.Status;

   Kiyeok : constant := 16#1100#;
   Ssangkiyeok : constant := 16#1101#;
   A : constant := 16#1161#;
   Final_Kiyeok : constant := 16#11A8#;
   Old_Final : constant := 16#11EB#;
   Old_Lead : constant := 16#A960#;
   Ga : constant := 16#AC00#;
   Gag : constant := 16#AC01#;
   Tone : constant := 16#302E#;
   Flat_Tone : constant := 16#302F#;

   procedure Expect (Text : Shaping.Code_Point_Array; IDs : List; Message : String; Clusters : List := []);
   procedure Expect (Text : Shaping.Code_Point_Array; IDs : List; Message : String; Clusters : List := []) is
      Output : Shaping.Indic.Shaped_Glyph_Array (1 .. 16);
      Count : Natural;
   begin
      Status := Shaping.Hangul.Shape (Font, Text, Output, Count);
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
   Assert (Shaping.Results.Is_Success (Status) and then Written > 0, "Hangul font builds");
   Status := Shaping.Faces.From_Owned_Bytes (Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Is_Success (Status), "Hangul face validates");
   Font := Shaping.Fonts.Create (Face);
   Assert (Shaping.Hangul.Is_Hangul (Kiyeok) and then Shaping.Hangul.Is_Hangul (Ga)
           and then Shaping.Hangul.Is_Hangul (16#D7A3#) and then Shaping.Hangul.Is_Hangul (Old_Lead)
           and then Shaping.Hangul.Is_Hangul (16#D7FB#) and then not Shaping.Hangul.Is_Hangul (16#3131#)
           and then not Shaping.Hangul.Is_Hangul (16#20#), "Hangul scalars");
   Expect ([Kiyeok, A], [300], "modern jamo compose into their syllable", [1]);
   Expect ([Kiyeok, A, Final_Kiyeok], [301], "with a trailing jamo", [1]);
   Expect ([Ga, Final_Kiyeok], [301], "an LV syllable takes a trailing jamo", [1]);
   Expect ([1 => Ga], [300], "a precomposed syllable the font has stays");
   Expect ([Ssangkiyeok, A], [2, 701], "jamo whose syllable the font lacks take the jamo features", [1, 1]);
   Expect ([Old_Lead, A], [704, 701], "an Old Hangul leading jamo forms a syllable through ljmo", [1, 1]);
   Expect ([Ga, Old_Final], [1, 701, 703], "an LV before a trailing jamo it cannot take is decomposed",
           [1, 1, 1]);
   Expect ([1 => 16#AC02#], [1, 701, 170], "a syllable the font lacks is decomposed", [1, 1, 1]);
   Expect ([Kiyeok, A, 16#20#, Kiyeok, A, Old_Final], [300, 0, 1, 701, 703],
           "each syllable is one cluster", [1, 3, 4, 4, 4]);
   Expect ([1 => A], [98], "a vowel alone takes no jamo feature");
   Expect ([Gag, Old_Final], [301, 236], "a trailing jamo after a whole LVT takes none");
   Expect ([Ga, Tone], [500, 300], "a tone mark with an advance moves before its syllable", [1, 1]);
   Expect ([Kiyeok, A, Final_Kiyeok, Tone], [500, 301], "and before a composed one", [1, 1]);
   Expect ([Ga, Old_Final, Tone], [500, 1, 701, 703], "and before a decomposed one", [1, 1, 1, 1]);
   Expect ([Ga, Flat_Tone], [300, 501], "a tone mark without advance stays after it", [1, 1]);
   Expect ([Ga, Tone, Tone], [500, 300, 500, 502], "a second tone mark is shown on a dotted circle",
           [1, 1, 1, 1]);
   Expect ([1 => Tone], [500, 502], "a tone mark alone: on a circle after it");
   Expect ([1 => Flat_Tone], [502, 501], "without advance, after the circle");
   Expect ([16#20#, Tone], [0, 500, 502], "after no syllable", [1, 1, 1]);
   declare
      Long : constant Shaping.Code_Point_Array (1 .. Shaping.Hangul.Max_Text + 1) := [others => Ga];
      Output : Shaping.Indic.Shaped_Glyph_Array (1 .. 512);
      Small : Shaping.Indic.Shaped_Glyph_Array (1 .. 2);
      Count : Natural;
   begin
      Status := Shaping.Hangul.Shape (Font, Long, Output, Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded and then Count = 0, "too long a run");
      Status := Shaping.Hangul.Shape (Font, [Ga, Old_Final], Small, Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded, "too small an output");
   end;
end Shaping_Hangul_Tests;
