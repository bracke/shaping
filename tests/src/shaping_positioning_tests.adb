with Ada.Text_IO;
with AUnit.Assertions;
with Shaping.Faces;
with Shaping.Fonts;
with Shaping.Internal.SFNT_Serialization;
with Shaping.Positioning;
with Shaping.Results;

--  The font maps A to glyph 1, V to 2, U+0301 to 3 and B to 4; glyph 3 is a
--  GDEF mark of no advance, the others advance 600. Its GPOS latn script
--  names kern (lookups 0 and 2) and mark (lookup 1): lookup 0 kerns A V by
--  -80, lookup 1 attaches the mark at (100, 500) to A at (300, 700), and
--  lookup 2, a chained context, runs lookup 3 on an A after a B, which
--  places it 50 to the right. Glyph 4 is also a GDEF ligature of two
--  components: lookup 4, of the mark feature too, puts the mark on its
--  first at (100, 700) or its second at (400, 700).
procedure Shaping_Positioning_Tests is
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
   subtype Bytes is Shaping.Byte_Array;

   function U16 (V : Natural) return Bytes is [Shaping.Byte (V / 256 mod 256), Shaping.Byte (V mod 256)];
   function S16 (V : Integer) return Bytes is (U16 (if V < 0 then V + 65_536 else V));
   function U32 (V : Natural) return Bytes is (U16 (V / 65_536) & U16 (V mod 65_536));
   function Tag (S : String) return Bytes is [for C of S => Shaping.Byte (Character'Pos (C))];
   function Coverage (Glyph : Natural) return Bytes is (U16 (1) & U16 (1) & U16 (Glyph));
   function Lookup (Kind : Natural; Subtable : Bytes) return Bytes is
     (U16 (Kind) & U16 (0) & U16 (1) & U16 (8) & Subtable);

   L0 : constant Bytes := Lookup (2, U16 (1) & U16 (12) & U16 (4) & U16 (0) & U16 (1) & U16 (18) & Coverage (1)
                                     & U16 (1) & U16 (2) & S16 (-80));
   L1 : constant Bytes := Lookup (4, U16 (1) & U16 (12) & U16 (18) & U16 (1) & U16 (24) & U16 (36)
                                     & Coverage (3) & Coverage (1) & U16 (1) & U16 (0) & U16 (6)
                                     & U16 (1) & S16 (100) & S16 (500) & U16 (1) & U16 (4)
                                     & U16 (1) & S16 (300) & S16 (700));
   L2 : constant Bytes := Lookup (8, U16 (3) & U16 (1) & U16 (18) & U16 (1) & U16 (24) & U16 (0) & U16 (1)
                                     & U16 (0) & U16 (3) & Coverage (4) & Coverage (1));
   L3 : constant Bytes := Lookup (1, U16 (1) & U16 (8) & U16 (1) & S16 (50) & Coverage (1));
   L4 : constant Bytes := Lookup (5, U16 (1) & U16 (12) & U16 (18) & U16 (1) & U16 (24) & U16 (36)
                                     & Coverage (3) & Coverage (4) & U16 (1) & U16 (0) & U16 (6)
                                     & U16 (1) & S16 (100) & S16 (500) & U16 (1) & U16 (4)
                                     & U16 (2) & U16 (6) & U16 (12) & U16 (1) & S16 (100) & S16 (700)
                                     & U16 (1) & S16 (400) & S16 (700));
   Lookup_List : constant Bytes := U16 (5) & U16 (12) & U16 (12 + L0'Length) & U16 (12 + L0'Length + L1'Length)
     & U16 (12 + L0'Length + L1'Length + L2'Length) & U16 (12 + L0'Length + L1'Length + L2'Length + L3'Length)
     & L0 & L1 & L2 & L3 & L4;
   Feature_List : constant Bytes := U16 (2) & Tag ("kern") & U16 (14) & Tag ("mark") & U16 (22)
     & U16 (0) & U16 (2) & U16 (0) & U16 (2) & U16 (0) & U16 (2) & U16 (1) & U16 (4);
   Script_List : constant Bytes := U16 (1) & Tag ("latn") & U16 (8)
     & U16 (4) & U16 (0) & U16 (0) & U16 (16#FFFF#) & U16 (2) & U16 (0) & U16 (1);
   GPOS : aliased Bytes := U16 (1) & U16 (0) & U16 (10) & U16 (10 + Script_List'Length)
     & U16 (10 + Script_List'Length + Feature_List'Length) & Script_List & Feature_List & Lookup_List;
   GDEF : aliased Bytes := U16 (1) & U16 (0) & U16 (12) & U16 (0) & U16 (0) & U16 (0)
     & U16 (1) & U16 (1) & U16 (4) & U16 (1) & U16 (1) & U16 (3) & U16 (2);
   --  (3,1) format 4 with five segments.
   Cmap : aliased Bytes := U16 (0) & U16 (1) & U16 (3) & U16 (1) & U32 (12)
     & U16 (4) & U16 (56) & U16 (0) & U16 (10) & U16 (8) & U16 (2) & U16 (2)
     & U16 (16#41#) & U16 (16#42#) & U16 (16#56#) & U16 (16#301#) & U16 (16#FFFF#) & U16 (0)
     & U16 (16#41#) & U16 (16#42#) & U16 (16#56#) & U16 (16#301#) & U16 (16#FFFF#)
     & U16 (65_536 - 16#40#) & U16 (65_536 - 16#3E#) & U16 (65_536 - 16#54#) & U16 (65_536 - 16#2FE#) & U16 (1)
     & U16 (0) & U16 (0) & U16 (0) & U16 (0) & U16 (0);
   Hhea : aliased Bytes := U32 (16#1_0000#) & S16 (800) & S16 (-200) & U16 (0) & U16 (600)
     & U16 (0) & U16 (0) & U16 (600) & U16 (1) & U16 (0) & U16 (0) & U16 (0) & U16 (0) & U16 (0) & U16 (0)
     & U16 (0) & U16 (5);
   Hmtx : aliased Bytes := U16 (500) & U16 (0) & U16 (600) & U16 (0) & U16 (600) & U16 (0) & U16 (0) & U16 (0)
     & U16 (600) & U16 (0);
   Maxp : aliased Bytes := U32 (16#5000#) & U16 (5);
   Tables : constant Shaping.Internal.SFNT_Serialization.Table_Source_Array :=
     [(Tag => 16#4744_4546#, Payload => GDEF'Unchecked_Access),
      (Tag => 16#4750_4F53#, Payload => GPOS'Unchecked_Access),
      (Tag => 16#636D_6170#, Payload => Cmap'Unchecked_Access),
      (Tag => 16#6868_6561#, Payload => Hhea'Unchecked_Access),
      (Tag => 16#686D_7478#, Payload => Hmtx'Unchecked_Access),
      (Tag => 16#6D61_7870#, Payload => Maxp'Unchecked_Access)];
   Data : aliased Bytes := [1 .. 2_048 => 0];
   Written : Shaping.Byte_Count;
   Face : Shaping.Faces.Face;
   Font : Shaping.Fonts.Font;
   Status : Shaping.Results.Status;

   type Expected is record
      ID : Shaping.Glyph_ID;
      Advance, X, Y : Integer;
      Part : Shaping.Positioning.Ligature_Part := (others => 0);
   end record;
   type Expected_Array is array (Positive range <>) of Expected;
   function G
     (ID : Shaping.Glyph_ID; Advance, X, Y : Integer; Part : Shaping.Positioning.Ligature_Part := (others => 0))
      return Expected is (ID, Advance, X, Y, Part);

   procedure Expect (Glyphs : Expected_Array; Message : String; Right_To_Left : Boolean := False);
   procedure Expect (Glyphs : Expected_Array; Message : String; Right_To_Left : Boolean := False) is
      Run : Shaping.Positioning.Positioned_Glyph_Array (Glyphs'Range);
      Positioned : Boolean;
   begin
      for K in Glyphs'Range loop
         Run (K).ID := Glyphs (K).ID;
         Run (K).Part := Glyphs (K).Part;
      end loop;
      Status := Shaping.Positioning.Position (Font, "latn", Right_To_Left, Shaping.Positioning.Zeroed_Last, Run,
                                              Positioned);
      Assert (Shaping.Results.Is_Success (Status) and then Positioned, Message & ": positioned");
      for K in Glyphs'Range loop
         Assert (Run (K).X_Advance = Glyphs (K).Advance and then Run (K).X_Offset = Glyphs (K).X
                 and then Run (K).Y_Offset = Glyphs (K).Y,
                 Message & ": glyph" & K'Image & " is" & Run (K).X_Advance'Image & " @" & Run (K).X_Offset'Image
                 & "," & Run (K).Y_Offset'Image);
      end loop;
   end Expect;
begin
   Status := Shaping.Internal.SFNT_Serialization.Serialize_Face (Data'Unchecked_Access, Tables, Written);
   Assert (Shaping.Results.Is_Success (Status) and then Written > 0, "positioning font builds");
   Status := Shaping.Faces.From_Owned_Bytes (Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Is_Success (Status), "positioning face validates");
   Font := Shaping.Fonts.Create (Face);
   Expect ([G (1, 520, 0, 0), G (2, 600, 0, 0)], "a kerned pair");
   Expect ([G (2, 600, 0, 0), G (1, 600, 0, 0)], "an unkerned pair");
   Expect ([G (4, 600, 0, 0), G (1, 600, 50, 0)], "a chained context after B");
   Expect ([G (1, 600, 0, 0), G (3, 0, -400, 200)], "a mark on its base, back over its advance");
   Expect ([G (4, 600, 0, 0), G (1, 600, 50, 0), G (3, 0, -350, 200)], "a mark follows its base's offset");
   Expect ([G (1, 600, 0, 0), G (3, 0, 200, 200)], "right to left, a mark stands from its base's origin",
           Right_To_Left => True);
   Expect ([G (4, 600, 0, 0, (1, 2, 0)), G (3, 0, -600, 200, (1, 0, 1))],
           "a mark goes on the ligature component it followed");
   Expect ([G (4, 600, 0, 0, (1, 2, 0)), G (3, 0, -300, 200, (1, 0, 2))], "a mark on the second component");
   Expect ([G (4, 600, 0, 0), G (3, 0, -300, 200)], "a mark of no component goes on the last");
   Expect ([G (4, 600, 0, 0, (1, 2, 0)), G (3, 0, -300, 200, (2, 0, 1))],
           "a mark of another ligature goes on the last component");
   declare
      Run : Shaping.Positioning.Positioned_Glyph_Array (1 .. Shaping.Positioning.Max_Glyphs + 1);
      Positioned : Boolean;
   begin
      Status := Shaping.Positioning.Position (Font, "latn", False, Shaping.Positioning.Zeroed_Last, Run, Positioned);
      Assert (not Shaping.Results.Is_Success (Status) and then not Positioned, "too many glyphs");
   end;
end Shaping_Positioning_Tests;
