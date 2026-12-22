with Ada.Text_IO;
with AUnit.Assertions;
with Shaping.Buffers;
with Shaping.Faces;
with Shaping.Features;
with Shaping.Fonts;
with Shaping.Internal.SFNT_Serialization;
with Shaping.Results;
with Shaping.Scripts;
with Shaping.Shape_Results;
with Shaping.Shaping;
with Shaping.Tags;
with Shaping.Text;

--  The font maps Cyrillic a .. ie (U+0430 .. U+0435) to glyphs 1 .. 6. Its GSUB
--  has two script records. cyrl names liga (lookup 0: glyphs 1 2 to 10) and
--  rlig (lookup 1, an Extension lookup to glyphs 3 4 to 11). DFLT names clig
--  (lookup 2: glyphs 5 6 to 12).
procedure Shaping_Ligature_Tests is
   --  Report the message too: outside a test case AUnit drops it.
   procedure Assert (Condition : Boolean; Message : String);
   procedure Assert (Condition : Boolean; Message : String) is
   begin
      if not Condition then
         Ada.Text_IO.Put_Line ("FAIL " & Message);
      end if;
      AUnit.Assertions.Assert (Condition, Message);
   end Assert;
   use type Shaping.Glyph_ID;
   use type Shaping.Byte_Count;
   use type Shaping.Byte_Array;
   subtype Bytes is Shaping.Byte_Array;

   function U16 (V : Natural) return Bytes is [Shaping.Byte (V / 256 mod 256), Shaping.Byte (V mod 256)];
   function U32 (V : Natural) return Bytes is (U16 (V / 65_536) & U16 (V mod 65_536));
   function Tag (S : String) return Bytes is
     [for C of S => Shaping.Byte (Character'Pos (C))];

   --  LigatureSubstFormat1 for one first glyph and one two-glyph ligature.
   function Ligature (First, Second, Result : Natural) return Bytes is
     (U16 (1) & U16 (8) & U16 (1) & U16 (14)                         --  format, coverage, set count, set
      & U16 (1) & U16 (1) & U16 (First)                               --  coverage at 8
      & U16 (1) & U16 (4)                                             --  ligature set at 14: one ligature at 4
      & U16 (Result) & U16 (2) & U16 (Second));                       --  the ligature: glyph, components

   L0 : constant Bytes := Ligature (1, 2, 10);
   L1 : constant Bytes := U16 (1) & U16 (4) & U32 (8) & Ligature (3, 4, 11);
   L2 : constant Bytes := Ligature (5, 6, 12);
   function Lookup (Kind : Natural; Subtable : Bytes) return Bytes is
     (U16 (Kind) & U16 (0) & U16 (1) & U16 (8) & Subtable);
   Lookup_0 : constant Bytes := Lookup (4, L0);
   Lookup_1 : constant Bytes := Lookup (7, L1);
   Lookup_2 : constant Bytes := Lookup (4, L2);
   Lookup_List : constant Bytes := U16 (3) & U16 (8) & U16 (8 + Lookup_0'Length)
     & U16 (8 + Lookup_0'Length + Lookup_1'Length) & Lookup_0 & Lookup_1 & Lookup_2;
   --  Features: count, three records of 6 bytes, then three tables of 6 bytes.
   Feature_List : constant Bytes := U16 (3)
     & Tag ("liga") & U16 (20) & Tag ("rlig") & U16 (26) & Tag ("clig") & U16 (32)
     & U16 (0) & U16 (1) & U16 (0) & U16 (0) & U16 (1) & U16 (1) & U16 (0) & U16 (1) & U16 (2);
   --  A script table with its default language system right after it.
   function Script (Features : Bytes) return Bytes is
     (U16 (4) & U16 (0) & U16 (0) & U16 (16#FFFF#) & U16 (Features'Length / 2) & Features);
   Cyrl : constant Bytes := Script (U16 (0) & U16 (1));
   Dflt : constant Bytes := Script (U16 (2));
   Script_List : constant Bytes := U16 (2) & Tag ("DFLT") & U16 (14) & Tag ("cyrl") & U16 (14 + Dflt'Length)
     & Dflt & Cyrl;
   GSUB : aliased Bytes := U16 (1) & U16 (0) & U16 (10) & U16 (10 + Script_List'Length)
     & U16 (10 + Script_List'Length + Feature_List'Length) & Script_List & Feature_List & Lookup_List;
   --  (3,1) format 4: U+0430 .. U+0435 to glyphs 1 .. 6, then the end segment.
   Cmap : aliased Bytes := U16 (0) & U16 (1) & U16 (3) & U16 (1) & U32 (12)
     & U16 (4) & U16 (32) & U16 (0) & U16 (4) & U16 (4) & U16 (1) & U16 (0)
     & U16 (16#435#) & U16 (16#FFFF#) & U16 (0) & U16 (16#430#) & U16 (16#FFFF#)
     & U16 (65_536 - 16#42F#) & U16 (1) & U16 (0) & U16 (0);
   Maxp : aliased Bytes := U32 (16#5000#) & U16 (16);
   Tables : constant Shaping.Internal.SFNT_Serialization.Table_Source_Array :=
     [(Tag => 16#4753_5542#, Payload => GSUB'Unchecked_Access),
      (Tag => 16#636D_6170#, Payload => Cmap'Unchecked_Access),
      (Tag => 16#6D61_7870#, Payload => Maxp'Unchecked_Access)];
   Data : aliased Bytes := [1 .. 1_024 => 0];
   Written : Shaping.Byte_Count;
   Face : Shaping.Faces.Face;
   Font : Shaping.Fonts.Font;
   Workspace : Shaping.Buffers.Shape_Workspace;
   Status : Shaping.Results.Status;

   type ID_List is array (Positive range <>) of Natural;
   procedure Expect (Text : String; Script : Shaping.Scripts.Script_ID; Set : Shaping.Features.Feature_Set;
                     IDs : ID_List; Message : String);
   procedure Expect (Text : String; Script : Shaping.Scripts.Script_ID; Set : Shaping.Features.Feature_Set;
                     IDs : ID_List; Message : String)
   is
      Input : aliased constant Bytes := [for C of Text => Shaping.Byte (Character'Pos (C))];
      Output : Shaping.Shape_Results.Glyph_Array (1 .. 8);
      Count : Natural;
   begin
      Status := Shaping.Shaping.Shape_Bounded
        (Font, Shaping.Text.From_UTF_8 (Input'Unchecked_Access), (Script => Script, others => <>), Set,
         Shaping.Shaping.Defaults, Workspace, Output, Count, Compute_Advances => False);
      Assert (Shaping.Results.Is_Success (Status) and then Count = IDs'Length, Message & ": count" & Count'Image);
      for I in IDs'Range loop
         Assert (Natural (Output (I - IDs'First + 1).ID) = IDs (I),
                 Message & ": glyph" & I'Image & " is" & Output (I - IDs'First + 1).ID'Image);
      end loop;
   end Expect;

   --  UTF-8 of U+0430 + N.
   function Letter (N : Natural) return String is
     [Character'Val (16#D0#), Character'Val (16#B0# + N)];
   function Set (Name : String; Value : Integer) return Shaping.Features.Feature_Set;
   function Set (Name : String; Value : Integer) return Shaping.Features.Feature_Set is
      Result : Shaping.Features.Feature_Set;
   begin
      Assert (Shaping.Results.Is_Success (Shaping.Features.Include
        (Shaping.Features.Empty, Shaping.Tags.Feature_Tag
           (Shaping.Tags.Make (Name (Name'First), Name (Name'First + 1), Name (Name'First + 2), Name (Name'Last))),
         Shaping.Features.Feature_Value (Value), Result)), "feature set");
      return Result;
   end Set;
   Cyrillic : constant Shaping.Scripts.Script_ID := Shaping.Scripts.Cyrillic_Script;
   Greek : constant Shaping.Scripts.Script_ID := Shaping.Scripts.Greek_Script;
begin
   Status := Shaping.Internal.SFNT_Serialization.Serialize_Face (Data'Unchecked_Access, Tables, Written);
   Assert (Shaping.Results.Is_Success (Status) and then Written > 0, "ligature font builds");
   Status := Shaping.Faces.From_Owned_Bytes (Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Is_Success (Status), "ligature face validates");
   Font := Shaping.Fonts.Create (Face);
   Expect (Letter (0) & Letter (1), Cyrillic, Set ("liga", 1), [10], "liga under the run's script record");
   Expect (Letter (2) & Letter (3), Cyrillic, Set ("liga", 1), [11], "rlig through an Extension lookup");
   Expect (Letter (4) & Letter (5), Cyrillic, Set ("clig", 1), [5, 6], "the cyrl record names no clig");
   Expect (Letter (0) & Letter (1), Cyrillic, Shaping.Features.Empty, [1, 2], "liga is off unless requested");
   Expect (Letter (2) & Letter (3), Cyrillic, Shaping.Features.Empty, [11], "rlig is on unless turned off");
   Expect (Letter (2) & Letter (3), Cyrillic, Set ("rlig", 0), [11],
           "rlig stays on under the default mandatory feature protection");
   Expect (Letter (4) & Letter (5), Greek, Set ("clig", 1), [12], "a script without a record uses DFLT");
   Expect (Letter (0) & Letter (1), Greek, Set ("liga", 1), [1, 2], "DFLT names no liga");
   Expect (Letter (0) & Letter (1) & Letter (2) & Letter (3), Cyrillic, Set ("liga", 1), [10, 11],
           "consecutive ligatures of two features");
end Shaping_Ligature_Tests;
