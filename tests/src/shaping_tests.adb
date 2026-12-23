with Ada.Directories;
with Shaping_Ligature_Tests;
with Shaping_Arabic_Tests;
with Shaping_Hangul_Tests;
with Shaping_Indic_Tests;
with Shaping_Positioning_Tests;
with Shaping_Southeast_Tests;
with Shaping_Web_Font_Tests;
with Shaping_USE_Tests;
with Ada.Text_IO;

with AUnit.Assertions;
with Interfaces;
with Zlib;
with Shaping.Generated.OpenType_Avar;
with Shaping.Generated.OpenType_CBDT;
with Shaping.Generated.OpenType_CBLC;
with Shaping.Generated.OpenType_Fvar;
with Shaping.Generated.OpenType_Gvar;
with Shaping.Generated.OpenType_Hvar;
with Shaping.Generated.OpenType_Mvar;
with Shaping.Generated.OpenType_Sbix;
with Shaping.Generated.OpenType_Vvar;
with Shaping.Generated.OpenType_COLR;
with Shaping.Generated.OpenType_CPAL;
with Shaping.Generated.OpenType_Head;
with Shaping.Generated.OpenType_SVG;
with Shaping.Buffers;
with Shaping.Compatibility;
with Shaping.Complex;
with Shaping.Containers;
with Shaping.Containers.WOFF;
with Shaping.Containers.WOFF.Reconstruction;
with Shaping.Containers.WOFF2;
with Shaping.Containers.WOFF2.Reconstruction;
with Shaping.Diagnostics;
with Shaping.Errors;
with Shaping.Faces;
with Shaping.Faces.Fingerprints;
with Shaping.Features;
with Shaping.Fonts;
with Shaping.Glyphs;
with Shaping.Internal.Byte_Views;
with Shaping.Internal.Byte_Writers;
with Shaping.Internal.Checked_Arithmetic;
with Shaping.Internal.Definition_Ada_Generator;
with Shaping.Internal.Definition_Diagnostics;
with Shaping.Internal.Definition_Formatter;
with Shaping.Internal.Definition_Generated_Verifier;
with Shaping.Internal.Definition_Lexer;
with Shaping.Internal.Definition_Migration;
with Shaping.Internal.Definition_Numbers;
with Shaping.Internal.Definition_Parser;
with Shaping.Internal.Definition_Generation;
with Shaping.Internal.Definition_Semantics;
with Shaping.Internal.Definition_Sets;
with Shaping.Internal.Definition_Table_Schemas;
with Shaping.Internal.Attachments;
with Shaping.Internal.OpenType_Checksums;
with Shaping.Internal.Glyph_Buffers;
with Shaping.Internal.Lookup_Kernel;
with Shaping.Internal.OpenType_Manifests;
with Shaping.Internal.OpenType_Schemas;
with Shaping.Internal.Operation_Budgets;
with Shaping.Internal.Release_Metadata;
with Shaping.Internal.Release_Qualification;
with Shaping.Internal.SFNT_Serialization;
with Shaping.Internal.Subset_Graphs;
with Shaping.Internal.Synthetic_SFNT;
with Shaping.Internal.Unicode_Ada_Generator;
with Shaping.Internal.Unicode_Composition_Generation;
with Shaping.Internal.Unicode_Data_Generation;
with Shaping.Internal.Unicode_Data_Importer;
with Shaping.Internal.Unicode_Manifests;
with Shaping.Internal.Unicode_Property_Generation;
with Shaping.Internal.Unicode_Property_Importer;
with Shaping.Internal.Unicode_Set_Importer;
with Shaping.Languages;
with Shaping.OpenType;
with Shaping.OpenType.Layout;
with Shaping.OpenType.Metrics;
with Shaping.OpenType.Names;
with Shaping.OpenType.Variations;
with Shaping.OpenType.Color;
with Shaping.Results;
with Shaping.Plans;
with Shaping.Shape_Results;
with Shaping.Shaping;
with Shaping.Scripts;
with Shaping.Serialization;
with Shaping.Subsetting;
with Shaping.Tags;
with Shaping.Text;
with Shaping.Tracing;
with Shaping.Unicode;

procedure Shaping_Tests is
   use AUnit.Assertions;
   use type Ada.Directories.File_Size;
   use type Interfaces.Unsigned_16;
   use type Interfaces.Unsigned_32;
   use type Shaping.Containers.Container_Format;
   use type Shaping.Containers.WOFF.Flavor_Kind;
   use type Shaping.Containers.WOFF.Flavor_Value;
   use type Shaping.Containers.WOFF.WOFF_Status;
   use type Shaping.Containers.WOFF2.Flavor_Kind;
   use type Shaping.Containers.WOFF2.Flavor_Value;
   use type Shaping.Containers.WOFF2.WOFF2_Status;
   use type Shaping.Byte;
   use type Shaping.Byte_Array;
   use type Shaping.Byte_Count;
   use type Shaping.Code_Point;
   use type Shaping.Cluster_ID;
   use type Shaping.Compatibility_Profile;
   use type Shaping.Compatibility.Difference_Kind;
   use type Shaping.Complex.Arabic_Joining_Form;
   use type Shaping.Complex.Hangul_Category;
   use type Shaping.Complex.Indic_Category;
   use type Shaping.Complex.USE_Category;
   use type Shaping.Design_Units;
   use type Shaping.Diagnostics.Diagnostic_ID;
   use type Shaping.Diagnostics.Subsystem;
   use type Shaping.Errors.Error_Code;
   use type Shaping.Errors.Severity;
   use type Shaping.Direction;
   use type Shaping.Face_Index;
   use type Shaping.Faces.Fingerprints.SHA256_Fingerprint;
   use type Shaping.Fonts.Mapping_Status;
   use type Shaping.Fonts.Named_Instance_ID;
   use type Shaping.Features.Feature_Value;
   use type Shaping.Tags.Variation_Value_Tag;
   use type Shaping.Tags.Feature_Tag;
   use type Shaping.Tags.Table_Tag;
   use type Shaping.Tags.Axis_Tag;
   use type Shaping.Glyph_ID;
   use type Shaping.Internal.Glyph_Buffers.Feature_Mask;
   use type Shaping.Internal.Subset_Graphs.Node_ID;
   use type Shaping.Internal.Subset_Graphs.Node_Kind;
   use type Shaping.Source_Index;
   use type Shaping.Shaping.Default_Ignorable_Policy;
   use type Shaping.Shaping.Dotted_Circle_Policy;
   use type Shaping.Shaping.Invalid_Text_Policy;
   use type Shaping.Shaping.Mandatory_Feature_Policy;
   use type Shaping.Languages.Language_ID;
   use type Shaping.Internal.Definition_Lexer.Source_Position;
   use type Shaping.Internal.Definition_Lexer.Token_Kind;
   use type Shaping.Internal.OpenType_Schemas.Field_Kind;
   use type Shaping.Support_Level;
   use type Shaping.Subsetting.Glyph_ID_Policy;
   use type Shaping.Internal.Release_Qualification.Qualification_Status;
   use type Shaping.Operation_Count;
   use type Shaping.OpenType.Variations.Design_Coordinate;
   use type Shaping.OpenType.Variations.Normalized_Coordinate;
   use type Shaping.OpenType.Color.Color_Extend_Mode;
   use type Shaping.OpenType.Color.Paint_Kind;
   use type Shaping.OpenType.Color.Palette_Color;
   use type Shaping.OpenType.Layout.Lookup_Kind;
   use type Shaping.OpenType.Metrics.Metric_Kind;
   use type Shaping.OpenType.Names.Name_Class;
   use type Shaping.OpenType.Names.Name_ID;
   use type Shaping.Paint_Node_Index;
   use type Shaping.Palette_Index;
   use type Shaping.Position_Value;
   use type Shaping.Scripts.Script_ID;
   use type Shaping.Scripts.Pipeline_Kind;
   use type Shaping.Subsetting.Dependency_ID;
   use type Shaping.Subsetting.Dependency_Kind;
   use type Shaping.Subsetting.Retention_Reason;
   use type Shaping.Subsetting.Table_Retention_Policy;
   use type Shaping.Subsetting.Table_Checksum_Value;
   use type Shaping.Subsetting.Unknown_Table_Policy;
   use type Shaping.Shape_Results.Fingerprint_Bytes;
   use type Shaping.Table_Length;
   use type Shaping.Table_Offset;
   use type Shaping.Table_Tag;
   use type Shaping.Tags.Tag_Value;
   use type Shaping.Text.Text_Encoding;
   use type Shaping.Tracing.Trace_Event_ID;

   type Counting_Paint_Visitor is new Shaping.OpenType.Color.Paint_Visitor with record
      Count : Natural := 0;
      First_Index : Shaping.Paint_Node_Index := 0;
      Last_Kind : Shaping.OpenType.Color.Paint_Kind := Shaping.OpenType.Color.Paint_None;
      Stop_After_First : Boolean := False;
   end record;

   overriding
   procedure Visit
     (Visitor     : in out Counting_Paint_Visitor;
      Paint_Index : Shaping.Paint_Node_Index;
      Paint       : Shaping.OpenType.Color.Paint_Node;
      Continue    : in out Boolean);
   use type Shaping.Tracing.Trace_Event_Family;
   use type Shaping.Unicode.General_Category_Kind;
   use type Shaping.Unicode.Joining_Group_Kind;
   use type Shaping.Unicode.Joining_Type_Kind;
   use type Shaping.Unicode.Script_Property;
   use type Shaping.Unicode.Vertical_Orientation_Kind;
   use type Shaping.Variation_Coordinate;
   use type Zlib.Status_Code;

   Head_Tag : constant Shaping.Tags.Table_Tag :=
     Shaping.Tags.Table_Tag (Shaping.Tags.Make ('h', 'e', 'a', 'd'));
   Cmap_Tag : constant Shaping.Tags.Table_Tag :=
     Shaping.Tags.Table_Tag (Shaping.Tags.Make ('c', 'm', 'a', 'p'));
   Payload : constant Shaping.Byte_Array :=
     [1 => 16#12#, 2 => 16#34#, 3 => 16#56#, 4 => 16#78#];
   Other_Payload : constant Shaping.Byte_Array :=
     [1 => 16#9A#, 2 => 16#BC#, 3 => 16#DE#, 4 => 16#F0#];
   Head_Payload : aliased constant Shaping.Byte_Array :=
     [1 => 16#00#, 2 => 16#01#, 3 => 16#00#, 4 => 16#00#,
      5 => 16#00#, 6 => 16#00#, 7 => 16#00#, 8 => 16#00#,
      9 => 16#00#, 10 => 16#00#, 11 => 16#00#, 12 => 16#00#];
   Cmap_Payload : aliased constant Shaping.Byte_Array :=
     [1 => 16#00#, 2 => 16#00#, 3 => 16#00#];
   Head_Table_Data : aliased Shaping.Byte_Array := [1 .. 54 => 0];
   Broken_Head_Table_Data : aliased Shaping.Byte_Array := [1 .. 54 => 0];
   Small_Head_Table_Data : aliased Shaping.Byte_Array := [1 .. 12 => 0];
   WOFF_Data : aliased Shaping.Byte_Array := [1 .. 68 => 0];
   Broken_WOFF_Data : aliased Shaping.Byte_Array := [1 .. 68 => 0];
   WOFF2_Data : aliased Shaping.Byte_Array := [1 .. 54 => 0];
   Broken_WOFF2_Data : aliased Shaping.Byte_Array := [1 .. 54 => 0];
   Serialized_Tables : constant Shaping.Internal.SFNT_Serialization.Table_Source_Array :=
     [1 =>
        (Tag => 16#6865_6164#,
         Payload => Head_Payload'Unchecked_Access),
      2 =>
        (Tag => 16#636D_6170#,
         Payload => Cmap_Payload'Unchecked_Access)];
   DSL_Source : aliased constant String :=
     "with Arabic; category Alpha => 16#0627# .. 16#064A#; -- note";
   Parser_Source : aliased constant String :=
     "with Unicode.Arabic; id Joining => unicode.arabic.joining;";
   Unicode_Manifest_Source : aliased constant String :=
     "version: 17.0.0" & Character'Val (10)
     & "digest-provider: cryptolib" & Character'Val (10)
     & "files:" & Character'Val (10)
     & "  - UnicodeData.txt" & Character'Val (10)
     & "  - Scripts.txt" & Character'Val (10)
     & "policy:" & Character'Val (10)
     & "  normal-build-downloads: false" & Character'Val (10)
     & "  upstream-files-modified-in-place: false" & Character'Val (10)
     & "  standards-update-tooling: Ada" & Character'Val (10);
   Broken_Unicode_Manifest_Source : aliased constant String :=
     "version: latest" & Character'Val (10)
     & "files:" & Character'Val (10)
     & "  - UnicodeData.txt" & Character'Val (10);
   Unicode_Data_Source : aliased constant String :=
     "0041;LATIN CAPITAL LETTER A;Lu;0;L;;;;;N;;;;0061;" & Character'Val (10)
     & "00C0;LATIN CAPITAL LETTER A WITH GRAVE;Lu;0;L;0041 0300;;;;N;;;;00E0;"
     & Character'Val (10)
     & "0301;COMBINING ACUTE ACCENT;Mn;230;NSM;;;;;N;;;;;" & Character'Val (10);
   Duplicate_Unicode_Data_Source : aliased constant String :=
     "0041;LATIN CAPITAL LETTER A;Lu;0;L;;;;;N;;;;0061;" & Character'Val (10)
     & "0041;LATIN CAPITAL LETTER A;Lu;0;L;;;;;N;;;;0061;" & Character'Val (10);
   Surrogate_Unicode_Data_Source : aliased constant String :=
     "D800;SURROGATE;Cs;0;L;;;;;N;;;;;" & Character'Val (10);
   Broken_CCC_Unicode_Data_Source : aliased constant String :=
     "0301;COMBINING ACUTE ACCENT;Mn;999;NSM;;;;;N;;;;;" & Character'Val (10);
   Unknown_Category_Unicode_Data_Source : aliased constant String :=
     "0041;LATIN CAPITAL LETTER A;XX;0;L;;;;;N;;;;0061;" & Character'Val (10);
   Tagged_Decomposition_Unicode_Data_Source : aliased constant String :=
     "00A0;NO-BREAK SPACE;Zs;0;CS;<noBreak> 0020;;;;N;;;;;" & Character'Val (10);
   Unicode_Set_Source : aliased constant String :=
     "# Composition exclusions excerpt" & Character'Val (10)
     & "0340 # COMBINING GRAVE TONE MARK" & Character'Val (10)
     & "0958..095F # DEVANAGARI LETTER QA..YYA" & Character'Val (10);
   Empty_Unicode_Set_Source : aliased constant String :=
     "# no composition exclusions" & Character'Val (10);
   Unicode_Composition_Exclusion_Source : aliased constant String :=
     "00C0 # LATIN CAPITAL LETTER A WITH GRAVE" & Character'Val (10);
   Reversed_Unicode_Set_Source : aliased constant String :=
     "095F..0958" & Character'Val (10);
   Overlap_Unicode_Set_Source : aliased constant String :=
     "0340..0345" & Character'Val (10)
     & "0344..0348" & Character'Val (10);
   Surrogate_Unicode_Set_Source : aliased constant String :=
     "D800" & Character'Val (10);
   Unicode_Property_Source : aliased constant String :=
     "# Scripts excerpt" & Character'Val (10)
     & "0041..005A ; Latin # L& [26] LATIN CAPITAL LETTER A..Z" & Character'Val (10)
     & "0300 ; Inherited # Mn COMBINING GRAVE ACCENT" & Character'Val (10);
   Reversed_Unicode_Property_Source : aliased constant String :=
     "005A..0041 ; Latin" & Character'Val (10);
   Overlap_Unicode_Property_Source : aliased constant String :=
     "0041..005A ; Latin" & Character'Val (10)
     & "0050..0060 ; Latin" & Character'Val (10);
   Surrogate_Unicode_Property_Source : aliased constant String :=
     "D800 ; Surrogate" & Character'Val (10);
   Unknown_Script_Property_Source : aliased constant String :=
     "0041 ; Not_A_Script" & Character'Val (10);
   OpenType_Manifest_Source : aliased constant String :=
     "version: 1.9.1" & Character'Val (10)
     & "digest-provider: cryptolib" & Character'Val (10)
     & "registries:" & Character'Val (10)
     & "  - OpenType table tags" & Character'Val (10)
     & "  - OpenType feature tags" & Character'Val (10)
     & "initial-schema-tables:" & Character'Val (10)
     & "  - head" & Character'Val (10)
     & "policy:" & Character'Val (10)
     & "  normal-build-downloads: false" & Character'Val (10)
     & "  upstream-files-modified-in-place: false" & Character'Val (10)
     & "  standards-update-tooling: Ada" & Character'Val (10);
   Broken_OpenType_Manifest_Source : aliased constant String :=
     "version: current" & Character'Val (10)
     & "initial-schema-tables:" & Character'Val (10)
     & "  - head" & Character'Val (10);
   Category_Source : aliased constant String := "category Alpha => 16#0627# .. 16#064A#;";
   Reversed_Category_Source : aliased constant String := "category Alpha => 3 .. 1;";
   Range_Source : aliased constant String := "range A => 1 .. 3;";
   Reversed_Range_Source : aliased constant String := "range A => 3 .. 1;";
   Table_Source : aliased constant String :=
     "-- UnitTable" & Character'Val (10)
     & "table Head tag 16#6865_6164# is "
     & "field Major : uint16 at 0 id opentype.head.major; "
     & "field Revision : uint32 at 4 id opentype.head.revision; "
     & "end table;";
   Overlap_Table_Source : aliased constant String :=
     "-- UnitTable" & Character'Val (10)
     & "table Head tag 16#6865_6164# is "
     & "field Major : uint16 at 0 id opentype.head.major; "
     & "field Minor : uint16 at 1 id opentype.head.minor; "
     & "end table;";
   Unknown_Field_Table_Source : aliased constant String :=
     "-- UnitTable" & Character'Val (10)
     & "table Head tag 16#6865_6164# is "
     & "field Major : blob at 0 id opentype.head.major; "
     & "end table;";
   Formatter_Source : aliased constant String :=
     "WITH Unicode.Arabic; id Joining=>unicode.arabic.joining;"
     & " category Alpha=>16#0627#..16#064A#; range A=>1..3;";
   Comment_Formatter_Source : aliased constant String := "with Arabic; -- note";
   Expected_Formatted : constant String :=
     "with Unicode.Arabic;" & Character'Val (10)
     & "id Joining => unicode.arabic.joining;" & Character'Val (10)
     & "category Alpha => 16#0627# .. 16#064A#;" & Character'Val (10)
     & "range A => 1 .. 3;" & Character'Val (10);
   Expected_Comment_Formatted : constant String :=
     "with Arabic;" & Character'Val (10)
     & "-- note" & Character'Val (10);
   Expected_Generated : constant String :=
     "--  Generated by shaping definition generator." & Character'Val (10)
     & "--  Shaping-DSL schema: 1." & Character'Val (10)
     & "with Interfaces;" & Character'Val (10)
     & "package Shaping.Generated.UnitA is" & Character'Val (10)
     & "   type Bound is record" & Character'Val (10)
     & "      First_Value : Interfaces.Unsigned_32;" & Character'Val (10)
     & "      Last_Value : Interfaces.Unsigned_32;" & Character'Val (10)
     & "   end record;" & Character'Val (10)
     & "   type Bound_Array is array (Natural range <>) of Bound;" & Character'Val (10)
     & "   type Text_Span is record" & Character'Val (10)
     & "      First : Natural;" & Character'Val (10)
     & "      Last : Natural;" & Character'Val (10)
     & "   end record;" & Character'Val (10)
     & "   type Text_Span_Array is array (Natural range <>) of Text_Span;"
     & Character'Val (10)
     & "   Stable_ID_Count : constant Natural := 0;" & Character'Val (10)
     & "   Category_Count : constant Natural := 0;" & Character'Val (10)
     & "   Range_Count : constant Natural := 0;" & Character'Val (10)
     & "   Table_Count : constant Natural := 0;" & Character'Val (10)
     & "   Category_Bounds : constant Bound_Array := "
     & "(1 .. 0 => (First_Value => 0, Last_Value => 0));" & Character'Val (10)
     & "   Range_Bounds : constant Bound_Array := "
     & "(1 .. 0 => (First_Value => 0, Last_Value => 0));" & Character'Val (10)
     & "   Category_Target_Text : constant String := """";" & Character'Val (10)
     & "   Category_Targets : constant Text_Span_Array := "
     & "(1 .. 0 => (First => 0, Last => 0));" & Character'Val (10)
     & "   Range_Target_Text : constant String := """";" & Character'Val (10)
     & "   Range_Targets : constant Text_Span_Array := "
     & "(1 .. 0 => (First => 0, Last => 0));" & Character'Val (10)
     & "   Stable_ID_Text : constant String := """";" & Character'Val (10)
     & "   Stable_ID_Targets : constant Text_Span_Array := "
     & "(1 .. 0 => (First => 0, Last => 0));" & Character'Val (10)
     & "   Stable_ID_Values : constant Text_Span_Array := "
     & "(1 .. 0 => (First => 0, Last => 0));" & Character'Val (10)
     & "end Shaping.Generated.UnitA;" & Character'Val (10);
   Mismatched_Generated : constant String :=
     "--  Generated by shaping definition generator." & Character'Val (10)
     & "--  Shaping-DSL schema: 1." & Character'Val (10)
     & "with Interfaces;" & Character'Val (10)
     & "package Shaping.Generated.UnitA is" & Character'Val (10)
     & "   type Bound is record" & Character'Val (10)
     & "      First_Value : Interfaces.Unsigned_32;" & Character'Val (10)
     & "      Last_Value : Interfaces.Unsigned_32;" & Character'Val (10)
     & "   end record;" & Character'Val (10)
     & "   type Bound_Array is array (Natural range <>) of Bound;" & Character'Val (10)
     & "   type Text_Span is record" & Character'Val (10)
     & "      First : Natural;" & Character'Val (10)
     & "      Last : Natural;" & Character'Val (10)
     & "   end record;" & Character'Val (10)
     & "   type Text_Span_Array is array (Natural range <>) of Text_Span;"
     & Character'Val (10)
     & "   Stable_ID_Count : constant Natural := 0;" & Character'Val (10)
     & "   Category_Count : constant Natural := 0;" & Character'Val (10)
     & "   Range_Count : constant Natural := 0;" & Character'Val (10)
     & "   Table_Count : constant Natural := 0;" & Character'Val (10)
     & "   Category_Bounds : constant Bound_Array := "
     & "(1 .. 0 => (First_Value => 0, Last_Value => 0));" & Character'Val (10)
     & "   Range_Bounds : constant Bound_Array := "
     & "(1 .. 0 => (First_Value => 0, Last_Value => 0));" & Character'Val (10)
     & "   Category_Target_Text : constant String := """";" & Character'Val (10)
     & "   Category_Targets : constant Text_Span_Array := "
     & "(1 .. 0 => (First => 0, Last => 0));" & Character'Val (10)
     & "   Range_Target_Text : constant String := """";" & Character'Val (10)
     & "   Range_Targets : constant Text_Span_Array := "
     & "(1 .. 0 => (First => 0, Last => 0));" & Character'Val (10)
     & "   Stable_ID_Text : constant String := """";" & Character'Val (10)
     & "   Stable_ID_Targets : constant Text_Span_Array := "
     & "(1 .. 0 => (First => 0, Last => 0));" & Character'Val (10)
     & "   Stable_ID_Values : constant Text_Span_Array := "
     & "(1 .. 0 => (First => 0, Last => 0));" & Character'Val (10)
     & "end Shaping.Generated.UnitB;" & Character'Val (10);
   Broken_Parser_Source : aliased constant String :=
     "with type;";
   Empty_Definition_Source : aliased constant String := "";
   Semantic_Graph_Source : aliased constant String :=
     "-- UnitB" & Character'Val (10) & "with UnitA;";
   Semantic_Cycle_Source : aliased constant String :=
     "-- UnitA" & Character'Val (10) & "with UnitA;";
   Set_Unit_A_Source : aliased constant String := "-- UnitA";
   Set_Unit_B_Source : aliased constant String :=
     "-- UnitB" & Character'Val (10) & "with UnitA;";
   Set_Unknown_Source : aliased constant String :=
     "-- UnitC" & Character'Val (10) & "with UnitZ;";
   Set_Cycle_A_Source : aliased constant String :=
     "-- UnitA" & Character'Val (10) & "with UnitB;";
   Set_Cycle_B_Source : aliased constant String :=
     "-- UnitB" & Character'Val (10) & "with UnitA;";
   Set_ID_A_Source : aliased constant String :=
     "-- UnitA" & Character'Val (10) & "id One => duplicate.id;";
   Set_ID_B_Source : aliased constant String :=
     "-- UnitB" & Character'Val (10) & "id Two => duplicate.id;";
   Set_Category_A_Source : aliased constant String :=
     "-- UnitA" & Character'Val (10) & "category Repeated => 1 .. 2;";
   Set_Category_B_Source : aliased constant String :=
     "-- UnitB" & Character'Val (10) & "category Repeated => 3 .. 4;";
   Set_Range_A_Source : aliased constant String :=
     "-- UnitA" & Character'Val (10) & "range Repeated => 1 .. 2;";
   Set_Range_B_Source : aliased constant String :=
     "-- UnitB" & Character'Val (10) & "range Repeated => 3 .. 4;";
   Duplicate_ID_Source : aliased constant String :=
     "id One => duplicate.id; id Two => duplicate.id;";
   Duplicate_ID_Target_Source : aliased constant String :=
     "id One => unit.one; id One => unit.two;";
   Generation_Counts_Source : aliased constant String :=
     "-- UnitC" & Character'Val (10)
     & "id One => unit.one; category Alpha => 1 .. 2; range Window => 3 .. 4;";
   Expected_Generated_Counts : constant String :=
     "--  Generated by shaping definition generator." & Character'Val (10)
     & "--  Shaping-DSL schema: 1." & Character'Val (10)
     & "with Interfaces;" & Character'Val (10)
     & "package Shaping.Generated.UnitC is" & Character'Val (10)
     & "   type Bound is record" & Character'Val (10)
     & "      First_Value : Interfaces.Unsigned_32;" & Character'Val (10)
     & "      Last_Value : Interfaces.Unsigned_32;" & Character'Val (10)
     & "   end record;" & Character'Val (10)
     & "   type Bound_Array is array (Natural range <>) of Bound;" & Character'Val (10)
     & "   type Text_Span is record" & Character'Val (10)
     & "      First : Natural;" & Character'Val (10)
     & "      Last : Natural;" & Character'Val (10)
     & "   end record;" & Character'Val (10)
     & "   type Text_Span_Array is array (Natural range <>) of Text_Span;"
     & Character'Val (10)
     & "   Stable_ID_Count : constant Natural := 1;" & Character'Val (10)
     & "   Category_Count : constant Natural := 1;" & Character'Val (10)
     & "   Range_Count : constant Natural := 1;" & Character'Val (10)
     & "   Table_Count : constant Natural := 0;" & Character'Val (10)
     & "   Category_Bounds : constant Bound_Array := "
     & "[1 => (First_Value => 1, Last_Value => 2)];" & Character'Val (10)
     & "   Range_Bounds : constant Bound_Array := "
     & "[1 => (First_Value => 3, Last_Value => 4)];" & Character'Val (10)
     & "   Category_Target_Text : constant String := ""Alpha"";" & Character'Val (10)
     & "   Category_Targets : constant Text_Span_Array := "
     & "[1 => (First => 1, Last => 5)];" & Character'Val (10)
     & "   Range_Target_Text : constant String := ""Window"";" & Character'Val (10)
     & "   Range_Targets : constant Text_Span_Array := "
     & "[1 => (First => 1, Last => 6)];" & Character'Val (10)
     & "   Stable_ID_Text : constant String := ""Oneunit.one"";" & Character'Val (10)
     & "   Stable_ID_Targets : constant Text_Span_Array := "
     & "[1 => (First => 1, Last => 3)];" & Character'Val (10)
     & "   Stable_ID_Values : constant Text_Span_Array := "
     & "[1 => (First => 4, Last => 11)];" & Character'Val (10)
     & "end Shaping.Generated.UnitC;" & Character'Val (10);
   Expected_Unicode_Generated : constant String :=
     "--  Generated by shaping Unicode data generator." & Character'Val (10)
     & "--  Shaping-DSL schema: 1." & Character'Val (10)
     & "--  Unicode source version: 17.0.0." & Character'Val (10)
     & "--  Input manifest digest: pending cryptolib release-tool validation." & Character'Val (10)
     & "--  Reproduction command: tools/bin/shaping_tool release-check." & Character'Val (10)
     & Character'Val (10)
     & "with Interfaces;" & Character'Val (10)
     & "with Shaping;" & Character'Val (10)
     & "with Shaping.Unicode;" & Character'Val (10)
     & Character'Val (10)
     & "package body Shaping.Generated.Test_Unicode is" & Character'Val (10)
     & Character'Val (10)
     & "   function Script_Of" & Character'Val (10)
     & "     (Value : Shaping.Code_Point) return Shaping.Unicode.Script_Property" & Character'Val (10)
     & "   is" & Character'Val (10)
     & "      use type Interfaces.Unsigned_32;" & Character'Val (10)
     & "      Scalar : constant Interfaces.Unsigned_32 :=" & Character'Val (10)
     & "        Interfaces.Unsigned_32 (Value);" & Character'Val (10)
     & "   begin" & Character'Val (10)
     & "      if Scalar in 16#000041# .. 16#00005A# then" & Character'Val (10)
     & "         return Shaping.Unicode.Latin;" & Character'Val (10)
     & "      elsif Scalar in 16#000300# .. 16#000300# then" & Character'Val (10)
     & "         return Shaping.Unicode.Inherited;" & Character'Val (10)
     & "      else" & Character'Val (10)
     & "         return Shaping.Unicode.Unknown_Script_Property;" & Character'Val (10)
     & "      end if;" & Character'Val (10)
     & "   end Script_Of;" & Character'Val (10)
     & Character'Val (10)
     & "end Shaping.Generated.Test_Unicode;" & Character'Val (10);
   Expected_Unicode_Record_Generated : constant String :=
     "--  Generated by shaping Unicode data generator." & Character'Val (10)
     & "--  Shaping-DSL schema: 1." & Character'Val (10)
     & "--  Unicode source version: 17.0.0." & Character'Val (10)
     & "--  Input manifest digest: pending cryptolib release-tool validation." & Character'Val (10)
     & "--  Reproduction command: tools/bin/shaping_tool release-check." & Character'Val (10)
     & Character'Val (10)
     & "with Interfaces;" & Character'Val (10)
     & "with Shaping;" & Character'Val (10)
     & "with Shaping.Unicode;" & Character'Val (10)
     & Character'Val (10)
     & "package body Shaping.Generated.Test_Unicode_Data is" & Character'Val (10)
     & Character'Val (10)
     & "   function Category_Of" & Character'Val (10)
     & "     (Value : Shaping.Code_Point) return Shaping.Unicode.General_Category_Kind"
     & Character'Val (10)
     & "   is" & Character'Val (10)
     & "      use type Interfaces.Unsigned_32;" & Character'Val (10)
     & "      Scalar : constant Interfaces.Unsigned_32 :=" & Character'Val (10)
     & "        Interfaces.Unsigned_32 (Value);" & Character'Val (10)
     & "   begin" & Character'Val (10)
     & "      if Scalar = 16#000041# then" & Character'Val (10)
     & "         return Shaping.Unicode.Uppercase_Letter;" & Character'Val (10)
     & "      elsif Scalar = 16#0000C0# then" & Character'Val (10)
     & "         return Shaping.Unicode.Uppercase_Letter;" & Character'Val (10)
     & "      elsif Scalar = 16#000301# then" & Character'Val (10)
     & "         return Shaping.Unicode.Nonspacing_Mark;" & Character'Val (10)
     & "      else" & Character'Val (10)
     & "         return Shaping.Unicode.Other_Category;" & Character'Val (10)
     & "      end if;" & Character'Val (10)
     & "   end Category_Of;" & Character'Val (10)
     & Character'Val (10)
     & "   function Canonical_Combining_Class" & Character'Val (10)
     & "     (Value : Shaping.Code_Point) return Natural" & Character'Val (10)
     & "   is" & Character'Val (10)
     & "      use type Interfaces.Unsigned_32;" & Character'Val (10)
     & "      Scalar : constant Interfaces.Unsigned_32 :=" & Character'Val (10)
     & "        Interfaces.Unsigned_32 (Value);" & Character'Val (10)
     & "   begin" & Character'Val (10)
     & "      if Scalar = 16#000041# then" & Character'Val (10)
     & "         return 0;" & Character'Val (10)
     & "      elsif Scalar = 16#0000C0# then" & Character'Val (10)
     & "         return 0;" & Character'Val (10)
     & "      elsif Scalar = 16#000301# then" & Character'Val (10)
     & "         return 230;" & Character'Val (10)
     & "      else" & Character'Val (10)
     & "         return 0;" & Character'Val (10)
     & "      end if;" & Character'Val (10)
     & "   end Canonical_Combining_Class;" & Character'Val (10)
     & Character'Val (10)
     & "end Shaping.Generated.Test_Unicode_Data;" & Character'Val (10);
   Expected_Unicode_Decomposition_Generated : constant String :=
     "--  Generated by shaping Unicode data generator." & Character'Val (10)
     & "--  Shaping-DSL schema: 1." & Character'Val (10)
     & "--  Unicode source version: 17.0.0." & Character'Val (10)
     & "--  Input manifest digest: pending cryptolib release-tool validation." & Character'Val (10)
     & "--  Reproduction command: tools/bin/shaping_tool release-check." & Character'Val (10)
     & Character'Val (10)
     & "with Shaping;" & Character'Val (10)
     & Character'Val (10)
     & "package body Shaping.Generated.Test_Decomposition is" & Character'Val (10)
     & Character'Val (10)
     & "   function Decomposition_Length" & Character'Val (10)
     & "     (Value : Shaping.Code_Point) return Natural" & Character'Val (10)
     & "   is" & Character'Val (10)
     & "   begin" & Character'Val (10)
     & "      if Value = 16#0000C0# then" & Character'Val (10)
     & "         return 2;" & Character'Val (10)
     & "      end if;" & Character'Val (10)
     & "      return 0;" & Character'Val (10)
     & "   end Decomposition_Length;" & Character'Val (10)
     & Character'Val (10)
     & "   function Decomposition_Code" & Character'Val (10)
     & "     (Value : Shaping.Code_Point; Index : Positive) return Shaping.Code_Point"
     & Character'Val (10)
     & "   is" & Character'Val (10)
     & "   begin" & Character'Val (10)
     & "      if Value = 16#0000C0# then" & Character'Val (10)
     & "         if Index = 1 then" & Character'Val (10)
     & "            return 16#000041#;" & Character'Val (10)
     & "         elsif Index = 2 then" & Character'Val (10)
     & "            return 16#000300#;" & Character'Val (10)
     & "         end if;" & Character'Val (10)
     & "      end if;" & Character'Val (10)
     & "      return 0;" & Character'Val (10)
     & "   end Decomposition_Code;" & Character'Val (10)
     & Character'Val (10)
     & "end Shaping.Generated.Test_Decomposition;" & Character'Val (10);
   Expected_Unicode_Composition_Generated : constant String :=
     "--  Generated by shaping Unicode data generator." & Character'Val (10)
     & "--  Shaping-DSL schema: 1." & Character'Val (10)
     & "--  Unicode source version: 17.0.0." & Character'Val (10)
     & "--  Input manifest digest: pending cryptolib release-tool validation." & Character'Val (10)
     & "--  Reproduction command: tools/bin/shaping_tool release-check." & Character'Val (10)
     & Character'Val (10)
     & "with Shaping;" & Character'Val (10)
     & Character'Val (10)
     & "package body Shaping.Generated.Test_Composition is" & Character'Val (10)
     & Character'Val (10)
     & "   function Compose" & Character'Val (10)
     & "     (First : Shaping.Code_Point;" & Character'Val (10)
     & "      Second : Shaping.Code_Point;" & Character'Val (10)
     & "      Composed : out Shaping.Code_Point) return Boolean" & Character'Val (10)
     & "   is" & Character'Val (10)
     & "   begin" & Character'Val (10)
     & "      Composed := 0;" & Character'Val (10)
     & "      if First = 16#000041# and then Second = 16#000300# then" & Character'Val (10)
     & "         Composed := 16#0000C0#;" & Character'Val (10)
     & "         return True;" & Character'Val (10)
     & "      end if;" & Character'Val (10)
     & "      return False;" & Character'Val (10)
     & "   end Compose;" & Character'Val (10)
     & Character'Val (10)
     & "end Shaping.Generated.Test_Composition;" & Character'Val (10);

   Font_Data : aliased Shaping.Byte_Array := [1 .. 32 => 0];
   Owned_Copy_Data : aliased Shaping.Byte_Array := [1 .. 32 => 0];
   Borrowed_Data : aliased Shaping.Byte_Array := [1 .. 32 => 0];
   View_Owned_Data : aliased Shaping.Byte_Array := [1 .. 32 => 0];
   Serialized_Data : aliased Shaping.Byte_Array := [1 .. 64 => 0];
   Head_Font_Data : aliased Shaping.Byte_Array := [1 .. 88 => 0];
   Small_Serialized_Data : aliased Shaping.Byte_Array := [1 .. 20 => 0];
   Two_Table_Data : aliased Shaping.Byte_Array := [1 .. 52 => 0];
   Dependency_Table_Data : aliased Shaping.Byte_Array := [1 .. 52 => 0];
   Duplicate_Table_Data : aliased Shaping.Byte_Array := [1 .. 52 => 0];
   Overlap_Table_Data : aliased Shaping.Byte_Array := [1 .. 52 => 0];
   Subset_Output : aliased Shaping.Byte_Array := [1 .. 64 => 0];
   WOFF_Subset_Output : aliased Shaping.Byte_Array := [1 .. 68 => 0];
   WOFF2_Subset_Output : aliased Shaping.Byte_Array := [1 .. 54 => 0];
   Explicit_Tag_Font_Data : aliased Shaping.Byte_Array := [1 .. 32 => 0];
   Explicit_Tag_WOFF2_Output : aliased Shaping.Byte_Array := [1 .. 58 => 0];
   Oversized_WOFF_Subset_Output : aliased Shaping.Byte_Array := [1 .. 128 => 0];
   Small_Subset_Output : aliased Shaping.Byte_Array := [1 .. 20 => 0];
   Second_Font_Data : aliased Shaping.Byte_Array := [1 .. 32 => 0];
   Collection_Data : aliased Shaping.Byte_Array := [1 .. 84 => 0];
   Duplicate_Collection_Data : aliased Shaping.Byte_Array := [1 .. 84 => 0];
   Broken_Font_Data : aliased Shaping.Byte_Array := [1 .. 32 => 0];
   Formatted_Output : String (1 .. 140) := [others => 'X'];
   Second_Formatted_Output : String (1 .. 512) := [others => 'X'];
   Seed_Formatted_Output : String (1 .. 512) := [others => 'X'];
   Small_Formatted_Output : String (1 .. 10) := [others => 'X'];
   Generated_Output : String (1 .. 3_000) := [others => 'Y'];
   Mismatched_Count_Output : String (1 .. Expected_Generated_Counts'Length) :=
     [others => 'Y'];
   Small_Generated_Output : String (1 .. 20) := [others => 'Y'];
   Data : aliased constant Shaping.Byte_Array :=
     [1 => 16#00#, 2 => 16#01#, 3 => 16#02#, 4 => 16#03#];
   View : constant Shaping.Internal.Byte_Views.Byte_View :=
     Shaping.Internal.Byte_Views.Borrow (Data'Unchecked_Access);
   Status : Shaping.Results.Status;
   Byte_Value : Shaping.Byte;
   U16_Value : Natural;
   U32_Value : Interfaces.Unsigned_32;
   Public_WOFF_Status : Shaping.Containers.WOFF.WOFF_Status;
   Public_WOFF2_Status : Shaping.Containers.WOFF2.WOFF2_Status;
   Public_Table_Count : Natural;
   Public_WOFF_Header : Shaping.Containers.WOFF.Header_Info;
   Public_WOFF2_Header : Shaping.Containers.WOFF2.Header_Info;
   Public_WOFF_Table : Shaping.Containers.WOFF.Table_Info;
   Public_WOFF2_Table : Shaping.Containers.WOFF2.Table_Info;
   Public_WOFF_Block : Shaping.Containers.WOFF.Block_Info;
   Public_WOFF2_Block : Shaping.Containers.WOFF2.Block_Info;
   DSL_Number : Interfaces.Unsigned_32;
   Sum : Interfaces.Unsigned_32;
   Product : Interfaces.Unsigned_32;
   Tag : Shaping.Tags.Tag_Value;
   Tag_Parse_Succeeded : Boolean;
   Hangul_First : Shaping.Code_Point;
   Hangul_Second : Shaping.Code_Point;
   Hangul_Third : Shaping.Code_Point;
   Hangul_Length : Natural;
   Hangul_Composed : Shaping.Code_Point;
   Unicode_Composed : Shaping.Code_Point;
   Unicode_Found : Boolean;
   Decomposed : Shaping.Code_Point_Array (1 .. 3) := [others => 16#FFFF#];
   Run_Decomposed : Shaping.Code_Point_Array (1 .. 5) := [others => 16#FFFF#];
   Run_Composed : Shaping.Code_Point_Array (1 .. 5) := [others => 16#FFFF#];
   Small_Decomposed : Shaping.Code_Point_Array (1 .. 1) := [others => 16#FFFF#];
   Decomposed_Written : Natural;
   Decomposed_Required : Natural;
   Face : Shaping.Faces.Face;
   View_Face : Shaping.Faces.Face;
   Font : Shaping.Fonts.Font;
   Scaled_Font : Shaping.Fonts.Font;
   Varied_Font : Shaping.Fonts.Font;
   Instance_Font : Shaping.Fonts.Font;
   Variations : Shaping.Fonts.Variation_Set;
   Updated_Variations : Shaping.Fonts.Variation_Set;
   Glyph : Shaping.Glyph_ID;
   Table_Info : Shaping.Faces.Table_Info;
   Table_View : Shaping.Faces.Table_View;
   Table_Cursor : Shaping.Faces.Table_Iterator;
   Diagnostic : Shaping.Diagnostics.Diagnostic;
   Head_Table : Shaping.Generated.OpenType_Head.Head_Table;
   Head_Schema : Shaping.Internal.OpenType_Schemas.Compiled_Table_Schema;
   Head_Field : Shaping.Internal.OpenType_Schemas.Field_Definition;
   OpenType_Manifest : Shaping.Internal.OpenType_Manifests.Manifest_Info;
   Unicode_Data : Shaping.Internal.Unicode_Data_Importer.Unicode_Data_File;
   Unicode_Compositions : Shaping.Internal.Unicode_Composition_Generation.Composition_Model;
   Unicode_Data_Model : Shaping.Internal.Unicode_Data_Generation.Unicode_Record_Model;
   Unicode_Manifest : Shaping.Internal.Unicode_Manifests.Manifest_Info;
   Unicode_Script_Model : Shaping.Internal.Unicode_Property_Generation.Script_Range_Model;
   Unicode_Property_File : Shaping.Internal.Unicode_Property_Importer.Property_Range_File;
   Unicode_Set : Shaping.Internal.Unicode_Set_Importer.Code_Point_Set_File;
   Migration_Report : Shaping.Internal.Definition_Migration.Migration_Report;
   Lexer : Shaping.Internal.Definition_Lexer.Lexer_State :=
     Shaping.Internal.Definition_Lexer.Create (DSL_Source'Unchecked_Access);
   Token : Shaping.Internal.Definition_Lexer.Token;
   Parsed : Shaping.Internal.Definition_Parser.Parsed_Unit;
   Empty_Parsed : Shaping.Internal.Definition_Parser.Parsed_Unit;
   Semantic : Shaping.Internal.Definition_Semantics.Semantic_Unit;
   Category_Semantic : Shaping.Internal.Definition_Semantics.Semantic_Unit;
   Range_Semantic : Shaping.Internal.Definition_Semantics.Semantic_Unit;
   Unit_A : Shaping.Internal.Definition_Semantics.Semantic_Unit;
   Unit_B : Shaping.Internal.Definition_Semantics.Semantic_Unit;
   Unit_C : Shaping.Internal.Definition_Semantics.Semantic_Unit;
   Semantic_Units : Shaping.Internal.Definition_Semantics.Semantic_Unit_Array (1 .. 2);
   Definition_Set : Shaping.Internal.Definition_Sets.Definition_Set;
   Generation : Shaping.Internal.Definition_Generation.Generation_Model;
   Dependency_Span : Shaping.Internal.Definition_Parser.Source_Span;
   Stable_Target_Span : Shaping.Internal.Definition_Parser.Source_Span;
   Stable_Value_Span : Shaping.Internal.Definition_Parser.Source_Span;
   Fingerprint : Shaping.Faces.Fingerprints.SHA256_Fingerprint;
   Second_Fingerprint : Shaping.Faces.Fingerprints.SHA256_Fingerprint;
   Written : Shaping.Byte_Count;
   Text_Written : Natural;
   Generated_Written : Natural;
   Count : Natural;
   Units : Natural;
   New_Glyph : Shaping.Glyph_ID;
   Old_Glyph : Shaping.Glyph_ID;
   Subset_Graph : Shaping.Internal.Subset_Graphs.Subset_Graph;
   Subset_Graph_Node : Shaping.Internal.Subset_Graphs.Graph_Node;
   Subset_Graph_Added : Boolean;
   Subset_Graph_Rounds : Natural;

   type Test_Output_Sink is new Shaping.Subsetting.Output_Sink with record
      Stored : Shaping.Byte_Array (1 .. 64) := [others => 0];
      Written : Natural := 0;
      Fail : Boolean := False;
   end record;

   function Contains
     (Text    : String;
      Pattern : String) return Boolean;

   procedure Build_Compressed_WOFF_Single_Table
     (Output    : not null Shaping.Internal.Byte_Writers.Writable_Byte_Array_Access;
      Table_Tag : Interfaces.Unsigned_32;
      Payload   : Shaping.Byte_Array;
      Written   : out Shaping.Byte_Count;
      Status    : out Shaping.Results.Status);

   procedure Build_Compressed_WOFF_Three_Tables
     (Output         : not null Shaping.Internal.Byte_Writers.Writable_Byte_Array_Access;
      First_Tag      : Interfaces.Unsigned_32;
      First_Payload  : Shaping.Byte_Array;
      Second_Tag     : Interfaces.Unsigned_32;
      Second_Payload : Shaping.Byte_Array;
      Third_Tag      : Interfaces.Unsigned_32;
      Third_Payload  : Shaping.Byte_Array;
      Written        : out Shaping.Byte_Count;
      Status         : out Shaping.Results.Status);

   overriding
   function Write
     (Sink : in out Test_Output_Sink;
      Data : Shaping.Byte_Array) return Shaping.Results.Status;

   overriding
   procedure Visit
     (Visitor     : in out Counting_Paint_Visitor;
      Paint_Index : Shaping.Paint_Node_Index;
      Paint       : Shaping.OpenType.Color.Paint_Node;
      Continue    : in out Boolean)
   is
   begin
      if Visitor.Count = 0 then
         Visitor.First_Index := Paint_Index;
      end if;

      Visitor.Count := Visitor.Count + 1;
      Visitor.Last_Kind := Paint.Kind;
      Continue := not Visitor.Stop_After_First;
   end Visit;

   function Contains
     (Text    : String;
      Pattern : String) return Boolean
   is
   begin
      if Pattern'Length = 0 then
         return True;
      end if;

      if Text'Length < Pattern'Length then
         return False;
      end if;

      for Index in Text'First .. Text'Last - Pattern'Length + 1 loop
         if Text (Index .. Index + Pattern'Length - 1) = Pattern then
            return True;
         end if;
      end loop;

      return False;
   end Contains;

   procedure Build_Compressed_WOFF_Single_Table
     (Output    : not null Shaping.Internal.Byte_Writers.Writable_Byte_Array_Access;
      Table_Tag : Interfaces.Unsigned_32;
      Payload   : Shaping.Byte_Array;
      Written   : out Shaping.Byte_Count;
      Status    : out Shaping.Results.Status)
   is
      Source : constant Zlib.Byte_Array (0 .. Payload'Length - 1) :=
        [for Index in 0 .. Payload'Length - 1 => Zlib.Byte (Payload (Payload'First + Index))];
      Compression_Status : Zlib.Status_Code;
      Compressed : constant Zlib.Byte_Array := Zlib.Deflate (Source, Zlib.Auto, Compression_Status);
      Padded_Length : constant Shaping.Byte_Count :=
        Shaping.Byte_Count (((Compressed'Length + 3) / 4) * 4);
      Writer : Shaping.Internal.Byte_Writers.Byte_Writer;
      Minimal_WOFF_Length : constant Shaping.Byte_Count := 64 + Padded_Length;
      WOFF_Length : constant Shaping.Byte_Count := Shaping.Byte_Count (Output.all'Length);
      SFNT_Length : constant Shaping.Byte_Count :=
        12 + 16 + Shaping.Byte_Count (((Payload'Length + 3) / 4) * 4);
   begin
      Written := 0;
      if Compression_Status /= Zlib.Ok then
         Status := Shaping.Results.Failure (Shaping.Errors.Malformed_Font);
         return;
      elsif Minimal_WOFF_Length > WOFF_Length then
         Status := Shaping.Results.Failure (Shaping.Errors.Capacity_Exceeded);
         return;
      end if;

      Writer := Shaping.Internal.Byte_Writers.Create (Output);
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#774F_4646#);
      if Shaping.Results.Is_Success (Status) then
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0001_0000#);
      end if;
      if Shaping.Results.Is_Success (Status) then
         Status :=
           Shaping.Internal.Byte_Writers.Write_U32_BE
             (Writer, Interfaces.Unsigned_32 (WOFF_Length));
      end if;
      if Shaping.Results.Is_Success (Status) then
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
      end if;
      if Shaping.Results.Is_Success (Status) then
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      end if;
      if Shaping.Results.Is_Success (Status) then
         Status :=
           Shaping.Internal.Byte_Writers.Write_U32_BE
             (Writer, Interfaces.Unsigned_32 (SFNT_Length));
      end if;
      if Shaping.Results.Is_Success (Status) then
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
      end if;
      if Shaping.Results.Is_Success (Status) then
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      end if;
      for Ignored in 1 .. 5 loop
         if Shaping.Results.Is_Success (Status) then
            Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         end if;
      end loop;
      if Shaping.Results.Is_Success (Status) then
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, Table_Tag);
      end if;
      if Shaping.Results.Is_Success (Status) then
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 64);
      end if;
      if Shaping.Results.Is_Success (Status) then
         Status :=
           Shaping.Internal.Byte_Writers.Write_U32_BE
             (Writer, Interfaces.Unsigned_32 (Compressed'Length));
      end if;
      if Shaping.Results.Is_Success (Status) then
         Status :=
           Shaping.Internal.Byte_Writers.Write_U32_BE
             (Writer, Interfaces.Unsigned_32 (Payload'Length));
      end if;
      if Shaping.Results.Is_Success (Status) then
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      end if;
      for Index in Compressed'Range loop
         if Shaping.Results.Is_Success (Status) then
            Status :=
              Shaping.Internal.Byte_Writers.Write_Byte
                (Writer, Shaping.Byte (Compressed (Index)));
         end if;
      end loop;
      if Shaping.Results.Is_Success (Status) then
         Status := Shaping.Internal.Byte_Writers.Pad_To (Writer, 4);
      end if;
      while Shaping.Results.Is_Success (Status)
        and then Shaping.Internal.Byte_Writers.Length (Writer) < WOFF_Length
      loop
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
      end loop;
      if Shaping.Results.Is_Success (Status) then
         Written := Shaping.Internal.Byte_Writers.Length (Writer);
      end if;
   end Build_Compressed_WOFF_Single_Table;

   procedure Build_Compressed_WOFF_Three_Tables
     (Output         : not null Shaping.Internal.Byte_Writers.Writable_Byte_Array_Access;
      First_Tag      : Interfaces.Unsigned_32;
      First_Payload  : Shaping.Byte_Array;
      Second_Tag     : Interfaces.Unsigned_32;
      Second_Payload : Shaping.Byte_Array;
      Third_Tag      : Interfaces.Unsigned_32;
      Third_Payload  : Shaping.Byte_Array;
      Written        : out Shaping.Byte_Count;
      Status         : out Shaping.Results.Status)
   is
      First_Source : constant Zlib.Byte_Array (0 .. First_Payload'Length - 1) :=
        [for Index in 0 .. First_Payload'Length - 1 =>
           Zlib.Byte (First_Payload (First_Payload'First + Index))];
      Second_Source : constant Zlib.Byte_Array (0 .. Second_Payload'Length - 1) :=
        [for Index in 0 .. Second_Payload'Length - 1 =>
           Zlib.Byte (Second_Payload (Second_Payload'First + Index))];
      Third_Source : constant Zlib.Byte_Array (0 .. Third_Payload'Length - 1) :=
        [for Index in 0 .. Third_Payload'Length - 1 =>
           Zlib.Byte (Third_Payload (Third_Payload'First + Index))];
      First_Status : Zlib.Status_Code;
      Second_Status : Zlib.Status_Code;
      Third_Status : Zlib.Status_Code;
      First_Compressed : constant Zlib.Byte_Array :=
        Zlib.Deflate (First_Source, Zlib.Auto, First_Status);
      Second_Compressed : constant Zlib.Byte_Array :=
        Zlib.Deflate (Second_Source, Zlib.Auto, Second_Status);
      Third_Compressed : constant Zlib.Byte_Array :=
        Zlib.Deflate (Third_Source, Zlib.Auto, Third_Status);
      First_Padded : constant Shaping.Byte_Count :=
        Shaping.Byte_Count (((First_Compressed'Length + 3) / 4) * 4);
      Second_Padded : constant Shaping.Byte_Count :=
        Shaping.Byte_Count (((Second_Compressed'Length + 3) / 4) * 4);
      Third_Padded : constant Shaping.Byte_Count :=
        Shaping.Byte_Count (((Third_Compressed'Length + 3) / 4) * 4);
      First_Offset : constant Shaping.Byte_Count := 44 + 3 * 20;
      Second_Offset : constant Shaping.Byte_Count := First_Offset + First_Padded;
      Third_Offset : constant Shaping.Byte_Count := Second_Offset + Second_Padded;
      Minimal_WOFF_Length : constant Shaping.Byte_Count := Third_Offset + Third_Padded;
      WOFF_Length : constant Shaping.Byte_Count := Shaping.Byte_Count (Output.all'Length);
      SFNT_Length : constant Shaping.Byte_Count :=
        12 + 16 * 3
        + Shaping.Byte_Count (((First_Payload'Length + 3) / 4) * 4)
        + Shaping.Byte_Count (((Second_Payload'Length + 3) / 4) * 4)
        + Shaping.Byte_Count (((Third_Payload'Length + 3) / 4) * 4);
      Writer : Shaping.Internal.Byte_Writers.Byte_Writer;

      procedure Write_Record
        (Tag             : Interfaces.Unsigned_32;
         Offset          : Shaping.Byte_Count;
         Compressed_Size : Natural;
         Original_Size   : Natural);

      procedure Write_Payload (Payload : Zlib.Byte_Array);

      procedure Write_Record
        (Tag             : Interfaces.Unsigned_32;
         Offset          : Shaping.Byte_Count;
         Compressed_Size : Natural;
         Original_Size   : Natural)
      is
      begin
         if Shaping.Results.Is_Success (Status) then
            Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, Tag);
         end if;
         if Shaping.Results.Is_Success (Status) then
            Status :=
              Shaping.Internal.Byte_Writers.Write_U32_BE
                (Writer, Interfaces.Unsigned_32 (Offset));
         end if;
         if Shaping.Results.Is_Success (Status) then
            Status :=
              Shaping.Internal.Byte_Writers.Write_U32_BE
                (Writer, Interfaces.Unsigned_32 (Compressed_Size));
         end if;
         if Shaping.Results.Is_Success (Status) then
            Status :=
              Shaping.Internal.Byte_Writers.Write_U32_BE
                (Writer, Interfaces.Unsigned_32 (Original_Size));
         end if;
         if Shaping.Results.Is_Success (Status) then
            Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         end if;
      end Write_Record;

      procedure Write_Payload (Payload : Zlib.Byte_Array) is
      begin
         for Index in Payload'Range loop
            if Shaping.Results.Is_Success (Status) then
               Status :=
                 Shaping.Internal.Byte_Writers.Write_Byte
                   (Writer, Shaping.Byte (Payload (Index)));
            end if;
         end loop;
         if Shaping.Results.Is_Success (Status) then
            Status := Shaping.Internal.Byte_Writers.Pad_To (Writer, 4);
         end if;
      end Write_Payload;
   begin
      Written := 0;
      if First_Status /= Zlib.Ok
        or else Second_Status /= Zlib.Ok
        or else Third_Status /= Zlib.Ok
      then
         Status := Shaping.Results.Failure (Shaping.Errors.Malformed_Font);
         return;
      elsif First_Compressed'Length > First_Payload'Length
        or else Second_Compressed'Length > Second_Payload'Length
        or else Third_Compressed'Length > Third_Payload'Length
        or else Minimal_WOFF_Length > WOFF_Length
      then
         Status := Shaping.Results.Failure (Shaping.Errors.Capacity_Exceeded);
         return;
      end if;

      Writer := Shaping.Internal.Byte_Writers.Create (Output);
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#774F_4646#);
      if Shaping.Results.Is_Success (Status) then
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0001_0000#);
      end if;
      if Shaping.Results.Is_Success (Status) then
         Status :=
           Shaping.Internal.Byte_Writers.Write_U32_BE
             (Writer, Interfaces.Unsigned_32 (WOFF_Length));
      end if;
      if Shaping.Results.Is_Success (Status) then
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 3);
      end if;
      if Shaping.Results.Is_Success (Status) then
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      end if;
      if Shaping.Results.Is_Success (Status) then
         Status :=
           Shaping.Internal.Byte_Writers.Write_U32_BE
             (Writer, Interfaces.Unsigned_32 (SFNT_Length));
      end if;
      if Shaping.Results.Is_Success (Status) then
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
      end if;
      if Shaping.Results.Is_Success (Status) then
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      end if;
      for Ignored in 1 .. 5 loop
         if Shaping.Results.Is_Success (Status) then
            Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         end if;
      end loop;

      Write_Record (First_Tag, First_Offset, First_Compressed'Length, First_Payload'Length);
      Write_Record (Second_Tag, Second_Offset, Second_Compressed'Length, Second_Payload'Length);
      Write_Record (Third_Tag, Third_Offset, Third_Compressed'Length, Third_Payload'Length);
      Write_Payload (First_Compressed);
      Write_Payload (Second_Compressed);
      Write_Payload (Third_Compressed);

      while Shaping.Results.Is_Success (Status)
        and then Shaping.Internal.Byte_Writers.Length (Writer) < WOFF_Length
      loop
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
      end loop;
      if Shaping.Results.Is_Success (Status) then
         Written := Shaping.Internal.Byte_Writers.Length (Writer);
      end if;
   end Build_Compressed_WOFF_Three_Tables;

   overriding
   function Write
     (Sink : in out Test_Output_Sink;
      Data : Shaping.Byte_Array) return Shaping.Results.Status
   is
   begin
      if Sink.Fail then
         Sink.Written := 0;
         return Shaping.Results.Failure (Shaping.Errors.Capacity_Exceeded);
      elsif Data'Length > Sink.Stored'Length then
         Sink.Written := 0;
         return Shaping.Results.Failure (Shaping.Errors.Capacity_Exceeded);
      end if;

      Sink.Written := Data'Length;
      for Index in Data'Range loop
         Sink.Stored (Index - Data'First + 1) := Data (Index);
      end loop;

      return Shaping.Results.Success;
   end Write;

begin
   Assert (Shaping.Image (Shaping.Left_To_Right) = "left-to-right",
           "left-to-right direction image");
   Assert (Shaping.Image (Shaping.Right_To_Left) = "right-to-left",
           "right-to-left direction image");
   Assert (Shaping.Image (Shaping.Top_To_Bottom) = "top-to-bottom",
           "top-to-bottom direction image");
   Assert (Shaping.Image (Shaping.Bottom_To_Top) = "bottom-to-top",
           "bottom-to-top direction image");
   Assert (Shaping.Image (Shaping.Portable) = "portable",
           "portable compatibility profile image");
   Assert (Shaping.Image (Shaping.Strict) = "strict",
           "strict compatibility profile image");
   Assert (Shaping.Image (Shaping.HarfBuzz) = "harfbuzz",
           "harfbuzz compatibility profile image");
   Assert (Shaping.Buffers.Image (Shaping.Buffers.Monotone_Graphemes) = "monotone-graphemes",
           "monotone graphemes image");
   Assert (Shaping.Buffers.Image (Shaping.Buffers.Monotone_Characters) = "monotone-characters",
           "monotone characters image");
   Assert
     (Shaping.Buffers.Image (Shaping.Buffers.Independent_Characters)
      = "independent-characters",
      "independent characters image");
   Assert (Shaping.Text.Image (Shaping.Text.UTF_8) = "UTF-8",
           "utf-8 encoding image");
   Assert (Shaping.Text.Image (Shaping.Text.UTF_16) = "UTF-16",
           "utf-16 encoding image");
   Assert (Shaping.Text.Image (Shaping.Text.UTF_32) = "UTF-32",
           "utf-32 encoding image");
   Assert (Shaping.Text.Image (Shaping.Text.Code_Points) = "code-points",
           "code points encoding image");
   Assert
     (Shaping.Shaping.Image (Shaping.Shaping.Desktop_Defaults) = "desktop-defaults",
      "desktop resource profile image");
   Assert
     (Shaping.Shaping.Image (Shaping.Shaping.Server_Defaults) = "server-defaults",
      "server resource profile image");
   Assert
     (Shaping.Shaping.Image (Shaping.Shaping.Bounded_Defaults) = "bounded-defaults",
      "bounded resource profile image");
   Assert
     (Shaping.Shaping.Image (Shaping.Shaping.Reject_Invalid_Text) = "reject-invalid-text",
      "reject invalid text policy image");
   Assert
     (Shaping.Shaping.Image (Shaping.Shaping.Replace_Malformed_Text) = "replace-malformed-text",
      "replace malformed text policy image");
   Assert
     (Shaping.Shaping.Image (Shaping.Shaping.Preserve_Default_Ignorables)
      = "preserve-default-ignorables",
      "preserve default ignorables image");
   Assert
     (Shaping.Shaping.Image (Shaping.Shaping.Drop_Default_Ignorables) = "drop-default-ignorables",
      "drop default ignorables image");
   Assert
     (Shaping.Shaping.Image (Shaping.Shaping.Preserve_Broken_Clusters) = "preserve-broken-clusters",
      "preserve broken clusters image");
   Assert
     (Shaping.Shaping.Image (Shaping.Shaping.Insert_Dotted_Circle_For_Broken_Clusters)
      = "insert-dotted-circle-for-broken-clusters",
      "insert dotted circle image");
   Assert
     (Shaping.Shaping.Image (Shaping.Shaping.Protect_Mandatory_Features)
      = "protect-mandatory-features",
      "protect mandatory features image");
   Assert
     (Shaping.Shaping.Image (Shaping.Shaping.Allow_Mandatory_Feature_Overrides)
      = "allow-mandatory-feature-overrides",
      "allow mandatory feature override image");

   Assert
     (Shaping.Results.Is_Success (Shaping.Results.Success),
      "status success predicate");
   Assert
     (Shaping.Results.Code (Shaping.Results.Success) = Shaping.Errors.Ok,
      "status success code");
   Status := Shaping.Results.Failure (Shaping.Errors.Malformed_Font);
   Assert
     (not Shaping.Results.Is_Success (Status),
      "status failure predicate");
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
      "status failure code");
   Status := Shaping.Results.Failure (Shaping.Errors.Ok);
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Internal_Error,
      "status rejects ok failure");
   Assert (Shaping.Errors.Image (Shaping.Errors.Ok) = "ok",
           "ok error image");
   Assert (Shaping.Errors.Image (Shaping.Errors.Invalid_Argument) = "invalid-argument",
           "invalid argument error image");
   Assert (Shaping.Errors.Image (Shaping.Errors.Invalid_Text) = "invalid-text",
           "invalid text error image");
   Assert (Shaping.Errors.Image (Shaping.Errors.Capacity_Exceeded) = "capacity-exceeded",
           "capacity exceeded error image");
   Assert (Shaping.Errors.Image (Shaping.Errors.Unsupported_Format) = "unsupported-format",
           "unsupported format error image");
   Assert (Shaping.Errors.Image (Shaping.Errors.Malformed_Font) = "malformed-font",
           "malformed font error image");
   Assert
     (Shaping.Errors.Image (Shaping.Errors.Resource_Limit_Exceeded)
      = "resource-limit-exceeded",
      "resource limit exceeded error image");
   Assert (Shaping.Errors.Image (Shaping.Errors.Cancelled) = "cancelled",
           "cancelled error image");
   Assert (Shaping.Errors.Image (Shaping.Errors.Arithmetic_Overflow) = "arithmetic-overflow",
           "arithmetic overflow error image");
   Assert (Shaping.Errors.Image (Shaping.Errors.Internal_Error) = "internal-error",
           "internal error image");
   Assert (Shaping.Errors.Image (Shaping.Errors.Information) = "information",
           "information severity image");
   Assert (Shaping.Errors.Image (Shaping.Errors.Warning) = "warning",
           "warning severity image");
   Assert (Shaping.Errors.Image (Shaping.Errors.Error) = "error",
           "error severity image");
      Assert (Shaping.Errors.Image (Shaping.Errors.Fatal) = "fatal",
              "fatal severity image");
   Assert
     (Shaping.Serialization.Image (Shaping.Serialization.Include_Content)
      = "include-content",
      "include content redaction image");
   Assert
     (Shaping.Serialization.Image (Shaping.Serialization.Include_Fingerprints_Only)
      = "include-fingerprints-only",
      "include fingerprints only redaction image");
   Assert
     (Shaping.Serialization.Image (Shaping.Serialization.Redact_Content) = "redact-content",
      "redact content image");

   Assert (Shaping.Tags.Try_Parse ("GSUB", Tag), "tag parses four characters");
   Assert (Shaping.Tags.Image (Tag) = "GSUB", "tag image is canonical");
   Shaping.Tags.Parse ("GPOS", Tag, Tag_Parse_Succeeded);
   Assert (Tag_Parse_Succeeded, "tag procedure parses four characters");
   Assert (Shaping.Tags.Image (Tag) = "GPOS", "tag procedure image is canonical");
   Shaping.Tags.Parse ("GPOSx", Tag, Tag_Parse_Succeeded);
   Assert (not Tag_Parse_Succeeded, "tag procedure rejects long image");
   Assert
     (Shaping.Tags.Image (Tag) = Character'Val (0) & Character'Val (0)
        & Character'Val (0) & Character'Val (0),
      "failed tag procedure clears value");
   Assert
     (not Shaping.Tags.Try_Parse ("GPOSx", Tag),
      "tag rejects long image");
   Assert
     (Shaping.Tags.Image (Tag) = Character'Val (0) & Character'Val (0)
        & Character'Val (0) & Character'Val (0),
      "failed tag parse clears value");
   Assert
     (Shaping.Tags.Table_GSUB = Shaping.Tags.Table_Tag (Shaping.Tags.Make ('G', 'S', 'U', 'B')),
      "GSUB table tag constant");
   Assert
     (Shaping.Tags.Feature_Liga = Shaping.Tags.Feature_Tag (Shaping.Tags.Make ('l', 'i', 'g', 'a')),
      "liga feature tag constant");

   declare
      Small_Output : aliased Shaping.Byte_Array := [1 .. 3 => 16#AA#];
      Direct_Output : Shaping.Byte_Array := [1 .. 8 => 16#AA#];
      Direct_Cursor : Shaping.Byte_Count := 0;
      Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
        Shaping.Internal.Byte_Writers.Create (Small_Output'Unchecked_Access);
   begin
      Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#11#);
      Assert (Shaping.Results.Is_Success (Status), "atomic writer seed byte");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#2233_4455#);
      Assert
        (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
         "atomic writer rejects oversized u32");
      Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 1,
              "atomic writer preserves cursor");
      Assert (Small_Output = [16#11#, 16#AA#, 16#AA#],
              "atomic writer preserves bytes");
      Status :=
        Shaping.Internal.Byte_Writers.Write_U16_BE_At
          (Writer, 2, 16#6677#);
      Assert
        (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
         "atomic writer rejects oversized u16 at offset");
      Assert (Small_Output = [16#11#, 16#AA#, 16#AA#],
              "atomic writer preserves bytes at offset");

      Shaping.Internal.Byte_Writers.Write_Byte_Into_Checked
        (Direct_Output, Direct_Cursor, 16#11#, Status);
      Assert (Shaping.Results.Is_Success (Status), "checked byte array writer byte");
      Shaping.Internal.Byte_Writers.Write_U16_BE_Into_Checked
        (Direct_Output, Direct_Cursor, 16#2233#, Status);
      Assert (Shaping.Results.Is_Success (Status), "checked byte array writer u16");
      Shaping.Internal.Byte_Writers.Write_U32_BE_Into_Checked
        (Direct_Output, Direct_Cursor, 16#4455_6677#, Status);
      Assert (Shaping.Results.Is_Success (Status), "checked byte array writer u32");
      Assert (Direct_Cursor = 7, "checked byte array writer cursor");
      Assert
        (Direct_Output (1 .. 7) = [16#11#, 16#22#, 16#33#, 16#44#, 16#55#, 16#66#, 16#77#],
         "checked byte array writer values");
      Shaping.Internal.Byte_Writers.Write_Byte_At_Into_Checked
        (Direct_Output, 7, 16#88#, Status);
      Assert (Shaping.Results.Is_Success (Status), "checked byte array writer byte at");
      Assert (Direct_Output (8) = 16#88#, "checked byte array writer byte at value");
      Shaping.Internal.Byte_Writers.Write_U16_BE_At_Into_Checked
        (Direct_Output, 7, 16#99AA#, Status);
      Assert
        (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
         "checked byte array writer rejects u16 at end");
      Direct_Output := [others => 16#AA#];
      Direct_Cursor := 0;
      Shaping.Internal.Byte_Writers.Write_Bytes_Into_Checked
        (Direct_Output, Direct_Cursor, [16#01#, 16#02#, 16#03#], Status);
      Assert (Shaping.Results.Is_Success (Status), "checked byte array writer bytes");
      Shaping.Internal.Byte_Writers.Pad_To_Into_Checked
        (Direct_Output, Direct_Cursor, 4, Status);
      Assert (Shaping.Results.Is_Success (Status), "checked byte array writer pad");
      Assert (Direct_Cursor = 4, "checked byte array writer padded cursor");
      Assert (Direct_Output (1 .. 4) = [16#01#, 16#02#, 16#03#, 0],
              "checked byte array writer padded bytes");
   end;

   declare
      Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
        Shaping.Internal.Byte_Writers.Create (Head_Table_Data'Unchecked_Access);
   begin
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
      Assert (Shaping.Results.Is_Success (Status), "head fixture major version");
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "head fixture minor version");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0001_0000#);
      Assert (Shaping.Results.Is_Success (Status), "head fixture font revision");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "head fixture check adjustment");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#5F0F_3CF5#);
      Assert (Shaping.Results.Is_Success (Status), "head fixture magic");
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "head fixture flags");
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1_000);
      Assert (Shaping.Results.Is_Success (Status), "head fixture units per em");
      for Padding_Index in 1 .. 30 loop
         pragma Unreferenced (Padding_Index);
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "head fixture padding");
      end loop;
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
      Assert (Shaping.Results.Is_Success (Status), "head fixture loca format");
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "head fixture glyph data format");
      Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 54, "head fixture length");
   end;
   Broken_Head_Table_Data := Head_Table_Data;
   Broken_Head_Table_Data (13) := 16#00#;

   declare
      Head_View : constant Shaping.Internal.Byte_Views.Byte_View :=
        Shaping.Internal.Byte_Views.Borrow (Head_Table_Data'Unchecked_Access);
      Broken_Head_View : constant Shaping.Internal.Byte_Views.Byte_View :=
        Shaping.Internal.Byte_Views.Borrow (Broken_Head_Table_Data'Unchecked_Access);
      Small_Head_View : constant Shaping.Internal.Byte_Views.Byte_View :=
        Shaping.Internal.Byte_Views.Borrow (Small_Head_Table_Data'Unchecked_Access);
   begin
      Status := Shaping.Generated.OpenType_Head.Schema (Head_Schema);
      Assert (Shaping.Results.Is_Success (Status), "head generated schema validates");
      Assert
        (Shaping.Internal.OpenType_Schemas.Tag (Head_Schema) = 16#6865_6164#,
         "head schema tag");
      Assert
        (Shaping.Internal.OpenType_Schemas.Field_Count (Head_Schema) = 5,
         "head schema field count");
      Assert
        (Shaping.Internal.OpenType_Schemas.Minimum_Length (Head_Schema) = 54,
         "head schema minimum length");
      Head_Field := Shaping.Internal.OpenType_Schemas.Field (Head_Schema, 1);
      Assert (Head_Field.Stable_ID = 1, "head schema stable field id");
      Assert (Head_Field.Offset = 0, "head schema version offset");
      Head_Field := Shaping.Internal.OpenType_Schemas.Field (Head_Schema, 99);
      Assert (Head_Field.Stable_ID = 0, "head schema invalid field clears");

      Status := Shaping.Generated.OpenType_Head.Read (Head_View, Head_Table);
      Assert (Shaping.Results.Is_Success (Status), "generated head table reads");
      Assert (Shaping.Generated.OpenType_Head.Major_Version (Head_Table) = 1,
              "generated head major version");
      Assert (Shaping.Generated.OpenType_Head.Minor_Version (Head_Table) = 0,
              "generated head minor version");
      Assert (Shaping.Generated.OpenType_Head.Units_Per_Em (Head_Table) = 1_000,
              "generated head units per em");
      Assert (Shaping.Generated.OpenType_Head.Index_To_Loc_Format (Head_Table) = 1,
              "generated head loca format");
      Assert (Shaping.Generated.OpenType_Head.Magic_Number (Head_Table) = 16#5F0F_3CF5#,
              "generated head magic");
      Status := Shaping.Generated.OpenType_Head.Read (Broken_Head_View, Head_Table);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "generated head rejects bad magic");
      Assert (Shaping.Generated.OpenType_Head.Major_Version (Head_Table) = 0,
              "failed generated head clears table");
      Status := Shaping.Generated.OpenType_Head.Read (Small_Head_View, Head_Table);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "generated head rejects short table");
      Assert (Shaping.Generated.OpenType_Head.Magic_Number (Head_Table) = 0,
              "short generated head clears table");
   end;

   Assert
     (Shaping.OpenType.Layout.Is_Substitution
        (Shaping.OpenType.Layout.Extension_Substitution),
      "layout extension substitution is GSUB");
   Assert
     (Shaping.OpenType.Layout.Is_Positioning
        (Shaping.OpenType.Layout.Extension_Positioning),
      "layout extension positioning is GPOS");
   Assert
     (Shaping.OpenType.Layout.Is_Contextual
        (Shaping.OpenType.Layout.Chained_Contextual_Substitution),
      "layout chained contextual substitution is contextual");
   Assert
     (Shaping.OpenType.Layout.Is_Contextual
        (Shaping.OpenType.Layout.Chained_Contextual_Positioning),
      "layout chained contextual positioning is contextual");
   Assert
     (not Shaping.OpenType.Layout.Is_Contextual
        (Shaping.OpenType.Layout.Single_Substitution),
      "layout single substitution is not contextual");
   Assert
     (Shaping.OpenType.Layout.Is_Extension
        (Shaping.OpenType.Layout.Extension_Substitution),
      "layout extension substitution is extension");
   Assert
     (not Shaping.OpenType.Layout.Is_Extension
        (Shaping.OpenType.Layout.Pair_Adjustment),
      "layout pair adjustment is not extension");
   Assert
     (Shaping.OpenType.Layout.Image (Shaping.OpenType.Layout.Single_Substitution) =
      "single-substitution",
      "layout single substitution image");
   Assert
     (Shaping.OpenType.Layout.Image (Shaping.OpenType.Layout.Ligature_Substitution) =
      "ligature-substitution",
      "layout ligature substitution image");
   Assert
     (Shaping.OpenType.Layout.Image (Shaping.OpenType.Layout.Reverse_Chaining_Substitution) =
      "reverse-chaining-substitution",
      "layout reverse chaining substitution image");
   Assert
     (Shaping.OpenType.Layout.Image (Shaping.OpenType.Layout.Pair_Adjustment) =
      "pair-adjustment",
      "layout pair adjustment image");
   Assert
     (Shaping.OpenType.Layout.Image (Shaping.OpenType.Layout.Mark_To_Ligature) =
      "mark-to-ligature",
      "layout mark to ligature image");
   Assert
     (Shaping.OpenType.Layout.Image (Shaping.OpenType.Layout.Chained_Contextual_Positioning) =
      "chained-contextual-positioning",
      "layout chained contextual positioning image");
   Assert
     (not Shaping.OpenType.Is_Present (Shaping.OpenType.Absent),
      "absent OpenType table is not present");
   Assert
     (Shaping.OpenType.Is_Present (Shaping.OpenType.Present_Raw),
      "raw OpenType table is present");
   Assert
     (Shaping.OpenType.Needs_Validation (Shaping.OpenType.Present_Raw),
      "raw OpenType table needs validation");
   Assert
     (Shaping.OpenType.Is_Usable (Shaping.OpenType.Validated),
      "validated OpenType table is usable");
   Assert
     (Shaping.OpenType.Is_Usable (Shaping.OpenType.Preserved),
      "preserved OpenType table is usable");
   Assert
     (Shaping.OpenType.Image (Shaping.OpenType.Absent) = "absent",
      "absent OpenType table status image");
   Assert
     (Shaping.OpenType.Image (Shaping.OpenType.Present_Raw) = "present-raw",
      "raw OpenType table status image");
   Assert
     (Shaping.OpenType.Image (Shaping.OpenType.Validated) = "validated",
      "validated OpenType table status image");
   Assert
     (Shaping.OpenType.Image (Shaping.OpenType.Preserved) = "preserved",
      "preserved OpenType table status image");
   Assert
     (Shaping.OpenType.Names.Is_Predefined
        (Shaping.OpenType.Names.PostScript_Name),
      "OpenType PostScript name id is predefined");
   Assert
     (not Shaping.OpenType.Names.Is_Predefined (15),
      "OpenType reserved name id is not predefined");
   Assert
     (Shaping.OpenType.Names.Is_Font_Specific (256),
      "OpenType font-specific name id is classified");
   Assert
     (Shaping.OpenType.Names.Classify (Shaping.OpenType.Names.PostScript_Name) =
      Shaping.OpenType.Names.Predefined_Name,
      "OpenType predefined name id classifies");
   Assert
     (Shaping.OpenType.Names.Classify (15) = Shaping.OpenType.Names.Reserved_Name,
      "OpenType reserved name id classifies");
   Assert
     (Shaping.OpenType.Names.Classify (256) = Shaping.OpenType.Names.Font_Specific_Name,
      "OpenType font-specific name id classifies");
   Assert
     (Shaping.OpenType.Names.Image (Shaping.OpenType.Names.Predefined_Name) = "predefined",
      "OpenType predefined name class image");
   Assert
     (Shaping.OpenType.Names.Image (Shaping.OpenType.Names.Reserved_Name) = "reserved",
      "OpenType reserved name class image");
   Assert
     (Shaping.OpenType.Names.Image (Shaping.OpenType.Names.Font_Specific_Name) = "font-specific",
      "OpenType font-specific name class image");

   declare
      Metrics : constant Shaping.OpenType.Metrics.Metric_Record :=
        Shaping.OpenType.Metrics.Zero;
   begin
      Assert (Metrics.X_Advance = 0, "zero metrics x advance");
      Assert (Metrics.Height = 0, "zero metrics height");
      Assert
        (Shaping.OpenType.Metrics.Is_Vertical
           (Shaping.OpenType.Metrics.Vertical_Advance),
         "vertical advance is vertical metric");
      Assert
        (not Shaping.OpenType.Metrics.Is_Vertical
           (Shaping.OpenType.Metrics.Horizontal_Advance),
         "horizontal advance is not vertical metric");
      Assert
        (Shaping.OpenType.Metrics.Is_Advance
           (Shaping.OpenType.Metrics.Horizontal_Advance),
         "horizontal advance is advance metric");
      Assert
        (not Shaping.OpenType.Metrics.Is_Advance
           (Shaping.OpenType.Metrics.Glyph_Extents),
         "glyph extents is not advance metric");
      Assert
        (Shaping.OpenType.Metrics.Requires_Extents
           (Shaping.OpenType.Metrics.Glyph_Extents),
         "glyph extents requires extents");
      Assert
        (Shaping.OpenType.Metrics.Image (Shaping.OpenType.Metrics.Horizontal_Advance) =
         "horizontal-advance",
         "horizontal advance metric image");
      Assert
        (Shaping.OpenType.Metrics.Image (Shaping.OpenType.Metrics.Vertical_Advance) =
         "vertical-advance",
         "vertical advance metric image");
      Assert
        (Shaping.OpenType.Metrics.Image (Shaping.OpenType.Metrics.Horizontal_Origin) =
         "horizontal-origin",
         "horizontal origin metric image");
      Assert
        (Shaping.OpenType.Metrics.Image (Shaping.OpenType.Metrics.Vertical_Origin) =
         "vertical-origin",
         "vertical origin metric image");
      Assert
        (Shaping.OpenType.Metrics.Image (Shaping.OpenType.Metrics.Glyph_Extents) =
         "glyph-extents",
         "glyph extents metric image");
   end;

   declare
      Axis : constant Shaping.OpenType.Variations.Axis_Record :=
        (Tag => Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'g', 'h', 't')),
         Minimum => 100,
         Default => 400,
         Maximum => 900);
      Broken_Axis : constant Shaping.OpenType.Variations.Axis_Record :=
        (Tag => Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('b', 'a', 'd', ' ')),
         Minimum => 900,
         Default => 400,
         Maximum => 100);
      Normalized : Shaping.OpenType.Variations.Normalized_Coordinate;
      Fvar_Data : aliased Shaping.Byte_Array := [1 .. 36 => 0];
      Broken_Fvar_Data : aliased Shaping.Byte_Array := [1 .. 36 => 0];
      Fvar_Font_Data : aliased Shaping.Byte_Array := [1 .. 64 => 0];
      Fvar_Table : Shaping.Generated.OpenType_Fvar.Fvar_Table;
      Fvar_Axis : Shaping.OpenType.Variations.Axis_Record;
      Fvar_Face : Shaping.Faces.Face;
      Public_Axis_Count : Natural;
      Avar_Data : aliased Shaping.Byte_Array := [1 .. 22 => 0];
      Broken_Avar_Data : aliased Shaping.Byte_Array := [1 .. 22 => 0];
      Avar_Font_Data : aliased Shaping.Byte_Array := [1 .. 52 => 0];
      Avar_Table : Shaping.Generated.OpenType_Avar.Avar_Table;
      Avar_Face : Shaping.Faces.Face;
      Public_Avar_Axis_Count : Natural;
      Mvar_Data : aliased Shaping.Byte_Array := [1 .. 20 => 0];
      Broken_Mvar_Data : aliased Shaping.Byte_Array := [1 .. 20 => 0];
      Mvar_Font_Data : aliased Shaping.Byte_Array := [1 .. 48 => 0];
      Mvar_Table : Shaping.Generated.OpenType_Mvar.Mvar_Table;
      Mvar_Record : Shaping.Generated.OpenType_Mvar.Mvar_Value_Record;
      Public_Mvar_Record : Shaping.OpenType.Variations.MVAR_Value_Record;
      Mvar_Face : Shaping.Faces.Face;
      Public_Mvar_Count : Natural;
      Public_Mvar_Offset : Shaping.Table_Offset;
      Hvar_Data : aliased Shaping.Byte_Array := [1 .. 20 => 0];
      Broken_Hvar_Data : aliased Shaping.Byte_Array := [1 .. 20 => 0];
      Hvar_Font_Data : aliased Shaping.Byte_Array := [1 .. 48 => 0];
      Hvar_Table : Shaping.Generated.OpenType_Hvar.Hvar_Table;
      Hvar_Face : Shaping.Faces.Face;
      Public_Hvar_Directory : Shaping.OpenType.Variations.HVAR_Directory;
      Vvar_Data : aliased Shaping.Byte_Array := [1 .. 24 => 0];
      Broken_Vvar_Data : aliased Shaping.Byte_Array := [1 .. 24 => 0];
      Vvar_Font_Data : aliased Shaping.Byte_Array := [1 .. 52 => 0];
      Vvar_Table : Shaping.Generated.OpenType_Vvar.Vvar_Table;
      Vvar_Face : Shaping.Faces.Face;
      Public_Vvar_Directory : Shaping.OpenType.Variations.VVAR_Directory;
      Gvar_Data : aliased Shaping.Byte_Array := [1 .. 28 => 0];
      Broken_Gvar_Data : aliased Shaping.Byte_Array := [1 .. 28 => 0];
      Gvar_Font_Data : aliased Shaping.Byte_Array := [1 .. 56 => 0];
      Gvar_Table : Shaping.Generated.OpenType_Gvar.Gvar_Table;
      Gvar_Face : Shaping.Faces.Face;
      Public_Gvar_Directory : Shaping.OpenType.Variations.GVAR_Directory;
      Region : constant Shaping.OpenType.Variations.Variation_Region :=
        (Axis_Tag => Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'g', 'h', 't')),
         Start_Coordinate => 0,
         Peak_Coordinate => 16#2000#,
         End_Coordinate => 16#4000#,
         Adjustment_Delta => 20);
      Broken_Region : constant Shaping.OpenType.Variations.Variation_Region :=
        (Axis_Tag => Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'g', 'h', 't')),
         Start_Coordinate => 16#2000#,
         Peak_Coordinate => 0,
         End_Coordinate => 16#4000#,
         Adjustment_Delta => 20);
      Store : Shaping.OpenType.Variations.Variation_Store;
      Next_Store : Shaping.OpenType.Variations.Variation_Store;
      Stored_Region : Shaping.OpenType.Variations.Variation_Region;
      Adjustment : Shaping.Design_Units;
      Axis_Map : Shaping.OpenType.Variations.Axis_Map;
      Next_Axis_Map : Shaping.OpenType.Variations.Axis_Map;
      Axis_Point : Shaping.OpenType.Variations.Axis_Map_Point;
      Mapped : Shaping.OpenType.Variations.Normalized_Coordinate;
      Delta_Map : Shaping.OpenType.Variations.Delta_Set_Index_Map;
      Next_Delta_Map : Shaping.OpenType.Variations.Delta_Set_Index_Map;
      Delta_Index : Shaping.OpenType.Variations.Delta_Set_Index;
      Condition_Set : Shaping.OpenType.Variations.Feature_Variation_Condition_Set;
      Next_Condition_Set : Shaping.OpenType.Variations.Feature_Variation_Condition_Set;
      Condition : Shaping.OpenType.Variations.Feature_Variation_Condition;
   begin
      Status := Shaping.OpenType.Variations.Validate_Axis (Axis);
      Assert (Shaping.Results.Is_Success (Status), "variation axis validates");
      Status := Shaping.OpenType.Variations.Validate_Axis (Broken_Axis);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "variation axis rejects invalid bounds");
      Status :=
        Shaping.OpenType.Variations.Normalize
          (Axis => Axis,
           Coordinate => 400,
           Normalized => Normalized);
      Assert (Shaping.Results.Is_Success (Status), "variation default normalizes");
      Assert (Normalized = 0, "variation default normalized value");
      Status :=
        Shaping.OpenType.Variations.Normalize
          (Axis => Axis,
           Coordinate => 900,
           Normalized => Normalized);
      Assert (Shaping.Results.Is_Success (Status), "variation maximum normalizes");
      Assert (Normalized = 16#4000#, "variation maximum normalized value");
      Status :=
        Shaping.OpenType.Variations.Normalize
          (Axis => Axis,
           Coordinate => 100,
           Normalized => Normalized);
      Assert (Shaping.Results.Is_Success (Status), "variation minimum normalizes");
      Assert (Normalized = -16#4000#, "variation minimum normalized value");

      declare
         Extreme_Axis : constant Shaping.OpenType.Variations.Axis_Record :=
           (Tag => Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'd', 't', 'h')),
            Minimum => Shaping.OpenType.Variations.Design_Coordinate'First,
            Default => 0,
            Maximum => Shaping.OpenType.Variations.Design_Coordinate'Last);
      begin
         Status :=
           Shaping.OpenType.Variations.Normalize
             (Axis => Extreme_Axis,
              Coordinate => Shaping.OpenType.Variations.Design_Coordinate'First,
              Normalized => Normalized);
         Assert (Shaping.Results.Is_Success (Status),
                 "variation extreme minimum normalizes");
         Assert (Normalized = -16#4000#,
                 "variation extreme minimum normalized value");
         Status :=
           Shaping.OpenType.Variations.Normalize
             (Axis => Extreme_Axis,
              Coordinate => Shaping.OpenType.Variations.Design_Coordinate'Last,
              Normalized => Normalized);
         Assert (Shaping.Results.Is_Success (Status),
                 "variation extreme maximum normalizes");
         Assert (Normalized = 16#4000#,
                 "variation extreme maximum normalized value");
      end;

      Status := Shaping.OpenType.Variations.Validate_Region (Region);
      Assert (Shaping.Results.Is_Success (Status), "variation region validates");
      Status := Shaping.OpenType.Variations.Validate_Region (Broken_Region);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "variation region rejects invalid peak interval");
      Store := Shaping.OpenType.Variations.Empty_Store;
      Assert (Shaping.OpenType.Variations.Region_Count (Store) = 0,
              "variation store starts empty");
      Status :=
        Shaping.OpenType.Variations.Include_Region
          (Store => Store,
           Region => Region,
           Result => Next_Store);
      Assert (Shaping.Results.Is_Success (Status), "variation region include succeeds");
      Store := Next_Store;
      Assert (Shaping.OpenType.Variations.Region_Count (Store) = 1,
              "variation store region count");
      Stored_Region := Shaping.OpenType.Variations.Region_At (Store, 1);
      Assert (Stored_Region.Adjustment_Delta = 20,
              "variation store region delta retained");
      Status :=
        Shaping.OpenType.Variations.Evaluate_Adjustment
          (Store => Store,
           Axis_Tag => Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'g', 'h', 't')),
           Coordinate => 16#2000#,
           Adjustment => Adjustment);
      Assert (Shaping.Results.Is_Success (Status), "variation adjustment evaluates");
      Assert (Adjustment = 20, "variation peak adjustment");
      Status :=
        Shaping.OpenType.Variations.Evaluate_Adjustment
          (Store => Store,
           Axis_Tag => Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'g', 'h', 't')),
           Coordinate => 16#1000#,
           Adjustment => Adjustment);
      Assert (Shaping.Results.Is_Success (Status), "variation midpoint evaluates");
      Assert (Adjustment = 10, "variation midpoint adjustment");
      Status :=
        Shaping.OpenType.Variations.Evaluate_Adjustment
          (Store => Store,
           Axis_Tag => Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'd', 't', 'h')),
           Coordinate => 16#2000#,
           Adjustment => Adjustment);
      Assert (Shaping.Results.Is_Success (Status), "variation unmatched axis evaluates");
      Assert (Adjustment = 0, "variation unmatched axis adjustment");
      Store := Shaping.OpenType.Variations.Empty_Store;
      for Region_Index in 1 .. Shaping.OpenType.Variations.Max_Variation_Regions loop
         Status :=
           Shaping.OpenType.Variations.Include_Region
             (Store => Store,
              Region => Region,
              Result => Next_Store);
         Assert (Shaping.Results.Is_Success (Status), "variation store fills bounded regions");
         Store := Next_Store;
      end loop;
      Status :=
        Shaping.OpenType.Variations.Include_Region
          (Store => Store,
           Region => Region,
           Result => Next_Store);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "variation store rejects over-capacity region");
      Assert (Shaping.OpenType.Variations.Region_Count (Next_Store) = 0,
              "variation store capacity failure clears result");
      Axis_Map := Shaping.OpenType.Variations.Empty_Axis_Map;
      Status :=
        Shaping.OpenType.Variations.Map_Coordinate
          (Map => Axis_Map,
           Coordinate => 16#1000#,
           Mapped => Mapped);
      Assert (Shaping.Results.Is_Success (Status), "empty axis map evaluates");
      Assert (Mapped = 16#1000#, "empty axis map is identity");
      Status :=
        Shaping.OpenType.Variations.Include_Axis_Map_Point
          (Map => Axis_Map,
           Point => (From_Coordinate => -16#4000#, To_Coordinate => -16#4000#),
           Result => Next_Axis_Map);
      Assert (Shaping.Results.Is_Success (Status), "axis map first point include");
      Axis_Map := Next_Axis_Map;
      Status :=
        Shaping.OpenType.Variations.Include_Axis_Map_Point
          (Map => Axis_Map,
           Point => (From_Coordinate => 0, To_Coordinate => 0),
           Result => Next_Axis_Map);
      Assert (Shaping.Results.Is_Success (Status), "axis map default point include");
      Axis_Map := Next_Axis_Map;
      Status :=
        Shaping.OpenType.Variations.Include_Axis_Map_Point
          (Map => Axis_Map,
           Point => (From_Coordinate => 16#4000#, To_Coordinate => 16#2000#),
           Result => Next_Axis_Map);
      Assert (Shaping.Results.Is_Success (Status), "axis map last point include");
      Axis_Map := Next_Axis_Map;
      Assert (Shaping.OpenType.Variations.Axis_Map_Point_Count (Axis_Map) = 3,
              "axis map point count");
      Axis_Point := Shaping.OpenType.Variations.Axis_Map_Point_At (Axis_Map, 3);
      Assert (Axis_Point.To_Coordinate = 16#2000#, "axis map point is retained");
      Status := Shaping.OpenType.Variations.Validate_Axis_Map (Axis_Map);
      Assert (Shaping.Results.Is_Success (Status), "axis map validates");
      Status :=
        Shaping.OpenType.Variations.Map_Coordinate
          (Map => Axis_Map,
           Coordinate => 16#2000#,
           Mapped => Mapped);
      Assert (Shaping.Results.Is_Success (Status), "axis map midpoint evaluates");
      Assert (Mapped = 16#1000#, "axis map midpoint interpolation");
      Status :=
        Shaping.OpenType.Variations.Map_Coordinate
          (Map => Axis_Map,
           Coordinate => 16#4000#,
           Mapped => Mapped);
      Assert (Shaping.Results.Is_Success (Status), "axis map endpoint evaluates");
      Assert (Mapped = 16#2000#, "axis map endpoint mapping");
      Status :=
        Shaping.OpenType.Variations.Include_Axis_Map_Point
          (Map => Axis_Map,
           Point => (From_Coordinate => 16#1000#, To_Coordinate => 16#3000#),
           Result => Next_Axis_Map);
      Assert (Shaping.Results.Is_Success (Status), "axis map invalid point appends");
      Status := Shaping.OpenType.Variations.Validate_Axis_Map (Next_Axis_Map);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "axis map rejects unsorted point");
      Axis_Map := Shaping.OpenType.Variations.Empty_Axis_Map;
      for Point_Index in 1 .. Shaping.OpenType.Variations.Max_Axis_Map_Points loop
         Status :=
           Shaping.OpenType.Variations.Include_Axis_Map_Point
             (Map => Axis_Map,
              Point =>
                (From_Coordinate => Shaping.OpenType.Variations.Normalized_Coordinate
                   (-16#4000# + Point_Index),
                 To_Coordinate => 0),
              Result => Next_Axis_Map);
         Assert (Shaping.Results.Is_Success (Status), "axis map fills bounded points");
         Axis_Map := Next_Axis_Map;
      end loop;
      Status :=
        Shaping.OpenType.Variations.Include_Axis_Map_Point
          (Map => Axis_Map,
           Point => (From_Coordinate => 16#4000#, To_Coordinate => 0),
           Result => Next_Axis_Map);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "axis map rejects over-capacity point");
      Delta_Map := Shaping.OpenType.Variations.Empty_Delta_Set_Index_Map;
      Assert (Shaping.OpenType.Variations.Delta_Set_Index_Count (Delta_Map) = 0,
              "delta-set index map starts empty");
      Status :=
        Shaping.OpenType.Variations.Include_Delta_Set_Index
          (Map => Delta_Map,
           Value => (Outer_Index => 2, Inner_Index => 3),
           Result => Next_Delta_Map);
      Assert (Shaping.Results.Is_Success (Status), "delta-set index include succeeds");
      Delta_Map := Next_Delta_Map;
      Assert (Shaping.OpenType.Variations.Delta_Set_Index_Count (Delta_Map) = 1,
              "delta-set index count");
      Delta_Index := Shaping.OpenType.Variations.Delta_Set_Index_At (Delta_Map, 1);
      Assert (Delta_Index.Outer_Index = 2, "delta-set outer index retained");
      Assert (Delta_Index.Inner_Index = 3, "delta-set inner index retained");
      for Delta_Map_Index in 2 .. Shaping.OpenType.Variations.Max_Delta_Set_Index_Map_Entries loop
         Status :=
           Shaping.OpenType.Variations.Include_Delta_Set_Index
             (Map => Delta_Map,
              Value => (Outer_Index => Delta_Map_Index, Inner_Index => 0),
              Result => Next_Delta_Map);
         Assert (Shaping.Results.Is_Success (Status), "delta-set index map fills entries");
         Delta_Map := Next_Delta_Map;
      end loop;
      Status :=
        Shaping.OpenType.Variations.Include_Delta_Set_Index
          (Map => Delta_Map,
           Value => (Outer_Index => 65, Inner_Index => 0),
           Result => Next_Delta_Map);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "delta-set index map rejects over-capacity entry");
      Assert (Shaping.OpenType.Variations.Delta_Set_Index_Count (Next_Delta_Map) = 0,
              "delta-set index map capacity failure clears result");
      Condition :=
        (Axis_Tag => Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'g', 'h', 't')),
         Minimum => 0,
         Maximum => 16#4000#);
      Status := Shaping.OpenType.Variations.Validate_Feature_Variation_Condition (Condition);
      Assert (Shaping.Results.Is_Success (Status), "feature variation condition validates");
      Assert
        (Shaping.OpenType.Variations.Matches_Feature_Variation_Condition
           (Condition => Condition,
            Axis_Tag => Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'g', 'h', 't')),
            Coordinate => 16#2000#),
         "feature variation condition matches");
      Assert
        (not Shaping.OpenType.Variations.Matches_Feature_Variation_Condition
           (Condition => Condition,
            Axis_Tag => Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'd', 't', 'h')),
            Coordinate => 16#2000#),
         "feature variation condition rejects other axis");
      Condition_Set := Shaping.OpenType.Variations.Empty_Feature_Variation_Condition_Set;
      Status :=
        Shaping.OpenType.Variations.Include_Feature_Variation_Condition
          (Conditions => Condition_Set,
           Condition => Condition,
           Result => Next_Condition_Set);
      Assert (Shaping.Results.Is_Success (Status), "feature variation condition include");
      Condition_Set := Next_Condition_Set;
      Assert
        (Shaping.OpenType.Variations.Feature_Variation_Condition_Count (Condition_Set) = 1,
         "feature variation condition count");
      Condition := Shaping.OpenType.Variations.Feature_Variation_Condition_At (Condition_Set, 1);
      Assert (Condition.Maximum = 16#4000#, "feature variation condition retained");
      Status :=
        Shaping.OpenType.Variations.Include_Feature_Variation_Condition
          (Conditions => Condition_Set,
           Condition =>
             (Axis_Tag => Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('b', 'a', 'd', ' ')),
              Minimum => 16#4000#,
              Maximum => 0),
           Result => Next_Condition_Set);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "feature variation condition rejects invalid range");
      Assert
        (Shaping.OpenType.Variations.Feature_Variation_Condition_Count (Next_Condition_Set) = 0,
         "invalid feature variation condition clears result");
      for Condition_Index in 2 .. Shaping.OpenType.Variations.Max_Feature_Variation_Conditions loop
         Status :=
           Shaping.OpenType.Variations.Include_Feature_Variation_Condition
             (Conditions => Condition_Set,
              Condition => Condition,
              Result => Next_Condition_Set);
         Assert (Shaping.Results.Is_Success (Status), "feature variation condition set fills");
         Condition_Set := Next_Condition_Set;
      end loop;
      Status :=
        Shaping.OpenType.Variations.Include_Feature_Variation_Condition
          (Conditions => Condition_Set,
           Condition => Condition,
           Result => Next_Condition_Set);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "feature variation condition set rejects over-capacity condition");
      Assert
        (Shaping.OpenType.Variations.Feature_Variation_Condition_Count (Next_Condition_Set) = 0,
         "feature variation condition capacity failure clears result");

      declare
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (Fvar_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "fvar major");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "fvar minor");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16);
         Assert (Shaping.Results.Is_Success (Status), "fvar axes offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "fvar reserved");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "fvar axis count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 20);
         Assert (Shaping.Results.Is_Success (Status), "fvar axis size");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "fvar instance count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "fvar instance size");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#7767_6874#);
         Assert (Shaping.Results.Is_Success (Status), "fvar axis tag");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0064_0000#);
         Assert (Shaping.Results.Is_Success (Status), "fvar min value");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0190_0000#);
         Assert (Shaping.Results.Is_Success (Status), "fvar default value");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0384_0000#);
         Assert (Shaping.Results.Is_Success (Status), "fvar max value");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "fvar flags");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 256);
         Assert (Shaping.Results.Is_Success (Status), "fvar name id");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 36, "fvar fixture length");
      end;

      Status :=
        Shaping.Generated.OpenType_Fvar.Read
          (View => Shaping.Internal.Byte_Views.Borrow (Fvar_Data'Unchecked_Access),
           Table => Fvar_Table);
      Assert (Shaping.Results.Is_Success (Status), "generated fvar reads");
      Assert (Shaping.Generated.OpenType_Fvar.Axis_Count (Fvar_Table) = 1,
              "generated fvar axis count");
      Fvar_Axis := Shaping.Generated.OpenType_Fvar.Axis (Fvar_Table, 1);
      Assert (Fvar_Axis.Tag = Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'g', 'h', 't')),
              "generated fvar axis tag");
      Assert (Fvar_Axis.Minimum = 100, "generated fvar min");
      Assert (Fvar_Axis.Default = 400, "generated fvar default");
      Assert (Fvar_Axis.Maximum = 900, "generated fvar max");
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Single_Table
          (Output => Fvar_Font_Data'Unchecked_Access,
           Table_Tag => 16#6676_6172#,
           Payload => Fvar_Data,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "public fvar sfnt builds");
      Status := Shaping.Faces.From_Owned_Bytes (Fvar_Font_Data'Unchecked_Access, Fvar_Face);
      Assert (Shaping.Results.Is_Success (Status), "public fvar face validates");
      Status := Shaping.Faces.Fvar_Axis_Count (Fvar_Face, 0, Public_Axis_Count);
      Assert (Shaping.Results.Is_Success (Status), "public fvar axis count reads");
      Assert (Public_Axis_Count = 1, "public fvar axis count");
      Status := Shaping.Faces.Fvar_Axis (Fvar_Face, 0, 1, Fvar_Axis);
      Assert (Shaping.Results.Is_Success (Status), "public fvar axis reads");
      Assert (Fvar_Axis.Tag = Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'g', 'h', 't')),
              "public fvar axis tag");
      Assert (Fvar_Axis.Default = 400, "public fvar default");
      declare
         Fvar_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
         Fvar_WOFF_Data : aliased Shaping.Byte_Array := [1 .. 160 => 0];
      begin
         Fvar_WOFF_Payload (1 .. Fvar_Data'Length) := Fvar_Data;
         Build_Compressed_WOFF_Single_Table
           (Output => Fvar_WOFF_Data'Unchecked_Access,
            Table_Tag => 16#6676_6172#,
            Payload => Fvar_WOFF_Payload,
            Written => Written,
            Status => Status);
         Assert (Shaping.Results.Is_Success (Status), "public fvar compressed WOFF builds");
         Status := Shaping.Faces.From_Owned_Bytes (Fvar_WOFF_Data'Unchecked_Access, Fvar_Face);
         Assert (Shaping.Results.Is_Success (Status), "public fvar compressed WOFF face validates");
         Status := Shaping.Faces.Fvar_Axis (Fvar_Face, 0, 1, Fvar_Axis);
         Assert (Shaping.Results.Is_Success (Status), "public fvar reads compressed WOFF");
         Assert (Fvar_Axis.Default = 400, "public fvar compressed WOFF default");
      end;
      Status := Shaping.Faces.Fvar_Axis (Fvar_Face, 0, 2, Fvar_Axis);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "public fvar rejects axis index");
      Assert (Fvar_Axis.Tag = Shaping.Tags.Axis_Tag'(1 => 0, 2 => 0, 3 => 0, 4 => 0),
              "public fvar rejected axis clears");

      Broken_Fvar_Data := Fvar_Data;
      Broken_Fvar_Data (29) := 16#00#;
      Status :=
        Shaping.Generated.OpenType_Fvar.Read
          (View => Shaping.Internal.Byte_Views.Borrow (Broken_Fvar_Data'Unchecked_Access),
           Table => Fvar_Table);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
              "generated fvar rejects invalid axis");
      Assert (Shaping.Generated.OpenType_Fvar.Axis_Count (Fvar_Table) = 0,
              "failed generated fvar clears output");

      declare
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (Avar_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "avar major");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "avar minor");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "avar reserved");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "avar axis count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 3);
         Assert (Shaping.Results.Is_Success (Status), "avar point count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#C000#);
         Assert (Shaping.Results.Is_Success (Status), "avar first from");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#C000#);
         Assert (Shaping.Results.Is_Success (Status), "avar first to");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "avar default from");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "avar default to");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#4000#);
         Assert (Shaping.Results.Is_Success (Status), "avar last from");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#2000#);
         Assert (Shaping.Results.Is_Success (Status), "avar last to");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 22, "avar fixture length");
      end;

      Status :=
        Shaping.Generated.OpenType_Avar.Read
          (View => Shaping.Internal.Byte_Views.Borrow (Avar_Data'Unchecked_Access),
           Table => Avar_Table);
      Assert (Shaping.Results.Is_Success (Status), "generated avar reads");
      Assert (Shaping.Generated.OpenType_Avar.Axis_Count (Avar_Table) = 1,
              "generated avar axis count");
      Axis_Map := Shaping.Generated.OpenType_Avar.Axis_Map (Avar_Table, 1);
      Status :=
        Shaping.OpenType.Variations.Map_Coordinate
          (Map => Axis_Map,
           Coordinate => 16#2000#,
           Mapped => Mapped);
      Assert (Shaping.Results.Is_Success (Status), "generated avar map evaluates");
      Assert (Mapped = 16#1000#, "generated avar midpoint mapping");
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Single_Table
          (Output => Avar_Font_Data'Unchecked_Access,
           Table_Tag => 16#6176_6172#,
           Payload => Avar_Data,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "public avar sfnt builds");
      Status := Shaping.Faces.From_Owned_Bytes (Avar_Font_Data'Unchecked_Access, Avar_Face);
      Assert (Shaping.Results.Is_Success (Status), "public avar face validates");
      Status := Shaping.Faces.Avar_Axis_Count (Avar_Face, 0, Public_Avar_Axis_Count);
      Assert (Shaping.Results.Is_Success (Status), "public avar axis count reads");
      Assert (Public_Avar_Axis_Count = 1, "public avar axis count");
      Status := Shaping.Faces.Avar_Axis_Map (Avar_Face, 0, 1, Axis_Map);
      Assert (Shaping.Results.Is_Success (Status), "public avar axis map reads");
      Status :=
        Shaping.OpenType.Variations.Map_Coordinate
          (Map => Axis_Map,
           Coordinate => 16#2000#,
           Mapped => Mapped);
      Assert (Shaping.Results.Is_Success (Status), "public avar map evaluates");
      Assert (Mapped = 16#1000#, "public avar midpoint mapping");
      declare
         Avar_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
         Avar_WOFF_Data : aliased Shaping.Byte_Array := [1 .. 160 => 0];
      begin
         Avar_WOFF_Payload (1 .. Avar_Data'Length) := Avar_Data;
         Build_Compressed_WOFF_Single_Table
           (Output => Avar_WOFF_Data'Unchecked_Access,
            Table_Tag => 16#6176_6172#,
            Payload => Avar_WOFF_Payload,
            Written => Written,
            Status => Status);
         Assert (Shaping.Results.Is_Success (Status), "public avar compressed WOFF builds");
         Status := Shaping.Faces.From_Owned_Bytes (Avar_WOFF_Data'Unchecked_Access, Avar_Face);
         Assert (Shaping.Results.Is_Success (Status), "public avar compressed WOFF face validates");
         Status := Shaping.Faces.Avar_Axis_Map (Avar_Face, 0, 1, Axis_Map);
         Assert (Shaping.Results.Is_Success (Status), "public avar reads compressed WOFF");
         Status :=
           Shaping.OpenType.Variations.Map_Coordinate
             (Map => Axis_Map,
              Coordinate => 16#2000#,
              Mapped => Mapped);
         Assert (Shaping.Results.Is_Success (Status), "public avar compressed WOFF evaluates");
         Assert (Mapped = 16#1000#, "public avar compressed WOFF midpoint mapping");
      end;
      Status := Shaping.Faces.Avar_Axis_Map (Avar_Face, 0, 2, Axis_Map);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "public avar rejects axis index");
      Assert (Shaping.OpenType.Variations.Axis_Map_Point_Count (Axis_Map) = 0,
              "public avar rejected axis map clears");

      Broken_Avar_Data := Avar_Data;
      Broken_Avar_Data (11) := 16#20#;
      Broken_Avar_Data (12) := 16#00#;
      Status :=
        Shaping.Generated.OpenType_Avar.Read
          (View => Shaping.Internal.Byte_Views.Borrow (Broken_Avar_Data'Unchecked_Access),
           Table => Avar_Table);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
              "generated avar rejects unsorted map");
      Assert (Shaping.Generated.OpenType_Avar.Axis_Count (Avar_Table) = 0,
              "failed generated avar clears output");

      declare
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (Mvar_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "mvar major");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "mvar minor");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "mvar reserved");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 8);
         Assert (Shaping.Results.Is_Success (Status), "mvar value record size");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "mvar value record count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 20);
         Assert (Shaping.Results.Is_Success (Status), "mvar item store offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#6861_7363#);
         Assert (Shaping.Results.Is_Success (Status), "mvar value tag");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "mvar outer index");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 3);
         Assert (Shaping.Results.Is_Success (Status), "mvar inner index");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 20, "mvar fixture length");
      end;

      Status :=
        Shaping.Generated.OpenType_Mvar.Read
          (View => Shaping.Internal.Byte_Views.Borrow (Mvar_Data'Unchecked_Access),
           Table => Mvar_Table);
      Assert (Shaping.Results.Is_Success (Status), "generated mvar reads");
      Assert (Shaping.Generated.OpenType_Mvar.Value_Record_Count (Mvar_Table) = 1,
              "generated mvar value count");
      Assert
        (Shaping.Generated.OpenType_Mvar.Item_Variation_Store_Offset (Mvar_Table) = 20,
         "generated mvar item store offset");
      Mvar_Record := Shaping.Generated.OpenType_Mvar.Value_Record (Mvar_Table, 1);
      Assert
        (Mvar_Record.Value_Tag
         = Shaping.Tags.Variation_Value_Tag (Shaping.Tags.Make ('h', 'a', 's', 'c')),
         "generated mvar value tag");
      Assert (Mvar_Record.Delta_Set_Outer_Index = 2, "generated mvar outer index");
      Assert (Mvar_Record.Delta_Set_Inner_Index = 3, "generated mvar inner index");
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Single_Table
          (Output => Mvar_Font_Data'Unchecked_Access,
           Table_Tag => 16#4D56_4152#,
           Payload => Mvar_Data,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "public mvar sfnt builds");
      Status := Shaping.Faces.From_Owned_Bytes (Mvar_Font_Data'Unchecked_Access, Mvar_Face);
      Assert (Shaping.Results.Is_Success (Status), "public mvar face validates");
      Status := Shaping.Faces.MVAR_Value_Record_Count (Mvar_Face, 0, Public_Mvar_Count);
      Assert (Shaping.Results.Is_Success (Status), "public mvar value count reads");
      Assert (Public_Mvar_Count = 1, "public mvar value count");
      Status :=
        Shaping.Faces.MVAR_Item_Variation_Store_Offset
          (Mvar_Face, 0, Public_Mvar_Offset);
      Assert (Shaping.Results.Is_Success (Status), "public mvar item store offset reads");
      Assert (Public_Mvar_Offset = 20, "public mvar item store offset");
      Status := Shaping.Faces.MVAR_Value_Record (Mvar_Face, 0, 1, Public_Mvar_Record);
      Assert (Shaping.Results.Is_Success (Status), "public mvar value record reads");
      Assert
        (Public_Mvar_Record.Value_Tag
         = Shaping.Tags.Variation_Value_Tag (Shaping.Tags.Make ('h', 'a', 's', 'c')),
         "public mvar value tag");
      Assert (Public_Mvar_Record.Delta_Set_Outer_Index = 2,
              "public mvar outer index");
      declare
         Mvar_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
         Mvar_WOFF_Data : aliased Shaping.Byte_Array := [1 .. 160 => 0];
      begin
         Mvar_WOFF_Payload (1 .. Mvar_Data'Length) := Mvar_Data;
         Build_Compressed_WOFF_Single_Table
           (Output => Mvar_WOFF_Data'Unchecked_Access,
            Table_Tag => 16#4D56_4152#,
            Payload => Mvar_WOFF_Payload,
            Written => Written,
            Status => Status);
         Assert (Shaping.Results.Is_Success (Status), "public mvar compressed WOFF builds");
         Status := Shaping.Faces.From_Owned_Bytes (Mvar_WOFF_Data'Unchecked_Access, Mvar_Face);
         Assert (Shaping.Results.Is_Success (Status), "public mvar compressed WOFF face validates");
         Status := Shaping.Faces.MVAR_Value_Record (Mvar_Face, 0, 1, Public_Mvar_Record);
         Assert (Shaping.Results.Is_Success (Status), "public mvar reads compressed WOFF");
         Assert (Public_Mvar_Record.Delta_Set_Outer_Index = 2,
                 "public mvar compressed WOFF outer index");
      end;
      Status := Shaping.Faces.MVAR_Value_Record (Mvar_Face, 0, 2, Public_Mvar_Record);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "public mvar rejects value index");
      Assert (Public_Mvar_Record.Delta_Set_Outer_Index = 0,
              "public mvar rejected record clears");

      Broken_Mvar_Data := Mvar_Data;
      Broken_Mvar_Data (8) := 7;
      Status :=
        Shaping.Generated.OpenType_Mvar.Read
          (View => Shaping.Internal.Byte_Views.Borrow (Broken_Mvar_Data'Unchecked_Access),
           Table => Mvar_Table);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
              "generated mvar rejects short record size");
      Assert (Shaping.Generated.OpenType_Mvar.Value_Record_Count (Mvar_Table) = 0,
              "failed generated mvar clears output");

      declare
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (Hvar_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "hvar major");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "hvar minor");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 20);
         Assert (Shaping.Results.Is_Success (Status), "hvar item store offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "hvar advance width offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "hvar left side bearing offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "hvar right side bearing offset");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 20, "hvar fixture length");
      end;

      Status :=
        Shaping.Generated.OpenType_Hvar.Read
          (View => Shaping.Internal.Byte_Views.Borrow (Hvar_Data'Unchecked_Access),
           Table => Hvar_Table);
      Assert (Shaping.Results.Is_Success (Status), "generated hvar reads");
      Assert
        (Shaping.Generated.OpenType_Hvar.Item_Variation_Store_Offset (Hvar_Table) = 20,
         "generated hvar item store offset");
      Assert
        (Shaping.Generated.OpenType_Hvar.Advance_Width_Mapping_Offset (Hvar_Table) = 0,
         "generated hvar advance width offset");
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Single_Table
          (Output => Hvar_Font_Data'Unchecked_Access,
           Table_Tag => 16#4856_4152#,
           Payload => Hvar_Data,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "public hvar sfnt builds");
      Status := Shaping.Faces.From_Owned_Bytes (Hvar_Font_Data'Unchecked_Access, Hvar_Face);
      Assert (Shaping.Results.Is_Success (Status), "public hvar face validates");
      Status := Shaping.Faces.HVAR_Directory (Hvar_Face, 0, Public_Hvar_Directory);
      Assert (Shaping.Results.Is_Success (Status), "public hvar directory reads");
      Assert (Public_Hvar_Directory.Item_Variation_Store_Offset = 20,
              "public hvar item store offset");
      Assert (Public_Hvar_Directory.Advance_Width_Mapping_Offset = 0,
              "public hvar advance width offset");
      declare
         Hvar_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
         Hvar_WOFF_Data : aliased Shaping.Byte_Array := [1 .. 160 => 0];
      begin
         Hvar_WOFF_Payload (1 .. Hvar_Data'Length) := Hvar_Data;
         Build_Compressed_WOFF_Single_Table
           (Output => Hvar_WOFF_Data'Unchecked_Access,
            Table_Tag => 16#4856_4152#,
            Payload => Hvar_WOFF_Payload,
            Written => Written,
            Status => Status);
         Assert (Shaping.Results.Is_Success (Status), "public hvar compressed WOFF builds");
         Status := Shaping.Faces.From_Owned_Bytes (Hvar_WOFF_Data'Unchecked_Access, Hvar_Face);
         Assert (Shaping.Results.Is_Success (Status), "public hvar compressed WOFF face validates");
         Status := Shaping.Faces.HVAR_Directory (Hvar_Face, 0, Public_Hvar_Directory);
         Assert (Shaping.Results.Is_Success (Status), "public hvar reads compressed WOFF");
         Assert (Public_Hvar_Directory.Item_Variation_Store_Offset = 20,
                 "public hvar compressed WOFF item store offset");
      end;
      Broken_Hvar_Data := Hvar_Data;
      Broken_Hvar_Data (8) := 21;
      Status :=
        Shaping.Generated.OpenType_Hvar.Read
          (View => Shaping.Internal.Byte_Views.Borrow (Broken_Hvar_Data'Unchecked_Access),
           Table => Hvar_Table);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
              "generated hvar rejects out-of-bounds offset");
      Assert
        (Shaping.Generated.OpenType_Hvar.Item_Variation_Store_Offset (Hvar_Table) = 0,
         "failed generated hvar clears output");

      declare
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (Vvar_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "vvar major");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "vvar minor");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 24);
         Assert (Shaping.Results.Is_Success (Status), "vvar item store offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "vvar advance height offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "vvar top side bearing offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "vvar bottom side bearing offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "vvar vertical origin offset");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 24, "vvar fixture length");
      end;

      Status :=
        Shaping.Generated.OpenType_Vvar.Read
          (View => Shaping.Internal.Byte_Views.Borrow (Vvar_Data'Unchecked_Access),
           Table => Vvar_Table);
      Assert (Shaping.Results.Is_Success (Status), "generated vvar reads");
      Assert
        (Shaping.Generated.OpenType_Vvar.Item_Variation_Store_Offset (Vvar_Table) = 24,
         "generated vvar item store offset");
      Assert
        (Shaping.Generated.OpenType_Vvar.Vertical_Origin_Mapping_Offset (Vvar_Table) = 0,
         "generated vvar vertical origin offset");
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Single_Table
          (Output => Vvar_Font_Data'Unchecked_Access,
           Table_Tag => 16#5656_4152#,
           Payload => Vvar_Data,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "public vvar sfnt builds");
      Status := Shaping.Faces.From_Owned_Bytes (Vvar_Font_Data'Unchecked_Access, Vvar_Face);
      Assert (Shaping.Results.Is_Success (Status), "public vvar face validates");
      Status := Shaping.Faces.VVAR_Directory (Vvar_Face, 0, Public_Vvar_Directory);
      Assert (Shaping.Results.Is_Success (Status), "public vvar directory reads");
      Assert (Public_Vvar_Directory.Item_Variation_Store_Offset = 24,
              "public vvar item store offset");
      Assert (Public_Vvar_Directory.Vertical_Origin_Mapping_Offset = 0,
              "public vvar vertical origin offset");
      declare
         Vvar_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
         Vvar_WOFF_Data : aliased Shaping.Byte_Array := [1 .. 160 => 0];
      begin
         Vvar_WOFF_Payload (1 .. Vvar_Data'Length) := Vvar_Data;
         Build_Compressed_WOFF_Single_Table
           (Output => Vvar_WOFF_Data'Unchecked_Access,
            Table_Tag => 16#5656_4152#,
            Payload => Vvar_WOFF_Payload,
            Written => Written,
            Status => Status);
         Assert (Shaping.Results.Is_Success (Status), "public vvar compressed WOFF builds");
         Status := Shaping.Faces.From_Owned_Bytes (Vvar_WOFF_Data'Unchecked_Access, Vvar_Face);
         Assert (Shaping.Results.Is_Success (Status), "public vvar compressed WOFF face validates");
         Status := Shaping.Faces.VVAR_Directory (Vvar_Face, 0, Public_Vvar_Directory);
         Assert (Shaping.Results.Is_Success (Status), "public vvar reads compressed WOFF");
         Assert (Public_Vvar_Directory.Item_Variation_Store_Offset = 24,
                 "public vvar compressed WOFF item store offset");
      end;
      Broken_Vvar_Data := Vvar_Data;
      Broken_Vvar_Data (8) := 25;
      Status :=
        Shaping.Generated.OpenType_Vvar.Read
          (View => Shaping.Internal.Byte_Views.Borrow (Broken_Vvar_Data'Unchecked_Access),
           Table => Vvar_Table);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
              "generated vvar rejects out-of-bounds offset");
      Assert
        (Shaping.Generated.OpenType_Vvar.Item_Variation_Store_Offset (Vvar_Table) = 0,
         "failed generated vvar clears output");

      declare
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (Gvar_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "gvar major");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "gvar minor");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "gvar axis count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "gvar shared tuple count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 20);
         Assert (Shaping.Results.Is_Success (Status), "gvar shared tuple offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "gvar glyph count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "gvar flags");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 24);
         Assert (Shaping.Results.Is_Success (Status), "gvar glyph data offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "gvar shared tuple bytes");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "gvar glyph data bytes");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 28, "gvar fixture length");
      end;

      Status :=
        Shaping.Generated.OpenType_Gvar.Read
          (View => Shaping.Internal.Byte_Views.Borrow (Gvar_Data'Unchecked_Access),
           Table => Gvar_Table);
      Assert (Shaping.Results.Is_Success (Status), "generated gvar reads");
      Assert (Shaping.Generated.OpenType_Gvar.Axis_Count (Gvar_Table) = 1,
              "generated gvar axis count");
      Assert (Shaping.Generated.OpenType_Gvar.Shared_Tuple_Count (Gvar_Table) = 1,
              "generated gvar shared tuple count");
      Assert (Shaping.Generated.OpenType_Gvar.Glyph_Count (Gvar_Table) = 2,
              "generated gvar glyph count");
      Assert (Shaping.Generated.OpenType_Gvar.Flags (Gvar_Table) = 1,
              "generated gvar flags");
      Assert (Shaping.Generated.OpenType_Gvar.Shared_Tuple_Offset (Gvar_Table) = 20,
              "generated gvar shared tuple offset");
      Assert
        (Shaping.Generated.OpenType_Gvar.Glyph_Variation_Data_Offset (Gvar_Table) = 24,
         "generated gvar glyph variation offset");
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Single_Table
          (Output => Gvar_Font_Data'Unchecked_Access,
           Table_Tag => 16#6776_6172#,
           Payload => Gvar_Data,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "public gvar sfnt builds");
      Status := Shaping.Faces.From_Owned_Bytes (Gvar_Font_Data'Unchecked_Access, Gvar_Face);
      Assert (Shaping.Results.Is_Success (Status), "public gvar face validates");
      Status := Shaping.Faces.GVAR_Directory (Gvar_Face, 0, Public_Gvar_Directory);
      Assert (Shaping.Results.Is_Success (Status), "public gvar directory reads");
      Assert (Public_Gvar_Directory.Axis_Count = 1, "public gvar axis count");
      Assert (Public_Gvar_Directory.Shared_Tuple_Count = 1,
              "public gvar shared tuple count");
      Assert (Public_Gvar_Directory.Glyph_Count = 2, "public gvar glyph count");
      Assert (Public_Gvar_Directory.Shared_Tuple_Offset = 20,
              "public gvar shared tuple offset");
      Assert (Public_Gvar_Directory.Glyph_Variation_Data_Offset = 24,
              "public gvar glyph variation offset");
      declare
         Gvar_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
         Gvar_WOFF_Data : aliased Shaping.Byte_Array := [1 .. 160 => 0];
      begin
         Gvar_WOFF_Payload (1 .. Gvar_Data'Length) := Gvar_Data;
         Build_Compressed_WOFF_Single_Table
           (Output => Gvar_WOFF_Data'Unchecked_Access,
            Table_Tag => 16#6776_6172#,
            Payload => Gvar_WOFF_Payload,
            Written => Written,
            Status => Status);
         Assert (Shaping.Results.Is_Success (Status), "public gvar compressed WOFF builds");
         Status := Shaping.Faces.From_Owned_Bytes (Gvar_WOFF_Data'Unchecked_Access, Gvar_Face);
         Assert (Shaping.Results.Is_Success (Status), "public gvar compressed WOFF face validates");
         Status := Shaping.Faces.GVAR_Directory (Gvar_Face, 0, Public_Gvar_Directory);
         Assert (Shaping.Results.Is_Success (Status), "public gvar reads compressed WOFF");
         Assert (Public_Gvar_Directory.Glyph_Variation_Data_Offset = 24,
                 "public gvar compressed WOFF glyph variation offset");
      end;

      Broken_Gvar_Data := Gvar_Data;
      Broken_Gvar_Data (12) := 0;
      Status :=
        Shaping.Generated.OpenType_Gvar.Read
          (View => Shaping.Internal.Byte_Views.Borrow (Broken_Gvar_Data'Unchecked_Access),
           Table => Gvar_Table);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
              "generated gvar rejects missing shared tuple offset");
      Assert (Shaping.Generated.OpenType_Gvar.Axis_Count (Gvar_Table) = 0,
              "failed generated gvar clears output");
   end;

   declare
      CPAL_Data : aliased Shaping.Byte_Array := [1 .. 24 => 0];
      CPAL_V1_Data : aliased Shaping.Byte_Array := [1 .. 44 => 0];
      Broken_CPAL_Data : aliased Shaping.Byte_Array := [1 .. 24 => 0];
      CPAL_Font_Data : aliased Shaping.Byte_Array := [1 .. 52 => 0];
      CPAL_V1_Font_Data : aliased Shaping.Byte_Array := [1 .. 72 => 0];
      CPAL_Table : Shaping.Generated.OpenType_CPAL.CPAL_Table;
      Color : Shaping.OpenType.Color.Palette_Color;
      Override_Color_Value : Shaping.OpenType.Color.Palette_Color;
      Overrides : Shaping.OpenType.Color.Palette_Overrides :=
        Shaping.OpenType.Color.Default_Palette_Overrides;
      Updated_Overrides : Shaping.OpenType.Color.Palette_Overrides :=
        Shaping.OpenType.Color.Default_Palette_Overrides;
      Palette_Metadata : Shaping.OpenType.Color.Palette_Metadata;
      Palette_Label : Shaping.OpenType.Names.Name_ID;
      CPAL_Face : Shaping.Faces.Face;
      Palette_Count : Natural;
      Palette_Entry_Count : Natural;
      COLR_Data : aliased Shaping.Byte_Array := [1 .. 28 => 0];
      Broken_COLR_Data : aliased Shaping.Byte_Array := [1 .. 28 => 0];
      COLR_Font_Data : aliased Shaping.Byte_Array := [1 .. 56 => 0];
      COLR_V1_Data : aliased Shaping.Byte_Array := [1 .. 64 => 0];
      COLR_V1_Var_Data : aliased Shaping.Byte_Array := [1 .. 75 => 0];
      Broken_COLR_V1_Data : aliased Shaping.Byte_Array := [1 .. 64 => 0];
      COLR_Table : Shaping.Generated.OpenType_COLR.COLR_Table;
      Layer : Shaping.OpenType.Color.COLR_V0_Layer;
      COLR_Face : Shaping.Faces.Face;
      Public_Layer_Count : Natural;
      COLR_V1_Font_Data : aliased Shaping.Byte_Array := [1 .. 112 => 0];
      COLR_V1_Face : Shaping.Faces.Face;
      Public_Paint_Count : Natural;
      Public_Paint_Index : Shaping.Paint_Node_Index;
      Paint_Node : Shaping.OpenType.Color.Paint_Node;
      Paint_Visitor : Counting_Paint_Visitor;
      Stopping_Paint_Visitor : Counting_Paint_Visitor;
      Visited_Paints : Natural;
      Public_Clip_Count : Natural;
      Clip_Box : Shaping.OpenType.Color.Clip_Box;
      Variation_Directory : Shaping.OpenType.Color.COLR_V1_Variation_Directory;
      Delta_Set : Shaping.OpenType.Variations.Delta_Set_Index;
      Delta_Set_Count : Natural;
      Item_Variation_Axis_Count : Natural;
      Item_Variation_Region_Count : Natural;
      Item_Variation_Data_Count : Natural;
      Variable_Value : Shaping.OpenType.Color.Variable_Value;
      CBLC_Data : aliased Shaping.Byte_Array := [1 .. 56 => 0];
      Broken_CBLC_Data : aliased Shaping.Byte_Array := [1 .. 56 => 0];
      CBLC_Font_Data : aliased Shaping.Byte_Array := [1 .. 84 => 0];
      CBLC_Table : Shaping.Generated.OpenType_CBLC.CBLC_Table;
      CBLC_Face : Shaping.Faces.Face;
      CBLC_Strike_Count : Natural;
      Maxp_Data : aliased Shaping.Byte_Array := [1 .. 8 => 0];
      Dummy_Data : aliased Shaping.Byte_Array := [1 .. 64 => 0];
      Sbix_Data : aliased Shaping.Byte_Array := [1 .. 40 => 0];
      Broken_Sbix_Data : aliased Shaping.Byte_Array := [1 .. 40 => 0];
      Sbix_Font_Data : aliased Shaping.Byte_Array := [1 .. 96 => 0];
      Sbix_Table : Shaping.Generated.OpenType_Sbix.Sbix_Table;
      Sbix_Face : Shaping.Faces.Face;
      Sbix_Strike_Count : Natural;
      Sbix_Glyph_Record : Shaping.OpenType.Color.Bitmap_Glyph_Record;
      CBDT_Data : aliased Shaping.Byte_Array := [1 .. 8 => 0];
      Broken_CBDT_Data : aliased Shaping.Byte_Array := [1 .. 8 => 0];
      CBDT_Font_Data : aliased Shaping.Byte_Array := [1 .. 36 => 0];
      CBDT_Table : Shaping.Generated.OpenType_CBDT.CBDT_Table;
      CBDT_Face : Shaping.Faces.Face;
      Payload_Range : Shaping.OpenType.Color.Bitmap_Payload_Range;
      Payload_View : Shaping.Faces.Table_View;
      Payload_Byte : Shaping.Byte;
      Strike : Shaping.OpenType.Color.Bitmap_Strike;
      SVG_Data : aliased Shaping.Byte_Array := [1 .. 32 => 0];
      Broken_SVG_Data : aliased Shaping.Byte_Array := [1 .. 32 => 0];
      SVG_Font_Data : aliased Shaping.Byte_Array := [1 .. 60 => 0];
      SVG_Table : Shaping.Generated.OpenType_SVG.SVG_Table;
      SVG_Range : Shaping.OpenType.Color.SVG_Document_Range;
      SVG_Face : Shaping.Faces.Face;
      SVG_Document_Count : Natural;
   begin
      declare
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (CPAL_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "cpal version");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "cpal entries");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "cpal palettes");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "cpal color records");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16);
         Assert (Shaping.Results.Is_Success (Status), "cpal color offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "cpal first index");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "cpal padding");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#30#);
         Assert (Shaping.Results.Is_Success (Status), "cpal blue");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#20#);
         Assert (Shaping.Results.Is_Success (Status), "cpal green");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#10#);
         Assert (Shaping.Results.Is_Success (Status), "cpal red");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#40#);
         Assert (Shaping.Results.Is_Success (Status), "cpal alpha");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#33#);
         Assert (Shaping.Results.Is_Success (Status), "cpal blue second");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#22#);
         Assert (Shaping.Results.Is_Success (Status), "cpal green second");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#11#);
         Assert (Shaping.Results.Is_Success (Status), "cpal red second");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#44#);
         Assert (Shaping.Results.Is_Success (Status), "cpal alpha second");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 24, "cpal fixture length");
      end;

      Status :=
        Shaping.Generated.OpenType_CPAL.Read
          (View => Shaping.Internal.Byte_Views.Borrow (CPAL_Data'Unchecked_Access),
           Table => CPAL_Table);
      Assert (Shaping.Results.Is_Success (Status), "generated cpal reads");
      Assert (Shaping.Generated.OpenType_CPAL.Palette_Count (CPAL_Table) = 1,
              "generated cpal palette count");
      Assert (Shaping.Generated.OpenType_CPAL.Entry_Count (CPAL_Table) = 2,
              "generated cpal entry count");
      Color := Shaping.Generated.OpenType_CPAL.Color (CPAL_Table, 1, 1);
      Assert (Color = (Red => 16#10#, Green => 16#20#, Blue => 16#30#, Alpha => 16#40#),
              "generated cpal bgra conversion");
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Single_Table
          (Output => CPAL_Font_Data'Unchecked_Access,
           Table_Tag => 16#4350_414C#,
           Payload => CPAL_Data,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "public cpal sfnt builds");
      Status := Shaping.Faces.From_Owned_Bytes (CPAL_Font_Data'Unchecked_Access, CPAL_Face);
      Assert (Shaping.Results.Is_Success (Status), "public cpal face validates");
      Status := Shaping.Faces.CPAL_Palette_Count (CPAL_Face, 0, Palette_Count);
      Assert (Shaping.Results.Is_Success (Status), "public cpal palette count reads");
      Assert (Palette_Count = 1, "public cpal palette count");
      Status := Shaping.Faces.CPAL_Entry_Count (CPAL_Face, 0, Palette_Entry_Count);
      Assert (Shaping.Results.Is_Success (Status), "public cpal entry count reads");
      Assert (Palette_Entry_Count = 2, "public cpal entry count");
      Status := Shaping.Faces.CPAL_Color (CPAL_Face, 0, 1, 2, Color);
      Assert (Shaping.Results.Is_Success (Status), "public cpal color reads");
      Assert (Color = (Red => 16#11#, Green => 16#22#, Blue => 16#33#, Alpha => 16#44#),
              "public cpal color value");
      declare
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (CPAL_V1_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 version");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 entries");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 palettes");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 color records");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 26);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 color offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 first index");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 34);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 type offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 38);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 palette label offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 40);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 entry label offset");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#60#);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 blue");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#50#);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 green");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#40#);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 red");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#70#);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 alpha");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#66#);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 blue second");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#55#);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 green second");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#44#);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 red second");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#77#);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 alpha second");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 3);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 palette type");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 300);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 palette label");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 301);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 entry label one");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 302);
         Assert (Shaping.Results.Is_Success (Status), "cpal v1 entry label two");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 44, "cpal v1 fixture length");
      end;

      Status :=
        Shaping.Generated.OpenType_CPAL.Read
          (View => Shaping.Internal.Byte_Views.Borrow (CPAL_V1_Data'Unchecked_Access),
           Table => CPAL_Table);
      Assert (Shaping.Results.Is_Success (Status), "generated cpal v1 reads");
      Assert (Shaping.Generated.OpenType_CPAL.Version (CPAL_Table) = 1,
              "generated cpal v1 version");
      Palette_Metadata := Shaping.Generated.OpenType_CPAL.Palette_Metadata (CPAL_Table, 1);
      Assert (Palette_Metadata.Type_Flags = 3, "generated cpal v1 palette type");
      Assert (Palette_Metadata.Label = 300, "generated cpal v1 palette label");
      Palette_Label := Shaping.Generated.OpenType_CPAL.Palette_Entry_Label (CPAL_Table, 2);
      Assert (Palette_Label = 302, "generated cpal v1 entry label");
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Single_Table
          (Output => CPAL_V1_Font_Data'Unchecked_Access,
           Table_Tag => 16#4350_414C#,
           Payload => CPAL_V1_Data,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "public cpal v1 sfnt builds");
      Status := Shaping.Faces.From_Owned_Bytes (CPAL_V1_Font_Data'Unchecked_Access, CPAL_Face);
      Assert (Shaping.Results.Is_Success (Status), "public cpal v1 face validates");
      Status := Shaping.Faces.CPAL_Palette_Metadata (CPAL_Face, 0, 1, Palette_Metadata);
      Assert (Shaping.Results.Is_Success (Status), "public cpal v1 metadata reads");
      Assert (Palette_Metadata.Type_Flags = 3, "public cpal v1 palette type");
      Assert (Palette_Metadata.Label = 300, "public cpal v1 palette label");
      Status := Shaping.Faces.CPAL_Palette_Entry_Label (CPAL_Face, 0, 2, Palette_Label);
      Assert (Shaping.Results.Is_Success (Status), "public cpal v1 entry label reads");
      Assert (Palette_Label = 302, "public cpal v1 entry label");
      declare
         Broken_CPAL_V1_Data : aliased Shaping.Byte_Array := CPAL_V1_Data;
      begin
         Broken_CPAL_V1_Data (23) := 16#00#;
         Broken_CPAL_V1_Data (24) := 16#00#;
         Broken_CPAL_V1_Data (25) := 16#00#;
         Broken_CPAL_V1_Data (26) := 16#40#;
         Status :=
           Shaping.Generated.OpenType_CPAL.Read
             (View => Shaping.Internal.Byte_Views.Borrow (Broken_CPAL_V1_Data'Unchecked_Access),
              Table => CPAL_Table);
         Assert
           (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
            "generated cpal v1 rejects bad entry label offset");
      end;
      declare
         CPAL_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
         CPAL_WOFF_Data : aliased Shaping.Byte_Array := [1 .. 160 => 0];
      begin
         CPAL_WOFF_Payload (1 .. CPAL_Data'Length) := CPAL_Data;
         Build_Compressed_WOFF_Single_Table
           (Output => CPAL_WOFF_Data'Unchecked_Access,
            Table_Tag => 16#4350_414C#,
            Payload => CPAL_WOFF_Payload,
            Written => Written,
            Status => Status);
         Assert (Shaping.Results.Is_Success (Status), "public cpal compressed WOFF builds");
         Status := Shaping.Faces.From_Owned_Bytes (CPAL_WOFF_Data'Unchecked_Access, CPAL_Face);
         Assert (Shaping.Results.Is_Success (Status), "public cpal compressed WOFF face validates");
         Status := Shaping.Faces.CPAL_Color (CPAL_Face, 0, 1, 2, Color);
         Assert (Shaping.Results.Is_Success (Status), "public cpal reads compressed WOFF");
         Assert (Color = (Red => 16#11#, Green => 16#22#, Blue => 16#33#, Alpha => 16#44#),
                 "public cpal compressed WOFF color value");
      end;
      Status := Shaping.Faces.CPAL_Color (CPAL_Face, 0, 2, 1, Color);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "public cpal rejects palette index");
      Assert (Color = (Red => 0, Green => 0, Blue => 0, Alpha => 0),
              "public cpal rejected color is cleared");
      Variable_Value := Shaping.OpenType.Color.Zero_Variable_Value;
      Assert (Variable_Value.Base_Value = 0, "zero variable color value base");
      Assert
        (not Shaping.OpenType.Color.Has_Variation_Index (Variable_Value),
         "zero variable color value has no variation index");
      Variable_Value :=
        (Base_Value => 16#4000#,
         Delta_Set_Outer_Index => 2,
         Delta_Set_Inner_Index => 3,
         Has_Variation => True);
      Assert
        (Shaping.OpenType.Color.Has_Variation_Index (Variable_Value),
         "variable color value exposes variation index state");
      Assert
        (Shaping.OpenType.Color.Foreground_Color (Overrides)
         = Shaping.OpenType.Color.Default_Foreground_Color,
         "default palette overrides foreground");
      Overrides :=
        Shaping.OpenType.Color.With_Foreground
          (Overrides,
           (Red => 1, Green => 2, Blue => 3, Alpha => 4));
      Assert
        (Shaping.OpenType.Color.Foreground_Color (Overrides)
         = (Red => 1, Green => 2, Blue => 3, Alpha => 4),
         "palette overrides foreground updates");
      Status :=
        Shaping.OpenType.Color.With_Override
          (Overrides,
           5,
           (Red => 10, Green => 20, Blue => 30, Alpha => 40),
           Updated_Overrides);
      Assert (Shaping.Results.Is_Success (Status), "palette override inserts");
      Overrides := Updated_Overrides;
      Assert (Shaping.OpenType.Color.Has_Override (Overrides, 5), "palette override present");
      Assert
        (Shaping.OpenType.Color.Override_Color (Overrides, 5, Override_Color_Value),
         "palette override color reads");
      Assert
        (Override_Color_Value = (Red => 10, Green => 20, Blue => 30, Alpha => 40),
         "palette override color value");
      Status :=
        Shaping.OpenType.Color.With_Override
          (Overrides,
           5,
           (Red => 11, Green => 21, Blue => 31, Alpha => 41),
           Updated_Overrides);
      Assert (Shaping.Results.Is_Success (Status), "palette override replaces");
      Overrides := Updated_Overrides;
      Assert
        (Shaping.OpenType.Color.Override_Color (Overrides, 5, Override_Color_Value),
         "replaced palette override color reads");
      Assert
        (Override_Color_Value = (Red => 11, Green => 21, Blue => 31, Alpha => 41),
         "replaced palette override color value");
      Status :=
        Shaping.OpenType.Color.With_Override
          (Overrides,
           Shaping.OpenType.Color.Foreground_Palette_Entry,
           (Red => 0, Green => 0, Blue => 0, Alpha => 0),
           Updated_Overrides);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "palette override rejects foreground sentinel");
      declare
         Full_Overrides : Shaping.OpenType.Color.Palette_Overrides :=
           Shaping.OpenType.Color.Default_Palette_Overrides;
      begin
         for Palette_Number in 1 .. Shaping.OpenType.Color.Max_Palette_Override_Entries loop
            Status :=
              Shaping.OpenType.Color.With_Override
                (Full_Overrides,
                 Shaping.Palette_Index (Palette_Number),
                 (Red => 1, Green => 2, Blue => 3, Alpha => 4),
                 Updated_Overrides);
            Assert (Shaping.Results.Is_Success (Status), "palette override fill succeeds");
            Full_Overrides := Updated_Overrides;
         end loop;

         Status :=
           Shaping.OpenType.Color.With_Override
             (Full_Overrides,
              Shaping.Palette_Index (Shaping.OpenType.Color.Max_Palette_Override_Entries + 1),
              (Red => 1, Green => 2, Blue => 3, Alpha => 4),
              Updated_Overrides);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
                 "palette override capacity failure");
      end;
      Assert (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.COLR_V0) = "COLR-v0",
              "color format colr v0 image");
      Assert (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.COLR_V1) = "COLR-v1",
              "color format colr v1 image");
      Assert (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.CPAL) = "CPAL",
              "color format cpal image");
      Assert (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.CBDT_CBLC) = "CBDT-CBLC",
              "color format cbdt cblc image");
      Assert (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.Sbix) = "sbix",
              "color format sbix image");
      Assert (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.SVG) = "SVG",
              "color format svg image");
      Assert (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.Paint_None) = "none",
              "paint none image");
      Assert (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.Paint_Layers) = "layers",
              "paint layers image");
      Assert (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.Paint_Solid) = "solid",
              "paint solid image");
      Assert
        (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.Paint_Linear_Gradient) = "linear-gradient",
         "paint linear gradient image");
      Assert
        (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.Paint_Radial_Gradient) = "radial-gradient",
         "paint radial gradient image");
      Assert
        (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.Paint_Sweep_Gradient) = "sweep-gradient",
         "paint sweep gradient image");
      Assert (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.Paint_Transform) = "transform",
              "paint transform image");
      Assert (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.Paint_Translate) = "translate",
              "paint translate image");
      Assert (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.Paint_Scale) = "scale",
              "paint scale image");
      Assert (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.Paint_Rotate) = "rotate",
              "paint rotate image");
      Assert (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.Paint_Skew) = "skew",
              "paint skew image");
      Assert (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.Paint_Composite) = "composite",
              "paint composite image");
      Assert (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.Paint_Glyph) = "glyph",
              "paint glyph image");
      Assert (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.Paint_Color_Glyph) = "color-glyph",
              "paint color glyph image");
      Assert (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.Extend_Pad) = "pad",
              "color extend pad image");
      Assert (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.Extend_Repeat) = "repeat",
              "color extend repeat image");
      Assert (Shaping.OpenType.Color.Image (Shaping.OpenType.Color.Extend_Reflect) = "reflect",
              "color extend reflect image");
      Broken_CPAL_Data := CPAL_Data;
      Broken_CPAL_Data (1) := 16#00#;
      Broken_CPAL_Data (2) := 16#01#;
      Status :=
        Shaping.Generated.OpenType_CPAL.Read
          (View => Shaping.Internal.Byte_Views.Borrow (Broken_CPAL_Data'Unchecked_Access),
           Table => CPAL_Table);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
              "generated cpal rejects unsupported version");
      Assert (Shaping.Generated.OpenType_CPAL.Palette_Count (CPAL_Table) = 0,
              "failed generated cpal clears table");

      declare
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (COLR_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr version");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr base count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 14);
         Assert (Shaping.Results.Is_Success (Status), "colr base offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 20);
         Assert (Shaping.Results.Is_Success (Status), "colr layer offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr layer count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 10);
         Assert (Shaping.Results.Is_Success (Status), "colr base glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr first layer");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr base layer count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 20);
         Assert (Shaping.Results.Is_Success (Status), "colr layer glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr layer palette");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 21);
         Assert (Shaping.Results.Is_Success (Status), "colr foreground glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#FFFF#);
         Assert (Shaping.Results.Is_Success (Status), "colr foreground sentinel");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 28, "colr fixture length");
      end;

      Status :=
        Shaping.Generated.OpenType_COLR.Read
          (View => Shaping.Internal.Byte_Views.Borrow (COLR_Data'Unchecked_Access),
           Table => COLR_Table);
      Assert (Shaping.Results.Is_Success (Status), "generated colr reads");
      Assert (Shaping.Generated.OpenType_COLR.Base_Glyph_Count (COLR_Table) = 1,
              "generated colr base count");
      Assert (Shaping.Generated.OpenType_COLR.Layer_Count (COLR_Table) = 2,
              "generated colr layer count");
      Assert (Shaping.Generated.OpenType_COLR.Base_Glyph (COLR_Table, 1) = 10,
              "generated colr base glyph");
      Assert (Shaping.Generated.OpenType_COLR.First_Layer (COLR_Table, 1) = 1,
              "generated colr first layer");
      Assert (Shaping.Generated.OpenType_COLR.Layers_For_Base (COLR_Table, 1) = 2,
              "generated colr base layers");
      Layer := Shaping.Generated.OpenType_COLR.Layer (COLR_Table, 2);
      Assert (Layer.Glyph = 21, "generated colr layer glyph");
      Assert (Shaping.OpenType.Color.Is_Foreground (Layer.Palette),
              "generated colr foreground sentinel");
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Single_Table
          (Output => COLR_Font_Data'Unchecked_Access,
           Table_Tag => 16#434F_4C52#,
           Payload => COLR_Data,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "public colr sfnt builds");
      Status := Shaping.Faces.From_Owned_Bytes (COLR_Font_Data'Unchecked_Access, COLR_Face);
      Assert (Shaping.Results.Is_Success (Status), "public colr face validates");
      Status := Shaping.Faces.COLR_V0_Layer_Count (COLR_Face, 0, 10, Public_Layer_Count);
      Assert (Shaping.Results.Is_Success (Status), "public colr layer count reads");
      Assert (Public_Layer_Count = 2, "public colr layer count");
      Status := Shaping.Faces.COLR_V0_Layer (COLR_Face, 0, 10, 2, Layer);
      Assert (Shaping.Results.Is_Success (Status), "public colr layer reads");
      Assert (Layer.Glyph = 21, "public colr layer glyph");
      Assert (Shaping.OpenType.Color.Is_Foreground (Layer.Palette),
              "public colr layer foreground");
      Status := Shaping.Faces.COLR_V0_Layer_Count (COLR_Face, 0, 99, Public_Layer_Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "public colr rejects missing base glyph");
      Assert (Public_Layer_Count = 0, "public colr rejected count clears");
      Status := Shaping.Faces.COLR_V0_Layer (COLR_Face, 0, 10, 3, Layer);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "public colr rejects layer index");
      Assert (Layer.Glyph = 0, "public colr rejected layer clears");
      Broken_COLR_Data := COLR_Data;
      Broken_COLR_Data (20) := 16#03#;
      Status :=
        Shaping.Generated.OpenType_COLR.Read
          (View => Shaping.Internal.Byte_Views.Borrow (Broken_COLR_Data'Unchecked_Access),
           Table => COLR_Table);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
              "generated colr rejects bad layer range");
      Assert (Shaping.Generated.OpenType_COLR.Base_Glyph_Count (COLR_Table) = 0,
              "failed generated colr clears table");

      declare
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (COLR_V1_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 version");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 v0 base count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 v0 base offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 v0 layer offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 v0 layer count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 34);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 base list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 44);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 layer list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 clip offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 var map offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 var store offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 base paint count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 30);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 base glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 23);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 base paint offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 layer count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 8);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 layer paint offset");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 solid format");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 3);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 solid palette");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#4000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 solid alpha");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 layers format");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 layers count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 first layer");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 63, "colr v1 fixture length");
      end;

      Status :=
        Shaping.Generated.OpenType_COLR.Read
          (View => Shaping.Internal.Byte_Views.Borrow (COLR_V1_Data'Unchecked_Access),
           Table => COLR_Table);
      Assert (Shaping.Results.Is_Success (Status), "generated colr v1 reads");
      Assert (Shaping.Generated.OpenType_COLR.Version (COLR_Table) = 1,
              "generated colr v1 version");
      Assert (Shaping.Generated.OpenType_COLR.Base_Glyph (COLR_Table, 1) = 30,
              "generated colr v1 base glyph");
      Assert (Shaping.Generated.OpenType_COLR.Paint_Count (COLR_Table) = 2,
              "generated colr v1 paint count");
      Paint_Node :=
        Shaping.Generated.OpenType_COLR.Paint
          (COLR_Table, Positive (Shaping.Generated.OpenType_COLR.Layer_Paint (COLR_Table, 1)));
      Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Solid,
              "generated colr v1 solid paint");
      Paint_Node :=
        Shaping.Generated.OpenType_COLR.Paint
          (COLR_Table, Positive (Shaping.Generated.OpenType_COLR.Base_Paint (COLR_Table, 1)));
      Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Layers,
              "generated colr v1 layers paint");
      Variation_Directory := Shaping.Generated.OpenType_COLR.Variation_Directory (COLR_Table);
      Assert (Variation_Directory.Delta_Set_Index_Map_Offset = 0,
              "generated colr v1 default var map offset");
      Assert (Variation_Directory.Item_Variation_Store_Offset = 0,
              "generated colr v1 default var store offset");
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Single_Table
          (Output => COLR_V1_Font_Data'Unchecked_Access,
           Table_Tag => 16#434F_4C52#,
           Payload => COLR_V1_Data,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "public colr v1 sfnt builds");
      Status := Shaping.Faces.From_Owned_Bytes (COLR_V1_Font_Data'Unchecked_Access, COLR_V1_Face);
      Assert (Shaping.Results.Is_Success (Status), "public colr v1 face validates");
      Status := Shaping.Faces.COLR_V1_Paint_Count (COLR_V1_Face, 0, Public_Paint_Count);
      Assert (Shaping.Results.Is_Success (Status), "public colr v1 paint count reads");
      Assert (Public_Paint_Count = 2, "public colr v1 paint count");
      Status := Shaping.Faces.COLR_V1_Layer_Paint (COLR_V1_Face, 0, 1, Public_Paint_Index);
      Assert (Shaping.Results.Is_Success (Status), "public colr v1 layer paint reads");
      Status := Shaping.Faces.COLR_V1_Paint
        (COLR_V1_Face, 0, Positive (Public_Paint_Index), Paint_Node);
      Assert (Shaping.Results.Is_Success (Status), "public colr v1 layer node reads");
      Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Solid,
              "public colr v1 layer node kind");
      Status := Shaping.Faces.COLR_V1_Base_Paint (COLR_V1_Face, 0, 30, Public_Paint_Index);
      Assert (Shaping.Results.Is_Success (Status), "public colr v1 base paint reads");
      Status := Shaping.Faces.COLR_V1_Paint
        (COLR_V1_Face, 0, Positive (Public_Paint_Index), Paint_Node);
      Assert (Shaping.Results.Is_Success (Status), "public colr v1 base node reads");
      Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Layers,
              "public colr v1 base node kind");
      Status :=
        Shaping.Faces.COLR_V1_Visit_Paints
          (COLR_V1_Face,
           0,
           Paint_Visitor,
           Visited_Paints);
      Assert (Shaping.Results.Is_Success (Status), "public colr v1 paint visitor succeeds");
      Assert (Visited_Paints = 2 and then Paint_Visitor.Count = 2,
              "public colr v1 paint visitor count");
      Assert (Paint_Visitor.First_Index = 1, "public colr v1 paint visitor order");
      Assert (Paint_Visitor.Last_Kind = Shaping.OpenType.Color.Paint_Layers,
              "public colr v1 paint visitor last kind");
      Stopping_Paint_Visitor.Stop_After_First := True;
      Status :=
        Shaping.Faces.COLR_V1_Visit_Paints
          (COLR_V1_Face,
           0,
           Stopping_Paint_Visitor,
           Visited_Paints);
      Assert (Shaping.Results.Is_Success (Status), "public colr v1 stopping visitor succeeds");
      Assert (Visited_Paints = 1 and then Stopping_Paint_Visitor.Count = 1,
              "public colr v1 stopping visitor count");
      Status := Shaping.Faces.COLR_V1_Variation_Directory
        (COLR_V1_Face, 0, Variation_Directory);
      Assert (Shaping.Results.Is_Success (Status), "public colr v1 variation directory reads");
      Assert (Variation_Directory.Item_Variation_Store_Offset = 0,
              "public colr v1 default var store offset");
      declare
         COLR_WOFF_Data : aliased Shaping.Byte_Array := [1 .. 160 => 0];
      begin
         Build_Compressed_WOFF_Single_Table
           (Output => COLR_WOFF_Data'Unchecked_Access,
            Table_Tag => 16#434F_4C52#,
            Payload => COLR_V1_Data,
            Written => Written,
            Status => Status);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 compressed WOFF builds");
         Status := Shaping.Faces.From_Owned_Bytes (COLR_WOFF_Data'Unchecked_Access, COLR_V1_Face);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 compressed WOFF face validates");
         Status := Shaping.Faces.COLR_V1_Paint_Count (COLR_V1_Face, 0, Public_Paint_Count);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 reads compressed WOFF");
         Assert (Public_Paint_Count = 2, "public colr v1 compressed WOFF paint count");
         Status := Shaping.Faces.COLR_V1_Base_Paint (COLR_V1_Face, 0, 30, Public_Paint_Index);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 compressed WOFF base paint");
         Status := Shaping.Faces.COLR_V1_Paint
           (COLR_V1_Face, 0, Positive (Public_Paint_Index), Paint_Node);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 compressed WOFF paint reads");
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Layers,
                 "public colr v1 compressed WOFF base node kind");
      end;
      Status := Shaping.Faces.COLR_V1_Base_Paint (COLR_V1_Face, 0, 99, Public_Paint_Index);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "public colr v1 rejects missing base glyph");
      Assert (Public_Paint_Index = 0, "public colr v1 rejected base clears");
      Status := Shaping.Faces.COLR_V1_Layer_Paint (COLR_V1_Face, 0, 2, Public_Paint_Index);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "public colr v1 rejects layer index");
      Assert (Public_Paint_Index = 0, "public colr v1 rejected layer clears");
      Status := Shaping.Faces.COLR_V1_Paint (COLR_V1_Face, 0, 3, Paint_Node);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "public colr v1 rejects paint index");
      Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_None,
              "public colr v1 rejected paint clears");

      declare
         COLR_V1_Clip_Data : aliased Shaping.Byte_Array := [1 .. 78 => 0];
         COLR_V1_Clip_Font_Data : aliased Shaping.Byte_Array := [1 .. 112 => 0];
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (COLR_V1_Clip_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist version");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist v0 base count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist v0 base offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist v0 layer offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist v0 layer count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 34);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist base list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 44);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist layer list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 48);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist clip offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist var map offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist var store offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist base paint count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 120);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist base glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 39);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist base paint offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist layer count");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist format");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist clip count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 120);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist start glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 122);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist end glyph");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist box high");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist box mid");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 12);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist box low");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 clipbox format");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#FFFB#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 clipbox x min");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#FFFA#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 clipbox y min");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 70);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 clipbox x max");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 80);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 clipbox y max");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0004_0005#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 clipbox var index");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist paint format");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 8);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist paint palette");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#4000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 cliplist paint alpha");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 78, "colr v1 cliplist fixture length");

         Status :=
           Shaping.Generated.OpenType_COLR.Read
             (View => Shaping.Internal.Byte_Views.Borrow (COLR_V1_Clip_Data'Unchecked_Access),
              Table => COLR_Table);
         Assert (Shaping.Results.Is_Success (Status), "generated colr v1 cliplist reads");
         Assert (Shaping.Generated.OpenType_COLR.Clip_Count (COLR_Table) = 1,
                 "generated colr v1 cliplist count");
         Clip_Box := Shaping.Generated.OpenType_COLR.Clip_Box (COLR_Table, 1);
         Assert (Clip_Box.First_Glyph = 120, "generated colr v1 clip first glyph");
         Assert (Clip_Box.Last_Glyph = 122, "generated colr v1 clip last glyph");
         Assert (Clip_Box.X_Min.Base_Value = -5, "generated colr v1 clip x min");
         Assert (Clip_Box.Y_Max.Delta_Set_Inner_Index = 8, "generated colr v1 clip y max inner");
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => COLR_V1_Clip_Font_Data'Unchecked_Access,
              Table_Tag => 16#434F_4C52#,
              Payload => COLR_V1_Clip_Data,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 cliplist sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (COLR_V1_Clip_Font_Data'Unchecked_Access, COLR_V1_Face);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 cliplist face validates");
         Status := Shaping.Faces.COLR_V1_Clip_Count (COLR_V1_Face, 0, Public_Clip_Count);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 cliplist count reads");
         Assert (Public_Clip_Count = 1, "public colr v1 cliplist count");
         Status := Shaping.Faces.COLR_V1_Clip_Box (COLR_V1_Face, 0, 1, Clip_Box);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 cliplist box reads");
         Assert (Clip_Box.X_Max.Base_Value = 70, "public colr v1 cliplist x max");
         Status := Shaping.Faces.COLR_V1_Clip_Box (COLR_V1_Face, 0, 2, Clip_Box);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
                 "public colr v1 rejects clip index");
         Assert (Clip_Box.Last_Glyph = 0, "public colr v1 rejected clip clears output");
         declare
            Broken_Clip_Data : aliased Shaping.Byte_Array := COLR_V1_Clip_Data;
         begin
            Broken_Clip_Data (56) := 16#00#;
            Broken_Clip_Data (57) := 16#77#;
            Status :=
              Shaping.Generated.OpenType_COLR.Read
                (View => Shaping.Internal.Byte_Views.Borrow (Broken_Clip_Data'Unchecked_Access),
                 Table => COLR_Table);
            Assert
              (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
               "generated colr v1 cliplist rejects inverted range");
         end;
      end;

      declare
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (COLR_V1_Var_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 varsolid version");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 varsolid v0 base count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 varsolid v0 base offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 varsolid v0 layer offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 varsolid v0 layer count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 34);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 varsolid base list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 44);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 varsolid layer list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 varsolid clip offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 57);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 varsolid var map offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 63);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 varsolid var store offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 varsolid base paint count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 40);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 varsolid base glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 14);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 varsolid base paint offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 varsolid layer count");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 3);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 varsolid format");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 5);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 varsolid palette");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#2000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 varsolid alpha");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0002_0003#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 varsolid var index");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 57, "colr v1 varsolid paint length");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 delta map format");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 delta map entry format");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 delta map count");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 9);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 delta map first entry");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 14);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 delta map second entry");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 63, "colr v1 delta map length");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 item store format");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 8);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 item store region list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 item store data count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 item store axis count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 item store region count");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 75, "colr v1 varsolid fixture length");
      end;

      Status :=
        Shaping.Generated.OpenType_COLR.Read
          (View => Shaping.Internal.Byte_Views.Borrow (COLR_V1_Var_Data'Unchecked_Access),
           Table => COLR_Table);
      Assert (Shaping.Results.Is_Success (Status), "generated colr v1 varsolid reads");
      Paint_Node :=
        Shaping.Generated.OpenType_COLR.Paint
          (COLR_Table, Positive (Shaping.Generated.OpenType_COLR.Base_Paint (COLR_Table, 1)));
      Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Solid,
              "generated colr v1 varsolid paint kind");
      Assert (Paint_Node.Palette = 5, "generated colr v1 varsolid palette");
      Assert (Paint_Node.Alpha = 16#2000#, "generated colr v1 varsolid alpha");
      Assert
        (Shaping.OpenType.Color.Has_Variation_Index (Paint_Node.Alpha_Variation),
         "generated colr v1 varsolid exposes variation");
      Assert (Paint_Node.Alpha_Variation.Base_Value = 16#2000#,
              "generated colr v1 varsolid variation base");
      Assert (Paint_Node.Alpha_Variation.Delta_Set_Outer_Index = 2,
              "generated colr v1 varsolid variation outer");
      Assert (Paint_Node.Alpha_Variation.Delta_Set_Inner_Index = 3,
              "generated colr v1 varsolid variation inner");
      Variation_Directory := Shaping.Generated.OpenType_COLR.Variation_Directory (COLR_Table);
      Assert (Variation_Directory.Delta_Set_Index_Map_Offset = 57,
              "generated colr v1 varsolid var map offset retained");
      Assert (Variation_Directory.Item_Variation_Store_Offset = 63,
              "generated colr v1 varsolid var store offset retained");
      Assert (Shaping.Generated.OpenType_COLR.Delta_Set_Index_Count (COLR_Table) = 2,
              "generated colr v1 delta map count");
      Assert (Shaping.Generated.OpenType_COLR.Item_Variation_Axis_Count (COLR_Table) = 1,
              "generated colr v1 item store axis count");
      Assert (Shaping.Generated.OpenType_COLR.Item_Variation_Region_Count (COLR_Table) = 0,
              "generated colr v1 item store region count");
      Assert (Shaping.Generated.OpenType_COLR.Item_Variation_Data_Count (COLR_Table) = 0,
              "generated colr v1 item store data count");
      Delta_Set := Shaping.Generated.OpenType_COLR.Delta_Set_Index (COLR_Table, 1);
      Assert (Delta_Set.Outer_Index = 2, "generated colr v1 delta first outer");
      Assert (Delta_Set.Inner_Index = 1, "generated colr v1 delta first inner");
      Delta_Set := Shaping.Generated.OpenType_COLR.Delta_Set_Index (COLR_Table, 2);
      Assert (Delta_Set.Outer_Index = 3, "generated colr v1 delta second outer");
      Assert (Delta_Set.Inner_Index = 2, "generated colr v1 delta second inner");
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Single_Table
          (Output => COLR_V1_Font_Data'Unchecked_Access,
           Table_Tag => 16#434F_4C52#,
           Payload => COLR_V1_Var_Data,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "public colr v1 varsolid sfnt builds");
      Status := Shaping.Faces.From_Owned_Bytes (COLR_V1_Font_Data'Unchecked_Access, COLR_V1_Face);
      Assert (Shaping.Results.Is_Success (Status), "public colr v1 varsolid face validates");
      Status := Shaping.Faces.COLR_V1_Base_Paint (COLR_V1_Face, 0, 40, Public_Paint_Index);
      Assert (Shaping.Results.Is_Success (Status), "public colr v1 varsolid base paint reads");
      Status := Shaping.Faces.COLR_V1_Paint
        (COLR_V1_Face, 0, Positive (Public_Paint_Index), Paint_Node);
      Assert (Shaping.Results.Is_Success (Status), "public colr v1 varsolid node reads");
      Assert
        (Shaping.OpenType.Color.Has_Variation_Index (Paint_Node.Alpha_Variation),
         "public colr v1 varsolid exposes variation");
      Status := Shaping.Faces.COLR_V1_Variation_Directory
        (COLR_V1_Face, 0, Variation_Directory);
      Assert (Shaping.Results.Is_Success (Status), "public colr v1 varsolid variation directory");
      Assert (Variation_Directory.Delta_Set_Index_Map_Offset = 57,
              "public colr v1 varsolid var map offset retained");
      Assert (Variation_Directory.Item_Variation_Store_Offset = 63,
              "public colr v1 varsolid var store offset retained");
      Status := Shaping.Faces.COLR_V1_Delta_Set_Index_Count
        (COLR_V1_Face, 0, Delta_Set_Count);
      Assert (Shaping.Results.Is_Success (Status), "public colr v1 delta map count reads");
      Assert (Delta_Set_Count = 2, "public colr v1 delta map count");
      Status := Shaping.Faces.COLR_V1_Delta_Set_Index
        (COLR_V1_Face, 0, 2, Delta_Set);
      Assert (Shaping.Results.Is_Success (Status), "public colr v1 delta map entry reads");
      Assert (Delta_Set.Outer_Index = 3, "public colr v1 delta map outer");
      Assert (Delta_Set.Inner_Index = 2, "public colr v1 delta map inner");
      Status := Shaping.Faces.COLR_V1_Item_Variation_Store_Counts
        (COLR_V1_Face,
         0,
         Item_Variation_Axis_Count,
         Item_Variation_Region_Count,
         Item_Variation_Data_Count);
      Assert (Shaping.Results.Is_Success (Status), "public colr v1 item store counts read");
      Assert (Item_Variation_Axis_Count = 1, "public colr v1 item store axis count");
      Assert (Item_Variation_Region_Count = 0, "public colr v1 item store region count");
      Assert (Item_Variation_Data_Count = 0, "public colr v1 item store data count");
      Status := Shaping.Faces.COLR_V1_Delta_Set_Index
        (COLR_V1_Face, 0, 3, Delta_Set);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "public colr v1 rejects delta map index");
      Assert (Delta_Set.Outer_Index = 0, "public colr v1 rejected delta clears");

      declare
         Broken_COLR_V1_Var_Offset_Data : aliased Shaping.Byte_Array := COLR_V1_Var_Data;
      begin
         Broken_COLR_V1_Var_Offset_Data (27) := 16#00#;
         Broken_COLR_V1_Var_Offset_Data (28) := 16#00#;
         Broken_COLR_V1_Var_Offset_Data (29) := 16#00#;
         Broken_COLR_V1_Var_Offset_Data (30) := 16#40#;
         Status :=
           Shaping.Generated.OpenType_COLR.Read
             (View => Shaping.Internal.Byte_Views.Borrow
                (Broken_COLR_V1_Var_Offset_Data'Unchecked_Access),
              Table => COLR_Table);
         Assert
           (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
            "generated colr v1 rejects out-of-bounds var map offset");
      end;
      declare
         Broken_COLR_V1_Delta_Map_Data : aliased Shaping.Byte_Array := COLR_V1_Var_Data;
      begin
         Broken_COLR_V1_Delta_Map_Data (59) := 16#C0#;
         Status :=
           Shaping.Generated.OpenType_COLR.Read
             (View => Shaping.Internal.Byte_Views.Borrow
                (Broken_COLR_V1_Delta_Map_Data'Unchecked_Access),
              Table => COLR_Table);
         Assert
           (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
            "generated colr v1 rejects reserved delta map entry bits");
      end;
      declare
         Broken_COLR_V1_Item_Store_Data : aliased Shaping.Byte_Array := COLR_V1_Var_Data;
      begin
         Broken_COLR_V1_Item_Store_Data (64) := 16#00#;
         Broken_COLR_V1_Item_Store_Data (65) := 16#02#;
         Status :=
           Shaping.Generated.OpenType_COLR.Read
             (View => Shaping.Internal.Byte_Views.Borrow
                (Broken_COLR_V1_Item_Store_Data'Unchecked_Access),
              Table => COLR_Table);
         Assert
           (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
            "generated colr v1 rejects item store format");
      end;

      declare
         COLR_V1_Linear_Data : aliased Shaping.Byte_Array := [1 .. 91 => 0];
         COLR_V1_Linear_Font_Data : aliased Shaping.Byte_Array := [1 .. 128 => 0];
         Stop : Shaping.OpenType.Color.Color_Stop;
         Stop_Count : Natural;
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (COLR_V1_Linear_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear version");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear v0 base count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear v0 base offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear v0 layer offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear v0 layer count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 34);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear base list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 44);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear layer list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear clip offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear var map offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear var store offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear base paint count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 47);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear base glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 14);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear base paint offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear layer count");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 5);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear format");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear line high");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear line mid");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 20);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear line low");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear x0");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear y0");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 30);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear x1");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear y1");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear x2");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 40);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear y2");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#000C_000D#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear var index");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear extend");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear stop count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear stop one offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 5);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear stop one palette");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#4000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear stop one alpha");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0001_0002#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear stop one var index");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#4000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear stop two offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#FFFF#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear stop two palette");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#2000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear stop two alpha");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#FFFF_FFFF#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 linear stop two no var index");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 91, "colr v1 linear fixture length");

         Status :=
           Shaping.Generated.OpenType_COLR.Read
             (View => Shaping.Internal.Byte_Views.Borrow (COLR_V1_Linear_Data'Unchecked_Access),
              Table => COLR_Table);
         Assert (Shaping.Results.Is_Success (Status), "generated colr v1 linear reads");
         Paint_Node :=
           Shaping.Generated.OpenType_COLR.Paint
             (COLR_Table, Positive (Shaping.Generated.OpenType_COLR.Base_Paint (COLR_Table, 1)));
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Linear_Gradient,
                 "generated colr v1 linear paint kind");
         Assert (Paint_Node.Extend_Mode = Shaping.OpenType.Color.Extend_Repeat,
                 "generated colr v1 linear extend");
         Assert (Paint_Node.Color_Stop_Count = 2, "generated colr v1 linear stop count");
         Assert (Paint_Node.Gradient_Y2.Delta_Set_Inner_Index = 18,
                 "generated colr v1 linear y2 inner");
         Stop := Shaping.Generated.OpenType_COLR.Color_Stop (COLR_Table, Paint_Node.First_Color_Stop);
         Assert (Stop.Palette = 5, "generated colr v1 linear first stop palette");
         Assert (Stop.Alpha_Variation.Delta_Set_Inner_Index = 3,
                 "generated colr v1 linear first stop alpha inner");
         Stop := Shaping.Generated.OpenType_COLR.Color_Stop (COLR_Table, Paint_Node.First_Color_Stop + 1);
         Assert (Shaping.OpenType.Color.Is_Foreground (Stop.Palette),
                 "generated colr v1 linear second stop foreground");
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => COLR_V1_Linear_Font_Data'Unchecked_Access,
              Table_Tag => 16#434F_4C52#,
              Payload => COLR_V1_Linear_Data,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 linear sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (COLR_V1_Linear_Font_Data'Unchecked_Access, COLR_V1_Face);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 linear face validates");
         Status := Shaping.Faces.COLR_V1_Base_Paint (COLR_V1_Face, 0, 47, Public_Paint_Index);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 linear base paint reads");
         Status := Shaping.Faces.COLR_V1_Paint
           (COLR_V1_Face, 0, Positive (Public_Paint_Index), Paint_Node);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 linear node reads");
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Linear_Gradient,
                 "public colr v1 linear node kind");
         Status := Shaping.Faces.COLR_V1_Color_Stop_Count (COLR_V1_Face, 0, Stop_Count);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 linear stop count reads");
         Assert (Stop_Count = 2, "public colr v1 linear stop count");
         Status := Shaping.Faces.COLR_V1_Color_Stop (COLR_V1_Face, 0, 1, Stop);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 linear stop reads");
         Assert (Stop.Alpha = 16#4000#, "public colr v1 linear stop alpha");
         Status := Shaping.Faces.COLR_V1_Color_Stop (COLR_V1_Face, 0, 3, Stop);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
                 "public colr v1 linear rejects stop index");
         Assert (Stop.Alpha = 0, "public colr v1 linear rejected stop clears output");
         declare
            Broken_Linear_Data : aliased Shaping.Byte_Array := COLR_V1_Linear_Data;
         begin
            Broken_Linear_Data (69) := 3;
            Status :=
              Shaping.Generated.OpenType_COLR.Read
                (View => Shaping.Internal.Byte_Views.Borrow (Broken_Linear_Data'Unchecked_Access),
                 Table => COLR_Table);
            Assert
              (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
               "generated colr v1 linear rejects bad extend mode");
         end;
      end;

      declare
         COLR_V1_Radial_Data : aliased Shaping.Byte_Array := [1 .. 81 => 0];
         COLR_V1_Radial_Font_Data : aliased Shaping.Byte_Array := [1 .. 116 => 0];
         Stop : Shaping.OpenType.Color.Color_Stop;
         Stop_Count : Natural;
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (COLR_V1_Radial_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial version");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial v0 base count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial v0 base offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial v0 layer offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial v0 layer count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 34);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial base list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 44);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial layer list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial clip offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial var map offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial var store offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial base paint count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 48);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial base glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 14);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial base paint offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial layer count");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 7);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial format");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial line high");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial line mid");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 20);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial line low");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial x0");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial y0");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 3);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial r0");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 20);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial x1");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 21);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial y1");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 30);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial r1");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#000D_000E#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial var index");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial extend");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial stop count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#2000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial stop offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 6);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial stop palette");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#3000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial stop alpha");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0002_0003#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 radial stop var index");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 81, "colr v1 radial fixture length");

         Status :=
           Shaping.Generated.OpenType_COLR.Read
             (View => Shaping.Internal.Byte_Views.Borrow (COLR_V1_Radial_Data'Unchecked_Access),
              Table => COLR_Table);
         Assert (Shaping.Results.Is_Success (Status), "generated colr v1 radial reads");
         Paint_Node :=
           Shaping.Generated.OpenType_COLR.Paint
             (COLR_Table, Positive (Shaping.Generated.OpenType_COLR.Base_Paint (COLR_Table, 1)));
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Radial_Gradient,
                 "generated colr v1 radial paint kind");
         Assert (Paint_Node.Extend_Mode = Shaping.OpenType.Color.Extend_Reflect,
                 "generated colr v1 radial extend");
         Assert (Paint_Node.Gradient_R0.Base_Value = 3, "generated colr v1 radial r0");
         Assert (Paint_Node.Gradient_R1.Delta_Set_Inner_Index = 19,
                 "generated colr v1 radial r1 inner");
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => COLR_V1_Radial_Font_Data'Unchecked_Access,
              Table_Tag => 16#434F_4C52#,
              Payload => COLR_V1_Radial_Data,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 radial sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (COLR_V1_Radial_Font_Data'Unchecked_Access, COLR_V1_Face);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 radial face validates");
         Status := Shaping.Faces.COLR_V1_Base_Paint (COLR_V1_Face, 0, 48, Public_Paint_Index);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 radial base paint reads");
         Status := Shaping.Faces.COLR_V1_Paint
           (COLR_V1_Face, 0, Positive (Public_Paint_Index), Paint_Node);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 radial node reads");
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Radial_Gradient,
                 "public colr v1 radial node kind");
         Status := Shaping.Faces.COLR_V1_Color_Stop_Count (COLR_V1_Face, 0, Stop_Count);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 radial stop count reads");
         Assert (Stop_Count = 1, "public colr v1 radial stop count");
         Status := Shaping.Faces.COLR_V1_Color_Stop (COLR_V1_Face, 0, 1, Stop);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 radial stop reads");
         Assert (Stop.Palette = 6, "public colr v1 radial stop palette");
      end;

      declare
         COLR_V1_Sweep_Data : aliased Shaping.Byte_Array := [1 .. 77 => 0];
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (COLR_V1_Sweep_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep version");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep v0 base count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep v0 base offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep v0 layer offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep v0 layer count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 34);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep base list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 44);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep layer list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep clip offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep var map offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep var store offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep base paint count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 49);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep base glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 14);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep base paint offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep layer count");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 9);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep format");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep line high");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep line mid");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep line low");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 11);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep center x");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 12);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep center y");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#0800#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep start");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#1000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep end");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#000E_000F#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep var index");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep extend");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep stop count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#3000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep stop offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 7);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep stop palette");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#2000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep stop alpha");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0003_0004#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 sweep stop var index");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 77, "colr v1 sweep fixture length");

         Status :=
           Shaping.Generated.OpenType_COLR.Read
             (View => Shaping.Internal.Byte_Views.Borrow (COLR_V1_Sweep_Data'Unchecked_Access),
              Table => COLR_Table);
         Assert (Shaping.Results.Is_Success (Status), "generated colr v1 sweep reads");
         Paint_Node :=
           Shaping.Generated.OpenType_COLR.Paint
             (COLR_Table, Positive (Shaping.Generated.OpenType_COLR.Base_Paint (COLR_Table, 1)));
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Sweep_Gradient,
                 "generated colr v1 sweep paint kind");
         Assert (Paint_Node.Gradient_X0.Base_Value = 11, "generated colr v1 sweep center x");
         Assert (Paint_Node.Gradient_Start_Angle.Base_Value = 16#0800#,
                 "generated colr v1 sweep start");
         Assert (Paint_Node.Gradient_End_Angle.Delta_Set_Inner_Index = 18,
                 "generated colr v1 sweep end inner");
      end;

      declare
         COLR_V1_Transform_Data : aliased Shaping.Byte_Array := [1 .. 88 => 0];
         COLR_V1_Transform_Font_Data : aliased Shaping.Byte_Array := [1 .. 124 => 0];
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (COLR_V1_Transform_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform version");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform v0 base count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform v0 base offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform v0 layer offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform v0 layer count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 34);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform base list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 44);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform layer list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform clip offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform var map offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform var store offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform base paint count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 45);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform base glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 14);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform base paint offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform layer count");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 13);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform format");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform child high");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform child mid");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 35);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform child low");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform matrix high");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform matrix mid");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 7);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform matrix low");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0001_0000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform xx");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform yx");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform xy");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0001_0000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform yy");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform dx");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#FFFF_FFF8#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform dy");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#000A_000B#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform var index");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform child solid format");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 13);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform child palette");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#4000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 transform child alpha");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 88, "colr v1 transform fixture length");

         Status :=
           Shaping.Generated.OpenType_COLR.Read
             (View => Shaping.Internal.Byte_Views.Borrow (COLR_V1_Transform_Data'Unchecked_Access),
              Table => COLR_Table);
         Assert (Shaping.Results.Is_Success (Status), "generated colr v1 transform reads");
         Paint_Node :=
           Shaping.Generated.OpenType_COLR.Paint
             (COLR_Table, Positive (Shaping.Generated.OpenType_COLR.Base_Paint (COLR_Table, 1)));
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Transform,
                 "generated colr v1 transform paint kind");
         Assert (Paint_Node.Transform_XX.Base_Value = 16#0001_0000#, "generated colr v1 transform xx");
         Assert (Paint_Node.Transform_DY.Base_Value = -8, "generated colr v1 transform dy");
         Assert (Paint_Node.Transform_YY.Delta_Set_Inner_Index = 14,
                 "generated colr v1 transform yy inner");
         Assert (Paint_Node.Transform_DY.Delta_Set_Inner_Index = 16,
                 "generated colr v1 transform dy inner");
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => COLR_V1_Transform_Font_Data'Unchecked_Access,
              Table_Tag => 16#434F_4C52#,
              Payload => COLR_V1_Transform_Data,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 transform sfnt builds");
         Status :=
           Shaping.Faces.From_Owned_Bytes
             (COLR_V1_Transform_Font_Data'Unchecked_Access, COLR_V1_Face);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 transform face validates");
         Status := Shaping.Faces.COLR_V1_Base_Paint (COLR_V1_Face, 0, 45, Public_Paint_Index);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 transform base paint reads");
         Status := Shaping.Faces.COLR_V1_Paint
           (COLR_V1_Face, 0, Positive (Public_Paint_Index), Paint_Node);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 transform node reads");
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Transform,
                 "public colr v1 transform node kind");
         declare
            Broken_Transform_Data : aliased Shaping.Byte_Array := COLR_V1_Transform_Data;
         begin
            Broken_Transform_Data (80) := 16#FF#;
            Broken_Transform_Data (81) := 16#FF#;
            Broken_Transform_Data (82) := 16#FF#;
            Broken_Transform_Data (83) := 16#FB#;
            Status :=
              Shaping.Generated.OpenType_COLR.Read
                (View => Shaping.Internal.Byte_Views.Borrow (Broken_Transform_Data'Unchecked_Access),
                 Table => COLR_Table);
            Assert
              (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
               "generated colr v1 transform rejects wrapped variation index");
         end;
      end;

      declare
         COLR_V1_Fixed_Transform_Data : aliased Shaping.Byte_Array := [1 .. 84 => 0];
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (COLR_V1_Fixed_Transform_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform version");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform v0 base count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform v0 base offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform v0 layer offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform v0 layer count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 34);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform base list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 44);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform layer list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform clip offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform var map offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform var store offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform base paint count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 46);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform base glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 14);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform base paint offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform layer count");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 12);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform format");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform child high");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform child mid");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 31);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform child low");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform matrix high");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform matrix mid");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 7);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform matrix low");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0001_0000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform xx");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform yx");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform xy");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0001_0000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform yy");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 32);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform dx");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 4);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform dy");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform child solid format");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 14);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform child palette");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#4000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 fixed transform child alpha");
         Assert
           (Shaping.Internal.Byte_Writers.Length (Writer) = 84,
            "colr v1 fixed transform fixture length");

         Status :=
           Shaping.Generated.OpenType_COLR.Read
             (View => Shaping.Internal.Byte_Views.Borrow (COLR_V1_Fixed_Transform_Data'Unchecked_Access),
              Table => COLR_Table);
         Assert (Shaping.Results.Is_Success (Status), "generated colr v1 fixed transform reads");
         Paint_Node :=
           Shaping.Generated.OpenType_COLR.Paint
             (COLR_Table, Positive (Shaping.Generated.OpenType_COLR.Base_Paint (COLR_Table, 1)));
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Transform,
                 "generated colr v1 fixed transform paint kind");
         Assert (Paint_Node.Transform_DX.Base_Value = 32, "generated colr v1 fixed transform dx");
         Assert
           (not Shaping.OpenType.Color.Has_Variation_Index (Paint_Node.Transform_DY),
            "generated colr v1 fixed transform has no variation");
      end;

      declare
         COLR_V1_Translate_Data : aliased Shaping.Byte_Array := [1 .. 65 => 0];
         COLR_V1_Translate_Font_Data : aliased Shaping.Byte_Array := [1 .. 100 => 0];
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (COLR_V1_Translate_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate version");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate v0 base count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate v0 base offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate v0 layer offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate v0 layer count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 34);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate base list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 44);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate layer list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate clip offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate var map offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate var store offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate base paint count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 50);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate base glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 14);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate base paint offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate layer count");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 15);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate format");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate child high");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate child mid");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 12);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate child low");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#FFFE#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate x");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 5);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate y");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0001_0002#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate var index");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate child solid format");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 4);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate child palette");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#4000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 translate child alpha");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 65, "colr v1 translate fixture length");

         Status :=
           Shaping.Generated.OpenType_COLR.Read
             (View => Shaping.Internal.Byte_Views.Borrow (COLR_V1_Translate_Data'Unchecked_Access),
              Table => COLR_Table);
         Assert (Shaping.Results.Is_Success (Status), "generated colr v1 translate reads");
         Paint_Node :=
           Shaping.Generated.OpenType_COLR.Paint
             (COLR_Table, Positive (Shaping.Generated.OpenType_COLR.Base_Paint (COLR_Table, 1)));
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Translate,
                 "generated colr v1 translate paint kind");
         Assert (Paint_Node.Translate_X.Base_Value = -2, "generated colr v1 translate x");
         Assert (Paint_Node.Translate_Y.Base_Value = 5, "generated colr v1 translate y");
         Assert (Paint_Node.Translate_X.Delta_Set_Outer_Index = 1,
                 "generated colr v1 translate x outer");
         Assert (Paint_Node.Translate_X.Delta_Set_Inner_Index = 2,
                 "generated colr v1 translate x inner");
         Assert (Paint_Node.Translate_Y.Delta_Set_Outer_Index = 1,
                 "generated colr v1 translate y outer");
         Assert (Paint_Node.Translate_Y.Delta_Set_Inner_Index = 3,
                 "generated colr v1 translate y inner");
         Paint_Node := Shaping.Generated.OpenType_COLR.Paint (COLR_Table, Positive (Paint_Node.Child));
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Solid,
                 "generated colr v1 translate child solid");
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => COLR_V1_Translate_Font_Data'Unchecked_Access,
              Table_Tag => 16#434F_4C52#,
              Payload => COLR_V1_Translate_Data,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 translate sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (COLR_V1_Translate_Font_Data'Unchecked_Access, COLR_V1_Face);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 translate face validates");
         Status := Shaping.Faces.COLR_V1_Base_Paint (COLR_V1_Face, 0, 50, Public_Paint_Index);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 translate base paint reads");
         Status := Shaping.Faces.COLR_V1_Paint
           (COLR_V1_Face, 0, Positive (Public_Paint_Index), Paint_Node);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 translate node reads");
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Translate,
                 "public colr v1 translate node kind");
      end;

      declare
         COLR_V1_Scale_Data : aliased Shaping.Byte_Array := [1 .. 65 => 0];
         COLR_V1_Scale_Font_Data : aliased Shaping.Byte_Array := [1 .. 100 => 0];
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (COLR_V1_Scale_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale version");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale v0 base count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale v0 base offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale v0 layer offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale v0 layer count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 34);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale base list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 44);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale layer list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale clip offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale var map offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale var store offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale base paint count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 60);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale base glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 14);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale base paint offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale layer count");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 17);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale format");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale child high");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale child mid");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 12);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale child low");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#4000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale x");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#2000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale y");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0003_0004#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale var index");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale child solid format");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 6);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale child palette");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#4000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 scale child alpha");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 65, "colr v1 scale fixture length");

         Status :=
           Shaping.Generated.OpenType_COLR.Read
             (View => Shaping.Internal.Byte_Views.Borrow (COLR_V1_Scale_Data'Unchecked_Access),
              Table => COLR_Table);
         Assert (Shaping.Results.Is_Success (Status), "generated colr v1 scale reads");
         Paint_Node :=
           Shaping.Generated.OpenType_COLR.Paint
             (COLR_Table, Positive (Shaping.Generated.OpenType_COLR.Base_Paint (COLR_Table, 1)));
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Scale,
                 "generated colr v1 scale paint kind");
         Assert (Paint_Node.Scale_X.Base_Value = 16#4000#, "generated colr v1 scale x");
         Assert (Paint_Node.Scale_Y.Base_Value = 16#2000#, "generated colr v1 scale y");
         Assert (Paint_Node.Scale_X.Delta_Set_Outer_Index = 3,
                 "generated colr v1 scale x outer");
         Assert (Paint_Node.Scale_X.Delta_Set_Inner_Index = 4,
                 "generated colr v1 scale x inner");
         Assert (Paint_Node.Scale_Y.Delta_Set_Outer_Index = 3,
                 "generated colr v1 scale y outer");
         Assert (Paint_Node.Scale_Y.Delta_Set_Inner_Index = 5,
                 "generated colr v1 scale y inner");
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => COLR_V1_Scale_Font_Data'Unchecked_Access,
              Table_Tag => 16#434F_4C52#,
              Payload => COLR_V1_Scale_Data,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 scale sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (COLR_V1_Scale_Font_Data'Unchecked_Access, COLR_V1_Face);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 scale face validates");
         Status := Shaping.Faces.COLR_V1_Base_Paint (COLR_V1_Face, 0, 60, Public_Paint_Index);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 scale base paint reads");
         Status := Shaping.Faces.COLR_V1_Paint
           (COLR_V1_Face, 0, Positive (Public_Paint_Index), Paint_Node);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 scale node reads");
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Scale,
                 "public colr v1 scale node kind");
      end;

      declare
         COLR_V1_Uniform_Scale_Data : aliased Shaping.Byte_Array := [1 .. 63 => 0];
         COLR_V1_Uniform_Scale_Font_Data : aliased Shaping.Byte_Array := [1 .. 96 => 0];
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (COLR_V1_Uniform_Scale_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale version");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale v0 base count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale v0 base offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale v0 layer offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale v0 layer count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 34);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale base list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 44);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale layer list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale clip offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale var map offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale var store offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale base paint count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 70);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale base glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 14);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale base paint offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale layer count");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 19);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale format");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale child high");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale child mid");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 10);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale child low");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#3000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale value");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0004_0005#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale var index");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale child solid format");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 7);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale child palette");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#4000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 uniform scale child alpha");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 63,
                 "colr v1 uniform scale fixture length");

         Status :=
           Shaping.Generated.OpenType_COLR.Read
             (View => Shaping.Internal.Byte_Views.Borrow (COLR_V1_Uniform_Scale_Data'Unchecked_Access),
              Table => COLR_Table);
         Assert (Shaping.Results.Is_Success (Status), "generated colr v1 uniform scale reads");
         Paint_Node :=
           Shaping.Generated.OpenType_COLR.Paint
             (COLR_Table, Positive (Shaping.Generated.OpenType_COLR.Base_Paint (COLR_Table, 1)));
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Scale,
                 "generated colr v1 uniform scale paint kind");
         Assert (Paint_Node.Scale_X.Base_Value = 16#3000#, "generated colr v1 uniform scale x");
         Assert (Paint_Node.Scale_Y.Base_Value = 16#3000#, "generated colr v1 uniform scale y");
         Assert (Paint_Node.Scale_X.Delta_Set_Outer_Index = 4,
                 "generated colr v1 uniform scale x outer");
         Assert (Paint_Node.Scale_X.Delta_Set_Inner_Index = 5,
                 "generated colr v1 uniform scale x inner");
         Assert (Paint_Node.Scale_Y.Delta_Set_Outer_Index = 4,
                 "generated colr v1 uniform scale y outer");
         Assert (Paint_Node.Scale_Y.Delta_Set_Inner_Index = 5,
                 "generated colr v1 uniform scale y inner");
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => COLR_V1_Uniform_Scale_Font_Data'Unchecked_Access,
              Table_Tag => 16#434F_4C52#,
              Payload => COLR_V1_Uniform_Scale_Data,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 uniform scale sfnt builds");
         Status :=
           Shaping.Faces.From_Owned_Bytes
             (COLR_V1_Uniform_Scale_Font_Data'Unchecked_Access, COLR_V1_Face);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 uniform scale face validates");
         Status := Shaping.Faces.COLR_V1_Base_Paint (COLR_V1_Face, 0, 70, Public_Paint_Index);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 uniform scale base paint reads");
         Status := Shaping.Faces.COLR_V1_Paint
           (COLR_V1_Face, 0, Positive (Public_Paint_Index), Paint_Node);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 uniform scale node reads");
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Scale,
                 "public colr v1 uniform scale node kind");
      end;

      declare
         COLR_V1_Centered_Scale_Data : aliased Shaping.Byte_Array := [1 .. 69 => 0];
         COLR_V1_Centered_Scale_Font_Data : aliased Shaping.Byte_Array := [1 .. 104 => 0];
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (COLR_V1_Centered_Scale_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale version");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale v0 base count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale v0 base offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale v0 layer offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale v0 layer count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 34);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale base list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 44);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale layer list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale clip offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale var map offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale var store offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale base paint count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 80);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale base glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 14);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale base paint offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale layer count");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 21);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale format");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale child high");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale child mid");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale child low");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#4000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale x");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#2000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale y");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#FFFD#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale center x");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 7);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale center y");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0005_0006#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale var index");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale child solid format");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 8);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale child palette");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#4000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 centered scale child alpha");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 69,
                 "colr v1 centered scale fixture length");

         Status :=
           Shaping.Generated.OpenType_COLR.Read
             (View => Shaping.Internal.Byte_Views.Borrow (COLR_V1_Centered_Scale_Data'Unchecked_Access),
              Table => COLR_Table);
         Assert (Shaping.Results.Is_Success (Status), "generated colr v1 centered scale reads");
         Paint_Node :=
           Shaping.Generated.OpenType_COLR.Paint
             (COLR_Table, Positive (Shaping.Generated.OpenType_COLR.Base_Paint (COLR_Table, 1)));
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Scale,
                 "generated colr v1 centered scale paint kind");
         Assert (Paint_Node.Scale_Center_X.Base_Value = -3,
                 "generated colr v1 centered scale center x");
         Assert (Paint_Node.Scale_Center_Y.Base_Value = 7,
                 "generated colr v1 centered scale center y");
         Assert (Paint_Node.Scale_X.Delta_Set_Inner_Index = 6,
                 "generated colr v1 centered scale x inner");
         Assert (Paint_Node.Scale_Y.Delta_Set_Inner_Index = 7,
                 "generated colr v1 centered scale y inner");
         Assert (Paint_Node.Scale_Center_X.Delta_Set_Inner_Index = 8,
                 "generated colr v1 centered scale center x inner");
         Assert (Paint_Node.Scale_Center_Y.Delta_Set_Inner_Index = 9,
                 "generated colr v1 centered scale center y inner");
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => COLR_V1_Centered_Scale_Font_Data'Unchecked_Access,
              Table_Tag => 16#434F_4C52#,
              Payload => COLR_V1_Centered_Scale_Data,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 centered scale sfnt builds");
         Status :=
           Shaping.Faces.From_Owned_Bytes
             (COLR_V1_Centered_Scale_Font_Data'Unchecked_Access, COLR_V1_Face);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 centered scale face validates");
         Status := Shaping.Faces.COLR_V1_Base_Paint (COLR_V1_Face, 0, 80, Public_Paint_Index);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 centered scale base paint reads");
         Status := Shaping.Faces.COLR_V1_Paint
           (COLR_V1_Face, 0, Positive (Public_Paint_Index), Paint_Node);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 centered scale node reads");
         Assert (Paint_Node.Scale_Center_X.Base_Value = -3,
                 "public colr v1 centered scale center x");
      end;

      declare
         COLR_V1_Rotate_Data : aliased Shaping.Byte_Array := [1 .. 67 => 0];
         COLR_V1_Rotate_Font_Data : aliased Shaping.Byte_Array := [1 .. 100 => 0];
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (COLR_V1_Rotate_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate version");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate v0 base count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate v0 base offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate v0 layer offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate v0 layer count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 34);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate base list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 44);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate layer list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate clip offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate var map offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate var store offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate base paint count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 90);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate base glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 14);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate base paint offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate layer count");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 27);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate format");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate child high");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate child mid");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 14);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate child low");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#1000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate angle");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#FFFC#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate center x");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 6);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate center y");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0007_0008#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate var index");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate child solid format");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 9);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate child palette");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#4000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 rotate child alpha");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 67, "colr v1 rotate fixture length");

         Status :=
           Shaping.Generated.OpenType_COLR.Read
             (View => Shaping.Internal.Byte_Views.Borrow (COLR_V1_Rotate_Data'Unchecked_Access),
              Table => COLR_Table);
         Assert (Shaping.Results.Is_Success (Status), "generated colr v1 rotate reads");
         Paint_Node :=
           Shaping.Generated.OpenType_COLR.Paint
             (COLR_Table, Positive (Shaping.Generated.OpenType_COLR.Base_Paint (COLR_Table, 1)));
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Rotate,
                 "generated colr v1 rotate paint kind");
         Assert (Paint_Node.Rotate_Angle.Base_Value = 16#1000#, "generated colr v1 rotate angle");
         Assert (Paint_Node.Rotate_Center_X.Base_Value = -4, "generated colr v1 rotate center x");
         Assert (Paint_Node.Rotate_Center_Y.Base_Value = 6, "generated colr v1 rotate center y");
         Assert (Paint_Node.Rotate_Angle.Delta_Set_Inner_Index = 8,
                 "generated colr v1 rotate angle inner");
         Assert (Paint_Node.Rotate_Center_X.Delta_Set_Inner_Index = 9,
                 "generated colr v1 rotate center x inner");
         Assert (Paint_Node.Rotate_Center_Y.Delta_Set_Inner_Index = 10,
                 "generated colr v1 rotate center y inner");
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => COLR_V1_Rotate_Font_Data'Unchecked_Access,
              Table_Tag => 16#434F_4C52#,
              Payload => COLR_V1_Rotate_Data,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 rotate sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (COLR_V1_Rotate_Font_Data'Unchecked_Access, COLR_V1_Face);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 rotate face validates");
         Status := Shaping.Faces.COLR_V1_Base_Paint (COLR_V1_Face, 0, 90, Public_Paint_Index);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 rotate base paint reads");
         Status := Shaping.Faces.COLR_V1_Paint
           (COLR_V1_Face, 0, Positive (Public_Paint_Index), Paint_Node);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 rotate node reads");
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Rotate,
                 "public colr v1 rotate node kind");
      end;

      declare
         COLR_V1_Skew_Data : aliased Shaping.Byte_Array := [1 .. 69 => 0];
         COLR_V1_Skew_Font_Data : aliased Shaping.Byte_Array := [1 .. 104 => 0];
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (COLR_V1_Skew_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew version");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew v0 base count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew v0 base offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew v0 layer offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew v0 layer count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 34);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew base list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 44);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew layer list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew clip offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew var map offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew var store offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew base paint count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 100);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew base glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 14);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew base paint offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew layer count");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 31);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew format");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew child high");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew child mid");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew child low");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#0800#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew x angle");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#F800#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew y angle");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#FFFB#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew center x");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 9);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew center y");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0008_0009#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew var index");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew child solid format");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 10);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew child palette");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#4000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 skew child alpha");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 69, "colr v1 skew fixture length");

         Status :=
           Shaping.Generated.OpenType_COLR.Read
             (View => Shaping.Internal.Byte_Views.Borrow (COLR_V1_Skew_Data'Unchecked_Access),
              Table => COLR_Table);
         Assert (Shaping.Results.Is_Success (Status), "generated colr v1 skew reads");
         Paint_Node :=
           Shaping.Generated.OpenType_COLR.Paint
             (COLR_Table, Positive (Shaping.Generated.OpenType_COLR.Base_Paint (COLR_Table, 1)));
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Skew,
                 "generated colr v1 skew paint kind");
         Assert (Paint_Node.Skew_X_Angle.Base_Value = 16#0800#, "generated colr v1 skew x");
         Assert (Paint_Node.Skew_Y_Angle.Base_Value = -16#0800#, "generated colr v1 skew y");
         Assert (Paint_Node.Skew_Center_X.Base_Value = -5, "generated colr v1 skew center x");
         Assert (Paint_Node.Skew_Center_Y.Base_Value = 9, "generated colr v1 skew center y");
         Assert (Paint_Node.Skew_Center_Y.Delta_Set_Inner_Index = 12,
                 "generated colr v1 skew center y inner");
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => COLR_V1_Skew_Font_Data'Unchecked_Access,
              Table_Tag => 16#434F_4C52#,
              Payload => COLR_V1_Skew_Data,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 skew sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (COLR_V1_Skew_Font_Data'Unchecked_Access, COLR_V1_Face);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 skew face validates");
         Status := Shaping.Faces.COLR_V1_Base_Paint (COLR_V1_Face, 0, 100, Public_Paint_Index);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 skew base paint reads");
         Status := Shaping.Faces.COLR_V1_Paint
           (COLR_V1_Face, 0, Positive (Public_Paint_Index), Paint_Node);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 skew node reads");
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Skew,
                 "public colr v1 skew node kind");
         declare
            Broken_Skew_Data : aliased Shaping.Byte_Array := COLR_V1_Skew_Data;
         begin
            Broken_Skew_Data (61) := 16#FF#;
            Broken_Skew_Data (62) := 16#FF#;
            Broken_Skew_Data (63) := 16#FF#;
            Broken_Skew_Data (64) := 16#FE#;
            Status :=
              Shaping.Generated.OpenType_COLR.Read
                (View => Shaping.Internal.Byte_Views.Borrow (Broken_Skew_Data'Unchecked_Access),
                 Table => COLR_Table);
            Assert
              (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
               "generated colr v1 skew rejects wrapped variation index");
         end;
      end;

      declare
         COLR_V1_Composite_Data : aliased Shaping.Byte_Array := [1 .. 66 => 0];
         COLR_V1_Composite_Font_Data : aliased Shaping.Byte_Array := [1 .. 100 => 0];
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (COLR_V1_Composite_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite version");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite v0 base count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite v0 base offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite v0 layer offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite v0 layer count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 34);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite base list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 44);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite layer list offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite clip offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite var map offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite var store offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite base paint count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 110);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite base glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 14);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite base paint offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite layer count");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 32);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite format");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite source high");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite source mid");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 8);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite source low");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 3);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite mode");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite backdrop high");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite backdrop mid");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 13);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite backdrop low");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite source solid format");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 11);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite source palette");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#4000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite source alpha");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite backdrop solid format");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 12);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite backdrop palette");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#4000#);
         Assert (Shaping.Results.Is_Success (Status), "colr v1 composite backdrop alpha");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 66, "colr v1 composite fixture length");

         Status :=
           Shaping.Generated.OpenType_COLR.Read
             (View => Shaping.Internal.Byte_Views.Borrow (COLR_V1_Composite_Data'Unchecked_Access),
              Table => COLR_Table);
         Assert (Shaping.Results.Is_Success (Status), "generated colr v1 composite reads");
         Paint_Node :=
           Shaping.Generated.OpenType_COLR.Paint
             (COLR_Table, Positive (Shaping.Generated.OpenType_COLR.Base_Paint (COLR_Table, 1)));
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Composite,
                 "generated colr v1 composite paint kind");
         Assert (Paint_Node.Composite_Mode = 3, "generated colr v1 composite mode");
         Assert (Paint_Node.Child /= 0, "generated colr v1 composite child set");
         Assert (Paint_Node.Backdrop /= 0, "generated colr v1 composite backdrop set");
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => COLR_V1_Composite_Font_Data'Unchecked_Access,
              Table_Tag => 16#434F_4C52#,
              Payload => COLR_V1_Composite_Data,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 composite sfnt builds");
         Status :=
           Shaping.Faces.From_Owned_Bytes
             (COLR_V1_Composite_Font_Data'Unchecked_Access, COLR_V1_Face);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 composite face validates");
         Status := Shaping.Faces.COLR_V1_Base_Paint (COLR_V1_Face, 0, 110, Public_Paint_Index);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 composite base paint reads");
         Status := Shaping.Faces.COLR_V1_Paint
           (COLR_V1_Face, 0, Positive (Public_Paint_Index), Paint_Node);
         Assert (Shaping.Results.Is_Success (Status), "public colr v1 composite node reads");
         Assert (Paint_Node.Kind = Shaping.OpenType.Color.Paint_Composite,
                 "public colr v1 composite node kind");
         declare
            Broken_Composite_Data : aliased Shaping.Byte_Array := COLR_V1_Composite_Data;
         begin
            Broken_Composite_Data (53) := 255;
            Status :=
              Shaping.Generated.OpenType_COLR.Read
                (View => Shaping.Internal.Byte_Views.Borrow (Broken_Composite_Data'Unchecked_Access),
                 Table => COLR_Table);
            Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
                    "generated colr v1 composite rejects invalid mode");
         end;
      end;

      Broken_COLR_V1_Data := COLR_V1_Data;
      Broken_COLR_V1_Data (63) := 2;
      Status :=
        Shaping.Generated.OpenType_COLR.Read
          (View => Shaping.Internal.Byte_Views.Borrow (Broken_COLR_V1_Data'Unchecked_Access),
           Table => COLR_Table);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
              "generated colr v1 rejects bad layer range");

      declare
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (CBLC_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0002_0000#);
         Assert (Shaping.Results.Is_Success (Status), "cblc version");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "cblc strike count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "cblc index array offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "cblc index table size");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "cblc index table count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "cblc color ref");
         for Metric_Byte in 1 .. 24 loop
            Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
            Assert (Shaping.Results.Is_Success (Status), "cblc metrics byte");
         end loop;
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 40);
         Assert (Shaping.Results.Is_Success (Status), "cblc start glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 42);
         Assert (Shaping.Results.Is_Success (Status), "cblc end glyph");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16);
         Assert (Shaping.Results.Is_Success (Status), "cblc ppem x");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 18);
         Assert (Shaping.Results.Is_Success (Status), "cblc ppem y");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 32);
         Assert (Shaping.Results.Is_Success (Status), "cblc bit depth");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "cblc flags");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 56, "cblc fixture length");
      end;

      Status :=
        Shaping.Generated.OpenType_CBLC.Read
          (View => Shaping.Internal.Byte_Views.Borrow (CBLC_Data'Unchecked_Access),
           Table => CBLC_Table);
      Assert (Shaping.Results.Is_Success (Status), "generated cblc reads");
      Assert (Shaping.Generated.OpenType_CBLC.Strike_Count (CBLC_Table) = 1,
              "generated cblc strike count");
      Strike := Shaping.Generated.OpenType_CBLC.Strike (CBLC_Table, 1);
      Assert (Strike.First_Glyph = 40, "generated cblc first glyph");
      Assert (Strike.Last_Glyph = 42, "generated cblc last glyph");
      Assert (Strike.Glyph_Count = 3, "generated cblc glyph count");
      Assert (Strike.Pixels_Per_Em_X = 16, "generated cblc ppem x");
      Assert (Strike.Pixels_Per_Em_Y = 18, "generated cblc ppem y");
      Assert (Strike.Bit_Depth = 32, "generated cblc bit depth");
      Assert (Strike.Flags = 1, "generated cblc flags");
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Single_Table
          (Output => CBLC_Font_Data'Unchecked_Access,
           Table_Tag => 16#4342_4C43#,
           Payload => CBLC_Data,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "public cblc sfnt builds");
      Status := Shaping.Faces.From_Owned_Bytes (CBLC_Font_Data'Unchecked_Access, CBLC_Face);
      Assert (Shaping.Results.Is_Success (Status), "public cblc face validates");
      Status := Shaping.Faces.CBLC_Strike_Count (CBLC_Face, 0, CBLC_Strike_Count);
      Assert (Shaping.Results.Is_Success (Status), "public cblc strike count reads");
      Assert (CBLC_Strike_Count = 1, "public cblc strike count");
      Status := Shaping.Faces.CBLC_Strike (CBLC_Face, 0, 1, Strike);
      Assert (Shaping.Results.Is_Success (Status), "public cblc strike reads");
      Assert (Strike.First_Glyph = 40 and then Strike.Last_Glyph = 42,
              "public cblc glyph range");
      declare
         CBLC_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
         CBLC_WOFF_Data : aliased Shaping.Byte_Array := [1 .. 160 => 0];
      begin
         CBLC_WOFF_Payload (1 .. CBLC_Data'Length) := CBLC_Data;
         Build_Compressed_WOFF_Single_Table
           (Output => CBLC_WOFF_Data'Unchecked_Access,
            Table_Tag => 16#4342_4C43#,
            Payload => CBLC_WOFF_Payload,
            Written => Written,
            Status => Status);
         Assert (Shaping.Results.Is_Success (Status), "public cblc compressed WOFF builds");
         Status := Shaping.Faces.From_Owned_Bytes (CBLC_WOFF_Data'Unchecked_Access, CBLC_Face);
         Assert (Shaping.Results.Is_Success (Status), "public cblc compressed WOFF face validates");
         Status := Shaping.Faces.CBLC_Strike (CBLC_Face, 0, 1, Strike);
         Assert (Shaping.Results.Is_Success (Status), "public cblc reads compressed WOFF");
         Assert (Strike.First_Glyph = 40 and then Strike.Last_Glyph = 42,
                 "public cblc compressed WOFF glyph range");
      end;
      Status := Shaping.Faces.CBLC_Strike (CBLC_Face, 0, 2, Strike);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "public cblc rejects strike index");
      Assert (Strike.Glyph_Count = 0, "public cblc rejected strike clears");
      Broken_CBLC_Data := CBLC_Data;
      Broken_CBLC_Data (51) := 0;
      Broken_CBLC_Data (52) := 39;
      Status :=
        Shaping.Generated.OpenType_CBLC.Read
          (View => Shaping.Internal.Byte_Views.Borrow (Broken_CBLC_Data'Unchecked_Access),
           Table => CBLC_Table);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
              "generated cblc rejects reversed glyph range");
      Assert (Shaping.Generated.OpenType_CBLC.Strike_Count (CBLC_Table) = 0,
              "failed generated cblc clears output");

      declare
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (Sbix_Data'Unchecked_Access);
      begin
         Maxp_Data (2) := 1;
         Maxp_Data (6) := 2;
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "sbix version");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "sbix flags");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "sbix strike count");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 12);
         Assert (Shaping.Results.Is_Success (Status), "sbix strike offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16);
         Assert (Shaping.Results.Is_Success (Status), "sbix ppem");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 72);
         Assert (Shaping.Results.Is_Success (Status), "sbix ppi");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16);
         Assert (Shaping.Results.Is_Success (Status), "sbix glyph 0 offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 27);
         Assert (Shaping.Results.Is_Success (Status), "sbix glyph 1 offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 27);
         Assert (Shaping.Results.Is_Success (Status), "sbix glyph sentinel offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "sbix glyph x offset");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 16#FFFE#);
         Assert (Shaping.Results.Is_Success (Status), "sbix glyph y offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#706E_6720#);
         Assert (Shaping.Results.Is_Success (Status), "sbix glyph graphic type");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#10#);
         Assert (Shaping.Results.Is_Success (Status), "sbix glyph payload 1");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#20#);
         Assert (Shaping.Results.Is_Success (Status), "sbix glyph payload 2");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#30#);
         Assert (Shaping.Results.Is_Success (Status), "sbix glyph payload 3");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 39, "sbix fixture length");
      end;

      Status :=
        Shaping.Generated.OpenType_Sbix.Read
          (View => Shaping.Internal.Byte_Views.Borrow (Sbix_Data'Unchecked_Access),
           Glyph_Count => 2,
           Table => Sbix_Table);
      Assert (Shaping.Results.Is_Success (Status), "generated sbix reads");
      Assert (Shaping.Generated.OpenType_Sbix.Strike_Count (Sbix_Table) = 1,
              "generated sbix strike count");
      Assert (Shaping.Generated.OpenType_Sbix.Glyph_Record_Count (Sbix_Table) = 1,
              "generated sbix glyph record count");
      Strike := Shaping.Generated.OpenType_Sbix.Strike (Sbix_Table, 1);
      Assert (Strike.Pixels_Per_Em_X = 16, "generated sbix ppem x");
      Assert (Strike.Pixels_Per_Em_Y = 16, "generated sbix ppem y");
      Assert (Strike.Pixels_Per_Inch = 72, "generated sbix ppi");
      Assert (Strike.Flags = 1, "generated sbix flags");
      Assert (Strike.Glyph_Count = 2, "generated sbix glyph count");
      Sbix_Glyph_Record := Shaping.Generated.OpenType_Sbix.Glyph_Record (Sbix_Table, 1);
      Assert (Sbix_Glyph_Record.Glyph = 0, "generated sbix glyph id");
      Assert (Sbix_Glyph_Record.X_Offset = 1, "generated sbix x offset");
      Assert (Sbix_Glyph_Record.Y_Offset = -2, "generated sbix y offset");
      Assert
        (Sbix_Glyph_Record.Graphic_Type = Shaping.Tags.Table_Tag (Shaping.Tags.Make ('p', 'n', 'g', ' ')),
         "generated sbix graphic type");
      Assert (Sbix_Glyph_Record.Payload.Offset = 36, "generated sbix payload offset");
      Assert (Sbix_Glyph_Record.Payload.Length = 3, "generated sbix payload length");
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Two_Tables
          (Output => Sbix_Font_Data'Unchecked_Access,
           First_Tag => 16#6D61_7870#,
           First_Payload => Maxp_Data,
           Second_Tag => 16#7362_6978#,
           Second_Payload => Sbix_Data,
           Duplicate_Tag => False,
           Overlap_Tables => False,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "public sbix sfnt builds");
      Status := Shaping.Faces.From_Owned_Bytes (Sbix_Font_Data'Unchecked_Access, Sbix_Face);
      Assert (Shaping.Results.Is_Success (Status), "public sbix face validates");
      Status := Shaping.Faces.Sbix_Strike_Count (Sbix_Face, 0, Sbix_Strike_Count);
      Assert (Shaping.Results.Is_Success (Status), "public sbix strike count reads");
      Assert (Sbix_Strike_Count = 1, "public sbix strike count");
      Status := Shaping.Faces.Sbix_Strike (Sbix_Face, 0, 1, Strike);
      Assert (Shaping.Results.Is_Success (Status), "public sbix strike reads");
      Assert (Strike.Pixels_Per_Em_X = 16 and then Strike.Pixels_Per_Inch = 72,
              "public sbix strike metadata");
      Status := Shaping.Faces.Sbix_Glyph_Record (Sbix_Face, 0, 1, Sbix_Glyph_Record);
      Assert (Shaping.Results.Is_Success (Status), "public sbix glyph record reads");
      Assert (Sbix_Glyph_Record.Payload.Length = 3, "public sbix glyph payload length");
      Status := Shaping.Faces.Sbix_Glyph_Data (Sbix_Face, 0, 1, Payload_View);
      Assert (Shaping.Results.Is_Success (Status), "public sbix glyph payload view reads");
      Assert (Shaping.Faces.Byte_Length (Payload_View) = 3, "public sbix glyph payload view length");
      Status := Shaping.Faces.Read_Byte (Payload_View, 2, Payload_Byte);
      Assert (Shaping.Results.Is_Success (Status), "public sbix glyph payload byte reads");
      Assert (Payload_Byte = 16#30#, "public sbix glyph payload byte");
      declare
         Sbix_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
         Maxp_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
         Sbix_WOFF_Data : aliased Shaping.Byte_Array := [1 .. 512 => 0];
      begin
         Sbix_WOFF_Payload (1 .. Sbix_Data'Length) := Sbix_Data;
         Maxp_WOFF_Payload (1 .. Maxp_Data'Length) := Maxp_Data;
         Build_Compressed_WOFF_Three_Tables
           (Output => Sbix_WOFF_Data'Unchecked_Access,
            First_Tag => 16#6D61_7870#,
            First_Payload => Maxp_WOFF_Payload,
            Second_Tag => 16#7362_6978#,
            Second_Payload => Sbix_WOFF_Payload,
            Third_Tag => 16#4455_4D59#,
            Third_Payload => Dummy_Data,
            Written => Written,
            Status => Status);
         Assert (Shaping.Results.Is_Success (Status), "public sbix compressed WOFF builds");
         Status := Shaping.Faces.From_Owned_Bytes (Sbix_WOFF_Data'Unchecked_Access, Sbix_Face);
         Assert (Shaping.Results.Is_Success (Status), "public sbix compressed WOFF face validates");
         Status := Shaping.Faces.Sbix_Strike (Sbix_Face, 0, 1, Strike);
         Assert (Shaping.Results.Is_Success (Status), "public sbix reads compressed WOFF");
         Assert (Strike.Pixels_Per_Em_X = 16 and then Strike.Pixels_Per_Inch = 72,
                 "public sbix compressed WOFF metadata");
         Status := Shaping.Faces.Sbix_Glyph_Record (Sbix_Face, 0, 1, Sbix_Glyph_Record);
         Assert (Shaping.Results.Is_Success (Status), "public sbix compressed WOFF glyph record");
         Status := Shaping.Faces.Sbix_Glyph_Data (Sbix_Face, 0, 1, Payload_View);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Unsupported_Format,
                 "public sbix compressed WOFF glyph payload view unsupported");
         Assert (Shaping.Faces.Byte_Length (Payload_View) = 0,
                 "public sbix compressed WOFF clears payload view");
      end;
      Status := Shaping.Faces.Sbix_Strike (Sbix_Face, 0, 2, Strike);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "public sbix rejects strike index");
      Assert (Strike.Pixels_Per_Em_X = 0, "public sbix rejected strike clears");
      Broken_Sbix_Data := Sbix_Data;
      Broken_Sbix_Data (12) := 17;
      Status :=
        Shaping.Generated.OpenType_Sbix.Read
          (View => Shaping.Internal.Byte_Views.Borrow (Broken_Sbix_Data'Unchecked_Access),
           Glyph_Count => 2,
           Table => Sbix_Table);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
              "generated sbix rejects out-of-bounds strike offset");
      Assert (Shaping.Generated.OpenType_Sbix.Strike_Count (Sbix_Table) = 0,
              "failed generated sbix clears output");

      declare
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (CBDT_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 3);
         Assert (Shaping.Results.Is_Success (Status), "cbdt major");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "cbdt minor");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0102_0304#);
         Assert (Shaping.Results.Is_Success (Status), "cbdt opaque payload");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 8, "cbdt fixture length");
      end;

      Status :=
        Shaping.Generated.OpenType_CBDT.Read
          (View => Shaping.Internal.Byte_Views.Borrow (CBDT_Data'Unchecked_Access),
           Table => CBDT_Table);
      Assert (Shaping.Results.Is_Success (Status), "generated cbdt reads");
      Payload_Range := Shaping.Generated.OpenType_CBDT.Payload (CBDT_Table);
      Assert (Payload_Range.Offset = 4, "generated cbdt payload offset");
      Assert (Payload_Range.Length = 4, "generated cbdt payload length");
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Single_Table
          (Output => CBDT_Font_Data'Unchecked_Access,
           Table_Tag => 16#4342_4454#,
           Payload => CBDT_Data,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "public cbdt sfnt builds");
      Status := Shaping.Faces.From_Owned_Bytes (CBDT_Font_Data'Unchecked_Access, CBDT_Face);
      Assert (Shaping.Results.Is_Success (Status), "public cbdt face validates");
      Status := Shaping.Faces.CBDT_Payload (CBDT_Face, 0, Payload_Range);
      Assert (Shaping.Results.Is_Success (Status), "public cbdt payload reads");
      Assert (Payload_Range.Offset = 4, "public cbdt payload offset");
      Assert (Payload_Range.Length = 4, "public cbdt payload length");
      Status := Shaping.Faces.CBDT_Payload_Data (CBDT_Face, 0, Payload_View);
      Assert (Shaping.Results.Is_Success (Status), "public cbdt payload view reads");
      Assert (Shaping.Faces.Byte_Length (Payload_View) = 4, "public cbdt payload view length");
      Status := Shaping.Faces.Read_Byte (Payload_View, 0, Payload_Byte);
      Assert (Shaping.Results.Is_Success (Status), "public cbdt payload byte reads");
      Assert (Payload_Byte = 16#01#, "public cbdt payload first byte");
      Status := Shaping.Faces.Read_Byte (Payload_View, 4, Payload_Byte);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
              "public cbdt payload view rejects byte offset");
      declare
         CBDT_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
         CBDT_WOFF_Data : aliased Shaping.Byte_Array := [1 .. 160 => 0];
      begin
         CBDT_WOFF_Payload (1 .. CBDT_Data'Length) := CBDT_Data;
         Build_Compressed_WOFF_Single_Table
           (Output => CBDT_WOFF_Data'Unchecked_Access,
            Table_Tag => 16#4342_4454#,
            Payload => CBDT_WOFF_Payload,
            Written => Written,
            Status => Status);
         Assert (Shaping.Results.Is_Success (Status), "public cbdt compressed WOFF builds");
         Status := Shaping.Faces.From_Owned_Bytes (CBDT_WOFF_Data'Unchecked_Access, CBDT_Face);
         Assert (Shaping.Results.Is_Success (Status), "public cbdt compressed WOFF face validates");
         Status := Shaping.Faces.CBDT_Payload (CBDT_Face, 0, Payload_Range);
         Assert (Shaping.Results.Is_Success (Status), "public cbdt reads compressed WOFF");
         Assert (Payload_Range.Offset = 4, "public cbdt compressed WOFF payload offset");
         Assert (Payload_Range.Length = 60, "public cbdt compressed WOFF payload length");
         Status := Shaping.Faces.CBDT_Payload_Data (CBDT_Face, 0, Payload_View);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Unsupported_Format,
                 "public cbdt compressed WOFF payload view unsupported");
         Assert (Shaping.Faces.Byte_Length (Payload_View) = 0,
                 "public cbdt compressed WOFF clears payload view");
      end;
      Broken_CBDT_Data := CBDT_Data;
      Broken_CBDT_Data (1) := 0;
      Broken_CBDT_Data (2) := 2;
      Status :=
        Shaping.Generated.OpenType_CBDT.Read
          (View => Shaping.Internal.Byte_Views.Borrow (Broken_CBDT_Data'Unchecked_Access),
           Table => CBDT_Table);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
              "generated cbdt rejects unsupported version");
      Payload_Range := Shaping.Generated.OpenType_CBDT.Payload (CBDT_Table);
      Assert (Payload_Range.Length = 0, "failed generated cbdt clears output");

      declare
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (SVG_Data'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "svg version");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 10);
         Assert (Shaping.Results.Is_Success (Status), "svg index offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "svg reserved");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "svg document count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 40);
         Assert (Shaping.Results.Is_Success (Status), "svg first glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 42);
         Assert (Shaping.Results.Is_Success (Status), "svg last glyph");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 14);
         Assert (Shaping.Results.Is_Success (Status), "svg document offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 4);
         Assert (Shaping.Results.Is_Success (Status), "svg document length");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#3C#);
         Assert (Shaping.Results.Is_Success (Status), "svg payload first");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#73#);
         Assert (Shaping.Results.Is_Success (Status), "svg payload second");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#76#);
         Assert (Shaping.Results.Is_Success (Status), "svg payload third");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 16#67#);
         Assert (Shaping.Results.Is_Success (Status), "svg payload fourth");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 28, "svg fixture length");
      end;

      Status :=
        Shaping.Generated.OpenType_SVG.Read
          (View => Shaping.Internal.Byte_Views.Borrow (SVG_Data'Unchecked_Access),
           Table => SVG_Table);
      Assert (Shaping.Results.Is_Success (Status), "generated svg reads");
      Assert (Shaping.Generated.OpenType_SVG.Document_Count (SVG_Table) = 1,
              "generated svg document count");
      SVG_Range := Shaping.Generated.OpenType_SVG.Document (SVG_Table, 1);
      Assert (SVG_Range.First_Glyph = 40 and then SVG_Range.Last_Glyph = 42,
              "generated svg glyph range");
      Assert (SVG_Range.Offset = 24 and then SVG_Range.Length = 4,
              "generated svg document byte range");
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Single_Table
          (Output => SVG_Font_Data'Unchecked_Access,
           Table_Tag => 16#5356_4720#,
           Payload => SVG_Data,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "public svg sfnt builds");
      Status := Shaping.Faces.From_Owned_Bytes (SVG_Font_Data'Unchecked_Access, SVG_Face);
      Assert (Shaping.Results.Is_Success (Status), "public svg face validates");
      Status := Shaping.Faces.SVG_Document_Count (SVG_Face, 0, SVG_Document_Count);
      Assert (Shaping.Results.Is_Success (Status), "public svg document count reads");
      Assert (SVG_Document_Count = 1, "public svg document count");
      Status := Shaping.Faces.SVG_Document (SVG_Face, 0, 1, SVG_Range);
      Assert (Shaping.Results.Is_Success (Status), "public svg document reads");
      Assert (SVG_Range.First_Glyph = 40 and then SVG_Range.Last_Glyph = 42,
              "public svg glyph range");
      Assert (SVG_Range.Offset = 24 and then SVG_Range.Length = 4,
              "public svg document byte range");
      Status := Shaping.Faces.SVG_Document_Data (SVG_Face, 0, 1, Payload_View);
      Assert (Shaping.Results.Is_Success (Status), "public svg payload view reads");
      Assert (Shaping.Faces.Byte_Length (Payload_View) = 4, "public svg payload view length");
      Status := Shaping.Faces.Read_Byte (Payload_View, 3, Payload_Byte);
      Assert (Shaping.Results.Is_Success (Status), "public svg payload byte reads");
      Assert (Payload_Byte = 16#67#, "public svg payload byte");
      declare
         SVG_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
         SVG_WOFF_Data : aliased Shaping.Byte_Array := [1 .. 160 => 0];
      begin
         SVG_WOFF_Payload (1 .. SVG_Data'Length) := SVG_Data;
         Build_Compressed_WOFF_Single_Table
           (Output => SVG_WOFF_Data'Unchecked_Access,
            Table_Tag => 16#5356_4720#,
            Payload => SVG_WOFF_Payload,
            Written => Written,
            Status => Status);
         Assert (Shaping.Results.Is_Success (Status), "public svg compressed WOFF builds");
         Status := Shaping.Faces.From_Owned_Bytes (SVG_WOFF_Data'Unchecked_Access, SVG_Face);
         Assert (Shaping.Results.Is_Success (Status), "public svg compressed WOFF face validates");
         Status := Shaping.Faces.SVG_Document (SVG_Face, 0, 1, SVG_Range);
         Assert (Shaping.Results.Is_Success (Status), "public svg reads compressed WOFF");
         Assert (SVG_Range.First_Glyph = 40 and then SVG_Range.Last_Glyph = 42,
                 "public svg compressed WOFF glyph range");
         Assert (SVG_Range.Offset = 24 and then SVG_Range.Length = 4,
                 "public svg compressed WOFF byte range");
         Status := Shaping.Faces.SVG_Document_Data (SVG_Face, 0, 1, Payload_View);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Unsupported_Format,
                 "public svg compressed WOFF payload view unsupported");
         Assert (Shaping.Faces.Byte_Length (Payload_View) = 0,
                 "public svg compressed WOFF clears payload view");
      end;
      Status := Shaping.Faces.SVG_Document (SVG_Face, 0, 2, SVG_Range);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "public svg rejects document index");
      Assert (SVG_Range.Length = 0, "public svg rejected range clears");

      Broken_SVG_Data := SVG_Data;
      Broken_SVG_Data (16) := 1;
      Status :=
        Shaping.Generated.OpenType_SVG.Read
          (View => Shaping.Internal.Byte_Views.Borrow (Broken_SVG_Data'Unchecked_Access),
           Table => SVG_Table);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
              "generated svg rejects reversed glyph range");
   end;

   declare
      use Shaping.Internal.OpenType_Schemas;
      Schema : Compiled_Table_Schema;
      Fields : constant Field_Definition_Array :=
        [1 => (Stable_ID => 1,
               Kind => UInt16_Field,
               Offset => 0,
               Size => 2,
               Required => True,
               Ownership => No_Offset,
               Cycle_Behavior => No_Cycles,
               Traversal_Bound => 0),
         2 => (Stable_ID => 2,
               Kind => UInt16_Field,
               Offset => 1,
               Size => 2,
               Required => True,
               Ownership => No_Offset,
               Cycle_Behavior => No_Cycles,
               Traversal_Bound => 0)];
   begin
      Status := Build (16#7465_7374#, Fields, Schema);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "opentype schema rejects overlapping fields");
      Assert (Field_Count (Schema) = 0, "failed opentype schema clears output");
   end;

   Status :=
     Shaping.Internal.OpenType_Manifests.Validate
       (OpenType_Manifest_Source'Unchecked_Access, OpenType_Manifest);
   Assert (Shaping.Results.Is_Success (Status), "opentype manifest validates");
   Assert
     (Shaping.Internal.OpenType_Manifests.Registry_Count (OpenType_Manifest) = 2,
      "opentype manifest registry count");
   Assert
     (Shaping.Internal.OpenType_Manifests.Table_Count (OpenType_Manifest) = 1,
      "opentype manifest table count");
   Status :=
     Shaping.Internal.OpenType_Manifests.Validate
       (Broken_OpenType_Manifest_Source'Unchecked_Access, OpenType_Manifest);
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
      "opentype manifest rejects moving version");
   Assert
     (Shaping.Internal.OpenType_Manifests.Table_Count (OpenType_Manifest) = 0,
      "failed opentype manifest clears output");

   Assert (Shaping.Unicode.Is_Valid_Scalar (16#0041#), "unicode scalar accepts A");
   Assert (not Shaping.Unicode.Is_Valid_Scalar (16#D800#), "unicode scalar rejects surrogate");
   Assert
     (Shaping.Unicode.Category_Of (16#0041#) = Shaping.Unicode.Uppercase_Letter,
      "unicode uppercase category");
   Assert
     (Shaping.Unicode.Category_Of (16#0301#) = Shaping.Unicode.Nonspacing_Mark,
      "unicode mark category");
   Assert
     (Shaping.Unicode.Canonical_Combining_Class (16#0301#) = 230,
      "unicode combining class acute");
   Assert
     (Shaping.Unicode.Canonical_Combining_Class (16#094D#) = 9,
      "unicode combining class virama");
   Assert
     (Shaping.Unicode.Is_Normalization_Starter (16#0041#),
      "unicode starter base");
   Assert
     (not Shaping.Unicode.Is_Normalization_Starter (16#0301#),
      "unicode nonstarter mark");
   Assert
     (Shaping.Unicode.Decomposition_Length (16#00C0#) = 2,
      "unicode canonical decomposition length");
   Assert
     (Shaping.Unicode.Decomposition_Code (16#00C0#, 1) = 16#0041#,
      "unicode canonical decomposition first scalar");
   Assert
     (Shaping.Unicode.Decomposition_Code (16#00C0#, 2) = 16#0300#,
      "unicode canonical decomposition second scalar");
   Assert
     (Shaping.Unicode.Decomposition_Code (16#00C0#, 3) = 0,
      "unicode canonical decomposition invalid scalar index");
   Assert
     (Shaping.Unicode.Compose (16#0041#, 16#0300#, Unicode_Composed),
      "unicode canonical composition succeeds");
   Assert (Unicode_Composed = 16#00C0#, "unicode canonical composition value");
   Assert
     (not Shaping.Unicode.Compose (16#0042#, 16#0300#, Unicode_Composed),
      "unicode canonical composition missing pair");
   Assert (Unicode_Composed = 0, "unicode canonical composition clears missing pair");
   Shaping.Unicode.Compose_Checked
     (16#0041#, 16#0300#, Unicode_Composed, Unicode_Found);
   Assert (Unicode_Found, "unicode checked canonical composition succeeds");
   Assert (Unicode_Composed = 16#00C0#, "unicode checked canonical composition value");
   Shaping.Unicode.Compose_Checked
     (16#0042#, 16#0300#, Unicode_Composed, Unicode_Found);
   Assert (not Unicode_Found, "unicode checked canonical composition missing pair");
   Assert (Unicode_Composed = 0, "unicode checked canonical composition clears missing pair");
   Status :=
     Shaping.Unicode.Decompose_Canonical
       (16#00C0#, Decomposed, Decomposed_Written, Decomposed_Required);
   Assert (Shaping.Results.Is_Success (Status), "unicode canonical scalar decomposes");
   Assert (Decomposed_Written = 2, "unicode canonical scalar decomposition written");
   Assert (Decomposed_Required = 2, "unicode canonical scalar decomposition required");
   Assert (Decomposed (1) = 16#0041#, "unicode canonical scalar decomposition first");
   Assert (Decomposed (2) = 16#0300#, "unicode canonical scalar decomposition second");
   Shaping.Unicode.Decompose_Canonical_Checked
     (16#00C0#, Decomposed, Decomposed_Written, Decomposed_Required, Status);
   Assert (Shaping.Results.Is_Success (Status), "unicode checked scalar decomposes");
   Assert (Decomposed_Written = 2, "unicode checked scalar decomposition written");
   Assert (Decomposed_Required = 2, "unicode checked scalar decomposition required");
   Assert (Decomposed (1) = 16#0041#, "unicode checked scalar decomposition first");
   Assert (Decomposed (2) = 16#0300#, "unicode checked scalar decomposition second");
   Status :=
     Shaping.Unicode.Decompose_Canonical
       (16#0041#, Decomposed, Decomposed_Written, Decomposed_Required);
   Assert (Shaping.Results.Is_Success (Status), "unicode identity scalar decomposes");
   Assert (Decomposed_Written = 1, "unicode identity scalar decomposition written");
   Assert (Decomposed_Required = 1, "unicode identity scalar decomposition required");
   Assert (Decomposed (1) = 16#0041#, "unicode identity scalar decomposition value");
   Small_Decomposed := [others => 16#FFFF#];
   Status :=
     Shaping.Unicode.Decompose_Canonical
       (16#00C0#, Small_Decomposed, Decomposed_Written, Decomposed_Required);
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
      "unicode canonical scalar decomposition rejects small output");
   Assert (Decomposed_Written = 0, "unicode canonical scalar decomposition clears written");
   Assert (Decomposed_Required = 2, "unicode canonical scalar decomposition reports required");
   Assert
     (Small_Decomposed (Small_Decomposed'First) = 16#FFFF#,
      "unicode canonical scalar decomposition leaves small output unchanged");
   declare
      Source_Run : constant Shaping.Code_Point_Array :=
        [1 => 16#0041#, 2 => 16#0301#, 3 => 16#0323#];
   begin
      Status :=
        Shaping.Unicode.Decompose_Canonical_Run
          (Source_Run, Run_Decomposed, Decomposed_Written, Decomposed_Required);
      Assert (Shaping.Results.Is_Success (Status), "unicode canonical run decomposes");
      Assert (Decomposed_Written = 3, "unicode canonical run decomposition written");
      Assert (Decomposed_Required = 3, "unicode canonical run decomposition required");
      Assert (Run_Decomposed (1) = 16#0041#, "unicode canonical run keeps starter");
      Assert (Run_Decomposed (2) = 16#0323#, "unicode canonical run reorders lower class");
      Assert (Run_Decomposed (3) = 16#0301#, "unicode canonical run reorders higher class");
      Shaping.Unicode.Decompose_Canonical_Run_Checked
        (Source_Run, Run_Decomposed, Decomposed_Written, Decomposed_Required, Status);
      Assert (Shaping.Results.Is_Success (Status), "unicode checked canonical run decomposes");
      Assert (Decomposed_Written = 3, "unicode checked canonical run decomposition written");
      Assert (Decomposed_Required = 3, "unicode checked canonical run decomposition required");
      Assert (Run_Decomposed (1) = 16#0041#, "unicode checked canonical run keeps starter");
      Assert (Run_Decomposed (2) = 16#0323#, "unicode checked canonical run reorders lower class");
      Assert (Run_Decomposed (3) = 16#0301#, "unicode checked canonical run reorders higher class");
   end;
   declare
      Source_Run : constant Shaping.Code_Point_Array :=
        [1 => 16#0041#, 2 => 16#0300#];
   begin
      Status :=
        Shaping.Unicode.Compose_Canonical_Run
          (Source_Run, Run_Composed, Decomposed_Written, Decomposed_Required);
      Assert (Shaping.Results.Is_Success (Status), "unicode canonical run composes");
      Assert (Decomposed_Written = 1, "unicode canonical run composition written");
      Assert (Decomposed_Required = 1, "unicode canonical run composition required");
      Assert (Run_Composed (1) = 16#00C0#, "unicode canonical run composition value");
      Shaping.Unicode.Compose_Canonical_Run_Checked
        (Source_Run, Run_Composed, Decomposed_Written, Decomposed_Required, Status);
      Assert (Shaping.Results.Is_Success (Status), "unicode checked canonical run composes");
      Assert (Decomposed_Written = 1, "unicode checked canonical run composition written");
      Assert (Decomposed_Required = 1, "unicode checked canonical run composition required");
      Assert (Run_Composed (1) = 16#00C0#, "unicode checked canonical run composition value");
   end;
   declare
      Source_Run : constant Shaping.Code_Point_Array :=
        [1 => 16#00C0#, 2 => 16#0323#];
   begin
      Status :=
        Shaping.Unicode.Decompose_Canonical_Run
          (Source_Run, Run_Decomposed, Decomposed_Written, Decomposed_Required);
      Assert (Shaping.Results.Is_Success (Status), "unicode canonical mapped run decomposes");
      Assert (Decomposed_Written = 3, "unicode canonical mapped run written");
      Assert (Decomposed_Required = 3, "unicode canonical mapped run required");
      Assert (Run_Decomposed (1) = 16#0041#, "unicode canonical mapped run base");
      Assert (Run_Decomposed (2) = 16#0323#, "unicode canonical mapped run lower class");
      Assert (Run_Decomposed (3) = 16#0300#, "unicode canonical mapped run higher class");
   end;
   declare
      Source_Run : constant Shaping.Code_Point_Array :=
        [1 => 16#0041#, 2 => 16#0323#, 3 => 16#0300#];
   begin
      Status :=
        Shaping.Unicode.Compose_Canonical_Run
          (Source_Run, Run_Composed, Decomposed_Written, Decomposed_Required);
      Assert (Shaping.Results.Is_Success (Status), "unicode canonical run composes across mark");
      Assert (Decomposed_Written = 2, "unicode canonical run composition across mark written");
      Assert (Run_Composed (1) = 16#00C0#, "unicode canonical run composition across mark base");
      Assert (Run_Composed (2) = 16#0323#, "unicode canonical run composition keeps mark");
   end;
   Small_Decomposed := [others => 16#FFFF#];
   declare
      Source_Run : constant Shaping.Code_Point_Array :=
        [1 => 16#0041#, 2 => 16#0300#];
   begin
      Status :=
        Shaping.Unicode.Compose_Canonical_Run
          (Source_Run, Small_Decomposed, Decomposed_Written, Decomposed_Required);
      Assert
        (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
         "unicode canonical run composition rejects small output");
      Assert (Decomposed_Written = 0, "unicode canonical run composition clears written");
      Assert (Decomposed_Required = 2, "unicode canonical run composition reports required");
      Assert
        (Small_Decomposed (Small_Decomposed'First) = 16#FFFF#,
         "unicode canonical run composition leaves small output unchanged");
   end;
   Small_Decomposed := [others => 16#FFFF#];
   declare
      Source_Run : constant Shaping.Code_Point_Array :=
        [1 => 16#00C0#];
   begin
      Status :=
        Shaping.Unicode.Decompose_Canonical_Run
          (Source_Run, Small_Decomposed, Decomposed_Written, Decomposed_Required);
      Assert
        (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
         "unicode canonical run decomposition rejects small output");
      Assert (Decomposed_Written = 0, "unicode canonical run decomposition clears written");
      Assert (Decomposed_Required = 2, "unicode canonical run decomposition reports required");
      Assert
        (Small_Decomposed (Small_Decomposed'First) = 16#FFFF#,
         "unicode canonical run decomposition leaves small output unchanged");
   end;
   declare
      Sequence : Shaping.Code_Point_Array :=
        [1 => 16#0041#, 2 => 16#0301#, 3 => 16#0323#];
   begin
      Shaping.Unicode.Reorder_Canonical (Sequence);
      Assert (Sequence (1) = 16#0041#, "unicode reorder keeps starter");
      Assert (Sequence (2) = 16#0323#, "unicode reorder lower class first");
      Assert (Sequence (3) = 16#0301#, "unicode reorder higher class last");
   end;
   Assert
     (Shaping.Unicode.Script_Of (16#0041#) = Shaping.Unicode.Latin,
      "unicode latin script");
   Assert
     (Shaping.Unicode.Script_Of (16#0627#) = Shaping.Unicode.Arabic,
      "unicode arabic script");
   Assert
     (Shaping.Unicode.Script_Of (16#0301#) = Shaping.Unicode.Inherited,
      "unicode inherited mark script");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Other_Category) = "other",
      "unicode other category image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Uppercase_Letter) = "uppercase-letter",
      "unicode uppercase category image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Lowercase_Letter) = "lowercase-letter",
      "unicode lowercase category image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Other_Letter) = "other-letter",
      "unicode other letter category image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Nonspacing_Mark) = "nonspacing-mark",
      "unicode nonspacing mark category image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Decimal_Number) = "decimal-number",
      "unicode decimal number category image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Space_Separator) = "space-separator",
      "unicode space separator category image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Format) = "format",
      "unicode format category image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Unknown_Script_Property) = "unknown",
      "unicode unknown script image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Common) = "common",
      "unicode common script image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Inherited) = "inherited",
      "unicode inherited script image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Latin) = "latin",
      "unicode latin script image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Greek) = "greek",
      "unicode greek script image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Cyrillic) = "cyrillic",
      "unicode cyrillic script image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Hebrew) = "hebrew",
      "unicode hebrew script image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Arabic) = "arabic",
      "unicode arabic script image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Devanagari) = "devanagari",
      "unicode devanagari script image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Bengali) = "bengali",
      "unicode bengali script image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Thai) = "thai",
      "unicode thai script image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Lao) = "lao",
      "unicode lao script image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Tibetan) = "tibetan",
      "unicode tibetan script image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Hangul) = "hangul",
      "unicode hangul script image");
   Assert
     (Shaping.Unicode.Joining_Type_Of (16#0628#) = Shaping.Unicode.Dual_Joining,
      "unicode beh joining type");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Non_Joining) = "non-joining",
      "unicode non joining image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Right_Joining) = "right-joining",
      "unicode right joining image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Left_Joining) = "left-joining",
      "unicode left joining image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Dual_Joining) = "dual-joining",
      "unicode dual joining image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Join_Causing) = "join-causing",
      "unicode join causing image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Transparent_Joining) = "transparent",
      "unicode transparent joining image");
   Assert
     (Shaping.Unicode.Joining_Group_Of (16#0628#) = Shaping.Unicode.Beh_Group,
      "unicode beh joining group");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.No_Joining_Group) = "none",
      "unicode no joining group image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Alef_Group) = "alef",
      "unicode alef joining group image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Beh_Group) = "beh",
      "unicode beh joining group image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Dal_Group) = "dal",
      "unicode dal joining group image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Heh_Group) = "heh",
      "unicode heh joining group image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Lam_Group) = "lam",
      "unicode lam joining group image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Reh_Group) = "reh",
      "unicode reh joining group image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Yeh_Group) = "yeh",
      "unicode yeh joining group image");
   Assert
     (Shaping.Unicode.Vertical_Orientation_Of (16#AC00#) = Shaping.Unicode.Upright,
      "unicode hangul vertical orientation");
   Assert
     (Shaping.Unicode.Vertical_Orientation_Of (16#0041#) = Shaping.Unicode.Rotated,
      "unicode latin vertical orientation");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Upright) = "upright",
      "unicode upright vertical orientation image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Rotated) = "rotated",
      "unicode rotated vertical orientation image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Transformed_Upright) = "transformed-upright",
      "unicode transformed upright orientation image");
   Assert
     (Shaping.Unicode.Image (Shaping.Unicode.Transformed_Rotated) = "transformed-rotated",
      "unicode transformed rotated orientation image");
   Assert
     (Shaping.Unicode.Is_Default_Ignorable (16#200D#),
      "unicode default ignorable zwj");
   Assert
     (Shaping.Unicode.Is_Variation_Selector (16#FE0F#),
      "unicode variation selector");
   Assert
     (Shaping.Unicode.Is_Noncharacter (16#10FFFF#),
      "unicode noncharacter");
   Status :=
     Shaping.Internal.Unicode_Manifests.Validate
       (Unicode_Manifest_Source'Unchecked_Access, Unicode_Manifest);
   Assert (Shaping.Results.Is_Success (Status), "unicode manifest validates");
   Assert
     (Shaping.Internal.Unicode_Manifests.File_Count (Unicode_Manifest) = 2,
      "unicode manifest file count");
   Status :=
     Shaping.Internal.Unicode_Manifests.Validate
       (Broken_Unicode_Manifest_Source'Unchecked_Access, Unicode_Manifest);
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
      "unicode manifest rejects moving version");
   Assert
     (Shaping.Internal.Unicode_Manifests.File_Count (Unicode_Manifest) = 0,
      "failed unicode manifest clears output");
   Status :=
     Shaping.Internal.Unicode_Data_Importer.Import
       (Unicode_Data_Source'Unchecked_Access, Unicode_Data);
   Assert (Shaping.Results.Is_Success (Status), "unicode data source imports");
   Assert
     (Shaping.Internal.Unicode_Data_Importer.Record_Count (Unicode_Data) = 3,
      "unicode data record count");
   Assert
     (Shaping.Internal.Unicode_Data_Importer.Code (Unicode_Data, 1) = 16#0041#,
      "unicode data first record code");
   Assert
     (Shaping.Internal.Unicode_Data_Importer.General_Category_Span (Unicode_Data, 1).First > 0,
      "unicode data general category span");
   Assert
     (Shaping.Internal.Unicode_Data_Importer.Canonical_Combining_Class (Unicode_Data, 3) = 230,
      "unicode data canonical combining class");
   Assert
     (Shaping.Internal.Unicode_Data_Importer.Decomposition_Span (Unicode_Data, 2).First > 0,
      "unicode data decomposition span");
   Assert
     (Shaping.Internal.Unicode_Data_Importer.Code (Unicode_Data, 4) = 0,
      "unicode data invalid index code");
   Status :=
     Shaping.Internal.Unicode_Data_Generation.Compile_Records
       (Unicode_Data_Source'Unchecked_Access,
        Unicode_Data,
        Unicode_Data_Model);
   Assert (Shaping.Results.Is_Success (Status), "unicode data generation model compiles");
   Assert
     (Shaping.Internal.Unicode_Data_Generation.Record_Count (Unicode_Data_Model) = 3,
      "unicode data generation model count");
   Assert
     (Shaping.Internal.Unicode_Data_Generation.Code (Unicode_Data_Model, 2) = 16#00C0#,
      "unicode data generation model code");
   Assert
     (Shaping.Internal.Unicode_Data_Generation.Category (Unicode_Data_Model, 1)
      = Shaping.Unicode.Uppercase_Letter,
      "unicode data generation model category");
   Assert
     (Shaping.Internal.Unicode_Data_Generation.Canonical_Combining_Class (Unicode_Data_Model, 3) = 230,
      "unicode data generation model canonical class");
   Assert
     (Shaping.Internal.Unicode_Data_Generation.Category_Of (Unicode_Data_Model, 16#0301#)
      = Shaping.Unicode.Nonspacing_Mark,
      "unicode data generation model category lookup");
   Assert
     (Shaping.Internal.Unicode_Data_Generation.Canonical_Combining_Class_Of
        (Unicode_Data_Model, 16#0301#) = 230,
      "unicode data generation model canonical class lookup");
   Assert
     (Shaping.Internal.Unicode_Data_Generation.Category_Of (Unicode_Data_Model, 16#0100#)
      = Shaping.Unicode.Other_Category,
      "unicode data generation model missing category lookup");
   Status :=
     Shaping.Internal.Unicode_Data_Generation.Compile_Records_With_Decomposition
       (Unicode_Data_Source'Unchecked_Access,
        Unicode_Data,
        Unicode_Data_Model);
   Assert (Shaping.Results.Is_Success (Status), "unicode decomposition generation model compiles");
   Assert
     (Shaping.Internal.Unicode_Data_Generation.Decomposition_Length (Unicode_Data_Model, 2) = 2,
      "unicode decomposition generation model length");
   Assert
     (Shaping.Internal.Unicode_Data_Generation.Decomposition_Code (Unicode_Data_Model, 2, 1) = 16#0041#,
      "unicode decomposition generation model first scalar");
   Assert
     (Shaping.Internal.Unicode_Data_Generation.Decomposition_Code (Unicode_Data_Model, 2, 2) = 16#0300#,
      "unicode decomposition generation model second scalar");
   Assert
     (Shaping.Internal.Unicode_Data_Generation.Decomposition_Code (Unicode_Data_Model, 2, 3) = 0,
      "unicode decomposition generation model invalid scalar index");
   Status :=
     Shaping.Internal.Unicode_Set_Importer.Import
       (Empty_Unicode_Set_Source'Unchecked_Access, Unicode_Set);
   Assert (Shaping.Results.Is_Success (Status), "empty unicode set source imports");
   Status :=
     Shaping.Internal.Unicode_Composition_Generation.Compile_Compositions
       (Unicode_Data_Model,
        Unicode_Set,
        Unicode_Compositions);
   Assert (Shaping.Results.Is_Success (Status), "unicode composition generation compiles");
   Assert
     (Shaping.Internal.Unicode_Composition_Generation.Composition_Count (Unicode_Compositions) = 1,
      "unicode composition generation count");
   Status :=
     Shaping.Internal.Unicode_Ada_Generator.Emit_Composition_Body
       (Unicode_Compositions,
        "Shaping.Generated.Test_Composition",
        Generated_Output,
        Generated_Written);
   Assert (Shaping.Results.Is_Success (Status), "unicode composition ada generator emits body");
   Assert
     (Generated_Written = Expected_Unicode_Composition_Generated'Length,
      "unicode composition ada generator length");
   Assert
     (Generated_Output (Generated_Output'First .. Generated_Output'First + Generated_Written - 1)
      = Expected_Unicode_Composition_Generated,
      "unicode composition ada generator deterministic output");
   Status :=
     Shaping.Internal.Unicode_Ada_Generator.Emit_Composition_Body
       (Unicode_Compositions,
        "Shaping.Generated.Test_Composition",
        Small_Generated_Output,
        Generated_Written);
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
      "unicode composition ada generator rejects small output");
   Assert (Generated_Written = 0, "unicode composition ada generator clears written count");
   Assert
     (Small_Generated_Output = [Small_Generated_Output'Range => 'Y'],
      "unicode composition ada generator leaves small output unchanged");
   Assert
     (Shaping.Internal.Unicode_Composition_Generation.First_Code (Unicode_Compositions, 1) = 16#0041#,
      "unicode composition generation first scalar");
   Assert
     (Shaping.Internal.Unicode_Composition_Generation.Second_Code (Unicode_Compositions, 1) = 16#0300#,
      "unicode composition generation second scalar");
   Assert
     (Shaping.Internal.Unicode_Composition_Generation.Composed_Code (Unicode_Compositions, 1) = 16#00C0#,
      "unicode composition generation composed scalar");
   Assert
     (Shaping.Internal.Unicode_Composition_Generation.Compose
        (Unicode_Compositions, 16#0041#, 16#0300#, Unicode_Composed),
      "unicode composition generation lookup");
   Assert (Unicode_Composed = 16#00C0#, "unicode composition generation lookup value");
   Assert
     (not Shaping.Internal.Unicode_Composition_Generation.Compose
        (Unicode_Compositions, 16#0042#, 16#0300#, Unicode_Composed),
      "unicode composition generation missing lookup");
   Assert (Unicode_Composed = 0, "unicode composition generation clears missing lookup");
   Status :=
     Shaping.Internal.Unicode_Set_Importer.Import
       (Unicode_Composition_Exclusion_Source'Unchecked_Access, Unicode_Set);
   Assert (Shaping.Results.Is_Success (Status), "unicode composition exclusion source imports");
   Status :=
     Shaping.Internal.Unicode_Composition_Generation.Compile_Compositions
       (Unicode_Data_Model,
        Unicode_Set,
        Unicode_Compositions);
   Assert (Shaping.Results.Is_Success (Status), "unicode excluded composition generation compiles");
   Assert
     (Shaping.Internal.Unicode_Composition_Generation.Composition_Count (Unicode_Compositions) = 0,
      "unicode composition generation honors exclusions");
   Status :=
     Shaping.Internal.Unicode_Ada_Generator.Emit_Decomposition_Body
       (Unicode_Data_Model,
        "Shaping.Generated.Test_Decomposition",
        Generated_Output,
        Generated_Written);
   Assert (Shaping.Results.Is_Success (Status), "unicode decomposition ada generator emits body");
   Assert
     (Generated_Written = Expected_Unicode_Decomposition_Generated'Length,
      "unicode decomposition ada generator length");
   Assert
     (Generated_Output (Generated_Output'First .. Generated_Output'First + Generated_Written - 1)
      = Expected_Unicode_Decomposition_Generated,
      "unicode decomposition ada generator deterministic output");
   Status :=
     Shaping.Internal.Unicode_Ada_Generator.Emit_Decomposition_Body
       (Unicode_Data_Model,
        "Shaping.Generated.Test_Decomposition",
        Small_Generated_Output,
        Generated_Written);
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
      "unicode decomposition ada generator rejects small output");
   Assert (Generated_Written = 0, "unicode decomposition ada generator clears written count");
   Assert
     (Small_Generated_Output = [Small_Generated_Output'Range => 'Y'],
      "unicode decomposition ada generator leaves small output unchanged");
   Status :=
     Shaping.Internal.Unicode_Ada_Generator.Emit_Record_Body
       (Unicode_Data_Model,
        "Shaping.Generated.Test_Unicode_Data",
        Generated_Output,
        Generated_Written);
   Assert (Shaping.Results.Is_Success (Status), "unicode data ada generator emits body");
   Assert
     (Generated_Written = Expected_Unicode_Record_Generated'Length,
      "unicode data ada generator length");
   Assert
     (Generated_Output (Generated_Output'First .. Generated_Output'First + Generated_Written - 1)
      = Expected_Unicode_Record_Generated,
      "unicode data ada generator deterministic output");
   Status :=
     Shaping.Internal.Unicode_Ada_Generator.Emit_Record_Body
       (Unicode_Data_Model,
        "Shaping.Generated.Test_Unicode_Data",
        Small_Generated_Output,
        Generated_Written);
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
      "unicode data ada generator rejects small output");
   Assert (Generated_Written = 0, "unicode data ada generator clears written count");
   Assert
     (Small_Generated_Output = [Small_Generated_Output'Range => 'Y'],
      "unicode data ada generator leaves small output unchanged");
   Status :=
     Shaping.Internal.Unicode_Data_Importer.Import
       (Duplicate_Unicode_Data_Source'Unchecked_Access, Unicode_Data);
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
      "unicode data source rejects duplicate records");
   Assert
     (Shaping.Internal.Unicode_Data_Importer.Record_Count (Unicode_Data) = 0,
      "failed unicode data source clears duplicate output");
   Status :=
     Shaping.Internal.Unicode_Data_Importer.Import
       (Surrogate_Unicode_Data_Source'Unchecked_Access, Unicode_Data);
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
      "unicode data source rejects surrogate records");
   Assert
     (Shaping.Internal.Unicode_Data_Importer.Record_Count (Unicode_Data) = 0,
      "failed unicode data source clears surrogate output");
   Status :=
     Shaping.Internal.Unicode_Data_Importer.Import
       (Broken_CCC_Unicode_Data_Source'Unchecked_Access, Unicode_Data);
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
      "unicode data source rejects invalid canonical class");
   Assert
     (Shaping.Internal.Unicode_Data_Importer.Record_Count (Unicode_Data) = 0,
      "failed unicode data source clears canonical-class output");
   Status :=
     Shaping.Internal.Unicode_Data_Importer.Import
       (Unknown_Category_Unicode_Data_Source'Unchecked_Access, Unicode_Data);
   Assert (Shaping.Results.Is_Success (Status), "unicode data source imports unknown category");
   Status :=
     Shaping.Internal.Unicode_Data_Generation.Compile_Records
       (Unknown_Category_Unicode_Data_Source'Unchecked_Access,
        Unicode_Data,
        Unicode_Data_Model);
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
      "unicode data generation model rejects unknown category");
   Assert
     (Shaping.Internal.Unicode_Data_Generation.Record_Count (Unicode_Data_Model) = 0,
      "failed unicode data generation model clears output");
   Status :=
     Shaping.Internal.Unicode_Data_Importer.Import
       (Tagged_Decomposition_Unicode_Data_Source'Unchecked_Access, Unicode_Data);
   Assert (Shaping.Results.Is_Success (Status), "unicode data imports tagged decomposition");
   Status :=
     Shaping.Internal.Unicode_Data_Generation.Compile_Records_With_Decomposition
       (Tagged_Decomposition_Unicode_Data_Source'Unchecked_Access,
        Unicode_Data,
        Unicode_Data_Model);
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
      "unicode decomposition generation rejects tagged mappings");
   Assert
     (Shaping.Internal.Unicode_Data_Generation.Record_Count (Unicode_Data_Model) = 0,
      "failed unicode decomposition generation clears output");
   Status :=
     Shaping.Internal.Unicode_Set_Importer.Import
       (Unicode_Set_Source'Unchecked_Access, Unicode_Set);
   Assert (Shaping.Results.Is_Success (Status), "unicode set source imports");
   Assert
     (Shaping.Internal.Unicode_Set_Importer.Range_Count (Unicode_Set) = 2,
      "unicode set source range count");
   Assert
     (Shaping.Internal.Unicode_Set_Importer.First_Code (Unicode_Set, 1) = 16#0340#,
      "unicode set source first scalar");
   Assert
     (Shaping.Internal.Unicode_Set_Importer.Last_Code (Unicode_Set, 2) = 16#095F#,
      "unicode set source range end");
   Assert
     (Shaping.Internal.Unicode_Set_Importer.Contains (Unicode_Set, 16#095A#),
      "unicode set source contains range scalar");
   Assert
     (not Shaping.Internal.Unicode_Set_Importer.Contains (Unicode_Set, 16#0960#),
      "unicode set source rejects missing scalar");
   Assert
     (Shaping.Internal.Unicode_Set_Importer.First_Code (Unicode_Set, 3) = 0,
      "unicode set source invalid index");
   Status :=
     Shaping.Internal.Unicode_Set_Importer.Import
       (Reversed_Unicode_Set_Source'Unchecked_Access, Unicode_Set);
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
      "unicode set source rejects reversed range");
   Assert
     (Shaping.Internal.Unicode_Set_Importer.Range_Count (Unicode_Set) = 0,
      "failed unicode set source clears reversed output");
   Status :=
     Shaping.Internal.Unicode_Set_Importer.Import
       (Overlap_Unicode_Set_Source'Unchecked_Access, Unicode_Set);
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
      "unicode set source rejects overlap");
   Assert
     (Shaping.Internal.Unicode_Set_Importer.Range_Count (Unicode_Set) = 0,
      "failed unicode set source clears overlap output");
   Status :=
     Shaping.Internal.Unicode_Set_Importer.Import
       (Surrogate_Unicode_Set_Source'Unchecked_Access, Unicode_Set);
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
      "unicode set source rejects surrogate");
   Assert
     (Shaping.Internal.Unicode_Set_Importer.Range_Count (Unicode_Set) = 0,
      "failed unicode set source clears surrogate output");
   Status :=
     Shaping.Internal.Unicode_Property_Importer.Import
       (Unicode_Property_Source'Unchecked_Access, Unicode_Property_File);
   Assert (Shaping.Results.Is_Success (Status), "unicode property source imports");
   Assert
     (Shaping.Internal.Unicode_Property_Importer.Range_Count (Unicode_Property_File) = 2,
      "unicode property source range count");
   Assert
     (Shaping.Internal.Unicode_Property_Importer.First_Code (Unicode_Property_File, 1) = 16#0041#,
      "unicode property source first range start");
   Assert
     (Shaping.Internal.Unicode_Property_Importer.Last_Code (Unicode_Property_File, 1) = 16#005A#,
      "unicode property source first range end");
   Assert
     (Shaping.Internal.Unicode_Property_Importer.First_Code (Unicode_Property_File, 2) = 16#0300#,
      "unicode property source singleton start");
   Assert
     (Shaping.Internal.Unicode_Property_Importer.Property_Name_Span (Unicode_Property_File, 1).First > 0,
      "unicode property source records property name span");
   Assert
     (Shaping.Internal.Unicode_Property_Importer.Property_Name_Span (Unicode_Property_File, 3).First = 0,
      "unicode property source invalid index returns empty span");
   Status :=
     Shaping.Internal.Unicode_Property_Generation.Compile_Script_Ranges
       (Unicode_Property_Source'Unchecked_Access,
        Unicode_Property_File,
        Unicode_Script_Model);
   Assert (Shaping.Results.Is_Success (Status), "unicode script ranges compile");
   Assert
     (Shaping.Internal.Unicode_Property_Generation.Script_Range_Count (Unicode_Script_Model) = 2,
      "unicode script range model count");
   Assert
     (Shaping.Internal.Unicode_Property_Generation.Script_First_Code (Unicode_Script_Model, 1) = 16#0041#,
      "unicode script range model first code");
   Assert
     (Shaping.Internal.Unicode_Property_Generation.Script_Last_Code (Unicode_Script_Model, 1) = 16#005A#,
      "unicode script range model last code");
   Assert
     (Shaping.Internal.Unicode_Property_Generation.Range_Script (Unicode_Script_Model, 1)
      = Shaping.Unicode.Latin,
      "unicode script range model script");
   Assert
     (Shaping.Internal.Unicode_Property_Generation.Script_For_Code (Unicode_Script_Model, 16#0042#)
      = Shaping.Unicode.Latin,
      "unicode script range model lookup inside range");
   Assert
     (Shaping.Internal.Unicode_Property_Generation.Script_For_Code (Unicode_Script_Model, 16#0300#)
      = Shaping.Unicode.Inherited,
      "unicode script range model lookup singleton");
   Assert
     (Shaping.Internal.Unicode_Property_Generation.Script_For_Code (Unicode_Script_Model, 16#0100#)
      = Shaping.Unicode.Unknown_Script_Property,
      "unicode script range model lookup missing");
   Status :=
     Shaping.Internal.Unicode_Ada_Generator.Emit_Script_Body
       (Unicode_Script_Model,
        "Shaping.Generated.Test_Unicode",
        Generated_Output,
        Generated_Written);
   Assert (Shaping.Results.Is_Success (Status), "unicode script ada generator emits body");
   Assert
     (Generated_Written = Expected_Unicode_Generated'Length,
      "unicode script ada generator length");
   Assert
     (Generated_Output (Generated_Output'First .. Generated_Output'First + Generated_Written - 1)
      = Expected_Unicode_Generated,
      "unicode script ada generator deterministic output");
   Status :=
     Shaping.Internal.Unicode_Ada_Generator.Emit_Script_Body
       (Unicode_Script_Model,
        "Shaping.Generated.Test_Unicode",
        Small_Generated_Output,
        Generated_Written);
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
      "unicode script ada generator rejects small output");
   Assert (Generated_Written = 0, "unicode script ada generator clears written count");
   Assert
     (Small_Generated_Output = [Small_Generated_Output'Range => 'Y'],
      "unicode script ada generator leaves small output unchanged");
   Status :=
     Shaping.Internal.Unicode_Property_Importer.Import
       (Reversed_Unicode_Property_Source'Unchecked_Access, Unicode_Property_File);
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
      "unicode property source rejects reversed range");
   Assert
     (Shaping.Internal.Unicode_Property_Importer.Range_Count (Unicode_Property_File) = 0,
      "failed unicode property source clears reversed output");
   Status :=
     Shaping.Internal.Unicode_Property_Importer.Import
       (Overlap_Unicode_Property_Source'Unchecked_Access, Unicode_Property_File);
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
      "unicode property source rejects overlapping ranges");
   Assert
     (Shaping.Internal.Unicode_Property_Importer.Range_Count (Unicode_Property_File) = 0,
      "failed unicode property source clears overlap output");
   Status :=
     Shaping.Internal.Unicode_Property_Importer.Import
       (Surrogate_Unicode_Property_Source'Unchecked_Access, Unicode_Property_File);
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
      "unicode property source rejects surrogate code points");
   Assert
     (Shaping.Internal.Unicode_Property_Importer.Range_Count (Unicode_Property_File) = 0,
      "failed unicode property source clears surrogate output");
   Status :=
     Shaping.Internal.Unicode_Property_Importer.Import
       (Unknown_Script_Property_Source'Unchecked_Access, Unicode_Property_File);
   Assert (Shaping.Results.Is_Success (Status), "unicode property source imports unknown name");
   Status :=
     Shaping.Internal.Unicode_Property_Generation.Compile_Script_Ranges
       (Unknown_Script_Property_Source'Unchecked_Access,
        Unicode_Property_File,
        Unicode_Script_Model);
   Assert
     (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
      "unicode script range compiler rejects unknown property name");
   Assert
     (Shaping.Internal.Unicode_Property_Generation.Script_Range_Count (Unicode_Script_Model) = 0,
      "failed unicode script range compiler clears output");
   Assert
     (Shaping.Unicode.Is_Hangul_Syllable (16#AC00#),
      "unicode hangul syllable");
   Shaping.Unicode.Decompose_Hangul
     (Value => 16#AC01#,
      First => Hangul_First,
      Second => Hangul_Second,
      Third => Hangul_Third,
      Length => Hangul_Length);
   Assert (Hangul_Length = 3, "unicode hangul decomposition length");
   Assert (Hangul_First = 16#1100#, "unicode hangul decomposition leading");
   Assert (Hangul_Second = 16#1161#, "unicode hangul decomposition vowel");
   Assert (Hangul_Third = 16#11A8#, "unicode hangul decomposition trailing");
   Assert
     (Shaping.Unicode.Compose_Hangul (16#1100#, 16#1161#, Hangul_Composed),
      "unicode hangul compose lv");
   Assert (Hangul_Composed = 16#AC00#, "unicode hangul composed lv value");
   Shaping.Unicode.Compose_Hangul_Checked
     (16#1100#, 16#1161#, Hangul_Composed, Unicode_Found);
   Assert (Unicode_Found, "unicode checked hangul compose lv");
   Assert (Hangul_Composed = 16#AC00#, "unicode checked hangul composed lv value");
   Assert
     (Shaping.Unicode.Compose (16#1100#, 16#1161#, Hangul_Composed),
      "unicode canonical compose falls back to hangul");
   Assert (Hangul_Composed = 16#AC00#, "unicode canonical compose hangul value");
   Status :=
     Shaping.Unicode.Decompose_Canonical
       (16#AC01#, Decomposed, Decomposed_Written, Decomposed_Required);
   Assert (Shaping.Results.Is_Success (Status), "unicode canonical hangul decomposes");
   Assert (Decomposed_Written = 3, "unicode canonical hangul decomposition written");
   Assert (Decomposed_Required = 3, "unicode canonical hangul decomposition required");
   Assert (Decomposed (1) = 16#1100#, "unicode canonical hangul decomposition leading");
   Assert (Decomposed (2) = 16#1161#, "unicode canonical hangul decomposition vowel");
   Assert (Decomposed (3) = 16#11A8#, "unicode canonical hangul decomposition trailing");
   Assert
     (Shaping.Unicode.Compose_Hangul (Hangul_Composed, 16#11A8#, Hangul_Composed),
      "unicode hangul compose lvt");
   Assert (Hangul_Composed = 16#AC01#, "unicode hangul composed lvt value");
   Shaping.Unicode.Compose_Hangul_Checked
     (16#AC00#, 16#11A8#, Hangul_Composed, Unicode_Found);
   Assert (Unicode_Found, "unicode checked hangul compose lvt");
   Assert (Hangul_Composed = 16#AC01#, "unicode checked hangul composed lvt value");
   Assert (Shaping.Scripts.Count = 23, "script registry count");
   Assert
     (Shaping.Scripts.Image (Shaping.Dedicated) = "dedicated",
      "script dedicated support image");
   Assert
     (Shaping.Scripts.Image (Shaping.Universal) = "universal",
      "script universal support image");
   Assert
     (Shaping.Scripts.Image (Shaping.Generic_Support) = "generic",
      "script generic support image");
   Assert
     (Shaping.Scripts.Image (Shaping.Provisional) = "provisional",
      "script provisional support image");
   Assert
     (Shaping.Scripts.Image (Shaping.Unsupported) = "unsupported",
      "script unsupported support image");
   Assert
     (Shaping.Scripts.Support (Shaping.Scripts.Latin_Script) = Shaping.Generic_Support,
      "latin generic support");
   Assert
     (Shaping.Scripts.Support (Shaping.Scripts.Arabic_Script) = Shaping.Dedicated,
      "arabic dedicated support");
   Assert
     (Shaping.Scripts.Support (Shaping.Scripts.Syriac_Script) = Shaping.Dedicated,
      "syriac dedicated support");
   Assert
     (Shaping.Scripts.Support (Shaping.Scripts.Khmer_Script) = Shaping.Dedicated,
      "khmer dedicated support");
   Assert
     (Shaping.Scripts.Support (Shaping.Scripts.Unknown_Script) = Shaping.Unsupported,
      "unknown script unsupported");
   Assert
     (Shaping.Scripts.Image (Shaping.Scripts.No_Pipeline) = "none",
      "script no pipeline image");
   Assert
     (Shaping.Scripts.Image (Shaping.Scripts.Generic_OpenType) = "generic-opentype",
      "script generic opentype pipeline image");
   Assert
     (Shaping.Scripts.Image (Shaping.Scripts.Arabic_Family) = "arabic-family",
      "script arabic family pipeline image");
   Assert
     (Shaping.Scripts.Image (Shaping.Scripts.Indic) = "indic",
      "script indic pipeline image");
   Assert
     (Shaping.Scripts.Image (Shaping.Scripts.Universal_Shaping_Engine)
      = "universal-shaping-engine",
      "script use pipeline image");
   Assert
     (Shaping.Scripts.Image (Shaping.Scripts.Hangul) = "hangul",
      "script hangul pipeline image");
   Assert
     (Shaping.Scripts.Pipeline (Shaping.Scripts.Latin_Script) = Shaping.Scripts.Generic_OpenType,
      "latin generic pipeline");
   Assert
     (Shaping.Scripts.Pipeline (Shaping.Scripts.Arabic_Script) = Shaping.Scripts.Arabic_Family,
      "arabic pipeline");
   Assert
     (Shaping.Scripts.Pipeline (Shaping.Scripts.Devanagari_Script) = Shaping.Scripts.Indic,
      "devanagari indic pipeline");
   Assert
     (Shaping.Scripts.Pipeline (Shaping.Scripts.Khmer_Script)
      = Shaping.Scripts.Universal_Shaping_Engine,
      "khmer use pipeline");
   Assert
     (Shaping.Scripts.Pipeline (Shaping.Scripts.Hangul_Script) = Shaping.Scripts.Hangul,
      "hangul pipeline");
   Assert (Shaping.Scripts.Is_Complex (Shaping.Scripts.Hangul_Script),
           "hangul is complex");
   Assert
     (Shaping.Complex.Arabic_Form (16#0628#) = Shaping.Complex.Medial_Form,
      "arabic dual joining class");
   Assert
     (Shaping.Complex.Arabic_Form (16#064B#) = Shaping.Complex.Transparent_Form,
      "arabic transparent class");
   Assert (Shaping.Complex.Image (Shaping.Complex.No_Joining_Form) = "none",
           "arabic no joining form image");
   Assert (Shaping.Complex.Image (Shaping.Complex.Isolated_Form) = "isolated",
           "arabic isolated form image");
   Assert (Shaping.Complex.Image (Shaping.Complex.Initial_Form) = "initial",
           "arabic initial form image");
   Assert (Shaping.Complex.Image (Shaping.Complex.Medial_Form) = "medial",
           "arabic medial form image");
   Assert (Shaping.Complex.Image (Shaping.Complex.Final_Form) = "final",
           "arabic final form image");
   Assert (Shaping.Complex.Image (Shaping.Complex.Transparent_Form) = "transparent",
           "arabic transparent form image");
   Assert
     (Shaping.Complex.Indic_Class (16#0915#) = Shaping.Complex.Indic_Consonant,
      "indic consonant class");
   Assert
     (Shaping.Complex.Indic_Class (16#094D#) = Shaping.Complex.Indic_Virama,
      "indic virama class");
   Assert (Shaping.Complex.Image (Shaping.Complex.Not_Indic) = "not-indic",
           "not indic image");
   Assert (Shaping.Complex.Image (Shaping.Complex.Indic_Consonant) = "consonant",
           "indic consonant image");
   Assert (Shaping.Complex.Image (Shaping.Complex.Indic_Matra) = "matra",
           "indic matra image");
   Assert (Shaping.Complex.Image (Shaping.Complex.Indic_Virama) = "virama",
           "indic virama image");
   Assert (Shaping.Complex.Image (Shaping.Complex.Indic_Nukta) = "nukta",
           "indic nukta image");
   Assert (Shaping.Complex.Image (Shaping.Complex.Indic_Number) = "number",
           "indic number image");
   Assert (Shaping.Complex.Image (Shaping.Complex.Indic_Mark) = "mark",
           "indic mark image");
   Assert
     (Shaping.Complex.USE_Class (16#200D#) = Shaping.Complex.USE_Joiner,
      "use joiner class");
   Assert (Shaping.Complex.Image (Shaping.Complex.Not_USE) = "not-use",
           "not use image");
   Assert (Shaping.Complex.Image (Shaping.Complex.USE_Base) = "base",
           "use base image");
   Assert (Shaping.Complex.Image (Shaping.Complex.USE_Mark) = "mark",
           "use mark image");
   Assert (Shaping.Complex.Image (Shaping.Complex.USE_Number) = "number",
           "use number image");
   Assert (Shaping.Complex.Image (Shaping.Complex.USE_Joiner) = "joiner",
           "use joiner image");
   Assert
     (Shaping.Complex.Hangul_Class (16#AC00#) = Shaping.Complex.Hangul_LV,
      "hangul lv class");
   Assert
     (Shaping.Complex.Hangul_Class (16#AC01#) = Shaping.Complex.Hangul_LVT,
      "hangul lvt class");
   Assert (Shaping.Complex.Image (Shaping.Complex.Not_Hangul) = "not-hangul",
           "not hangul image");
   Assert (Shaping.Complex.Image (Shaping.Complex.Hangul_L) = "l",
           "hangul l image");
   Assert (Shaping.Complex.Image (Shaping.Complex.Hangul_V) = "v",
           "hangul v image");
   Assert (Shaping.Complex.Image (Shaping.Complex.Hangul_T) = "t",
           "hangul t image");
   Assert (Shaping.Complex.Image (Shaping.Complex.Hangul_LV) = "lv",
           "hangul lv image");
   Assert (Shaping.Complex.Image (Shaping.Complex.Hangul_LVT) = "lvt",
           "hangul lvt image");

   declare
      File : Ada.Text_IO.File_Type;
      Buffer : String (1 .. 512) := [others => Character'Val (0)];
      Line : String (1 .. 160);
      Line_Last : Natural;
      Last : Natural := 0;
   begin
      Ada.Text_IO.Open
        (File => File,
         Mode => Ada.Text_IO.In_File,
         Name => "definitions/schema1_foundation.shaping");

      while not Ada.Text_IO.End_Of_File (File) loop
         Ada.Text_IO.Get_Line (File, Line, Line_Last);
         Assert (Last + Line_Last + 1 <= Buffer'Last, "seed definition buffer capacity");
         Buffer (Last + 1 .. Last + Line_Last) := Line (1 .. Line_Last);
         Last := Last + Line_Last;
         Last := Last + 1;
         Buffer (Last) := Character'Val (10);
      end loop;
      Ada.Text_IO.Close (File);

      declare
         Seed_Source : aliased constant String := Buffer (1 .. Last);
      begin
         Status :=
           Shaping.Internal.Definition_Parser.Parse
             (Seed_Source'Unchecked_Access, Parsed);
         Assert (Shaping.Results.Is_Success (Status), "seed definition parses");
         Assert
           (Shaping.Internal.Definition_Parser.Dependency_Count (Parsed) = 1,
            "seed dependency count");
         Assert
           (Shaping.Internal.Definition_Parser.Stable_ID_Count (Parsed) = 1,
            "seed stable-id count");
         Assert
           (Shaping.Internal.Definition_Parser.Category_Count (Parsed) = 1,
            "seed category count");
         Assert
           (Shaping.Internal.Definition_Parser.Range_Count (Parsed) = 1,
            "seed range count");
         Assert
           (Shaping.Internal.Definition_Parser.Table_Count (Parsed) = 1,
            "seed table count");
         Assert
           (Shaping.Internal.Definition_Parser.Comment_Count (Parsed) = 2,
            "seed comment count");
         Status :=
           Shaping.Internal.Definition_Semantics.Validate_Unit
             (Source => Seed_Source'Unchecked_Access,
              Unit_Name => (First => 4, Last => 8),
              Parsed => Parsed,
              Semantic => Semantic);
         Assert (Shaping.Results.Is_Success (Status), "seed semantic validation");

         Status :=
           Shaping.Internal.Definition_Formatter.Format
             (Seed_Source'Unchecked_Access, Seed_Formatted_Output, Text_Written);
         Assert (Shaping.Results.Is_Success (Status), "seed formatter succeeds");
         Assert (Text_Written > 0, "seed formatter writes text");

         declare
            Canonical_Seed_Source : aliased constant String :=
              Seed_Formatted_Output (Seed_Formatted_Output'First
                                     .. Seed_Formatted_Output'First + Text_Written - 1);
            Second_Text_Written : Natural;
         begin
            Status :=
              Shaping.Internal.Definition_Formatter.Format
                (Canonical_Seed_Source'Unchecked_Access,
                 Second_Formatted_Output,
                 Second_Text_Written);
            Assert (Shaping.Results.Is_Success (Status), "seed formatter is repeatable");
            Assert (Second_Text_Written = Text_Written, "seed repeated formatter length");
            Assert
              (Second_Formatted_Output
                 (Second_Formatted_Output'First
                  .. Second_Formatted_Output'First + Second_Text_Written - 1)
               = Canonical_Seed_Source,
               "seed repeated formatter output");
         end;
      end;
   end;

   Assert (Shaping.Internal.Byte_Views.Length (View) = 4, "byte view length");

   Status := Shaping.Internal.Byte_Views.Read_Byte (View, 2, Byte_Value);
   Assert (Shaping.Results.Is_Success (Status), "byte read succeeds");
   Assert (Byte_Value = 16#02#, "byte read value");
   Shaping.Internal.Byte_Views.Read_Byte_From_Checked (Data, 2, Byte_Value, Status);
   Assert (Shaping.Results.Is_Success (Status), "checked byte array read succeeds");
   Assert (Byte_Value = 16#02#, "checked byte array read value");

   Status := Shaping.Internal.Byte_Views.Read_U16_BE (View, 1, U16_Value);
   Assert (Shaping.Results.Is_Success (Status), "u16 read succeeds");
   Assert (U16_Value = 16#0102#, "u16 read value");
   Shaping.Internal.Byte_Views.Read_U16_BE_From_Checked (Data, 1, U16_Value, Status);
   Assert (Shaping.Results.Is_Success (Status), "checked u16 array read succeeds");
   Assert (U16_Value = 16#0102#, "checked u16 array read value");

   Status := Shaping.Internal.Byte_Views.Read_U32_BE (View, 0, U32_Value);
   Assert (Shaping.Results.Is_Success (Status), "u32 read succeeds");
   Assert (U32_Value = 16#0001_0203#, "u32 read value");
   Shaping.Internal.Byte_Views.Read_U32_BE_From_Checked (Data, 0, U32_Value, Status);
   Assert (Shaping.Results.Is_Success (Status), "checked u32 array read succeeds");
   Assert (U32_Value = 16#0001_0203#, "checked u32 array read value");

   Status := Shaping.Internal.Byte_Views.Read_U32_BE (View, 1, U32_Value);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "out-of-bounds u32 fails structurally");
   Assert (U32_Value = 0, "failed u32 read clears output");
   Shaping.Internal.Byte_Views.Read_U32_BE_From_Checked (Data, 1, U32_Value, Status);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "checked out-of-bounds u32 array read fails structurally");
   Assert (U32_Value = 0, "checked failed u32 array read clears output");

   Status :=
     Shaping.Internal.Checked_Arithmetic.Add_U32
       (Interfaces.Unsigned_32'Last, 1, Sum);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Arithmetic_Overflow,
           "u32 addition overflow fails");
   Assert (Sum = 0, "failed addition clears output");

   Status :=
     Shaping.Internal.Checked_Arithmetic.Multiply_U32
       (16#1_0000#, 16#1_0000#, Product);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Arithmetic_Overflow,
           "u32 multiplication overflow fails");
   Assert (Product = 0, "failed multiplication clears output");

   Assert (Shaping.Tags.Try_Parse ("GSUB", Tag), "strict tag parses");
   Assert (Shaping.Tags.Image (Tag) = "GSUB", "tag image round trips");
   Assert (not Shaping.Tags.Try_Parse ("GPOSx", Tag), "long tag fails");
   Assert (Shaping.Tags.Image (Tag) = [1 .. 4 => Character'Val (0)],
           "failed tag parse clears output");

   Diagnostic :=
     Shaping.Internal.Definition_Diagnostics.From_Status
       (Shaping.Internal.Definition_Diagnostics.Syntax_Error,
        Shaping.Results.Failure (Shaping.Errors.Invalid_Text));
   Assert
     (Shaping.Diagnostics.ID (Diagnostic)
      = Shaping.Internal.Definition_Diagnostics.Syntax_Error,
      "definition diagnostic stable ID");
   Assert
     (Shaping.Diagnostics.Area (Diagnostic) = Shaping.Diagnostics.Definitions,
      "definition diagnostic subsystem");
   Assert
     (Shaping.Diagnostics.Level (Diagnostic) = Shaping.Errors.Error,
      "definition diagnostic failure severity");
   Assert
     (Shaping.Diagnostics.Code (Diagnostic) = Shaping.Errors.Invalid_Text,
      "definition diagnostic status code");
   Diagnostic :=
     Shaping.Internal.Definition_Diagnostics.From_Status
       (Shaping.Internal.Definition_Diagnostics.Generation_Error,
        Shaping.Results.Success);
   Assert
     (Shaping.Diagnostics.Level (Diagnostic) = Shaping.Errors.Information,
      "definition diagnostic success severity");

   Assert
     (Shaping.Internal.Definition_Lexer.Is_Reserved_Word ("TyPe"),
      "dsl reserved words are case-insensitive");

   Status := Shaping.Internal.Definition_Lexer.Next (Lexer, Token);
   Assert (Shaping.Results.Is_Success (Status), "dsl first token succeeds");
   Assert
     (Shaping.Internal.Definition_Lexer.Kind (Token)
      = Shaping.Internal.Definition_Lexer.Reserved_Word,
      "dsl with is reserved word token");
   Assert (Shaping.Internal.Definition_Lexer.Span (Token).First = 1, "dsl span first");
   Assert (Shaping.Internal.Definition_Lexer.Span (Token).Last = 4, "dsl span last");

   Status := Shaping.Internal.Definition_Lexer.Next (Lexer, Token);
   Assert (Shaping.Results.Is_Success (Status), "dsl identifier token succeeds");
   Assert (Shaping.Internal.Definition_Lexer.Is_Identifier (Token), "dsl identifier token");

   Status := Shaping.Internal.Definition_Lexer.Next (Lexer, Token);
   Assert (Shaping.Results.Is_Success (Status), "dsl semicolon token succeeds");
   Assert
     (Shaping.Internal.Definition_Lexer.Kind (Token)
      = Shaping.Internal.Definition_Lexer.Semicolon,
      "dsl semicolon token");

   Status := Shaping.Internal.Definition_Lexer.Next (Lexer, Token);
   Assert (Shaping.Results.Is_Success (Status), "dsl category token succeeds");
   Assert (Shaping.Internal.Definition_Lexer.Is_Identifier (Token), "dsl category identifier");

   Status := Shaping.Internal.Definition_Lexer.Next (Lexer, Token);
   Assert (Shaping.Results.Is_Success (Status), "dsl alpha token succeeds");
   Assert (Shaping.Internal.Definition_Lexer.Is_Identifier (Token), "dsl alpha identifier");

   Status := Shaping.Internal.Definition_Lexer.Next (Lexer, Token);
   Assert (Shaping.Results.Is_Success (Status), "dsl association token succeeds");
   Assert
     (Shaping.Internal.Definition_Lexer.Kind (Token)
      = Shaping.Internal.Definition_Lexer.Association,
      "dsl association token");

   Status := Shaping.Internal.Definition_Lexer.Next (Lexer, Token);
   Assert (Shaping.Results.Is_Success (Status), "dsl first number succeeds");
   Assert
     (Shaping.Internal.Definition_Lexer.Kind (Token)
      = Shaping.Internal.Definition_Lexer.Numeric_Literal,
      "dsl based numeric literal");

   Status := Shaping.Internal.Definition_Lexer.Next (Lexer, Token);
   Assert (Shaping.Results.Is_Success (Status), "dsl range token succeeds");
   Assert
     (Shaping.Internal.Definition_Lexer.Kind (Token)
      = Shaping.Internal.Definition_Lexer.Range_Delimiter,
      "dsl range delimiter token");

   Status := Shaping.Internal.Definition_Lexer.Next (Lexer, Token);
   Assert (Shaping.Results.Is_Success (Status), "dsl second number succeeds");
   Assert
     (Shaping.Internal.Definition_Lexer.Kind (Token)
      = Shaping.Internal.Definition_Lexer.Numeric_Literal,
      "dsl second based numeric literal");

   Status := Shaping.Internal.Definition_Lexer.Next (Lexer, Token);
   Assert (Shaping.Results.Is_Success (Status), "dsl second semicolon succeeds");

   Status := Shaping.Internal.Definition_Lexer.Next (Lexer, Token);
   Assert (Shaping.Results.Is_Success (Status), "dsl comment token succeeds");
   Assert
     (Shaping.Internal.Definition_Lexer.Kind (Token)
      = Shaping.Internal.Definition_Lexer.Comment,
      "dsl comment token");

   Status := Shaping.Internal.Definition_Lexer.Next (Lexer, Token);
   Assert (Shaping.Results.Is_Success (Status), "dsl eof token succeeds");
   Assert
     (Shaping.Internal.Definition_Lexer.Kind (Token)
      = Shaping.Internal.Definition_Lexer.End_Of_Input,
      "dsl eof token");

   Status := Shaping.Internal.Definition_Numbers.Parse_U32 ("1_234", DSL_Number);
   Assert (Shaping.Results.Is_Success (Status), "dsl decimal number parses");
   Assert (DSL_Number = 1_234, "dsl decimal number value");
   Status := Shaping.Internal.Definition_Numbers.Parse_U32 ("16#0627#", DSL_Number);
   Assert (Shaping.Results.Is_Success (Status), "dsl based number parses");
   Assert (DSL_Number = 16#0627#, "dsl based number value");
   Status := Shaping.Internal.Definition_Numbers.Parse_U32 ("2#1010_1010#", DSL_Number);
   Assert (Shaping.Results.Is_Success (Status), "dsl based underscore number parses");
   Assert (DSL_Number = 16#AA#, "dsl based underscore number value");
   Status := Shaping.Internal.Definition_Numbers.Parse_U32 ("16#1_0000_0000#", DSL_Number);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Arithmetic_Overflow,
           "dsl numeric overflow fails");
   Assert (DSL_Number = 0, "dsl numeric overflow clears output");
   Status := Shaping.Internal.Definition_Numbers.Parse_U32 ("16#__#", DSL_Number);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "dsl malformed based number fails");
   Assert (DSL_Number = 0, "dsl malformed number clears output");
   Status := Shaping.Internal.Definition_Numbers.Parse_U32 ("1__2", DSL_Number);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "dsl malformed underscore number fails");

   Status :=
     Shaping.Internal.Definition_Parser.Parse
       (Parser_Source'Unchecked_Access, Parsed);
   Assert (Shaping.Results.Is_Success (Status), "dsl parsed unit succeeds");
   Assert
     (Shaping.Internal.Definition_Parser.Dependency_Count (Parsed) = 1,
      "dsl parsed dependency count");
   Assert
     (Shaping.Internal.Definition_Parser.Stable_ID_Count (Parsed) = 1,
      "dsl parsed stable-id count");
   Dependency_Span :=
     Shaping.Internal.Definition_Parser.Dependency_Span (Parsed, 1);
   Assert (Dependency_Span.First = 6, "dsl dependency span first");
   Assert (Dependency_Span.Last = 19, "dsl dependency span last");
   Stable_Target_Span :=
     Shaping.Internal.Definition_Parser.Stable_ID_Target_Span (Parsed, 1);
   Assert (Stable_Target_Span.First = 25, "dsl stable-id target first");
   Assert (Stable_Target_Span.Last = 31, "dsl stable-id target last");
   Stable_Value_Span :=
     Shaping.Internal.Definition_Parser.Stable_ID_Value_Span (Parsed, 1);
   Assert (Stable_Value_Span.First = 36, "dsl stable-id value first");
   Assert (Stable_Value_Span.Last = 57, "dsl stable-id value last");
   Assert
     (Shaping.Internal.Definition_Parser.Dependency_Span (Parsed, 2).First = 0,
      "dsl invalid dependency span clears");
   Status :=
     Shaping.Internal.Definition_Semantics.Validate_Unit
       (Source => Parser_Source'Unchecked_Access,
        Unit_Name => (First => 100, Last => 104),
        Parsed => Parsed,
        Semantic => Semantic);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "semantic validation rejects out-of-source unit name");
   Assert
     (Shaping.Internal.Definition_Semantics.Stable_ID_Count (Semantic) = 0,
      "failed source span semantic unit clears stable IDs");

   Status :=
     Shaping.Internal.Definition_Parser.Parse
       (DSL_Source'Unchecked_Access, Parsed);
   Assert (Shaping.Results.Is_Success (Status), "dsl comment source parses");
   Assert
     (Shaping.Internal.Definition_Parser.Comment_Count (Parsed) = 1,
      "dsl parsed comment count");
   Assert
     (Shaping.Internal.Definition_Parser.Comment_Span (Parsed, 1).First = 54,
      "dsl parsed comment span");
   Assert
     (Shaping.Internal.Definition_Parser.Comment_Span (Parsed, 2).First = 0,
      "dsl invalid comment span clears");

   Status :=
     Shaping.Internal.Definition_Parser.Parse
       (Category_Source'Unchecked_Access, Parsed);
   Assert (Shaping.Results.Is_Success (Status), "dsl category parse succeeds");
   Assert (Shaping.Internal.Definition_Parser.Category_Count (Parsed) = 1,
           "dsl parsed category count");
   Assert (Shaping.Internal.Definition_Parser.Category_Target_Span (Parsed, 1).First = 10,
           "dsl category target span");
   Assert (Shaping.Internal.Definition_Parser.Category_First_Span (Parsed, 1).First = 19,
           "dsl category first span");
   Assert (Shaping.Internal.Definition_Parser.Category_Last_Span (Parsed, 1).First = 31,
           "dsl category last span");
   Status :=
     Shaping.Internal.Definition_Semantics.Validate_Unit
       (Source => Category_Source'Unchecked_Access,
        Unit_Name => (First => 10, Last => 14),
        Parsed => Parsed,
        Semantic => Category_Semantic);
   Assert (Shaping.Results.Is_Success (Status), "semantic category validates");
   Assert (Shaping.Internal.Definition_Semantics.Category_Count (Category_Semantic) = 1,
           "semantic category count");
   Assert
     (Shaping.Internal.Definition_Semantics.Category_First_Value (Category_Semantic, 1)
      = 16#0627#,
      "semantic category first value");
   Assert
     (Shaping.Internal.Definition_Semantics.Category_Last_Value (Category_Semantic, 1)
      = 16#064A#,
      "semantic category last value");
   Assert
     (Shaping.Internal.Definition_Semantics.Category_Last_Value (Category_Semantic, 2)
      = 0,
      "semantic invalid category value clears");

   Status :=
     Shaping.Internal.Definition_Parser.Parse
       (Reversed_Category_Source'Unchecked_Access, Parsed);
   Assert (Shaping.Results.Is_Success (Status), "dsl reversed category parses");
   Status :=
     Shaping.Internal.Definition_Semantics.Validate_Unit
       (Source => Reversed_Category_Source'Unchecked_Access,
        Unit_Name => (First => 10, Last => 14),
        Parsed => Parsed,
        Semantic => Category_Semantic);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "semantic category rejects reversed values");
   Assert (Shaping.Internal.Definition_Semantics.Category_Count (Category_Semantic) = 0,
           "failed semantic category clears output");

   Status :=
     Shaping.Internal.Definition_Parser.Parse
       (Range_Source'Unchecked_Access, Parsed);
   Assert (Shaping.Results.Is_Success (Status), "dsl range parse succeeds");
   Assert (Shaping.Internal.Definition_Parser.Range_Count (Parsed) = 1,
           "dsl parsed range count");
   Assert (Shaping.Internal.Definition_Parser.Range_Target_Span (Parsed, 1).First = 7,
           "dsl range target span");
   Assert (Shaping.Internal.Definition_Parser.Range_First_Span (Parsed, 1).First = 12,
           "dsl range first span");
   Assert (Shaping.Internal.Definition_Parser.Range_Last_Span (Parsed, 1).First = 17,
           "dsl range last span");
   Status :=
     Shaping.Internal.Definition_Semantics.Validate_Unit
       (Source => Range_Source'Unchecked_Access,
        Unit_Name => (First => 7, Last => 7),
        Parsed => Parsed,
        Semantic => Range_Semantic);
   Assert (Shaping.Results.Is_Success (Status), "semantic range validates");
   Assert (Shaping.Internal.Definition_Semantics.Range_Count (Range_Semantic) = 1,
           "semantic range count");
   Assert (Shaping.Internal.Definition_Semantics.Range_First_Value (Range_Semantic, 1) = 1,
           "semantic range first value");
   Assert (Shaping.Internal.Definition_Semantics.Range_Last_Value (Range_Semantic, 1) = 3,
           "semantic range last value");
   Assert (Shaping.Internal.Definition_Semantics.Range_Last_Value (Range_Semantic, 2) = 0,
           "semantic invalid range value clears");

   Status :=
     Shaping.Internal.Definition_Parser.Parse
       (Reversed_Range_Source'Unchecked_Access, Parsed);
   Assert (Shaping.Results.Is_Success (Status), "dsl reversed range parses");
   Status :=
     Shaping.Internal.Definition_Semantics.Validate_Unit
       (Source => Reversed_Range_Source'Unchecked_Access,
        Unit_Name => (First => 7, Last => 7),
        Parsed => Parsed,
        Semantic => Range_Semantic);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "semantic range rejects reversed values");
   Assert (Shaping.Internal.Definition_Semantics.Range_Count (Range_Semantic) = 0,
           "failed semantic range clears output");

   Status :=
     Shaping.Internal.Definition_Parser.Parse
       (Table_Source'Unchecked_Access, Parsed);
   Assert (Shaping.Results.Is_Success (Status), "dsl table schema parses");
   Assert
     (Shaping.Internal.Definition_Parser.Table_Count (Parsed) = 1,
      "dsl table schema count");
   Assert
     (Shaping.Internal.Definition_Parser.Table_Field_Count (Parsed, 1) = 2,
      "dsl table field count");
   Assert
     (Shaping.Internal.Definition_Parser.Table_Field_Count (Parsed, 2) = 0,
      "dsl invalid table field count clears");
   Status :=
     Shaping.Internal.Definition_Semantics.Validate_Unit
       (Source => Table_Source'Unchecked_Access,
        Unit_Name => (First => 4, Last => 12),
        Parsed => Parsed,
        Semantic => Semantic);
   Assert (Shaping.Results.Is_Success (Status), "semantic table schema validates");
   Assert
     (Shaping.Internal.Definition_Semantics.Table_Count (Semantic) = 1,
      "semantic table count");
   Assert
     (Shaping.Internal.Definition_Semantics.Table_Tag_Value (Semantic, 1)
      = 16#6865_6164#,
      "semantic table tag");
   Assert
     (Shaping.Internal.Definition_Semantics.Table_Minimum_Length (Semantic, 1) = 8,
      "semantic table minimum length");
   Assert
     (Shaping.Internal.Definition_Semantics.Table_Field_Count (Semantic, 1) = 2,
      "semantic table field count");
   Assert
     (Shaping.Internal.Definition_Semantics.Table_Field_Kind_Value (Semantic, 1, 2)
      = Shaping.Internal.OpenType_Schemas.UInt32_Field,
      "semantic table field kind");
   Assert
     (Shaping.Internal.Definition_Semantics.Table_Field_Offset_Value (Semantic, 1, 2) = 4,
      "semantic table field offset");
   Assert
     (Shaping.Internal.Definition_Semantics.Table_Field_ID_Span (Semantic, 1, 2).First > 0,
      "semantic table field stable id");
   Status :=
     Shaping.Internal.Definition_Table_Schemas.Compile
       (Unit => Semantic,
        Table_Index => 1,
        Schema => Head_Schema);
   Assert (Shaping.Results.Is_Success (Status), "dsl table schema compiles");
   Assert
     (Shaping.Internal.OpenType_Schemas.Tag (Head_Schema) = 16#6865_6164#,
      "compiled dsl table tag");
   Assert
     (Shaping.Internal.OpenType_Schemas.Field_Count (Head_Schema) = 2,
      "compiled dsl table field count");
   Head_Field := Shaping.Internal.OpenType_Schemas.Field (Head_Schema, 2);
   Assert
     (Head_Field.Kind = Shaping.Internal.OpenType_Schemas.UInt32_Field,
      "compiled dsl table field kind");
   Assert (Head_Field.Offset = 4, "compiled dsl table field offset");
   Assert
     (Shaping.Internal.OpenType_Schemas.Minimum_Length (Head_Schema) = 8,
      "compiled dsl table minimum length");
   Status :=
     Shaping.Internal.Definition_Table_Schemas.Compile
       (Unit => Semantic,
        Table_Index => 2,
        Schema => Head_Schema);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
           "dsl table schema compile rejects invalid table");

   Status :=
     Shaping.Internal.Definition_Parser.Parse
       (Overlap_Table_Source'Unchecked_Access, Parsed);
   Assert (Shaping.Results.Is_Success (Status), "dsl overlapping table schema parses");
   Status :=
     Shaping.Internal.Definition_Semantics.Validate_Unit
       (Source => Overlap_Table_Source'Unchecked_Access,
        Unit_Name => (First => 4, Last => 12),
        Parsed => Parsed,
        Semantic => Semantic);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "semantic table schema rejects overlapping fields");
   Assert
     (Shaping.Internal.Definition_Semantics.Table_Count (Semantic) = 0,
      "failed semantic table clears output");

   Status :=
     Shaping.Internal.Definition_Parser.Parse
       (Unknown_Field_Table_Source'Unchecked_Access, Parsed);
   Assert (Shaping.Results.Is_Success (Status), "dsl unknown field kind parses");
   Status :=
     Shaping.Internal.Definition_Semantics.Validate_Unit
       (Source => Unknown_Field_Table_Source'Unchecked_Access,
        Unit_Name => (First => 4, Last => 12),
        Parsed => Parsed,
        Semantic => Semantic);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "semantic table schema rejects unknown field kind");

   Status :=
     Shaping.Internal.Definition_Parser.Parse
       (Broken_Parser_Source'Unchecked_Access, Parsed);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "dsl parser rejects reserved dependency name");
   Assert
     (Shaping.Internal.Definition_Parser.Dependency_Count (Parsed) = 0,
      "dsl failed parse clears dependency count");

   declare
      Comment_Capacity_Source : aliased String :=
        [1 .. (Shaping.Internal.Definition_Parser.Max_Comments + 1) * 4 =>
           Character'Val (0)];
      Cursor : Natural := Comment_Capacity_Source'First;
   begin
      for Comment_Index in 1 .. Shaping.Internal.Definition_Parser.Max_Comments + 1 loop
         pragma Unreferenced (Comment_Index);
         Comment_Capacity_Source (Cursor .. Cursor + 3) :=
           "--x" & Character'Val (10);
         Cursor := Cursor + 4;
      end loop;

      Status :=
        Shaping.Internal.Definition_Parser.Parse
          (Comment_Capacity_Source'Unchecked_Access, Parsed);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "dsl parser rejects too many comments");
      Assert
        (Shaping.Internal.Definition_Parser.Comment_Count (Parsed) = 0,
         "dsl comment capacity failure clears parsed unit");
   end;

   declare
      Fragment : constant String := "with A;" & Character'Val (10);
      Source : aliased String :=
        [1 .. (Shaping.Internal.Definition_Parser.Max_Dependencies + 1)
              * Fragment'Length => Character'Val (0)];
      Cursor : Natural := Source'First;
   begin
      for Dependency_Index in 1 .. Shaping.Internal.Definition_Parser.Max_Dependencies + 1 loop
         pragma Unreferenced (Dependency_Index);
         Source (Cursor .. Cursor + Fragment'Length - 1) := Fragment;
         Cursor := Cursor + Fragment'Length;
      end loop;

      Status :=
        Shaping.Internal.Definition_Parser.Parse
          (Source'Unchecked_Access, Parsed);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "dsl parser rejects too many dependencies");
      Assert
        (Shaping.Internal.Definition_Parser.Dependency_Count (Parsed) = 0,
         "dsl dependency capacity failure clears parsed unit");
   end;

   declare
      Fragment : constant String := "id A => a;" & Character'Val (10);
      Source : aliased String :=
        [1 .. (Shaping.Internal.Definition_Parser.Max_Stable_IDs + 1)
              * Fragment'Length => Character'Val (0)];
      Cursor : Natural := Source'First;
   begin
      for Stable_ID_Index in 1 .. Shaping.Internal.Definition_Parser.Max_Stable_IDs + 1 loop
         pragma Unreferenced (Stable_ID_Index);
         Source (Cursor .. Cursor + Fragment'Length - 1) := Fragment;
         Cursor := Cursor + Fragment'Length;
      end loop;

      Status :=
        Shaping.Internal.Definition_Parser.Parse
          (Source'Unchecked_Access, Parsed);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "dsl parser rejects too many stable IDs");
      Assert
        (Shaping.Internal.Definition_Parser.Stable_ID_Count (Parsed) = 0,
         "dsl stable-id capacity failure clears parsed unit");
   end;

   declare
      Fragment : constant String := "category A => 1 .. 1;" & Character'Val (10);
      Source : aliased String :=
        [1 .. (Shaping.Internal.Definition_Parser.Max_Categories + 1)
              * Fragment'Length => Character'Val (0)];
      Cursor : Natural := Source'First;
   begin
      for Category_Index in 1 .. Shaping.Internal.Definition_Parser.Max_Categories + 1 loop
         pragma Unreferenced (Category_Index);
         Source (Cursor .. Cursor + Fragment'Length - 1) := Fragment;
         Cursor := Cursor + Fragment'Length;
      end loop;

      Status :=
        Shaping.Internal.Definition_Parser.Parse
          (Source'Unchecked_Access, Parsed);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "dsl parser rejects too many categories");
      Assert
        (Shaping.Internal.Definition_Parser.Category_Count (Parsed) = 0,
         "dsl category capacity failure clears parsed unit");
   end;

   declare
      Fragment : constant String := "range A => 1 .. 1;" & Character'Val (10);
      Source : aliased String :=
        [1 .. (Shaping.Internal.Definition_Parser.Max_Ranges + 1)
              * Fragment'Length => Character'Val (0)];
      Cursor : Natural := Source'First;
   begin
      for Range_Index in 1 .. Shaping.Internal.Definition_Parser.Max_Ranges + 1 loop
         pragma Unreferenced (Range_Index);
         Source (Cursor .. Cursor + Fragment'Length - 1) := Fragment;
         Cursor := Cursor + Fragment'Length;
      end loop;

      Status :=
        Shaping.Internal.Definition_Parser.Parse
          (Source'Unchecked_Access, Parsed);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "dsl parser rejects too many ranges");
      Assert
        (Shaping.Internal.Definition_Parser.Range_Count (Parsed) = 0,
         "dsl range capacity failure clears parsed unit");
   end;

   Status :=
     Shaping.Internal.Definition_Formatter.Format
       (Formatter_Source'Unchecked_Access, Formatted_Output, Text_Written);
   Assert (Shaping.Results.Is_Success (Status), "dsl formatter succeeds");
   Assert (Text_Written = Expected_Formatted'Length, "dsl formatter length");
   Assert
     (Formatted_Output (Formatted_Output'First .. Formatted_Output'First + Text_Written - 1)
      = Expected_Formatted,
      "dsl formatter canonical output");
   declare
      Canonical_Source : aliased constant String :=
        Formatted_Output (Formatted_Output'First .. Formatted_Output'First + Text_Written - 1);
      Second_Text_Written : Natural;
   begin
      Status :=
        Shaping.Internal.Definition_Formatter.Format
          (Canonical_Source'Unchecked_Access, Second_Formatted_Output, Second_Text_Written);
      Assert (Shaping.Results.Is_Success (Status), "dsl formatter idempotence succeeds");
      Assert (Second_Text_Written = Text_Written, "dsl formatter idempotence length");
      Assert
        (Second_Formatted_Output
           (Second_Formatted_Output'First
            .. Second_Formatted_Output'First + Second_Text_Written - 1)
         = Canonical_Source,
         "dsl formatter idempotence output");
   end;
   Status :=
     Shaping.Internal.Definition_Formatter.Format
       (Comment_Formatter_Source'Unchecked_Access, Formatted_Output, Text_Written);
   Assert (Shaping.Results.Is_Success (Status), "dsl comment formatter succeeds");
   Assert (Text_Written = Expected_Comment_Formatted'Length,
           "dsl comment formatter length");
   Assert
     (Formatted_Output (Formatted_Output'First .. Formatted_Output'First + Text_Written - 1)
      = Expected_Comment_Formatted,
      "dsl comment formatter preserves comment");

   Status :=
     Shaping.Internal.Definition_Migration.Migrate_To_Current
       (Formatter_Source'Unchecked_Access,
        1,
        Formatted_Output,
        Text_Written,
        Migration_Report);
   Assert (Shaping.Results.Is_Success (Status), "dsl migration succeeds");
   Assert (Text_Written = Expected_Formatted'Length, "dsl migration length");
   Assert
     (Formatted_Output (Formatted_Output'First .. Formatted_Output'First + Text_Written - 1)
      = Expected_Formatted,
      "dsl migration canonical output");
   declare
      Migrated_Source : aliased constant String :=
        Formatted_Output (Formatted_Output'First .. Formatted_Output'First + Text_Written - 1);
      Second_Text_Written : Natural;
   begin
      Status :=
        Shaping.Internal.Definition_Migration.Migrate_To_Current
          (Migrated_Source'Unchecked_Access,
           1,
           Second_Formatted_Output,
           Second_Text_Written,
           Migration_Report);
      Assert (Shaping.Results.Is_Success (Status), "dsl migration idempotence succeeds");
      Assert (Second_Text_Written = Text_Written, "dsl migration idempotence length");
      Assert
        (Second_Formatted_Output
           (Second_Formatted_Output'First
            .. Second_Formatted_Output'First + Second_Text_Written - 1)
         = Migrated_Source,
         "dsl migration idempotence output");
   end;
   Assert
     (Shaping.Internal.Definition_Migration.Source_Schema (Migration_Report) = 1,
      "dsl migration source schema");
   Assert
     (Shaping.Internal.Definition_Migration.Target_Schema (Migration_Report) = 1,
      "dsl migration target schema");
   Assert
     (not Shaping.Internal.Definition_Migration.Schema_Changed (Migration_Report),
      "dsl migration schema unchanged");
   Status :=
     Shaping.Internal.Definition_Migration.Migrate_To_Current
       (Formatter_Source'Unchecked_Access,
        2,
        Formatted_Output,
        Text_Written,
        Migration_Report);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Unsupported_Format,
           "dsl migration rejects unsupported schema");
   Assert (Text_Written = 0, "failed migration clears written count");

   Status :=
     Shaping.Internal.Definition_Formatter.Format
       (Formatter_Source'Unchecked_Access, Small_Formatted_Output, Text_Written);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
           "dsl formatter bounded capacity failure");
   Assert (Text_Written = 0, "failed formatter clears written count");
   Assert (Small_Formatted_Output = [Small_Formatted_Output'Range => 'X'],
           "failed formatter leaves output unchanged");

   Status :=
     Shaping.Internal.Definition_Formatter.Format
       (Broken_Parser_Source'Unchecked_Access, Formatted_Output, Text_Written);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "dsl formatter rejects invalid source");
   Assert (Text_Written = 0, "invalid formatter clears written count");

   Status :=
     Shaping.Internal.Definition_Parser.Parse
       (Empty_Definition_Source'Unchecked_Access, Empty_Parsed);
   Assert (Shaping.Results.Is_Success (Status), "empty parsed unit succeeds");

   Status :=
     Shaping.Internal.Definition_Parser.Parse
       (Semantic_Graph_Source'Unchecked_Access, Parsed);
   Assert (Shaping.Results.Is_Success (Status), "semantic graph parse succeeds");
   Status :=
     Shaping.Internal.Definition_Semantics.Validate_Unit
       (Source => Semantic_Graph_Source'Unchecked_Access,
        Unit_Name => (First => 15, Last => 19),
        Parsed => Empty_Parsed,
        Semantic => Unit_A);
   Assert (Shaping.Results.Is_Success (Status), "semantic dependency unit validates");
   Status :=
     Shaping.Internal.Definition_Semantics.Validate_Unit
       (Source => Semantic_Graph_Source'Unchecked_Access,
        Unit_Name => (First => 4, Last => 8),
        Parsed => Parsed,
        Semantic => Unit_B);
   Assert (Shaping.Results.Is_Success (Status), "semantic dependent unit validates");
   Assert
     (Shaping.Internal.Definition_Semantics.Dependency_Count (Unit_B) = 1,
      "semantic dependency count");
   Semantic_Units := [1 => Unit_A, 2 => Unit_B];
   Status :=
     Shaping.Internal.Definition_Semantics.Validate_Dependency_Graph
       (Semantic_Graph_Source'Unchecked_Access, Semantic_Units);
   Assert (Shaping.Results.Is_Success (Status), "semantic graph is acyclic");
   Status :=
     Shaping.Internal.Definition_Generation.Lower
       (Semantic_Graph_Source'Unchecked_Access, Semantic_Units, Generation);
   Assert (Shaping.Results.Is_Success (Status), "generation lowering succeeds");
   Assert
     (Shaping.Internal.Definition_Generation.Unit_Count (Generation) = 2,
      "generation unit count");
   Assert
     (Shaping.Internal.Definition_Generation.Unit_Name_Span (Generation, 1).First = 15,
      "generation first unit is dependency");
   Assert
     (Shaping.Internal.Definition_Generation.Unit_Name_Span (Generation, 2).First = 4,
      "generation second unit is dependent");
   Assert
     (Shaping.Internal.Definition_Generation.Stable_ID_Count (Generation, 1) = 0,
      "generation stable-id count");
   Assert
     (Shaping.Internal.Definition_Generation.Category_Count (Generation, 1) = 0,
      "generation category count");
   Assert
     (Shaping.Internal.Definition_Generation.Range_Count (Generation, 1) = 0,
      "generation range count");
   Assert
     (Shaping.Internal.Definition_Generation.Unit_Name_Span (Generation, 3).First = 0,
      "generation invalid unit span clears");
   Assert
     (Shaping.Internal.Definition_Generation.Category_Count (Generation, 3) = 0,
      "generation invalid category count clears");
   Assert
     (Shaping.Internal.Definition_Generation.Range_Count (Generation, 3) = 0,
      "generation invalid range count clears");

   Status :=
     Shaping.Internal.Definition_Sets.Build
       ([1 =>
           (Source => Set_Unit_A_Source'Unchecked_Access,
            Unit_Name => (First => 4, Last => 8)),
         2 =>
           (Source => Set_Unit_B_Source'Unchecked_Access,
            Unit_Name => (First => 4, Last => 8))],
        Definition_Set);
   Assert (Shaping.Results.Is_Success (Status), "definition set builds");
   Assert
     (Shaping.Internal.Definition_Sets.Unit_Count (Definition_Set) = 2,
      "definition set unit count");
   Assert
     (Shaping.Internal.Definition_Semantics.Dependency_Count
        (Shaping.Internal.Definition_Sets.Unit (Definition_Set, 2)) = 1,
      "definition set preserves dependencies");
   Assert
     (Shaping.Internal.Definition_Semantics.Unit_Name_Span
        (Shaping.Internal.Definition_Sets.Unit (Definition_Set, 3)).First = 0,
      "definition set invalid unit accessor clears");

   Status :=
     Shaping.Internal.Definition_Sets.Build
       ([1 =>
           (Source => Set_Unit_A_Source'Unchecked_Access,
            Unit_Name => (First => 4, Last => 8)),
         2 =>
           (Source => Set_Unknown_Source'Unchecked_Access,
            Unit_Name => (First => 4, Last => 8))],
        Definition_Set);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "definition set rejects unknown dependency");
   Assert
     (Shaping.Internal.Definition_Sets.Unit_Count (Definition_Set) = 0,
      "failed definition set clears unit count");

   Status :=
     Shaping.Internal.Definition_Sets.Build
       ([1 =>
           (Source => Set_Unit_A_Source'Unchecked_Access,
            Unit_Name => (First => 4, Last => 8)),
         2 =>
           (Source => Set_Unit_A_Source'Unchecked_Access,
            Unit_Name => (First => 4, Last => 8))],
        Definition_Set);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "definition set rejects duplicate unit names");
   Assert
     (Shaping.Internal.Definition_Sets.Unit_Count (Definition_Set) = 0,
      "duplicate definition set clears unit count");

   Status :=
     Shaping.Internal.Definition_Sets.Build
       ([1 =>
           (Source => Set_Cycle_A_Source'Unchecked_Access,
            Unit_Name => (First => 4, Last => 8)),
         2 =>
           (Source => Set_Cycle_B_Source'Unchecked_Access,
            Unit_Name => (First => 4, Last => 8))],
        Definition_Set);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "definition set rejects dependency cycles");
   Assert
     (Shaping.Internal.Definition_Sets.Unit_Count (Definition_Set) = 0,
      "cycle definition set clears unit count");

   Status :=
     Shaping.Internal.Definition_Sets.Build
       ([1 =>
           (Source => Set_ID_A_Source'Unchecked_Access,
            Unit_Name => (First => 4, Last => 8)),
         2 =>
           (Source => Set_ID_B_Source'Unchecked_Access,
            Unit_Name => (First => 4, Last => 8))],
        Definition_Set);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "definition set rejects duplicate stable-id values");
   Assert
     (Shaping.Internal.Definition_Sets.Unit_Count (Definition_Set) = 0,
      "duplicate stable-id definition set clears unit count");

   Status :=
     Shaping.Internal.Definition_Sets.Build
       ([1 =>
           (Source => Set_Category_A_Source'Unchecked_Access,
            Unit_Name => (First => 4, Last => 8)),
         2 =>
           (Source => Set_Category_B_Source'Unchecked_Access,
            Unit_Name => (First => 4, Last => 8))],
        Definition_Set);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "definition set rejects duplicate category targets");
   Assert
     (Shaping.Internal.Definition_Sets.Unit_Count (Definition_Set) = 0,
      "duplicate category definition set clears unit count");

   Status :=
     Shaping.Internal.Definition_Sets.Build
       ([1 =>
           (Source => Set_Range_A_Source'Unchecked_Access,
            Unit_Name => (First => 4, Last => 8)),
         2 =>
           (Source => Set_Range_B_Source'Unchecked_Access,
            Unit_Name => (First => 4, Last => 8))],
        Definition_Set);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "definition set rejects duplicate range targets");
   Assert
     (Shaping.Internal.Definition_Sets.Unit_Count (Definition_Set) = 0,
      "duplicate range definition set clears unit count");

   declare
      Oversized_Set_Input : Shaping.Internal.Definition_Sets.Source_Unit_Input_Array
        (1 .. Shaping.Internal.Definition_Sets.Max_Units + 1);
   begin
      Oversized_Set_Input :=
        [others =>
           (Source => Set_Unit_A_Source'Unchecked_Access,
            Unit_Name => (First => 4, Last => 8))];
      Status :=
        Shaping.Internal.Definition_Sets.Build
          (Oversized_Set_Input, Definition_Set);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "definition set rejects too many units");
      Assert
        (Shaping.Internal.Definition_Sets.Unit_Count (Definition_Set) = 0,
         "oversized definition set clears unit count");
   end;

   Status :=
     Shaping.Internal.Definition_Ada_Generator.Emit_Package_Spec
       (Semantic_Graph_Source'Unchecked_Access,
        Generation,
        1,
        Generated_Output,
        Generated_Written);
   Assert (Shaping.Results.Is_Success (Status), "ada generator succeeds");
   Assert (Generated_Written = Expected_Generated'Length, "ada generator length");
   Assert
     (Generated_Output
        (Generated_Output'First .. Generated_Output'First + Generated_Written - 1)
      = Expected_Generated,
      "ada generator output");
   Status :=
     Shaping.Internal.Definition_Generated_Verifier.Verify_Package_Spec
       (Generated_Output
          (Generated_Output'First .. Generated_Output'First + Generated_Written - 1));
   Assert (Shaping.Results.Is_Success (Status), "generated verifier accepts output");
   Status :=
     Shaping.Internal.Definition_Generated_Verifier.Verify_Package_Spec
       (Mismatched_Generated);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "generated verifier rejects mismatched end name");
   Status :=
     Shaping.Internal.Definition_Generated_Verifier.Verify_Package_Spec
       (Expected_Generated (Expected_Generated'First + 1 .. Expected_Generated'Last));
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "generated verifier rejects missing header");

   Status :=
     Shaping.Internal.Definition_Ada_Generator.Emit_Package_Spec
       (Semantic_Graph_Source'Unchecked_Access,
        Generation,
        1,
        Small_Generated_Output,
        Generated_Written);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
           "ada generator bounded capacity failure");
   Assert (Generated_Written = 0, "failed ada generation clears written count");
   Assert (Small_Generated_Output = [Small_Generated_Output'Range => 'Y'],
           "failed ada generation leaves output unchanged");

   Status :=
     Shaping.Internal.Definition_Ada_Generator.Emit_Package_Spec
       (Semantic_Graph_Source'Unchecked_Access,
        Generation,
        3,
        Generated_Output,
        Generated_Written);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
           "ada generator rejects invalid unit index");
   Assert (Generated_Written = 0, "invalid ada generation clears written count");

   Status :=
     Shaping.Internal.Definition_Parser.Parse
       (Generation_Counts_Source'Unchecked_Access, Parsed);
   Assert (Shaping.Results.Is_Success (Status), "generation counts parse succeeds");
   Status :=
     Shaping.Internal.Definition_Semantics.Validate_Unit
       (Source => Generation_Counts_Source'Unchecked_Access,
        Unit_Name => (First => 4, Last => 8),
        Parsed => Parsed,
        Semantic => Unit_C);
   Assert (Shaping.Results.Is_Success (Status), "generation counts validate");
   Status :=
     Shaping.Internal.Definition_Generation.Lower
       (Generation_Counts_Source'Unchecked_Access, [1 => Unit_C], Generation);
   Assert (Shaping.Results.Is_Success (Status), "generation counts lower");
   Assert
     (Shaping.Internal.Definition_Generation.Stable_ID_Count (Generation, 1) = 1,
      "generation count stable IDs");
   Assert
     (Shaping.Internal.Definition_Generation.Stable_ID_Target_Span (Generation, 1, 1).First
      = 13,
      "generation stable-id target span");
   Assert
     (Shaping.Internal.Definition_Generation.Stable_ID_Value_Span (Generation, 1, 1).First
      = 20,
      "generation stable-id value span");
   Assert
     (Shaping.Internal.Definition_Generation.Stable_ID_Value_Span (Generation, 1, 2).First
      = 0,
      "generation invalid stable-id span clears");
   Assert
     (Shaping.Internal.Definition_Generation.Category_Count (Generation, 1) = 1,
      "generation count categories");
   Assert
     (Shaping.Internal.Definition_Generation.Range_Count (Generation, 1) = 1,
      "generation count ranges");
   Assert
     (Shaping.Internal.Definition_Generation.Category_First_Value (Generation, 1, 1)
      = 1,
      "generation category first value");
   Assert
     (Shaping.Internal.Definition_Generation.Category_Target_Span (Generation, 1, 1).First
      = 39,
      "generation category target span");
   Assert
     (Shaping.Internal.Definition_Generation.Category_Last_Value (Generation, 1, 1)
      = 2,
      "generation category last value");
   Assert
     (Shaping.Internal.Definition_Generation.Category_Last_Value (Generation, 1, 2)
      = 0,
      "generation invalid category value clears");
   Assert
     (Shaping.Internal.Definition_Generation.Range_First_Value (Generation, 1, 1)
      = 3,
      "generation range first value");
   Assert
     (Shaping.Internal.Definition_Generation.Range_Target_Span (Generation, 1, 1).First
      = 62,
      "generation range target span");
   Assert
     (Shaping.Internal.Definition_Generation.Range_Last_Value (Generation, 1, 1)
      = 4,
      "generation range last value");
   Assert
     (Shaping.Internal.Definition_Generation.Range_Last_Value (Generation, 2, 1)
      = 0,
      "generation invalid range value clears");
   Assert
     (Shaping.Internal.Definition_Generation.Table_Count (Generation, 1) = 0,
      "generation count tables empty");

   Status :=
     Shaping.Internal.Definition_Parser.Parse
       (Table_Source'Unchecked_Access, Parsed);
   Assert (Shaping.Results.Is_Success (Status), "generation table parse succeeds");
   Status :=
     Shaping.Internal.Definition_Semantics.Validate_Unit
       (Source => Table_Source'Unchecked_Access,
        Unit_Name => (First => 4, Last => 12),
        Parsed => Parsed,
        Semantic => Unit_C);
   Assert (Shaping.Results.Is_Success (Status), "generation table validates");
   Status :=
     Shaping.Internal.Definition_Generation.Lower
       (Table_Source'Unchecked_Access, [1 => Unit_C], Generation);
   Assert (Shaping.Results.Is_Success (Status), "generation table lowers");
   Assert
     (Shaping.Internal.Definition_Generation.Table_Count (Generation, 1) = 1,
      "generation table count");
   Assert
     (Shaping.Internal.Definition_Generation.Table_Tag_Value (Generation, 1, 1)
      = 16#6865_6164#,
      "generation table tag");
   Assert
     (Shaping.Internal.Definition_Generation.Table_Minimum_Length (Generation, 1, 1) = 8,
      "generation table minimum");
   Assert
     (Shaping.Internal.Definition_Generation.Table_Field_Count (Generation, 1, 1) = 2,
      "generation table fields");
   Assert
     (Shaping.Internal.Definition_Generation.Table_Field_Count (Generation, 1, 2) = 0,
      "generation invalid table fields clears");

   Status :=
     Shaping.Internal.Definition_Parser.Parse
       (Generation_Counts_Source'Unchecked_Access, Parsed);
   Assert (Shaping.Results.Is_Success (Status), "generation counts reparse succeeds");
   Status :=
     Shaping.Internal.Definition_Semantics.Validate_Unit
       (Source => Generation_Counts_Source'Unchecked_Access,
        Unit_Name => (First => 4, Last => 8),
        Parsed => Parsed,
        Semantic => Unit_C);
   Assert (Shaping.Results.Is_Success (Status), "generation counts revalidate");
   Status :=
     Shaping.Internal.Definition_Generation.Lower
       (Generation_Counts_Source'Unchecked_Access, [1 => Unit_C], Generation);
   Assert (Shaping.Results.Is_Success (Status), "generation counts relower");
   Status :=
     Shaping.Internal.Definition_Ada_Generator.Emit_Package_Spec
       (Generation_Counts_Source'Unchecked_Access,
        Generation,
        1,
        Generated_Output,
        Generated_Written);
   Assert (Shaping.Results.Is_Success (Status), "ada generator counts succeeds");
   Assert (Generated_Written = Expected_Generated_Counts'Length,
           "ada generator counts length");
   Assert
     (Generated_Output
        (Generated_Output'First .. Generated_Output'First + Generated_Written - 1)
      = Expected_Generated_Counts,
      "ada generator counts output");
   Status :=
     Shaping.Internal.Definition_Generated_Verifier.Verify_Package_Spec
       (Generated_Output
          (Generated_Output'First .. Generated_Output'First + Generated_Written - 1));
   Assert (Shaping.Results.Is_Success (Status), "generated verifier accepts counts");
   Mismatched_Count_Output :=
     Generated_Output
       (Generated_Output'First .. Generated_Output'First + Generated_Written - 1);
   declare
      Count_Prefix : constant String := "   Stable_ID_Count : constant Natural := ";
      Replaced : Boolean := False;
   begin
      for Index in Mismatched_Count_Output'First
        .. Mismatched_Count_Output'Last - Count_Prefix'Length
      loop
         if Mismatched_Count_Output (Index .. Index + Count_Prefix'Length - 1)
           = Count_Prefix
         then
            Mismatched_Count_Output (Index + Count_Prefix'Length) := '2';
            Replaced := True;
            exit;
         end if;
      end loop;

      Assert (Replaced, "generated count test mutates stable count");
   end;
   Status :=
     Shaping.Internal.Definition_Generated_Verifier.Verify_Package_Spec
       (Mismatched_Count_Output);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "generated verifier rejects count mismatch");

   Status :=
     Shaping.Internal.Definition_Parser.Parse
       (Semantic_Cycle_Source'Unchecked_Access, Parsed);
   Assert (Shaping.Results.Is_Success (Status), "semantic cycle parse succeeds");
   Status :=
     Shaping.Internal.Definition_Semantics.Validate_Unit
       (Source => Semantic_Cycle_Source'Unchecked_Access,
        Unit_Name => (First => 4, Last => 8),
        Parsed => Parsed,
        Semantic => Semantic);
   Assert (Shaping.Results.Is_Success (Status), "semantic cycle unit validates");
   Status :=
     Shaping.Internal.Definition_Semantics.Validate_Dependency_Graph
       (Semantic_Cycle_Source'Unchecked_Access, [1 => Semantic]);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "semantic graph rejects cycles");
   Status :=
     Shaping.Internal.Definition_Generation.Lower
       (Semantic_Cycle_Source'Unchecked_Access, [1 => Semantic], Generation);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "generation lowering rejects cycles");
   Assert
     (Shaping.Internal.Definition_Generation.Unit_Count (Generation) = 0,
      "failed generation lowering clears model");

   Status :=
     Shaping.Internal.Definition_Parser.Parse
       (Duplicate_ID_Source'Unchecked_Access, Parsed);
   Assert (Shaping.Results.Is_Success (Status), "duplicate-id parse succeeds");
   Status :=
     Shaping.Internal.Definition_Semantics.Validate_Unit
       (Source => Duplicate_ID_Source'Unchecked_Access,
        Unit_Name => (First => 1, Last => 2),
        Parsed => Parsed,
        Semantic => Semantic);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "semantic validation rejects duplicate stable IDs");
   Assert
     (Shaping.Internal.Definition_Semantics.Stable_ID_Count (Semantic) = 0,
      "failed semantic unit clears stable IDs");
   Status :=
     Shaping.Internal.Definition_Parser.Parse
       (Duplicate_ID_Target_Source'Unchecked_Access, Parsed);
   Assert (Shaping.Results.Is_Success (Status), "duplicate-id-target parse succeeds");
   Status :=
     Shaping.Internal.Definition_Semantics.Validate_Unit
       (Source => Duplicate_ID_Target_Source'Unchecked_Access,
        Unit_Name => (First => 1, Last => 3),
        Parsed => Parsed,
        Semantic => Semantic);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
           "semantic validation rejects duplicate stable-ID targets");
   Assert
     (Shaping.Internal.Definition_Semantics.Stable_ID_Count (Semantic) = 0,
      "failed stable-ID target semantic unit clears stable IDs");

   Status :=
     Shaping.Internal.Synthetic_SFNT.Build_Single_Table
       (Output => Owned_Copy_Data'Unchecked_Access,
        Table_Tag => 16#6865_6164#,
        Payload => Payload,
        Written => Written);
   Assert (Shaping.Results.Is_Success (Status), "owned-copy sfnt builds");
   Status :=
     Shaping.Faces.From_Owned_Bytes
       (Owned_Copy_Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Is_Success (Status), "owned-copy face validates");
   Owned_Copy_Data (32) := 16#00#;
   Status := Shaping.Faces.Read_Source_Byte (Face, 31, Byte_Value);
   Assert (Shaping.Results.Is_Success (Status), "owned-copy byte read succeeds");
   Assert (Byte_Value = 16#78#, "owned face is independent of input buffer");

   Status :=
     Shaping.Internal.Synthetic_SFNT.Build_Single_Table
       (Output => Borrowed_Data'Unchecked_Access,
        Table_Tag => 16#6865_6164#,
        Payload => Payload,
        Written => Written);
   Assert (Shaping.Results.Is_Success (Status), "borrowed sfnt builds");
   Status :=
     Shaping.Faces.From_Borrowed_Bytes
       (Borrowed_Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Is_Success (Status), "borrowed face validates");
   Borrowed_Data (32) := 16#99#;
   Status := Shaping.Faces.Read_Source_Byte (Face, 31, Byte_Value);
   Assert (Shaping.Results.Is_Success (Status), "borrowed byte read succeeds");
   Assert (Byte_Value = 16#99#, "borrowed face observes caller storage");

   Status :=
     Shaping.Internal.Synthetic_SFNT.Build_Single_Table
       (Output => View_Owned_Data'Unchecked_Access,
        Table_Tag => 16#6865_6164#,
        Payload => Payload,
        Written => Written);
   Assert (Shaping.Results.Is_Success (Status), "table-view sfnt builds");

   Status :=
     Shaping.Internal.SFNT_Serialization.Serialize_Face
       (Output => Serialized_Data'Unchecked_Access,
        Tables => Serialized_Tables,
        Written => Written);
   Assert (Shaping.Results.Is_Success (Status), "serialized sfnt succeeds");
   Assert (Written = 60, "serialized sfnt length");
   declare
      Serialized_View : constant Shaping.Internal.Byte_Views.Byte_View :=
        Shaping.Internal.Byte_Views.Borrow (Serialized_Data'Unchecked_Access);
   begin
      Status :=
        Shaping.Internal.OpenType_Checksums.Table_Checksum
          (View => Serialized_View,
           Offset => 0,
           Length => Written,
           Value => U32_Value);
      Assert (Shaping.Results.Is_Success (Status), "serialized checksum succeeds");
      Assert (U32_Value = 16#B1B0_AFBA#, "serialized checksum adjustment");
   end;
   Status :=
     Shaping.Faces.From_Owned_Bytes
       (Serialized_Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Is_Success (Status), "serialized sfnt validates");
   Status := Shaping.Faces.Table (Face, 0, 1, Table_Info);
   Assert (Shaping.Results.Is_Success (Status), "serialized first table metadata");
   Assert (Shaping.Tags.Image (Shaping.Tags.Tag_Value (Shaping.Faces.Tag (Table_Info))) = "cmap",
           "serialized tables are sorted by tag");
   Assert (Shaping.Faces.Offset (Table_Info) = 44, "serialized cmap offset");
   Assert (Shaping.Faces.Length (Table_Info) = 3, "serialized cmap length");
   Status := Shaping.Faces.Table (Face, 0, 2, Table_Info);
   Assert (Shaping.Results.Is_Success (Status), "serialized second table metadata");
   Assert (Shaping.Tags.Image (Shaping.Tags.Tag_Value (Shaping.Faces.Tag (Table_Info))) = "head",
           "serialized second table tag");
   Assert (Shaping.Faces.Offset (Table_Info) = 48, "serialized head offset");
   Status :=
     Shaping.Faces.Table_Data (Face, Table_Info, Table_View);
   Assert (Shaping.Results.Is_Success (Status), "serialized head view");
   Status := Shaping.Faces.Read_U32_BE (Table_View, 8, U32_Value);
   Assert (Shaping.Results.Is_Success (Status), "serialized head adjustment read");
   Assert (U32_Value /= 0, "serialized head adjustment patched");

   Status :=
     Shaping.Internal.SFNT_Serialization.Serialize_Face
       (Output => Small_Serialized_Data'Unchecked_Access,
        Tables => Serialized_Tables,
        Written => Written);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
           "serialized sfnt bounded capacity failure");
   Assert (Written = 0, "failed serialization clears written count");

   declare
      Head_Table_Source : constant Shaping.Internal.SFNT_Serialization.Table_Source_Array :=
        [1 => (Tag => 16#6865_6164#,
               Payload => Head_Table_Data'Unchecked_Access)];
   begin
      Status :=
        Shaping.Internal.SFNT_Serialization.Serialize_Face
          (Output => Head_Font_Data'Unchecked_Access,
           Tables => Head_Table_Source,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "font model sfnt builds");
      Status := Shaping.Faces.From_Owned_Bytes (Head_Font_Data'Unchecked_Access, Face);
      Assert (Shaping.Results.Is_Success (Status), "font model face validates");
      Font := Shaping.Fonts.Create (Face);
      Assert (Shaping.Fonts.Is_Valid (Font), "font model is valid");
      Assert (Shaping.Fonts.Face_Number (Font) = 0, "font default face number");
      Assert (Shaping.Faces.Is_Valid (Shaping.Fonts.Source_Face (Font)),
              "font source face is retained");
      Status := Shaping.Fonts.Units_Per_Em (Font, Units);
      Assert (Shaping.Results.Is_Success (Status), "font unitsPerEm reads");
      Assert (Units = 1_000, "font unitsPerEm value");
      declare
         WOFF_Font_Data : aliased Shaping.Byte_Array := [1 .. 160 => 0];
         WOFF_Font : Shaping.Fonts.Font;
      begin
         Build_Compressed_WOFF_Single_Table
           (Output => WOFF_Font_Data'Unchecked_Access,
            Table_Tag => 16#6865_6164#,
            Payload => Head_Table_Data,
            Written => Written,
            Status => Status);
         Assert (Shaping.Results.Is_Success (Status), "font head compressed WOFF builds");
         Status := Shaping.Faces.From_Owned_Bytes (WOFF_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font head compressed WOFF face validates");
         WOFF_Font := Shaping.Fonts.Create (Face);
         Status := Shaping.Fonts.Units_Per_Em (WOFF_Font, Units);
         Assert (Shaping.Results.Is_Success (Status), "font unitsPerEm reads compressed WOFF");
         Assert (Units = 1_000, "font compressed WOFF unitsPerEm value");
      end;
      Scaled_Font := Shaping.Fonts.With_Scale (Font, 2_048, 2_048);
      Assert (Shaping.Fonts.X_Scale (Font) = 0, "font scale update is functional");
      Assert (Shaping.Fonts.X_Scale (Scaled_Font) = 2_048, "font x scale updates");
      Assert (Shaping.Fonts.Y_Scale (Scaled_Font) = 2_048, "font y scale updates");
      Assert
        (Shaping.Fonts.Named_Instance (Scaled_Font) = Shaping.Fonts.No_Named_Instance,
         "font default named instance is empty");
      Variations := Shaping.Fonts.Empty_Variations;
      Status :=
        Shaping.Fonts.Include
          (Item => Variations,
           Tag => Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'g', 'h', 't')),
           Coordinate => 16#0001_0000#,
           Result => Updated_Variations);
      Assert (Shaping.Results.Is_Success (Status), "font variation include");
      Assert (Shaping.Fonts.Variation_Count (Updated_Variations) = 1,
              "font variation count");
      Assert
        (Shaping.Fonts.Variation_Tag (Updated_Variations, 1)
         = Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'g', 'h', 't')),
         "font variation tag");
      Assert (Shaping.Fonts.Variation_Coordinate_At (Updated_Variations, 1) = 16#0001_0000#,
              "font variation coordinate");
      Varied_Font := Shaping.Fonts.With_Variations (Scaled_Font, Updated_Variations);
      Assert (Shaping.Fonts.Variation_Count (Varied_Font) = 1,
              "font stores variations");
      Assert
        (Shaping.Fonts.Variation_Tag (Varied_Font, 1)
         = Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'g', 'h', 't')),
         "font stores variation tag");
      Assert (Shaping.Fonts.Variation_Coordinate_At (Varied_Font, 1) = 16#0001_0000#,
              "font stores variation coordinate");
      Instance_Font := Shaping.Fonts.With_Named_Instance (Varied_Font, 2);
      Assert (Shaping.Fonts.Face_Number (Instance_Font) = 0,
              "font updates preserve face number");
      Assert
        (not Shaping.Fonts.Has_Named_Instance (Varied_Font),
         "named instance update is functional");
      Assert (Shaping.Fonts.Has_Named_Instance (Instance_Font), "font stores named instance");
      Assert
        (Shaping.Fonts.Named_Instance (Instance_Font) = 2,
         "font named instance is inspectable");
      Assert
        (Shaping.Fonts.Variation_Count (Instance_Font) = 1,
         "named instance update preserves variations");
      Assert
        (Shaping.Fonts.X_Scale (Instance_Font) = 2_048,
         "named instance update preserves scale");
      Assert
        (Shaping.Fonts.Map_Nominal_Glyph (Varied_Font, 16#0041#, Glyph)
         = Shaping.Fonts.Unsupported_Mapping,
         "font nominal mapping status is structured");
      Assert (Glyph = 0, "unsupported nominal mapping clears glyph");
      Assert (Shaping.Fonts.Image (Shaping.Fonts.Mapped) = "mapped",
              "font mapped status image");
      Assert (Shaping.Fonts.Image (Shaping.Fonts.Missing_Glyph) = "missing-glyph",
              "font missing glyph status image");
      Assert (Shaping.Fonts.Image (Shaping.Fonts.Font_Invalid) = "font-invalid",
              "font invalid status image");
      Assert
        (Shaping.Fonts.Image (Shaping.Fonts.Unsupported_Mapping)
         = "unsupported-mapping",
         "font unsupported mapping status image");
      declare
         Hhea_Payload : aliased Shaping.Byte_Array := [1 .. 36 => 0];
         Hmtx_Payload : aliased Shaping.Byte_Array := [1 .. 12 => 0];
         Metrics_Font_Data : aliased Shaping.Byte_Array := [1 .. 92 => 0];
         Metrics_Font : Shaping.Fonts.Font;
         Advance : Shaping.Design_Units;
         Metrics : Shaping.OpenType.Metrics.Metric_Record;
      begin
         Hhea_Payload (36) := 2;
         Hmtx_Payload (1) := 1;
         Hmtx_Payload (2) := 244;
         Hmtx_Payload (5) := 2;
         Hmtx_Payload (6) := 88;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Two_Tables
             (Output => Metrics_Font_Data'Unchecked_Access,
              First_Tag => 16#6868_6561#,
              First_Payload => Hhea_Payload,
              Second_Tag => 16#686D_7478#,
              Second_Payload => Hmtx_Payload,
              Duplicate_Tag => False,
              Overlap_Tables => False,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font hmtx sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Metrics_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font hmtx face validates");
         Metrics_Font := Shaping.Fonts.Create (Face);
         Status := Shaping.Fonts.Horizontal_Advance (Metrics_Font, 0, Advance);
         Assert (Shaping.Results.Is_Success (Status), "font hmtx first glyph advance reads");
         Assert (Advance = 500, "font hmtx first glyph advance value");
         Status := Shaping.Fonts.Horizontal_Advance (Metrics_Font, 1, Advance);
         Assert (Shaping.Results.Is_Success (Status), "font hmtx second glyph advance reads");
         Assert (Advance = 600, "font hmtx second glyph advance value");
         Status := Shaping.Fonts.Glyph_Metrics (Metrics_Font, 1, Metrics);
         Assert (Shaping.Results.Is_Success (Status), "font hmtx combined metrics reads");
         Assert (Metrics.X_Advance = 600, "font hmtx combined metrics x advance");
         Assert (Metrics.Y_Advance = 0, "font hmtx combined metrics y advance");
         Status := Shaping.Fonts.Horizontal_Advance (Metrics_Font, 3, Advance);
         Assert (Shaping.Results.Is_Success (Status), "font hmtx trailing glyph advance reads");
         Assert (Advance = 600, "font hmtx trailing glyph advance value");
         Status := Shaping.Fonts.Horizontal_Advance (Metrics_Font, 5, Advance);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
                 "font hmtx rejects unbounded glyph advance");
         Assert (Advance = 0, "font hmtx failed advance clears output");
         declare
            Maxp_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
            Hhea_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
            Hmtx_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
            WOFF_Font_Data : aliased Shaping.Byte_Array := [1 .. 220 => 0];
            WOFF_Font : Shaping.Fonts.Font;
         begin
            Maxp_WOFF_Payload (2) := 1;
            Maxp_WOFF_Payload (6) := 4;
            Hhea_WOFF_Payload (36) := 2;
            Hmtx_WOFF_Payload (1) := 1;
            Hmtx_WOFF_Payload (2) := 244;
            Hmtx_WOFF_Payload (5) := 2;
            Hmtx_WOFF_Payload (6) := 88;
            Build_Compressed_WOFF_Three_Tables
              (Output => WOFF_Font_Data'Unchecked_Access,
               First_Tag => 16#6D61_7870#,
               First_Payload => Maxp_WOFF_Payload,
               Second_Tag => 16#6868_6561#,
               Second_Payload => Hhea_WOFF_Payload,
               Third_Tag => 16#686D_7478#,
               Third_Payload => Hmtx_WOFF_Payload,
               Written => Written,
               Status => Status);
            Assert (Shaping.Results.Is_Success (Status), "font hmtx compressed WOFF builds");
            Status := Shaping.Faces.From_Owned_Bytes (WOFF_Font_Data'Unchecked_Access, Face);
            Assert (Shaping.Results.Is_Success (Status), "font hmtx compressed WOFF face validates");
            WOFF_Font := Shaping.Fonts.Create (Face);
            Status := Shaping.Fonts.Horizontal_Advance (WOFF_Font, 1, Advance);
            Assert (Shaping.Results.Is_Success (Status), "font hmtx reads compressed WOFF");
            Assert (Advance = 600, "font compressed WOFF hmtx advance value");
         end;
      end;
      declare
         Maxp_Payload : aliased constant Shaping.Byte_Array :=
           [1 => 0, 2 => 1, 3 => 0, 4 => 0, 5 => 0, 6 => 2];
         Hhea_Payload : aliased Shaping.Byte_Array := [1 .. 36 => 0];
         Hmtx_Payload : aliased Shaping.Byte_Array := [1 .. 12 => 0];
         Metrics_Font_Data : aliased Shaping.Byte_Array := [1 .. 128 => 0];
         Metrics_Tables : constant Shaping.Internal.SFNT_Serialization.Table_Source_Array :=
           [1 => (Tag => 16#6D61_7870#, Payload => Maxp_Payload'Unchecked_Access),
            2 => (Tag => 16#6868_6561#, Payload => Hhea_Payload'Unchecked_Access),
            3 => (Tag => 16#686D_7478#, Payload => Hmtx_Payload'Unchecked_Access)];
         Metrics_Font : Shaping.Fonts.Font;
         Advance : Shaping.Design_Units;
      begin
         Hhea_Payload (36) := 3;
         Hmtx_Payload (1) := 1;
         Hmtx_Payload (2) := 244;
         Hmtx_Payload (5) := 2;
         Hmtx_Payload (6) := 88;
         Hmtx_Payload (9) := 2;
         Hmtx_Payload (10) := 188;
         Status :=
           Shaping.Internal.SFNT_Serialization.Serialize_Face
             (Output => Metrics_Font_Data'Unchecked_Access,
              Tables => Metrics_Tables,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font hmtx maxp sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Metrics_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font hmtx maxp face validates");
         Metrics_Font := Shaping.Fonts.Create (Face);
         Status := Shaping.Fonts.Horizontal_Advance (Metrics_Font, 2, Advance);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
                 "font hmtx rejects glyph beyond maxp");
         Assert (Advance = 0, "font hmtx maxp failure clears advance");
      end;
      declare
         Vhea_Payload : aliased Shaping.Byte_Array := [1 .. 36 => 0];
         Vmtx_Payload : aliased Shaping.Byte_Array := [1 .. 12 => 0];
         Metrics_Font_Data : aliased Shaping.Byte_Array := [1 .. 92 => 0];
         Metrics_Font : Shaping.Fonts.Font;
         Advance : Shaping.Design_Units;
         Metrics : Shaping.OpenType.Metrics.Metric_Record;
      begin
         Vhea_Payload (36) := 2;
         Vmtx_Payload (1) := 2;
         Vmtx_Payload (2) := 188;
         Vmtx_Payload (5) := 3;
         Vmtx_Payload (6) := 32;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Two_Tables
             (Output => Metrics_Font_Data'Unchecked_Access,
              First_Tag => 16#7668_6561#,
              First_Payload => Vhea_Payload,
              Second_Tag => 16#766D_7478#,
              Second_Payload => Vmtx_Payload,
              Duplicate_Tag => False,
              Overlap_Tables => False,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font vmtx sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Metrics_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font vmtx face validates");
         Metrics_Font := Shaping.Fonts.Create (Face);
         Status := Shaping.Fonts.Vertical_Advance (Metrics_Font, 0, Advance);
         Assert (Shaping.Results.Is_Success (Status), "font vmtx first glyph advance reads");
         Assert (Advance = 700, "font vmtx first glyph advance value");
         Status := Shaping.Fonts.Vertical_Advance (Metrics_Font, 1, Advance);
         Assert (Shaping.Results.Is_Success (Status), "font vmtx second glyph advance reads");
         Assert (Advance = 800, "font vmtx second glyph advance value");
         Status := Shaping.Fonts.Glyph_Metrics (Metrics_Font, 1, Metrics);
         Assert (Shaping.Results.Is_Success (Status), "font vmtx combined metrics reads");
         Assert (Metrics.X_Advance = 0, "font vmtx combined metrics x advance");
         Assert (Metrics.Y_Advance = 800, "font vmtx combined metrics y advance");
         Status := Shaping.Fonts.Vertical_Advance (Metrics_Font, 3, Advance);
         Assert (Shaping.Results.Is_Success (Status), "font vmtx trailing glyph advance reads");
         Assert (Advance = 800, "font vmtx trailing glyph advance value");
         Status := Shaping.Fonts.Vertical_Advance (Metrics_Font, 5, Advance);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
                 "font vmtx rejects unbounded glyph advance");
         Assert (Advance = 0, "font vmtx failed advance clears output");
         declare
            Maxp_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
            Vhea_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
            Vmtx_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
            WOFF_Font_Data : aliased Shaping.Byte_Array := [1 .. 220 => 0];
            WOFF_Font : Shaping.Fonts.Font;
         begin
            Maxp_WOFF_Payload (2) := 1;
            Maxp_WOFF_Payload (6) := 4;
            Vhea_WOFF_Payload (36) := 2;
            Vmtx_WOFF_Payload (1) := 2;
            Vmtx_WOFF_Payload (2) := 188;
            Vmtx_WOFF_Payload (5) := 3;
            Vmtx_WOFF_Payload (6) := 32;
            Build_Compressed_WOFF_Three_Tables
              (Output => WOFF_Font_Data'Unchecked_Access,
               First_Tag => 16#6D61_7870#,
               First_Payload => Maxp_WOFF_Payload,
               Second_Tag => 16#7668_6561#,
               Second_Payload => Vhea_WOFF_Payload,
               Third_Tag => 16#766D_7478#,
               Third_Payload => Vmtx_WOFF_Payload,
               Written => Written,
               Status => Status);
            Assert (Shaping.Results.Is_Success (Status), "font vmtx compressed WOFF builds");
            Status := Shaping.Faces.From_Owned_Bytes (WOFF_Font_Data'Unchecked_Access, Face);
            Assert (Shaping.Results.Is_Success (Status), "font vmtx compressed WOFF face validates");
            WOFF_Font := Shaping.Fonts.Create (Face);
            Status := Shaping.Fonts.Vertical_Advance (WOFF_Font, 1, Advance);
            Assert (Shaping.Results.Is_Success (Status), "font vmtx reads compressed WOFF");
            Assert (Advance = 800, "font compressed WOFF vmtx advance value");
         end;
      end;
      declare
         Maxp_Payload : aliased constant Shaping.Byte_Array :=
           [1 => 0, 2 => 1, 3 => 0, 4 => 0, 5 => 0, 6 => 7];
         Maxp_Font_Data : aliased Shaping.Byte_Array := [1 .. 36 => 0];
         Maxp_Font : Shaping.Fonts.Font;
         Glyph_Total : Natural;
         Origin : Shaping.Design_Units;
      begin
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Maxp_Font_Data'Unchecked_Access,
              Table_Tag => 16#6D61_7870#,
              Payload => Maxp_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font maxp sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Maxp_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font maxp face validates");
         Maxp_Font := Shaping.Fonts.Create (Face);
         Status := Shaping.Fonts.Glyph_Count (Maxp_Font, Glyph_Total);
         Assert (Shaping.Results.Is_Success (Status), "font maxp glyph count reads");
         Assert (Glyph_Total = 7, "font maxp glyph count value");
         declare
            Maxp_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
            WOFF_Font_Data : aliased Shaping.Byte_Array := [1 .. 160 => 0];
            WOFF_Font : Shaping.Fonts.Font;
         begin
            Maxp_WOFF_Payload (2) := 1;
            Maxp_WOFF_Payload (6) := 7;
            Build_Compressed_WOFF_Single_Table
              (Output => WOFF_Font_Data'Unchecked_Access,
               Table_Tag => 16#6D61_7870#,
               Payload => Maxp_WOFF_Payload,
               Written => Written,
               Status => Status);
            Assert (Shaping.Results.Is_Success (Status), "font maxp compressed WOFF builds");
            Status := Shaping.Faces.From_Owned_Bytes (WOFF_Font_Data'Unchecked_Access, Face);
            Assert (Shaping.Results.Is_Success (Status), "font maxp compressed WOFF face validates");
            WOFF_Font := Shaping.Fonts.Create (Face);
            Status := Shaping.Fonts.Glyph_Count (WOFF_Font, Glyph_Total);
            Assert (Shaping.Results.Is_Success (Status), "font maxp reads compressed WOFF");
            Assert (Glyph_Total = 7, "font compressed WOFF maxp glyph count value");
         end;
         Status := Shaping.Fonts.Horizontal_Origin (Maxp_Font, 6, Origin);
         Assert (Shaping.Results.Is_Success (Status), "font horizontal origin succeeds");
         Assert (Origin = 0, "font horizontal origin value");
         Status := Shaping.Fonts.Horizontal_Origin (Maxp_Font, 7, Origin);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
                 "font horizontal origin rejects glyph beyond maxp");
         Assert (Origin = 0, "font horizontal origin failure clears origin");
      end;
      declare
         Maxp_Payload : aliased constant Shaping.Byte_Array :=
           [1 => 0, 2 => 2, 3 => 0, 4 => 0, 5 => 0, 6 => 7];
         Maxp_Font_Data : aliased Shaping.Byte_Array := [1 .. 36 => 0];
         Maxp_Font : Shaping.Fonts.Font;
         Glyph_Total : Natural;
      begin
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Maxp_Font_Data'Unchecked_Access,
              Table_Tag => 16#6D61_7870#,
              Payload => Maxp_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font broken maxp sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Maxp_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font broken maxp face validates");
         Maxp_Font := Shaping.Fonts.Create (Face);
         Status := Shaping.Fonts.Glyph_Count (Maxp_Font, Glyph_Total);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
                 "font maxp rejects unsupported version");
         Assert (Glyph_Total = 0, "font maxp unsupported version clears count");
      end;
      declare
         VORG_Payload : aliased Shaping.Byte_Array := [1 .. 16 => 0];
         VORG_Font_Data : aliased Shaping.Byte_Array := [1 .. 44 => 0];
         VORG_Font : Shaping.Fonts.Font;
         Origin : Shaping.Design_Units;
         Metrics : Shaping.OpenType.Metrics.Metric_Record;
      begin
         VORG_Payload (2) := 1;
         VORG_Payload (5) := 3;
         VORG_Payload (6) := 132;
         VORG_Payload (8) := 2;
         VORG_Payload (10) := 1;
         VORG_Payload (11) := 2;
         VORG_Payload (12) := 188;
         VORG_Payload (14) := 3;
         VORG_Payload (15) := 16#FF#;
         VORG_Payload (16) := 16#D8#;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => VORG_Font_Data'Unchecked_Access,
              Table_Tag => 16#564F_5247#,
              Payload => VORG_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font VORG sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (VORG_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font VORG face validates");
         VORG_Font := Shaping.Fonts.Create (Face);
         Status := Shaping.Fonts.Vertical_Origin (VORG_Font, 1, Origin);
         Assert (Shaping.Results.Is_Success (Status), "font VORG glyph origin reads");
         Assert (Origin = 700, "font VORG glyph origin value");
         Status := Shaping.Fonts.Glyph_Metrics (VORG_Font, 1, Metrics);
         Assert (Shaping.Results.Is_Success (Status), "font VORG combined metrics reads");
         Assert (Metrics.Y_Origin = 700, "font VORG combined metrics y origin");
         Status := Shaping.Fonts.Vertical_Origin (VORG_Font, 2, Origin);
         Assert (Shaping.Results.Is_Success (Status), "font VORG default origin reads");
         Assert (Origin = 900, "font VORG default origin value");
         Status := Shaping.Fonts.Vertical_Origin (VORG_Font, 3, Origin);
         Assert (Shaping.Results.Is_Success (Status), "font VORG negative origin reads");
         Assert (Origin = -40, "font VORG negative origin value");
         declare
            VORG_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
            WOFF_Font_Data : aliased Shaping.Byte_Array := [1 .. 160 => 0];
            WOFF_Font : Shaping.Fonts.Font;
         begin
            VORG_WOFF_Payload (2) := 1;
            VORG_WOFF_Payload (5) := 3;
            VORG_WOFF_Payload (6) := 132;
            VORG_WOFF_Payload (8) := 2;
            VORG_WOFF_Payload (10) := 1;
            VORG_WOFF_Payload (11) := 2;
            VORG_WOFF_Payload (12) := 188;
            VORG_WOFF_Payload (14) := 3;
            VORG_WOFF_Payload (15) := 16#FF#;
            VORG_WOFF_Payload (16) := 16#D8#;
            Build_Compressed_WOFF_Single_Table
              (Output => WOFF_Font_Data'Unchecked_Access,
               Table_Tag => 16#564F_5247#,
               Payload => VORG_WOFF_Payload,
               Written => Written,
               Status => Status);
            Assert (Shaping.Results.Is_Success (Status), "font VORG compressed WOFF builds");
            Status := Shaping.Faces.From_Owned_Bytes (WOFF_Font_Data'Unchecked_Access, Face);
            Assert (Shaping.Results.Is_Success (Status), "font VORG compressed WOFF face validates");
            WOFF_Font := Shaping.Fonts.Create (Face);
            Status := Shaping.Fonts.Vertical_Origin (WOFF_Font, 1, Origin);
            Assert (Shaping.Results.Is_Success (Status), "font VORG reads compressed WOFF");
            Assert (Origin = 700, "font compressed WOFF VORG glyph origin value");
         end;
      end;
      declare
         VORG_Payload : aliased Shaping.Byte_Array := [1 .. 8 => 0];
         VORG_Font_Data : aliased Shaping.Byte_Array := [1 .. 36 => 0];
         VORG_Font : Shaping.Fonts.Font;
         Origin : Shaping.Design_Units;
      begin
         VORG_Payload (2) := 1;
         VORG_Payload (8) := 1;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => VORG_Font_Data'Unchecked_Access,
              Table_Tag => 16#564F_5247#,
              Payload => VORG_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font malformed VORG sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (VORG_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font malformed VORG face validates");
         VORG_Font := Shaping.Fonts.Create (Face);
         Status := Shaping.Fonts.Vertical_Origin (VORG_Font, 1, Origin);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
                 "font VORG rejects unbounded records");
         Assert (Origin = 0, "font VORG failure clears origin");
      end;
      declare
         Head_Payload : aliased Shaping.Byte_Array := [1 .. 54 => 0];
         Loca_Payload : aliased Shaping.Byte_Array := [1 .. 6 => 0];
         Glyf_Payload : aliased Shaping.Byte_Array := [1 .. 20 => 0];
         Extent_Font_Data : aliased Shaping.Byte_Array := [1 .. 144 => 0];
         Extent_Tables : constant Shaping.Internal.SFNT_Serialization.Table_Source_Array :=
           [1 => (Tag => 16#6865_6164#, Payload => Head_Payload'Unchecked_Access),
            2 => (Tag => 16#6C6F_6361#, Payload => Loca_Payload'Unchecked_Access),
            3 => (Tag => 16#676C_7966#, Payload => Glyf_Payload'Unchecked_Access)];
         Extent_Font : Shaping.Fonts.Font;
         Metrics : Shaping.OpenType.Metrics.Metric_Record;
         Combined_Metrics : Shaping.OpenType.Metrics.Metric_Record;
      begin
         Head_Payload (2) := 1;
         Head_Payload (13) := 16#5F#;
         Head_Payload (14) := 16#0F#;
         Head_Payload (15) := 16#3C#;
         Head_Payload (16) := 16#F5#;
         Head_Payload (19) := 4;
         Loca_Payload (6) := 5;
         Glyf_Payload (3) := 16#FF#;
         Glyf_Payload (4) := 16#EC#;
         Glyf_Payload (5) := 16#FF#;
         Glyf_Payload (6) := 16#F6#;
         Glyf_Payload (8) := 40;
         Glyf_Payload (10) := 60;
         Status :=
           Shaping.Internal.SFNT_Serialization.Serialize_Face
             (Output => Extent_Font_Data'Unchecked_Access,
              Tables => Extent_Tables,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font glyf short loca sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Extent_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font glyf short loca face validates");
         Extent_Font := Shaping.Fonts.Create (Face);
         Status := Shaping.Fonts.Glyph_Extents (Extent_Font, 0, Metrics);
         Assert (Shaping.Results.Is_Success (Status), "font empty glyph extents succeed");
         Assert (Metrics.Width = 0, "font empty glyph extents width");
         Status := Shaping.Fonts.Glyph_Extents (Extent_Font, 1, Metrics);
         Assert (Shaping.Results.Is_Success (Status), "font glyf short loca extents read");
         Assert (Metrics.X_Bearing = -20, "font glyf short loca x bearing");
         Assert (Metrics.Y_Bearing = 60, "font glyf short loca y bearing");
         Assert (Metrics.Width = 60, "font glyf short loca width");
         Assert (Metrics.Height = 70, "font glyf short loca height");
         Status := Shaping.Fonts.Glyph_Metrics (Extent_Font, 1, Combined_Metrics);
         Assert (Shaping.Results.Is_Success (Status), "font glyf combined metrics reads");
         Assert (Combined_Metrics.X_Bearing = -20, "font glyf combined metrics x bearing");
         Assert (Combined_Metrics.Width = 60, "font glyf combined metrics width");
         Status := Shaping.Fonts.Glyph_Extents (Extent_Font, 2, Metrics);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
                 "font glyf short loca rejects unbounded glyph");
         Assert (Metrics.Width = 0, "font failed extents clear metrics");
         declare
            Head_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
            Loca_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
            Glyf_WOFF_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
            WOFF_Font_Data : aliased Shaping.Byte_Array := [1 .. 220 => 0];
            WOFF_Font : Shaping.Fonts.Font;
         begin
            Head_WOFF_Payload (2) := 1;
            Head_WOFF_Payload (13) := 16#5F#;
            Head_WOFF_Payload (14) := 16#0F#;
            Head_WOFF_Payload (15) := 16#3C#;
            Head_WOFF_Payload (16) := 16#F5#;
            Head_WOFF_Payload (19) := 4;
            Loca_WOFF_Payload (6) := 5;
            Glyf_WOFF_Payload (3) := 16#FF#;
            Glyf_WOFF_Payload (4) := 16#EC#;
            Glyf_WOFF_Payload (5) := 16#FF#;
            Glyf_WOFF_Payload (6) := 16#F6#;
            Glyf_WOFF_Payload (8) := 40;
            Glyf_WOFF_Payload (10) := 60;
            Build_Compressed_WOFF_Three_Tables
              (Output => WOFF_Font_Data'Unchecked_Access,
               First_Tag => 16#6865_6164#,
               First_Payload => Head_WOFF_Payload,
               Second_Tag => 16#6C6F_6361#,
               Second_Payload => Loca_WOFF_Payload,
               Third_Tag => 16#676C_7966#,
               Third_Payload => Glyf_WOFF_Payload,
               Written => Written,
               Status => Status);
            Assert (Shaping.Results.Is_Success (Status), "font glyf compressed WOFF builds");
            Status := Shaping.Faces.From_Owned_Bytes (WOFF_Font_Data'Unchecked_Access, Face);
            Assert (Shaping.Results.Is_Success (Status), "font glyf compressed WOFF face validates");
            WOFF_Font := Shaping.Fonts.Create (Face);
            Status := Shaping.Fonts.Glyph_Extents (WOFF_Font, 1, Metrics);
            Assert (Shaping.Results.Is_Success (Status), "font glyf reads compressed WOFF");
            Assert (Metrics.Width = 60, "font compressed WOFF glyf width value");
            Assert (Metrics.Height = 70, "font compressed WOFF glyf height value");
         end;
      end;
      declare
         Head_Payload : aliased Shaping.Byte_Array := [1 .. 54 => 0];
         Loca_Payload : aliased Shaping.Byte_Array := [1 .. 12 => 0];
         Glyf_Payload : aliased Shaping.Byte_Array := [1 .. 16 => 0];
         Extent_Font_Data : aliased Shaping.Byte_Array := [1 .. 152 => 0];
         Extent_Tables : constant Shaping.Internal.SFNT_Serialization.Table_Source_Array :=
           [1 => (Tag => 16#6865_6164#, Payload => Head_Payload'Unchecked_Access),
            2 => (Tag => 16#6C6F_6361#, Payload => Loca_Payload'Unchecked_Access),
            3 => (Tag => 16#676C_7966#, Payload => Glyf_Payload'Unchecked_Access)];
         Extent_Font : Shaping.Fonts.Font;
         Metrics : Shaping.OpenType.Metrics.Metric_Record;
      begin
         Head_Payload (2) := 1;
         Head_Payload (13) := 16#5F#;
         Head_Payload (14) := 16#0F#;
         Head_Payload (15) := 16#3C#;
         Head_Payload (16) := 16#F5#;
         Head_Payload (19) := 4;
         Head_Payload (52) := 1;
         Loca_Payload (8) := 12;
         Loca_Payload (12) := 16;
         Status :=
           Shaping.Internal.SFNT_Serialization.Serialize_Face
             (Output => Extent_Font_Data'Unchecked_Access,
              Tables => Extent_Tables,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font glyf long loca sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Extent_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font glyf long loca face validates");
         Extent_Font := Shaping.Fonts.Create (Face);
         Status := Shaping.Fonts.Glyph_Extents (Extent_Font, 1, Metrics);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
                 "font glyf long loca rejects short glyph record");
         Assert (Metrics.Width = 0, "font glyf long loca failure clears metrics");
      end;
      declare
         Post_Payload : aliased Shaping.Byte_Array := [1 .. 48 => 0];
         Post_Font_Data : aliased Shaping.Byte_Array := [1 .. 76 => 0];
         Post_Font : Shaping.Fonts.Font;
         Name_Output : String (1 .. 16);
         Name_Written : Natural;
      begin
         Post_Payload (2) := 2;
         Post_Payload (34) := 3;
         Post_Payload (36) := 36;
         Post_Payload (37) := 1;
         Post_Payload (38) := 2;
         Post_Payload (39) := 1;
         Post_Payload (40) := 3;
         Post_Payload (41) := 1;
         Post_Payload (42) := 16#58#;
         Post_Payload (43) := 5;
         Post_Payload (44) := 16#61#;
         Post_Payload (45) := 16#6C#;
         Post_Payload (46) := 16#70#;
         Post_Payload (47) := 16#68#;
         Post_Payload (48) := 16#61#;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Post_Font_Data'Unchecked_Access,
              Table_Tag => 16#706F_7374#,
              Payload => Post_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font post sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Post_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font post face validates");
         Post_Font := Shaping.Fonts.Create (Face);
         Status := Shaping.Fonts.Glyph_Name (Post_Font, 0, Name_Output, Name_Written);
         Assert (Shaping.Results.Is_Success (Status), "font post standard name reads");
         Assert (Name_Output (1 .. Name_Written) = "A", "font post standard name value");
         Status := Shaping.Fonts.Glyph_Name (Post_Font, 1, Name_Output, Name_Written);
         Assert (Shaping.Results.Is_Success (Status), "font post custom one-byte name reads");
         Assert (Name_Output (1 .. Name_Written) = "X", "font post custom one-byte name value");
         Status := Shaping.Fonts.Glyph_Name (Post_Font, 2, Name_Output, Name_Written);
         Assert (Shaping.Results.Is_Success (Status), "font post custom name reads");
         Assert (Name_Output (1 .. Name_Written) = "alpha", "font post custom name value");
         declare
            WOFF_Font_Data : aliased Shaping.Byte_Array := [1 .. 180 => 0];
            WOFF_Font : Shaping.Fonts.Font;
         begin
            Build_Compressed_WOFF_Single_Table
              (Output => WOFF_Font_Data'Unchecked_Access,
               Table_Tag => 16#706F_7374#,
               Payload => Post_Payload,
               Written => Written,
               Status => Status);
            Assert (Shaping.Results.Is_Success (Status), "font post compressed WOFF builds");
            Status := Shaping.Faces.From_Owned_Bytes (WOFF_Font_Data'Unchecked_Access, Face);
            Assert (Shaping.Results.Is_Success (Status), "font post compressed WOFF face validates");
            WOFF_Font := Shaping.Fonts.Create (Face);
            Status := Shaping.Fonts.Glyph_Name (WOFF_Font, 2, Name_Output, Name_Written);
            Assert (Shaping.Results.Is_Success (Status), "font post reads compressed WOFF");
            Assert (Name_Output (1 .. Name_Written) = "alpha", "font compressed WOFF post name value");
         end;
         declare
            Small_Name_Output : String (1 .. 4);
         begin
            Status := Shaping.Fonts.Glyph_Name (Post_Font, 2, Small_Name_Output, Name_Written);
            Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
                    "font post glyph name reports capacity");
            Assert (Name_Written = 0, "font post glyph name capacity clears written");
         end;
      end;
      declare
         Standard_Post_Payload : aliased Shaping.Byte_Array := [1 .. 42 => 0];
         Standard_Post_Font_Data : aliased Shaping.Byte_Array := [1 .. 72 => 0];
         Standard_Post_Font : Shaping.Fonts.Font;
         Name_Output : String (1 .. 16);
         Name_Written : Natural;
      begin
         Standard_Post_Payload (2) := 2;
         Standard_Post_Payload (34) := 4;
         Standard_Post_Payload (36) := 19;
         Standard_Post_Payload (38) := 97;
         Standard_Post_Payload (40) := 16#CD#;
         Standard_Post_Payload (41) := 1;
         Standard_Post_Payload (42) := 1;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Standard_Post_Font_Data'Unchecked_Access,
              Table_Tag => 16#706F_7374#,
              Payload => Standard_Post_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font standard post sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Standard_Post_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font standard post face validates");
         Standard_Post_Font := Shaping.Fonts.Create (Face);
         Status := Shaping.Fonts.Glyph_Name (Standard_Post_Font, 0, Name_Output, Name_Written);
         Assert (Shaping.Results.Is_Success (Status), "font post zero standard name reads");
         Assert (Name_Output (1 .. Name_Written) = "zero", "font post zero standard name");
         Status := Shaping.Fonts.Glyph_Name (Standard_Post_Font, 1, Name_Output, Name_Written);
         Assert (Shaping.Results.Is_Success (Status), "font post asciitilde standard name reads");
         Assert (Name_Output (1 .. Name_Written) = "asciitilde", "font post asciitilde standard name");
         Status := Shaping.Fonts.Glyph_Name (Standard_Post_Font, 2, Name_Output, Name_Written);
         Assert (Shaping.Results.Is_Success (Status), "font post icircumflex standard name reads");
         Assert (Name_Output (1 .. Name_Written) = "Icircumflex", "font post icircumflex standard name");
         Status := Shaping.Fonts.Glyph_Name (Standard_Post_Font, 3, Name_Output, Name_Written);
         Assert (Shaping.Results.Is_Success (Status), "font post dcroat standard name reads");
         Assert (Name_Output (1 .. Name_Written) = "dcroat", "font post dcroat standard name");
      end;
      declare
         Format_One_Post_Payload : aliased Shaping.Byte_Array := [1 .. 32 => 0];
         Format_One_Post_Font_Data : aliased Shaping.Byte_Array := [1 .. 60 => 0];
         Format_One_Post_Font : Shaping.Fonts.Font;
         Name_Output : String (1 .. 16);
         Name_Written : Natural;
      begin
         Format_One_Post_Payload (2) := 1;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Format_One_Post_Font_Data'Unchecked_Access,
              Table_Tag => 16#706F_7374#,
              Payload => Format_One_Post_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font post format 1 sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Format_One_Post_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font post format 1 face validates");
         Format_One_Post_Font := Shaping.Fonts.Create (Face);
         Status := Shaping.Fonts.Glyph_Name (Format_One_Post_Font, 257, Name_Output, Name_Written);
         Assert (Shaping.Results.Is_Success (Status), "font post format 1 standard name reads");
         Assert (Name_Output (1 .. Name_Written) = "dcroat", "font post format 1 standard name");
         Status := Shaping.Fonts.Glyph_Name (Format_One_Post_Font, 258, Name_Output, Name_Written);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
                 "font post format 1 rejects glyph beyond standard set");
         Assert (Name_Written = 0, "font post format 1 rejected name clears written");
      end;
      declare
         Format_Two_Five_Post_Payload : aliased Shaping.Byte_Array := [1 .. 37 => 0];
         Format_Two_Five_Post_Font_Data : aliased Shaping.Byte_Array := [1 .. 68 => 0];
         Format_Two_Five_Post_Font : Shaping.Fonts.Font;
         Name_Output : String (1 .. 16);
         Name_Written : Natural;
      begin
         Format_Two_Five_Post_Payload (2) := 2;
         Format_Two_Five_Post_Payload (3) := 16#50#;
         Format_Two_Five_Post_Payload (34) := 3;
         Format_Two_Five_Post_Payload (35) := 36;
         Format_Two_Five_Post_Payload (36) := 37;
         Format_Two_Five_Post_Payload (37) := 16#FE#;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Format_Two_Five_Post_Font_Data'Unchecked_Access,
              Table_Tag => 16#706F_7374#,
              Payload => Format_Two_Five_Post_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font post format 2.5 sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Format_Two_Five_Post_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font post format 2.5 face validates");
         Format_Two_Five_Post_Font := Shaping.Fonts.Create (Face);
         Status := Shaping.Fonts.Glyph_Name (Format_Two_Five_Post_Font, 0, Name_Output, Name_Written);
         Assert (Shaping.Results.Is_Success (Status), "font post format 2.5 first name reads");
         Assert (Name_Output (1 .. Name_Written) = "A", "font post format 2.5 first name");
         Status := Shaping.Fonts.Glyph_Name (Format_Two_Five_Post_Font, 1, Name_Output, Name_Written);
         Assert (Shaping.Results.Is_Success (Status), "font post format 2.5 second name reads");
         Assert (Name_Output (1 .. Name_Written) = "C", "font post format 2.5 second name");
         Status := Shaping.Fonts.Glyph_Name (Format_Two_Five_Post_Font, 2, Name_Output, Name_Written);
         Assert (Shaping.Results.Is_Success (Status), "font post format 2.5 negative offset name reads");
         Assert (Name_Output (1 .. Name_Written) = ".notdef", "font post format 2.5 negative offset name");
      end;
      declare
         Format_Two_Five_Post_Payload : aliased Shaping.Byte_Array := [1 .. 35 => 0];
         Format_Two_Five_Post_Font_Data : aliased Shaping.Byte_Array := [1 .. 64 => 0];
         Format_Two_Five_Post_Font : Shaping.Fonts.Font;
         Name_Output : String (1 .. 16);
         Name_Written : Natural;
      begin
         Format_Two_Five_Post_Payload (2) := 2;
         Format_Two_Five_Post_Payload (3) := 16#50#;
         Format_Two_Five_Post_Payload (34) := 1;
         Format_Two_Five_Post_Payload (35) := 16#FF#;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Format_Two_Five_Post_Font_Data'Unchecked_Access,
              Table_Tag => 16#706F_7374#,
              Payload => Format_Two_Five_Post_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font malformed post format 2.5 sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Format_Two_Five_Post_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font malformed post format 2.5 face validates");
         Format_Two_Five_Post_Font := Shaping.Fonts.Create (Face);
         Status := Shaping.Fonts.Glyph_Name (Format_Two_Five_Post_Font, 0, Name_Output, Name_Written);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
                 "font post format 2.5 rejects invalid standard index");
         Assert (Name_Written = 0, "font post format 2.5 malformed name clears written");
      end;
      declare
         Post_Payload : aliased Shaping.Byte_Array := [1 .. 41 => 0];
         Post_Font_Data : aliased Shaping.Byte_Array := [1 .. 72 => 0];
         Post_Font : Shaping.Fonts.Font;
         Name_Output : String (1 .. 16);
         Name_Written : Natural;
      begin
         Post_Payload (2) := 2;
         Post_Payload (34) := 1;
         Post_Payload (35) := 1;
         Post_Payload (36) := 2;
         Post_Payload (37) := 5;
         Post_Payload (38) := 16#61#;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Post_Font_Data'Unchecked_Access,
              Table_Tag => 16#706F_7374#,
              Payload => Post_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font malformed post sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Post_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font malformed post face validates");
         Post_Font := Shaping.Fonts.Create (Face);
         Status := Shaping.Fonts.Glyph_Name (Post_Font, 0, Name_Output, Name_Written);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
                 "font post rejects unbounded custom name");
         Assert (Name_Written = 0, "font post malformed name clears written");
      end;
      declare
         Post_Payload : aliased Shaping.Byte_Array := [1 .. 38 => 0];
         Post_Font_Data : aliased Shaping.Byte_Array := [1 .. 68 => 0];
         Post_Font : Shaping.Fonts.Font;
         Name_Output : String (1 .. 16);
         Name_Written : Natural;
      begin
         Post_Payload (2) := 2;
         Post_Payload (34) := 1;
         Post_Payload (35) := 1;
         Post_Payload (36) := 2;
         Post_Payload (37) := 1;
         Post_Payload (38) := 16#2D#;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Post_Font_Data'Unchecked_Access,
              Table_Tag => 16#706F_7374#,
              Payload => Post_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font invalid post name sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Post_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font invalid post name face validates");
         Post_Font := Shaping.Fonts.Create (Face);
         Status := Shaping.Fonts.Glyph_Name (Post_Font, 0, Name_Output, Name_Written);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
                 "font post rejects invalid custom name character");
         Assert (Name_Written = 0, "font post invalid custom name clears written");
      end;
      declare
         Post_Payload : aliased Shaping.Byte_Array := [1 .. 101 => 0];
         Post_Font_Data : aliased Shaping.Byte_Array := [1 .. 132 => 0];
         Post_Font : Shaping.Fonts.Font;
         Name_Output : String (1 .. 80);
         Name_Written : Natural;
      begin
         Post_Payload (2) := 2;
         Post_Payload (34) := 1;
         Post_Payload (35) := 1;
         Post_Payload (36) := 2;
         Post_Payload (37) := 64;
         for Index in 38 .. 101 loop
            Post_Payload (Index) := 16#41#;
         end loop;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Post_Font_Data'Unchecked_Access,
              Table_Tag => 16#706F_7374#,
              Payload => Post_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font overlength post name sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Post_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font overlength post name face validates");
         Post_Font := Shaping.Fonts.Create (Face);
         Status := Shaping.Fonts.Glyph_Name (Post_Font, 0, Name_Output, Name_Written);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
                 "font post rejects overlength custom name");
         Assert (Name_Written = 0, "font post overlength custom name clears written");
      end;
      declare
         Cmap_Payload : aliased Shaping.Byte_Array := [1 .. 274 => 0];
         Cmap_Font_Data : aliased Shaping.Byte_Array := [1 .. 304 => 0];
         Cmap_Font : Shaping.Fonts.Font;
      begin
         Cmap_Payload (4) := 1;
         Cmap_Payload (5) := 0;
         Cmap_Payload (6) := 3;
         Cmap_Payload (8) := 1;
         Cmap_Payload (12) := 12;
         Cmap_Payload (15) := 1;
         Cmap_Payload (16) := 6;
         Cmap_Payload (84) := 37;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Cmap_Font_Data'Unchecked_Access,
              Table_Tag => 16#636D_6170#,
              Payload => Cmap_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 0 sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Cmap_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 0 face validates");
         Cmap_Font := Shaping.Fonts.Create (Face);
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#0041#, Glyph)
            = Shaping.Fonts.Mapped,
            "font cmap format 0 maps glyph");
         Assert (Glyph = 37, "font cmap format 0 glyph value");
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#0042#, Glyph)
            = Shaping.Fonts.Missing_Glyph,
            "font cmap format 0 reports missing glyph");
         Assert (Glyph = 0, "font cmap format 0 missing glyph clears glyph");
      end;
      declare
         Cmap_Payload : aliased Shaping.Byte_Array := [1 .. 550 => 0];
         Cmap_Font_Data : aliased Shaping.Byte_Array := [1 .. 580 => 0];
         Cmap_Font : Shaping.Fonts.Font;
      begin
         Cmap_Payload (4) := 1;
         Cmap_Payload (5) := 0;
         Cmap_Payload (6) := 1;
         Cmap_Payload (12) := 12;
         Cmap_Payload (14) := 2;
         Cmap_Payload (15) := 2;
         Cmap_Payload (16) := 26;
         Cmap_Payload (22) := 8;
         Cmap_Payload (532) := 1;
         Cmap_Payload (534) := 1;
         Cmap_Payload (538) := 10;
         Cmap_Payload (540) := 16#F6#;
         Cmap_Payload (542) := 1;
         Cmap_Payload (546) := 4;
         Cmap_Payload (548) := 8;
         Cmap_Payload (550) := 37;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Cmap_Font_Data'Unchecked_Access,
              Table_Tag => 16#636D_6170#,
              Payload => Cmap_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 2 sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Cmap_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 2 face validates");
         Cmap_Font := Shaping.Fonts.Create (Face);
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#0001#, Glyph)
            = Shaping.Fonts.Mapped,
            "font cmap format 2 maps single-byte glyph");
         Assert (Glyph = 8, "font cmap format 2 single-byte glyph value");
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#01F6#, Glyph)
            = Shaping.Fonts.Mapped,
            "font cmap format 2 maps high-byte glyph");
         Assert (Glyph = 37, "font cmap format 2 high-byte glyph value");
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#01F7#, Glyph)
            = Shaping.Fonts.Missing_Glyph,
            "font cmap format 2 reports missing glyph");
         Assert (Glyph = 0, "font cmap format 2 missing glyph clears glyph");
      end;
      declare
         Cmap_Payload : aliased Shaping.Byte_Array := [1 .. 44 => 0];
         Cmap_Font_Data : aliased Shaping.Byte_Array := [1 .. 72 => 0];
         Cmap_Font : Shaping.Fonts.Font;
      begin
         Cmap_Payload (4) := 1;
         Cmap_Payload (5) := 0;
         Cmap_Payload (6) := 3;
         Cmap_Payload (8) := 1;
         Cmap_Payload (12) := 12;
         Cmap_Payload (14) := 4;
         Cmap_Payload (16) := 32;
         Cmap_Payload (20) := 4;
         Cmap_Payload (22) := 4;
         Cmap_Payload (24) := 1;
         Cmap_Payload (28) := 16#41#;
         Cmap_Payload (29) := 16#FF#;
         Cmap_Payload (30) := 16#FF#;
         Cmap_Payload (34) := 16#41#;
         Cmap_Payload (35) := 16#FF#;
         Cmap_Payload (36) := 16#FF#;
         Cmap_Payload (37) := 16#FF#;
         Cmap_Payload (38) := 16#E4#;
         Cmap_Payload (40) := 1;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Cmap_Font_Data'Unchecked_Access,
              Table_Tag => 16#636D_6170#,
              Payload => Cmap_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 4 sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Cmap_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 4 face validates");
         Cmap_Font := Shaping.Fonts.Create (Face);
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#0041#, Glyph)
            = Shaping.Fonts.Mapped,
            "font cmap format 4 maps glyph");
         Assert (Glyph = 37, "font cmap format 4 glyph value");
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#0042#, Glyph)
            = Shaping.Fonts.Missing_Glyph,
            "font cmap format 4 reports missing glyph");
         Assert (Glyph = 0, "font cmap format 4 missing glyph clears glyph");

         declare
            Source_Table : constant Zlib.Byte_Array (0 .. Cmap_Payload'Length - 1) :=
              [for Index in 0 .. Cmap_Payload'Length - 1 =>
                 Zlib.Byte (Cmap_Payload (Cmap_Payload'First + Index))];
            Compression_Status : Zlib.Status_Code;
            Compressed_Table : constant Zlib.Byte_Array :=
              Zlib.Deflate (Source_Table, Zlib.Auto, Compression_Status);
            Padded_Length : constant Natural := ((Compressed_Table'Length + 3) / 4) * 4;
            WOFF_Cmap_Data : aliased Shaping.Byte_Array := [1 .. 64 + Padded_Length => 0];
            WOFF_Cmap_Face : Shaping.Faces.Face;
            WOFF_Cmap_Font : Shaping.Fonts.Font;
            Writer : Shaping.Internal.Byte_Writers.Byte_Writer;
         begin
            Assert (Compression_Status = Zlib.Ok, "font compressed cmap fixture deflates");
            Writer := Shaping.Internal.Byte_Writers.Create (WOFF_Cmap_Data'Unchecked_Access);
            Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#774F_4646#);
            Assert (Shaping.Results.Is_Success (Status), "font compressed cmap woff signature");
            Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0001_0000#);
            Assert (Shaping.Results.Is_Success (Status), "font compressed cmap woff flavor");
            Status :=
              Shaping.Internal.Byte_Writers.Write_U32_BE
                (Writer, Interfaces.Unsigned_32 (WOFF_Cmap_Data'Length));
            Assert (Shaping.Results.Is_Success (Status), "font compressed cmap woff length");
            Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
            Assert (Shaping.Results.Is_Success (Status), "font compressed cmap table count");
            Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
            Assert (Shaping.Results.Is_Success (Status), "font compressed cmap reserved");
            Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 72);
            Assert (Shaping.Results.Is_Success (Status), "font compressed cmap sfnt length");
            Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
            Assert (Shaping.Results.Is_Success (Status), "font compressed cmap major version");
            Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
            Assert (Shaping.Results.Is_Success (Status), "font compressed cmap minor version");
            for Ignored in 1 .. 5 loop
               Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
               Assert (Shaping.Results.Is_Success (Status), "font compressed cmap block metadata");
            end loop;
            Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#636D_6170#);
            Assert (Shaping.Results.Is_Success (Status), "font compressed cmap table tag");
            Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 64);
            Assert (Shaping.Results.Is_Success (Status), "font compressed cmap table offset");
            Status :=
              Shaping.Internal.Byte_Writers.Write_U32_BE
                (Writer, Interfaces.Unsigned_32 (Compressed_Table'Length));
            Assert (Shaping.Results.Is_Success (Status), "font compressed cmap table length");
            Status :=
              Shaping.Internal.Byte_Writers.Write_U32_BE
                (Writer, Interfaces.Unsigned_32 (Cmap_Payload'Length));
            Assert (Shaping.Results.Is_Success (Status), "font compressed cmap original length");
            Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
            Assert (Shaping.Results.Is_Success (Status), "font compressed cmap checksum");
            for Index in Compressed_Table'Range loop
               WOFF_Cmap_Data (65 + Index - Compressed_Table'First) :=
                 Shaping.Byte (Compressed_Table (Index));
            end loop;

            Status := Shaping.Faces.From_Owned_Bytes (WOFF_Cmap_Data'Unchecked_Access, WOFF_Cmap_Face);
            Assert (Shaping.Results.Is_Success (Status), "font compressed cmap woff validates");
            WOFF_Cmap_Font := Shaping.Fonts.Create (WOFF_Cmap_Face);
            Assert
              (Shaping.Fonts.Map_Nominal_Glyph (WOFF_Cmap_Font, 16#0041#, Glyph)
               = Shaping.Fonts.Mapped,
               "font compressed cmap maps glyph");
            Assert (Glyph = 37, "font compressed cmap glyph value");
         end;
      end;
      declare
         Cmap_Payload : aliased Shaping.Byte_Array := [1 .. 46 => 0];
         Cmap_Font_Data : aliased Shaping.Byte_Array := [1 .. 76 => 0];
         Cmap_Font : Shaping.Fonts.Font;
      begin
         Cmap_Payload (4) := 1;
         Cmap_Payload (6) := 3;
         Cmap_Payload (8) := 1;
         Cmap_Payload (12) := 12;
         Cmap_Payload (14) := 4;
         Cmap_Payload (16) := 34;
         Cmap_Payload (20) := 4;
         Cmap_Payload (22) := 4;
         Cmap_Payload (24) := 1;
         Cmap_Payload (28) := 16#41#;
         Cmap_Payload (29) := 16#FF#;
         Cmap_Payload (30) := 16#FF#;
         Cmap_Payload (34) := 16#41#;
         Cmap_Payload (35) := 16#FF#;
         Cmap_Payload (36) := 16#FF#;
         Cmap_Payload (40) := 1;
         Cmap_Payload (42) := 4;
         Cmap_Payload (46) := 37;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Cmap_Font_Data'Unchecked_Access,
              Table_Tag => 16#636D_6170#,
              Payload => Cmap_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 4 array sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Cmap_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 4 array face validates");
         Cmap_Font := Shaping.Fonts.Create (Face);
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#0041#, Glyph)
            = Shaping.Fonts.Mapped,
            "font cmap format 4 array maps glyph");
         Assert (Glyph = 37, "font cmap format 4 array glyph value");
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#0042#, Glyph)
            = Shaping.Fonts.Missing_Glyph,
            "font cmap format 4 array reports missing glyph");
         Assert (Glyph = 0, "font cmap format 4 array missing glyph clears glyph");
      end;
      declare
         Cmap_Payload : aliased Shaping.Byte_Array := [1 .. 64 => 0];
         Cmap_Font_Data : aliased Shaping.Byte_Array := [1 .. 92 => 0];
         Cmap_Font : Shaping.Fonts.Font;
      begin
         Cmap_Payload (4) := 2;
         Cmap_Payload (6) := 3;
         Cmap_Payload (8) := 1;
         Cmap_Payload (12) := 20;
         Cmap_Payload (14) := 3;
         Cmap_Payload (16) := 1;
         Cmap_Payload (20) := 32;
         Cmap_Payload (22) := 6;
         Cmap_Payload (24) := 12;
         Cmap_Payload (28) := 16#42#;
         Cmap_Payload (30) := 1;
         Cmap_Payload (32) := 44;
         Cmap_Payload (34) := 4;
         Cmap_Payload (36) := 32;
         Cmap_Payload (40) := 4;
         Cmap_Payload (42) := 4;
         Cmap_Payload (44) := 1;
         Cmap_Payload (48) := 16#41#;
         Cmap_Payload (49) := 16#FF#;
         Cmap_Payload (50) := 16#FF#;
         Cmap_Payload (54) := 16#41#;
         Cmap_Payload (55) := 16#FF#;
         Cmap_Payload (56) := 16#FF#;
         Cmap_Payload (57) := 16#FF#;
         Cmap_Payload (58) := 16#E4#;
         Cmap_Payload (60) := 1;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Cmap_Font_Data'Unchecked_Access,
              Table_Tag => 16#636D_6170#,
              Payload => Cmap_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font cmap fallback sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Cmap_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font cmap fallback face validates");
         Cmap_Font := Shaping.Fonts.Create (Face);
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#0041#, Glyph)
            = Shaping.Fonts.Mapped,
            "font cmap fallback maps later subtable");
         Assert (Glyph = 37, "font cmap fallback glyph value");
      end;
      declare
         Cmap_Payload : aliased Shaping.Byte_Array := [1 .. 24 => 0];
         Cmap_Font_Data : aliased Shaping.Byte_Array := [1 .. 52 => 0];
         Cmap_Font : Shaping.Fonts.Font;
      begin
         Cmap_Payload (4) := 1;
         Cmap_Payload (6) := 3;
         Cmap_Payload (8) := 1;
         Cmap_Payload (12) := 12;
         Cmap_Payload (14) := 6;
         Cmap_Payload (16) := 12;
         Cmap_Payload (20) := 16#41#;
         Cmap_Payload (22) := 1;
         Cmap_Payload (24) := 37;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Cmap_Font_Data'Unchecked_Access,
              Table_Tag => 16#636D_6170#,
              Payload => Cmap_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 6 sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Cmap_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 6 face validates");
         Cmap_Font := Shaping.Fonts.Create (Face);
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#0041#, Glyph)
            = Shaping.Fonts.Mapped,
            "font cmap format 6 maps glyph");
         Assert (Glyph = 37, "font cmap format 6 glyph value");
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#0042#, Glyph)
            = Shaping.Fonts.Missing_Glyph,
            "font cmap format 6 reports missing glyph");
         Assert (Glyph = 0, "font cmap format 6 missing glyph clears glyph");
      end;
      declare
         Cmap_Payload : aliased Shaping.Byte_Array := [1 .. 34 => 0];
         Cmap_Font_Data : aliased Shaping.Byte_Array := [1 .. 64 => 0];
         Cmap_Font : Shaping.Fonts.Font;
      begin
         Cmap_Payload (4) := 1;
         Cmap_Payload (6) := 3;
         Cmap_Payload (8) := 10;
         Cmap_Payload (12) := 12;
         Cmap_Payload (14) := 10;
         Cmap_Payload (20) := 22;
         Cmap_Payload (26) := 1;
         Cmap_Payload (27) := 16#F6#;
         Cmap_Payload (32) := 1;
         Cmap_Payload (34) := 99;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Cmap_Font_Data'Unchecked_Access,
              Table_Tag => 16#636D_6170#,
              Payload => Cmap_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 10 sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Cmap_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 10 face validates");
         Cmap_Font := Shaping.Fonts.Create (Face);
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#01_F600#, Glyph)
            = Shaping.Fonts.Mapped,
            "font cmap format 10 maps glyph");
         Assert (Glyph = 99, "font cmap format 10 glyph value");
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#01_F601#, Glyph)
            = Shaping.Fonts.Missing_Glyph,
            "font cmap format 10 reports missing glyph");
         Assert (Glyph = 0, "font cmap format 10 missing glyph clears glyph");
      end;
      declare
         Cmap_Payload : aliased Shaping.Byte_Array := [1 .. 8_236 => 0];
         Cmap_Font_Data : aliased Shaping.Byte_Array := [1 .. 8_264 => 0];
         Cmap_Font : Shaping.Fonts.Font;
      begin
         Cmap_Payload (4) := 1;
         Cmap_Payload (6) := 3;
         Cmap_Payload (8) := 10;
         Cmap_Payload (12) := 12;
         Cmap_Payload (14) := 8;
         Cmap_Payload (19) := 16#20#;
         Cmap_Payload (20) := 16#20#;
         Cmap_Payload (8_224) := 1;
         Cmap_Payload (8_226) := 1;
         Cmap_Payload (8_227) := 16#F6#;
         Cmap_Payload (8_230) := 1;
         Cmap_Payload (8_231) := 16#F6#;
         Cmap_Payload (8_236) := 99;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Cmap_Font_Data'Unchecked_Access,
              Table_Tag => 16#636D_6170#,
              Payload => Cmap_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 8 sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Cmap_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 8 face validates");
         Cmap_Font := Shaping.Fonts.Create (Face);
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#01_F600#, Glyph)
            = Shaping.Fonts.Mapped,
            "font cmap format 8 maps glyph");
         Assert (Glyph = 99, "font cmap format 8 glyph value");
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#01_F601#, Glyph)
            = Shaping.Fonts.Missing_Glyph,
            "font cmap format 8 reports missing glyph");
         Assert (Glyph = 0, "font cmap format 8 missing glyph clears glyph");
      end;
      declare
         Cmap_Payload : aliased Shaping.Byte_Array := [1 .. 40 => 0];
         Cmap_Font_Data : aliased Shaping.Byte_Array := [1 .. 68 => 0];
         Cmap_Font : Shaping.Fonts.Font;
      begin
         Cmap_Payload (4) := 1;
         Cmap_Payload (5) := 0;
         Cmap_Payload (6) := 3;
         Cmap_Payload (8) := 10;
         Cmap_Payload (12) := 12;
         Cmap_Payload (14) := 12;
         Cmap_Payload (20) := 28;
         Cmap_Payload (28) := 1;
         Cmap_Payload (30) := 1;
         Cmap_Payload (31) := 16#F6#;
         Cmap_Payload (34) := 1;
         Cmap_Payload (35) := 16#F6#;
         Cmap_Payload (40) := 99;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Cmap_Font_Data'Unchecked_Access,
              Table_Tag => 16#636D_6170#,
              Payload => Cmap_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 12 sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Cmap_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 12 face validates");
         Cmap_Font := Shaping.Fonts.Create (Face);
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#01_F600#, Glyph)
            = Shaping.Fonts.Mapped,
            "font cmap format 12 maps glyph");
         Assert (Glyph = 99, "font cmap format 12 glyph value");
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#01_F601#, Glyph)
            = Shaping.Fonts.Missing_Glyph,
            "font cmap format 12 reports missing glyph");
         Assert (Glyph = 0, "font cmap format 12 missing glyph clears glyph");
      end;
      declare
         Cmap_Payload : aliased Shaping.Byte_Array := [1 .. 40 => 0];
         Cmap_Font_Data : aliased Shaping.Byte_Array := [1 .. 68 => 0];
         Cmap_Font : Shaping.Fonts.Font;
      begin
         Cmap_Payload (4) := 1;
         Cmap_Payload (6) := 3;
         Cmap_Payload (8) := 10;
         Cmap_Payload (12) := 12;
         Cmap_Payload (14) := 13;
         Cmap_Payload (20) := 28;
         Cmap_Payload (28) := 1;
         Cmap_Payload (30) := 1;
         Cmap_Payload (31) := 16#F6#;
         Cmap_Payload (34) := 1;
         Cmap_Payload (35) := 16#F6#;
         Cmap_Payload (36) := 1;
         Cmap_Payload (40) := 99;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Cmap_Font_Data'Unchecked_Access,
              Table_Tag => 16#636D_6170#,
              Payload => Cmap_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 13 sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Cmap_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 13 face validates");
         Cmap_Font := Shaping.Fonts.Create (Face);
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#01_F600#, Glyph)
            = Shaping.Fonts.Mapped,
            "font cmap format 13 maps first glyph");
         Assert (Glyph = 99, "font cmap format 13 first glyph value");
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#01_F601#, Glyph)
            = Shaping.Fonts.Mapped,
            "font cmap format 13 maps second glyph");
         Assert (Glyph = 99, "font cmap format 13 second glyph value");
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Cmap_Font, 16#01_F602#, Glyph)
            = Shaping.Fonts.Missing_Glyph,
            "font cmap format 13 reports missing glyph");
         Assert (Glyph = 0, "font cmap format 13 missing glyph clears glyph");
      end;
      declare
         Cmap_Payload : aliased Shaping.Byte_Array := [1 .. 42 => 0];
         Cmap_Font_Data : aliased Shaping.Byte_Array := [1 .. 72 => 0];
         Cmap_Font : Shaping.Fonts.Font;
      begin
         Cmap_Payload (4) := 1;
         Cmap_Payload (8) := 5;
         Cmap_Payload (12) := 12;
         Cmap_Payload (14) := 14;
         Cmap_Payload (18) := 30;
         Cmap_Payload (22) := 1;
         Cmap_Payload (24) := 16#FE#;
         Cmap_Payload (25) := 16#0F#;
         Cmap_Payload (33) := 21;
         Cmap_Payload (37) := 1;
         Cmap_Payload (39) := 16#27#;
         Cmap_Payload (40) := 16#64#;
         Cmap_Payload (42) := 55;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Cmap_Font_Data'Unchecked_Access,
              Table_Tag => 16#636D_6170#,
              Payload => Cmap_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 14 sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Cmap_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 14 face validates");
         Cmap_Font := Shaping.Fonts.Create (Face);
         Assert
           (Shaping.Fonts.Map_Variation_Glyph (Cmap_Font, 16#2764#, 16#FE0F#, Glyph)
            = Shaping.Fonts.Mapped,
            "font cmap format 14 maps glyph");
         Assert (Glyph = 55, "font cmap format 14 glyph value");
         Assert
           (Shaping.Fonts.Map_Variation_Glyph (Cmap_Font, 16#2765#, 16#FE0F#, Glyph)
            = Shaping.Fonts.Missing_Glyph,
            "font cmap format 14 reports missing glyph");
         Assert (Glyph = 0, "font cmap format 14 missing glyph clears glyph");
         Assert
           (Shaping.Fonts.Map_Variation_Glyph (Cmap_Font, 16#2764#, 16#FE0E#, Glyph)
            = Shaping.Fonts.Missing_Glyph,
            "font cmap format 14 reports missing selector");
         Assert (Glyph = 0, "font cmap format 14 missing selector clears glyph");
      end;
      declare
         Cmap_Payload : aliased Shaping.Byte_Array := [1 .. 81 => 0];
         Cmap_Font_Data : aliased Shaping.Byte_Array := [1 .. 112 => 0];
         Cmap_Font : Shaping.Fonts.Font;
      begin
         Cmap_Payload (4) := 2;
         Cmap_Payload (6) := 3;
         Cmap_Payload (8) := 1;
         Cmap_Payload (12) := 20;
         Cmap_Payload (16) := 5;
         Cmap_Payload (20) := 52;
         Cmap_Payload (22) := 4;
         Cmap_Payload (24) := 32;
         Cmap_Payload (28) := 4;
         Cmap_Payload (30) := 4;
         Cmap_Payload (32) := 1;
         Cmap_Payload (35) := 16#27#;
         Cmap_Payload (36) := 16#64#;
         Cmap_Payload (37) := 16#FF#;
         Cmap_Payload (38) := 16#FF#;
         Cmap_Payload (41) := 16#27#;
         Cmap_Payload (42) := 16#64#;
         Cmap_Payload (43) := 16#FF#;
         Cmap_Payload (44) := 16#FF#;
         Cmap_Payload (45) := 16#D8#;
         Cmap_Payload (46) := 16#C8#;
         Cmap_Payload (48) := 1;
         Cmap_Payload (54) := 14;
         Cmap_Payload (58) := 29;
         Cmap_Payload (62) := 1;
         Cmap_Payload (64) := 16#FE#;
         Cmap_Payload (65) := 16#0E#;
         Cmap_Payload (69) := 21;
         Cmap_Payload (77) := 1;
         Cmap_Payload (79) := 16#27#;
         Cmap_Payload (80) := 16#64#;
         Status :=
           Shaping.Internal.Synthetic_SFNT.Build_Single_Table
             (Output => Cmap_Font_Data'Unchecked_Access,
              Table_Tag => 16#636D_6170#,
              Payload => Cmap_Payload,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 14 default sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Cmap_Font_Data'Unchecked_Access, Face);
         Assert (Shaping.Results.Is_Success (Status), "font cmap format 14 default face validates");
         Cmap_Font := Shaping.Fonts.Create (Face);
         Assert
           (Shaping.Fonts.Map_Variation_Glyph (Cmap_Font, 16#2764#, 16#FE0E#, Glyph)
            = Shaping.Fonts.Mapped,
            "font cmap format 14 default maps nominal glyph");
         Assert (Glyph = 44, "font cmap format 14 default glyph value");
      end;
      declare
         type Fixed_Service is limited new Shaping.Fonts.Font_Service with null record;

         overriding
         function Nominal_Glyph
           (Service : Fixed_Service;
            Value   : Shaping.Code_Point;
            Glyph   : out Shaping.Glyph_ID) return Shaping.Fonts.Mapping_Status;

         overriding
         function Nominal_Glyph
           (Service : Fixed_Service;
            Value   : Shaping.Code_Point;
            Glyph   : out Shaping.Glyph_ID) return Shaping.Fonts.Mapping_Status
         is
            pragma Unreferenced (Service);
         begin
            if Value = 16#0041# then
               Glyph := 37;
               return Shaping.Fonts.Mapped;
            end if;
            Glyph := 0;
            return Shaping.Fonts.Missing_Glyph;
         end Nominal_Glyph;

         Service : aliased Fixed_Service;
         Service_Font : Shaping.Fonts.Font;
      begin
         Service_Font := Shaping.Fonts.With_Service (Font, Service'Unchecked_Access);
         Assert (Shaping.Fonts.Has_Custom_Service (Service_Font), "font stores custom service");
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Service_Font, 16#0041#, Glyph)
            = Shaping.Fonts.Mapped,
            "font delegates nominal mapping");
         Assert (Glyph = 37, "font delegated glyph value");
         Assert
           (Shaping.Fonts.Map_Nominal_Glyph (Service_Font, 16#0042#, Glyph)
            = Shaping.Fonts.Missing_Glyph,
            "font delegates missing glyph status");
         Assert (Glyph = 0, "font delegated missing glyph clears glyph");
      end;
   end;

   declare
      type Generic_Service is limited new Shaping.Fonts.Font_Service with null record;

      overriding
      function Nominal_Glyph
        (Service : Generic_Service;
         Value   : Shaping.Code_Point;
         Glyph   : out Shaping.Glyph_ID) return Shaping.Fonts.Mapping_Status;

      overriding
      function Nominal_Glyph
        (Service : Generic_Service;
         Value   : Shaping.Code_Point;
         Glyph   : out Shaping.Glyph_ID) return Shaping.Fonts.Mapping_Status
      is
         pragma Unreferenced (Service);
      begin
         if Value = 16#0041# then
            Glyph := 37;
            return Shaping.Fonts.Mapped;
         elsif Value = 16#0042# then
            Glyph := 38;
            return Shaping.Fonts.Mapped;
         end if;

         Glyph := 0;
         return Shaping.Fonts.Missing_Glyph;
      end Nominal_Glyph;

      Service : aliased Generic_Service;
      Service_Font : Shaping.Fonts.Font;
      Feature_Tag : Shaping.Tags.Feature_Tag;
      Feature_Value : Shaping.Features.Feature_Value;
      Feature_First : Shaping.Cluster_ID;
      Feature_Last : Shaping.Cluster_ID;
      Feature_Set : Shaping.Features.Feature_Set;
      Updated_Features : Shaping.Features.Feature_Set;
      Ranged_Features : Shaping.Features.Feature_Set;
      Next_Features : Shaping.Features.Feature_Set;
      Normalized_Features : Shaping.Features.Feature_Set;
      Ordered_Features : Shaping.Features.Feature_Set;
      Reordered_Features : Shaping.Features.Feature_Set;
      Mandatory_Features : Shaping.Features.Feature_Set;
      Protected_Features : Shaping.Features.Feature_Set;
      Text_Data : aliased constant Shaping.Byte_Array := [1 => 16#41#, 2 => 16#42#];
      Invalid_Text_Data : aliased constant Shaping.Byte_Array := [1 => 16#C0#, 2 => 16#AF#];
      Missing_Text_Data : aliased constant Shaping.Byte_Array := [1 => 16#43#];
      Mark_Text_Data : aliased constant Shaping.Byte_Array := [1 => 16#CC#, 2 => 16#81#];
      Soft_Hyphen_Text_Data : aliased constant Shaping.Byte_Array :=
        [1 => 16#41#, 2 => 16#C2#, 3 => 16#AD#, 4 => 16#42#];
      ZWJ_Text_Data : aliased constant Shaping.Byte_Array :=
        [1 => 16#41#, 2 => 16#E2#, 3 => 16#80#, 4 => 16#8D#, 5 => 16#42#];
      Variation_Text_Data : aliased constant Shaping.Byte_Array :=
        [1 => 16#E2#, 2 => 16#9D#, 3 => 16#A4#, 4 => 16#EF#, 5 => 16#B8#, 6 => 16#8F#];
      Metric_Text_Data : aliased constant Shaping.Byte_Array := [1 => 16#41#];
      Shape_UTF16_Data : aliased constant Shaping.UTF_16_Code_Unit_Array :=
        [1 => 16#0041#, 2 => 16#0042#];
      Shape_UTF32_Data : aliased constant Shaping.UTF_32_Code_Unit_Array :=
        [1 => 16#0041#, 2 => 16#0042#];
      Shape_Scalars : aliased constant Shaping.Code_Point_Array :=
        [1 => 16#0041#, 2 => 16#0042#];
      Shape_Clusters : aliased constant Shaping.Cluster_ID_Array := [1 => 42, 2 => 7];
      Text_View : constant Shaping.Text.Text_View :=
        Shaping.Text.From_UTF_8 (Text_Data'Unchecked_Access);
      Ranged_Text_View : Shaping.Text.Text_View;
      Context_Text_View : Shaping.Text.Text_View;
      Next_Context_Text_View : Shaping.Text.Text_View;
      Bad_Context_Text_View : Shaping.Text.Text_View;
      Invalid_Text_View : constant Shaping.Text.Text_View :=
        Shaping.Text.From_UTF_8 (Invalid_Text_Data'Unchecked_Access);
      Missing_Text_View : constant Shaping.Text.Text_View :=
        Shaping.Text.From_UTF_8 (Missing_Text_Data'Unchecked_Access);
      Mark_Text_View : constant Shaping.Text.Text_View :=
        Shaping.Text.From_UTF_8 (Mark_Text_Data'Unchecked_Access);
      Soft_Hyphen_Text_View : constant Shaping.Text.Text_View :=
        Shaping.Text.From_UTF_8 (Soft_Hyphen_Text_Data'Unchecked_Access);
      ZWJ_Text_View : constant Shaping.Text.Text_View :=
        Shaping.Text.From_UTF_8 (ZWJ_Text_Data'Unchecked_Access);
      Variation_Text_View : constant Shaping.Text.Text_View :=
        Shaping.Text.From_UTF_8 (Variation_Text_Data'Unchecked_Access);
      Metric_Text_View : constant Shaping.Text.Text_View :=
        Shaping.Text.From_UTF_8 (Metric_Text_Data'Unchecked_Access);
      Shape_UTF16_View : constant Shaping.Text.Text_View :=
        Shaping.Text.From_UTF_16 (Shape_UTF16_Data'Unchecked_Access);
      Shape_UTF32_View : constant Shaping.Text.Text_View :=
        Shaping.Text.From_UTF_32 (Shape_UTF32_Data'Unchecked_Access);
      Scalar_Text_View : constant Shaping.Text.Text_View :=
        Shaping.Text.From_Code_Points
          (Shape_Scalars'Unchecked_Access, Shape_Clusters'Unchecked_Access);
      Properties : constant Shaping.Shape_Results.Segment_Properties :=
        (Text_Direction => Shaping.Left_To_Right,
         Script => Shaping.Scripts.Latin_Script,
         Language => Shaping.Languages.Default_Language,
         Bidi_Level => 0);
      RTL_Properties : constant Shaping.Shape_Results.Segment_Properties :=
        (Text_Direction => Shaping.Right_To_Left,
         Script => Shaping.Scripts.Hebrew_Script,
         Language => Shaping.Languages.Default_Language,
         Bidi_Level => 1);
      Vertical_Properties : constant Shaping.Shape_Results.Segment_Properties :=
        (Text_Direction => Shaping.Top_To_Bottom,
         Script => Shaping.Scripts.Latin_Script,
         Language => Shaping.Languages.Default_Language,
         Bidi_Level => 0);
      Options : Shaping.Shaping.Shape_Options;
      Trace_Options : Shaping.Shaping.Shape_Options;
      Replacement_Options : Shaping.Shaping.Shape_Options;
      Glyph_Limit_Options : Shaping.Shaping.Shape_Options;
      Default_Ignorable_Options : Shaping.Shaping.Shape_Options;
      Dotted_Circle_Options : Shaping.Shaping.Shape_Options;
      Mandatory_Options : Shaping.Shaping.Shape_Options;
      Cancellation : aliased Shaping.Shaping.Cancellation_Source;
      Shape_Result : Shaping.Shape_Results.Shape_Result;
      Second_Shape_Result : Shaping.Shape_Results.Shape_Result;
      Ordered_Shape_Result : Shaping.Shape_Results.Shape_Result;
      Reordered_Shape_Result : Shaping.Shape_Results.Shape_Result;
      Protected_Shape_Result : Shaping.Shape_Results.Shape_Result;
      Override_Shape_Result : Shaping.Shape_Results.Shape_Result;
      Expected_Fingerprint : Shaping.Faces.Fingerprints.SHA256_Fingerprint;
      Result_Fingerprint : Shaping.Shape_Results.Fingerprint_Bytes;
      Plan_Fingerprint : Shaping.Shape_Results.Fingerprint_Bytes;
      Text_Fingerprint : Shaping.Shape_Results.Fingerprint_Bytes;
      Usage : Shaping.Shape_Results.Resource_Usage;
      Missing_Record : Shaping.Shape_Results.Missing_Glyph_Record;
      JSON_Output : String (1 .. 4_096);
      Second_JSON_Output : String (1 .. 4_096);
      Fingerprint_JSON_Output : String (1 .. 4_096);
      Redacted_JSON_Output : String (1 .. 4_096);
      Failed_JSON_Output : String (1 .. 4_096);
      Small_JSON_Output : String (1 .. 16);
      JSON_Written : Natural;
      Second_JSON_Written : Natural;
      Fingerprint_JSON_Written : Natural;
      Redacted_JSON_Written : Natural;
      Failed_JSON_Written : Natural;
      Output : Shaping.Shape_Results.Glyph_Array (1 .. 2);
      One_Output : Shaping.Shape_Results.Glyph_Array (1 .. 1);
      Small_Output : Shaping.Shape_Results.Glyph_Array (1 .. 1);
      Workspace : Shaping.Buffers.Shape_Workspace;
      Output_Count : Natural;
      Cmap14_Payload : aliased Shaping.Byte_Array := [1 .. 42 => 0];
      Cmap14_Font_Data : aliased Shaping.Byte_Array := [1 .. 72 => 0];
      Cmap14_Face : Shaping.Faces.Face;
      Cmap14_Font : Shaping.Fonts.Font;
   begin
      Status := Shaping.Features.Parse ("+liga", Feature_Tag, Feature_Value);
      Assert (Shaping.Results.Is_Success (Status), "feature plus parse");
      Assert (Feature_Tag = Shaping.Tags.Feature_Liga, "feature plus tag");
      Assert (Feature_Value = 1, "feature plus value");
      Status := Shaping.Features.Parse ("liga=0", Feature_Tag, Feature_Value);
      Assert (Shaping.Results.Is_Success (Status), "feature assignment parse");
      Assert (Feature_Value = 0, "feature assignment value");
      Status := Shaping.Features.Parse ("liga=42", Feature_Tag, Feature_Value);
      Assert (Shaping.Results.Is_Success (Status), "feature multi-digit assignment parse");
      Assert (Feature_Value = 42, "feature multi-digit assignment value");
      Status := Shaping.Features.Parse ("liga=-7", Feature_Tag, Feature_Value);
      Assert (Shaping.Results.Is_Success (Status), "feature signed assignment parse");
      Assert (Feature_Value = -7, "feature signed assignment value");
      Status := Shaping.Features.Parse ("liga=true", Feature_Tag, Feature_Value);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "feature parser rejects malformed value");
      Status := Shaping.Features.Parse ("liga=2147483648", Feature_Tag, Feature_Value);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "feature parser rejects overflowing value");
      Status :=
        Shaping.Features.Parse_Range
          ("liga[2:5]=0", Feature_Tag, Feature_Value, Feature_First, Feature_Last);
      Assert (Shaping.Results.Is_Success (Status), "feature range assignment parses");
      Assert (Feature_Tag = Shaping.Tags.Feature_Liga, "feature range assignment tag");
      Assert (Feature_Value = 0, "feature range assignment value");
      Assert (Feature_First = 2, "feature range assignment first");
      Assert (Feature_Last = 5, "feature range assignment last");
      Status :=
        Shaping.Features.Parse_Range
          ("liga[2:5]=123", Feature_Tag, Feature_Value, Feature_First, Feature_Last);
      Assert (Shaping.Results.Is_Success (Status), "feature range multi-digit assignment parses");
      Assert (Feature_Value = 123, "feature range multi-digit value");
      Status :=
        Shaping.Features.Parse_Range
          ("liga[2:5]=-3", Feature_Tag, Feature_Value, Feature_First, Feature_Last);
      Assert (Shaping.Results.Is_Success (Status), "feature range signed assignment parses");
      Assert (Feature_Value = -3, "feature range signed value");
      Status :=
        Shaping.Features.Parse_Range
          ("+rlig[7:9]", Feature_Tag, Feature_Value, Feature_First, Feature_Last);
      Assert (Shaping.Results.Is_Success (Status), "feature range enable parses");
      Assert (Feature_Tag = Shaping.Tags.Feature_Rlig, "feature range enable tag");
      Assert (Feature_Value = 1, "feature range enable value");
      Status :=
        Shaping.Features.Parse_Range
          ("-rlig[7:9]", Feature_Tag, Feature_Value, Feature_First, Feature_Last);
      Assert (Shaping.Results.Is_Success (Status), "feature range disable parses");
      Assert (Feature_Value = 0, "feature range disable value");
      Status :=
        Shaping.Features.Parse_Range
          ("liga[5:2]=1", Feature_Tag, Feature_Value, Feature_First, Feature_Last);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "feature range parser rejects reversed bounds");
      Status :=
        Shaping.Features.Parse_Range
          ("liga[2:x]=1", Feature_Tag, Feature_Value, Feature_First, Feature_Last);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "feature range parser rejects malformed bound");
      Status :=
        Shaping.Features.Parse_Range
          ("liga[2:5]=true", Feature_Tag, Feature_Value, Feature_First, Feature_Last);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "feature range parser rejects malformed value");
      Status :=
        Shaping.Features.Parse_Range
          ("liga[2:5]=2147483648", Feature_Tag, Feature_Value, Feature_First, Feature_Last);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "feature range parser rejects overflowing value");
      Feature_Set := Shaping.Features.Empty;
      Status :=
        Shaping.Features.Include
          (Set => Feature_Set,
           Tag => Shaping.Tags.Feature_Liga,
           Value => 1,
           Result => Updated_Features);
      Assert (Shaping.Results.Is_Success (Status), "feature include succeeds");
      Assert (Shaping.Features.Count (Updated_Features) = 1, "feature count");
      Assert (Shaping.Features.Tag_At (Updated_Features, 1) = Shaping.Tags.Feature_Liga,
              "feature tag retained");
      Assert (Shaping.Features.Value_At (Updated_Features, 1) = 1,
              "feature value retained");
      Assert
        (Shaping.Features.First_Cluster_At (Updated_Features, 1)
         = Shaping.Features.Whole_Run_First,
         "whole-run feature first cluster");
      Assert
        (Shaping.Features.Last_Cluster_At (Updated_Features, 1)
         = Shaping.Features.Whole_Run_Last,
         "whole-run feature last cluster");
      Status :=
        Shaping.Features.Include_Range
          (Set => Updated_Features,
           Tag => Shaping.Tags.Feature_Rlig,
           Value => 1,
           First_Cluster => 2,
           Last_Cluster => 5,
           Result => Ranged_Features);
      Assert (Shaping.Results.Is_Success (Status), "feature range include succeeds");
      Assert (Shaping.Features.Count (Ranged_Features) = 2, "feature range count");
      Assert (Shaping.Features.First_Cluster_At (Ranged_Features, 2) = 2,
              "feature range first cluster");
      Assert (Shaping.Features.Last_Cluster_At (Ranged_Features, 2) = 5,
              "feature range last cluster");
      Status :=
        Shaping.Features.Include_Range
          (Set => Ranged_Features,
           Tag => Shaping.Tags.Feature_Rlig,
           Value => 0,
           First_Cluster => 2,
           Last_Cluster => 5,
           Result => Next_Features);
      Assert (Shaping.Results.Is_Success (Status), "feature range replaces exact range");
      Ranged_Features := Next_Features;
      Assert (Shaping.Features.Count (Ranged_Features) = 2, "feature replacement count");
      Assert (Shaping.Features.Value_At (Ranged_Features, 2) = 0,
              "feature range replacement value");
      Status :=
        Shaping.Features.Include_Range
          (Set => Ranged_Features,
           Tag => Shaping.Tags.Feature_Rlig,
           Value => 1,
           First_Cluster => 4,
           Last_Cluster => 8,
           Result => Next_Features);
      Assert (Shaping.Results.Is_Success (Status), "feature overlapping range retained");
      Ranged_Features := Next_Features;
      Assert (Shaping.Features.Count (Ranged_Features) = 3, "feature overlapping range count");
      Assert (not Shaping.Features.Is_Normalized (Ranged_Features),
              "overlapping feature set is not normalized");
      Status :=
        Shaping.Features.Normalize
          (Set => Ranged_Features,
           Result => Normalized_Features);
      Assert (Shaping.Results.Is_Success (Status), "feature set normalizes");
      Assert (Shaping.Features.Is_Normalized (Normalized_Features),
              "normalized feature set reports normalized");
      Assert (Shaping.Features.Count (Normalized_Features) = 3,
              "normalized feature count");
      Assert
        (Shaping.Features.Tag_At (Normalized_Features, 1) = Shaping.Tags.Feature_Liga,
         "normalized feature tag order");
      Assert
        (Shaping.Features.First_Cluster_At (Normalized_Features, 2) = 2,
         "normalized overlapping feature first range start");
      Assert
        (Shaping.Features.Last_Cluster_At (Normalized_Features, 2) = 3,
         "normalized overlapping feature first range end");
      Assert
        (Shaping.Features.First_Cluster_At (Normalized_Features, 3) = 4,
         "normalized overlapping feature second range start");
      Assert
        (Shaping.Features.Last_Cluster_At (Normalized_Features, 3) = 8,
         "normalized overlapping feature second range end");
      Shaping.Features.Normalize_Checked
        (Set => Ranged_Features,
         Result => Normalized_Features,
         Status => Status);
      Assert (Shaping.Results.Is_Success (Status), "checked feature set normalizes");
      Assert (Shaping.Features.Is_Normalized (Normalized_Features),
              "checked normalized feature set reports normalized");
      Assert (Shaping.Features.Count (Normalized_Features) = 3,
              "checked normalized feature count");
      Status :=
        Shaping.Features.Include_Range
          (Set => Ranged_Features,
           Tag => Shaping.Tags.Feature_Rlig,
           Value => 1,
           First_Cluster => 9,
           Last_Cluster => 3,
           Result => Next_Features);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "feature range rejects reversed clusters");
      Assert (Shaping.Features.Count (Next_Features) = 0,
              "feature range failure clears result");
      Mandatory_Features := Shaping.Features.Empty;
      Status :=
        Shaping.Features.Include
          (Set => Mandatory_Features,
           Tag => Shaping.Tags.Feature_Rlig,
           Value => 0,
           Result => Next_Features);
      Assert (Shaping.Results.Is_Success (Status), "mandatory feature override include");
      Mandatory_Features := Next_Features;
      Status :=
        Shaping.Features.Protect_Mandatory
          (Set => Mandatory_Features,
           Result => Protected_Features);
      Assert (Shaping.Results.Is_Success (Status), "mandatory features protect");
      Assert (Shaping.Features.Count (Protected_Features) = 1,
              "mandatory feature protection count");
      Assert (Shaping.Features.Tag_At (Protected_Features, 1) = Shaping.Tags.Feature_Rlig,
              "mandatory feature protection tag");
      Assert (Shaping.Features.Value_At (Protected_Features, 1) = 1,
              "mandatory feature protection value");
      Shaping.Features.Protect_Mandatory_Checked
        (Set => Mandatory_Features,
         Result => Protected_Features,
         Status => Status);
      Assert (Shaping.Results.Is_Success (Status), "checked mandatory features protect");
      Assert (Shaping.Features.Count (Protected_Features) = 1,
              "checked mandatory feature protection count");
      Assert (Shaping.Features.Tag_At (Protected_Features, 1) = Shaping.Tags.Feature_Rlig,
              "checked mandatory feature protection tag");
      Assert (Shaping.Features.Value_At (Protected_Features, 1) = 1,
              "checked mandatory feature protection value");

      Cmap14_Payload (4) := 1;
      Cmap14_Payload (8) := 5;
      Cmap14_Payload (12) := 12;
      Cmap14_Payload (14) := 14;
      Cmap14_Payload (18) := 30;
      Cmap14_Payload (22) := 1;
      Cmap14_Payload (24) := 16#FE#;
      Cmap14_Payload (25) := 16#0F#;
      Cmap14_Payload (33) := 21;
      Cmap14_Payload (37) := 1;
      Cmap14_Payload (39) := 16#27#;
      Cmap14_Payload (40) := 16#64#;
      Cmap14_Payload (42) := 55;
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Single_Table
          (Output => Cmap14_Font_Data'Unchecked_Access,
           Table_Tag => 16#636D_6170#,
           Payload => Cmap14_Payload,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "generic shaping cmap14 sfnt builds");
      Status := Shaping.Faces.From_Owned_Bytes (Cmap14_Font_Data'Unchecked_Access, Cmap14_Face);
      Assert (Shaping.Results.Is_Success (Status), "generic shaping cmap14 face validates");
      Cmap14_Font := Shaping.Fonts.Create (Cmap14_Face);

      Service_Font := Shaping.Fonts.With_Service (Font, Service'Unchecked_Access);
      Options := Shaping.Shaping.Defaults;
      Assert (Shaping.Shaping.Operation_Limit (Options) = 4_096,
              "default shaping options use server resource profile");
      Assert
        (Shaping.Shaping.Resource_Profile_Operation_Limit
           (Shaping.Shaping.Server_Defaults) = 4_096,
         "server resource profile operation limit");
      Assert
        (Shaping.Shaping.Resource_Profile_Glyph_Output_Limit
           (Shaping.Shaping.Server_Defaults) = Shaping.Shape_Results.Max_Result_Glyphs,
         "server resource profile glyph limit");
      Assert
        (Shaping.Shaping.Glyph_Output_Limit (Options) = Shaping.Shape_Results.Max_Result_Glyphs,
         "default shaping options use server glyph limit");
      Options :=
        Shaping.Shaping.With_Resource_Limit_Profile
          (Options, Shaping.Shaping.Desktop_Defaults);
      Assert (Shaping.Shaping.Operation_Limit (Options) = 8_192,
              "desktop shaping profile operation limit");
      Assert
        (Shaping.Shaping.Resource_Profile_Operation_Limit
           (Shaping.Shaping.Desktop_Defaults) = 8_192,
         "desktop resource profile operation limit");
      Assert
        (Shaping.Shaping.Glyph_Output_Limit (Options) = Shaping.Shape_Results.Max_Result_Glyphs,
         "desktop shaping profile glyph limit");
      Options :=
        Shaping.Shaping.With_Resource_Limit_Profile
          (Options, Shaping.Shaping.Bounded_Defaults);
      Assert (Shaping.Shaping.Operation_Limit (Options) = 1_024,
              "bounded shaping profile operation limit");
      Assert
        (Shaping.Shaping.Resource_Profile_Operation_Limit
           (Shaping.Shaping.Bounded_Defaults) = 1_024,
         "bounded resource profile operation limit");
      Assert
        (Shaping.Shaping.Resource_Profile_Glyph_Output_Limit
           (Shaping.Shaping.Bounded_Defaults) = 128,
         "bounded resource profile glyph limit");
      Assert (Shaping.Shaping.Glyph_Output_Limit (Options) = 128,
              "bounded shaping profile glyph limit");
      Options :=
        Shaping.Shaping.With_Resource_Limit_Profile
          (Options, Shaping.Shaping.Server_Defaults);
      Assert (Shaping.Shaping.Operation_Limit (Options) = 4_096,
              "server shaping profile operation limit");
      Assert
        (Shaping.Shaping.Glyph_Output_Limit (Options) = Shaping.Shape_Results.Max_Result_Glyphs,
         "server shaping profile glyph limit");
      Glyph_Limit_Options := Shaping.Shaping.With_Glyph_Output_Limit (Options, 1);
      Assert (Shaping.Shaping.Glyph_Output_Limit (Glyph_Limit_Options) = 1,
              "explicit glyph-output limit is retained");
      Status :=
        Shaping.Shaping.Shape_Bounded
          (Font => Service_Font,
           Input_Text => Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Glyph_Limit_Options,
           Workspace => Workspace,
           Output => Output,
           Count => Output_Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Resource_Limit_Exceeded,
              "bounded generic shaping honors glyph-output limit");
      Assert (Output_Count = 0, "glyph-output limit clears bounded count");
      Assert (Shaping.Buffers.Mutation_Count (Workspace) = 0,
              "glyph-output limit fails before mutation");
      Status :=
        Shaping.Shaping.Shape_Bounded
          (Font => Cmap14_Font,
           Input_Text => Variation_Text_View,
           Properties => Properties,
           Active_Features => Shaping.Features.Empty,
           Options => Options,
           Workspace => Workspace,
           Output => Output,
           Count => Output_Count);
      Assert (Shaping.Results.Is_Success (Status), "variation selector shaping succeeds");
      Assert (Output_Count = 1, "variation selector shaping consumes selector");
      Assert (Output (1).ID = 55, "variation selector shaping glyph");
      Assert (Output (1).Cluster = 0, "variation selector shaping cluster");
      Assert (not Output (1).Flags.Missing, "variation selector shaping not missing");
      declare
         Cmap_Payload : aliased Shaping.Byte_Array := [1 .. 44 => 0];
         Head_Payload : aliased Shaping.Byte_Array := [1 .. 54 => 0];
         Hhea_Payload : aliased Shaping.Byte_Array := [1 .. 36 => 0];
         Hmtx_Payload : aliased Shaping.Byte_Array := [1 .. 8 => 0];
         Metric_Font_Data : aliased Shaping.Byte_Array := [1 .. 220 => 0];
         Metric_Tables : constant Shaping.Internal.SFNT_Serialization.Table_Source_Array :=
           [1 => (Tag => 16#636D_6170#, Payload => Cmap_Payload'Unchecked_Access),
            2 => (Tag => 16#6865_6164#, Payload => Head_Payload'Unchecked_Access),
            3 => (Tag => 16#6868_6561#, Payload => Hhea_Payload'Unchecked_Access),
            4 => (Tag => 16#686D_7478#, Payload => Hmtx_Payload'Unchecked_Access)];
         Metric_Face : Shaping.Faces.Face;
         Metric_Font : Shaping.Fonts.Font;
         Scaled_Metric_Font : Shaping.Fonts.Font;
         Metrics : Shaping.OpenType.Metrics.Metric_Record;
      begin
         Cmap_Payload (4) := 1;
         Cmap_Payload (5) := 0;
         Cmap_Payload (6) := 3;
         Cmap_Payload (8) := 1;
         Cmap_Payload (12) := 12;
         Cmap_Payload (14) := 4;
         Cmap_Payload (16) := 32;
         Cmap_Payload (20) := 4;
         Cmap_Payload (22) := 4;
         Cmap_Payload (24) := 1;
         Cmap_Payload (28) := 16#41#;
         Cmap_Payload (29) := 16#FF#;
         Cmap_Payload (30) := 16#FF#;
         Cmap_Payload (34) := 16#41#;
         Cmap_Payload (35) := 16#FF#;
         Cmap_Payload (36) := 16#FF#;
         Cmap_Payload (37) := 16#FF#;
         Cmap_Payload (38) := 16#C0#;
         Cmap_Payload (40) := 1;
         Head_Payload (2) := 1;
         Head_Payload (13) := 16#5F#;
         Head_Payload (14) := 16#0F#;
         Head_Payload (15) := 16#3C#;
         Head_Payload (16) := 16#F5#;
         Head_Payload (19) := 3;
         Head_Payload (20) := 232;
         Hhea_Payload (36) := 2;
         Hmtx_Payload (1) := 1;
         Hmtx_Payload (2) := 44;
         Hmtx_Payload (5) := 1;
         Hmtx_Payload (6) := 244;
         Status :=
           Shaping.Internal.SFNT_Serialization.Serialize_Face
             (Output => Metric_Font_Data'Unchecked_Access,
              Tables => Metric_Tables,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "generic shaping hmtx sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Metric_Font_Data'Unchecked_Access, Metric_Face);
         Assert (Shaping.Results.Is_Success (Status), "generic shaping hmtx face validates");
         Metric_Font := Shaping.Fonts.Create (Metric_Face);
         Status :=
           Shaping.Shaping.Shape_Bounded
             (Font => Metric_Font,
              Input_Text => Metric_Text_View,
              Properties => Properties,
              Active_Features => Shaping.Features.Empty,
              Options => Options,
              Workspace => Workspace,
              Output => One_Output,
              Count => Output_Count);
         Assert (Shaping.Results.Is_Success (Status), "generic shaping hmtx succeeds");
         Assert (Output_Count = 1, "generic shaping hmtx count");
         Assert (One_Output (1).ID = 1, "generic shaping hmtx glyph");
         Assert (One_Output (1).X_Advance = 500, "generic shaping hmtx x advance");
         Assert (One_Output (1).Y_Advance = 0, "generic shaping hmtx y advance");
         Status := Shaping.Fonts.Glyph_Metrics (Metric_Font, 1, Metrics);
         Assert (Shaping.Results.Is_Success (Status), "font metrics with head but no glyf succeeds");
         Assert (Metrics.X_Advance = 500, "font metrics with head but no glyf x advance");
         Assert (Metrics.Width = 0, "font metrics with head but no glyf leaves extents zero");
         Scaled_Metric_Font := Shaping.Fonts.With_Scale (Metric_Font, 2_000, 2_000);
         Status :=
           Shaping.Shaping.Shape_Bounded
             (Font => Scaled_Metric_Font,
              Input_Text => Metric_Text_View,
              Properties => Properties,
              Active_Features => Shaping.Features.Empty,
              Options => Options,
              Workspace => Workspace,
              Output => One_Output,
              Count => Output_Count);
         Assert (Shaping.Results.Is_Success (Status), "generic shaping scaled hmtx succeeds");
         Assert (Output_Count = 1, "generic shaping scaled hmtx count");
         Assert (One_Output (1).X_Advance = 1_000, "generic shaping scaled hmtx x advance");
      end;
      declare
         Cmap_Payload : aliased Shaping.Byte_Array := [1 .. 44 => 0];
         Vhea_Payload : aliased Shaping.Byte_Array := [1 .. 36 => 0];
         Vmtx_Payload : aliased Shaping.Byte_Array := [1 .. 8 => 0];
         Metric_Font_Data : aliased Shaping.Byte_Array := [1 .. 148 => 0];
         Metric_Tables : constant Shaping.Internal.SFNT_Serialization.Table_Source_Array :=
           [1 => (Tag => 16#636D_6170#, Payload => Cmap_Payload'Unchecked_Access),
            2 => (Tag => 16#7668_6561#, Payload => Vhea_Payload'Unchecked_Access),
            3 => (Tag => 16#766D_7478#, Payload => Vmtx_Payload'Unchecked_Access)];
         Metric_Face : Shaping.Faces.Face;
         Metric_Font : Shaping.Fonts.Font;
      begin
         Cmap_Payload (4) := 1;
         Cmap_Payload (5) := 0;
         Cmap_Payload (6) := 3;
         Cmap_Payload (8) := 1;
         Cmap_Payload (12) := 12;
         Cmap_Payload (14) := 4;
         Cmap_Payload (16) := 32;
         Cmap_Payload (20) := 4;
         Cmap_Payload (22) := 4;
         Cmap_Payload (24) := 1;
         Cmap_Payload (28) := 16#41#;
         Cmap_Payload (29) := 16#FF#;
         Cmap_Payload (30) := 16#FF#;
         Cmap_Payload (34) := 16#41#;
         Cmap_Payload (35) := 16#FF#;
         Cmap_Payload (36) := 16#FF#;
         Cmap_Payload (37) := 16#FF#;
         Cmap_Payload (38) := 16#C0#;
         Cmap_Payload (40) := 1;
         Vhea_Payload (36) := 2;
         Vmtx_Payload (1) := 2;
         Vmtx_Payload (2) := 88;
         Vmtx_Payload (5) := 2;
         Vmtx_Payload (6) := 188;
         Status :=
           Shaping.Internal.SFNT_Serialization.Serialize_Face
             (Output => Metric_Font_Data'Unchecked_Access,
              Tables => Metric_Tables,
              Written => Written);
         Assert (Shaping.Results.Is_Success (Status), "generic shaping vmtx sfnt builds");
         Status := Shaping.Faces.From_Owned_Bytes (Metric_Font_Data'Unchecked_Access, Metric_Face);
         Assert (Shaping.Results.Is_Success (Status), "generic shaping vmtx face validates");
         Metric_Font := Shaping.Fonts.Create (Metric_Face);
         Status :=
           Shaping.Shaping.Shape_Bounded
             (Font => Metric_Font,
              Input_Text => Metric_Text_View,
              Properties => Vertical_Properties,
              Active_Features => Shaping.Features.Empty,
              Options => Options,
              Workspace => Workspace,
              Output => One_Output,
              Count => Output_Count);
         Assert (Shaping.Results.Is_Success (Status), "generic shaping vmtx succeeds");
         Assert (Output_Count = 1, "generic shaping vmtx count");
         Assert (One_Output (1).ID = 1, "generic shaping vmtx glyph");
         Assert (One_Output (1).X_Advance = 0, "generic shaping vmtx x advance");
         Assert (One_Output (1).Y_Advance = 700, "generic shaping vmtx y advance");
      end;
      Shape_Result :=
        Shaping.Shaping.Shape
          (Font => Service_Font,
           Input_Text => Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Glyph_Limit_Options);
      Assert
        (Shaping.Results.Code (Shaping.Shape_Results.Status (Shape_Result))
         = Shaping.Errors.Resource_Limit_Exceeded,
         "owned generic shaping honors glyph-output limit");
      Shaping.Shaping.Cancel (Cancellation);
      Assert (Shaping.Shaping.Is_Cancelled (Cancellation), "cancellation source records cancel");
      Options :=
        Shaping.Shaping.With_Cancellation_Source
          (Options, Cancellation'Unchecked_Access);
      Status :=
        Shaping.Shaping.Shape_Bounded
          (Font => Service_Font,
           Input_Text => Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Options,
           Workspace => Workspace,
           Output => Output,
           Count => Output_Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Cancelled,
              "bounded generic shaping honors cancellation");
      Assert (Output_Count = 0, "cancelled shaping clears count");
      Shaping.Shaping.Reset (Cancellation);
      Assert (not Shaping.Shaping.Is_Cancelled (Cancellation), "cancellation source resets");
      Status :=
        Shaping.Shaping.Shape_Bounded
          (Font => Service_Font,
           Input_Text => Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Options,
           Workspace => Workspace,
           Output => Output,
           Count => Output_Count);
      Assert (Shaping.Results.Is_Success (Status), "bounded generic shaping succeeds");
      Assert (Output_Count = 2, "bounded generic shaping count");
      Assert (Output (1).ID = 37, "bounded generic first glyph");
      Assert (Output (2).ID = 38, "bounded generic second glyph");
      Assert (Output (1).Cluster = 0, "bounded generic first cluster");
      Assert (Output (2).Cluster = 1, "bounded generic second cluster");
      Assert (Shaping.Buffers.Mutation_Count (Workspace) = 2,
              "bounded generic mutation count");
      Status :=
        Shaping.Shaping.Shape_Bounded
          (Font => Service_Font,
           Input_Text => Mark_Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Options,
           Workspace => Workspace,
           Output => One_Output,
           Count => Output_Count);
      Assert (Shaping.Results.Is_Success (Status),
              "bounded generic shaping preserves broken mark by default");
      Assert (Output_Count = 1, "broken mark default glyph count");
      Assert (One_Output (1).Flags.Missing, "broken mark default missing glyph");
      Assert (not One_Output (1).Flags.Synthetic, "broken mark default is not synthetic");
      Dotted_Circle_Options :=
        Shaping.Shaping.With_Dotted_Circle_Policy
          (Options, Shaping.Shaping.Insert_Dotted_Circle_For_Broken_Clusters);
      Assert
        (Shaping.Shaping.Dotted_Circle_Handling (Dotted_Circle_Options)
         = Shaping.Shaping.Insert_Dotted_Circle_For_Broken_Clusters,
         "dotted-circle policy is recorded");
      Status :=
        Shaping.Shaping.Shape_Bounded
          (Font => Service_Font,
           Input_Text => Mark_Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Dotted_Circle_Options,
           Workspace => Workspace,
           Output => Output,
           Count => Output_Count);
      Assert (Shaping.Results.Is_Success (Status),
              "bounded generic shaping inserts dotted circle");
      Assert (Output_Count = 2, "dotted-circle insertion glyph count");
      Assert (Output (1).Flags.Synthetic, "dotted-circle glyph is synthetic");
      Assert (Output (1).Flags.Unsafe_To_Break, "dotted-circle glyph is unsafe to break");
      Assert (Output (1).Cluster = 0, "dotted-circle glyph cluster");
      Assert (Output (2).Flags.Missing, "dotted-circle mark remains mapped");
      Status :=
        Shaping.Shaping.Shape_Bounded
          (Font => Service_Font,
           Input_Text => Soft_Hyphen_Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Options,
           Workspace => Workspace,
           Output => Output,
           Count => Output_Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "default ignorable preservation observes caller capacity");
      Default_Ignorable_Options :=
        Shaping.Shaping.With_Default_Ignorable_Policy
          (Options, Shaping.Shaping.Drop_Default_Ignorables);
      Assert
        (Shaping.Shaping.Default_Ignorable_Handling (Default_Ignorable_Options)
         = Shaping.Shaping.Drop_Default_Ignorables,
         "default-ignorable drop policy is recorded");
      Status :=
        Shaping.Shaping.Shape_Bounded
          (Font => Service_Font,
           Input_Text => Soft_Hyphen_Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Default_Ignorable_Options,
           Workspace => Workspace,
           Output => Output,
           Count => Output_Count);
      Assert (Shaping.Results.Is_Success (Status),
              "bounded generic shaping drops default ignorable");
      Assert (Output_Count = 2, "default ignorable drop glyph count");
      Assert (Output (1).Cluster = 0, "default ignorable drop first cluster");
      Assert (Output (2).Cluster = 2, "default ignorable drop preserves later cluster");
      Status :=
        Shaping.Shaping.Shape_Bounded
          (Font => Service_Font,
           Input_Text => ZWJ_Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Default_Ignorable_Options,
           Workspace => Workspace,
           Output => Output,
           Count => Output_Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "join controls are preserved by default-ignorable drop policy");

      Status :=
        Shaping.Text.With_Item_Range
          (Text_View, 2, 2, Ranged_Text_View);
      Assert (Shaping.Results.Is_Success (Status), "text item range attaches");
      Assert (Shaping.Text.Has_Item_Range (Ranged_Text_View),
              "text item range is present");
      Assert (Shaping.Text.Item_First (Ranged_Text_View) = 2,
              "text item range first");
      Assert (Shaping.Text.Item_Last (Ranged_Text_View) = 2,
              "text item range last");
      Status :=
        Shaping.Shaping.Shape_Bounded
          (Font => Service_Font,
           Input_Text => Ranged_Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Options,
           Workspace => Workspace,
           Output => Output,
           Count => Output_Count);
      Assert (Shaping.Results.Is_Success (Status), "bounded ranged shaping succeeds");
      Assert (Output_Count = 1, "bounded ranged shaping count");
      Assert (Output (1).ID = 38, "bounded ranged shaping glyph");
      Assert (Output (1).Cluster = 1, "bounded ranged shaping cluster");

      Status :=
        Shaping.Shaping.Shape_Bounded
          (Font => Service_Font,
           Input_Text => Text_View,
           Properties => RTL_Properties,
           Active_Features => Updated_Features,
           Options => Options,
           Workspace => Workspace,
           Output => Output,
           Count => Output_Count);
      Assert (Shaping.Results.Is_Success (Status), "bounded rtl shaping succeeds");
      Assert (Output_Count = 2, "bounded rtl shaping count");
      Assert (Output (1).ID = 38, "bounded rtl first visual glyph");
      Assert (Output (2).ID = 37, "bounded rtl second visual glyph");
      Assert (Output (1).Cluster = 1, "bounded rtl first visual cluster");
      Assert (Output (2).Cluster = 0, "bounded rtl second visual cluster");
      Status :=
        Shaping.Text.With_Context_Range
          (Ranged_Text_View, 1, 2, Context_Text_View);
      Assert (Shaping.Results.Is_Success (Status), "text context range attaches");
      Assert (Shaping.Text.Has_Context_Range (Context_Text_View),
              "text context range is present");
      Assert (Shaping.Text.Context_First (Context_Text_View) = 1,
              "text context range first");
      Assert (Shaping.Text.Context_Last (Context_Text_View) = 2,
              "text context range last");
      Status :=
        Shaping.Text.With_Context_Range
          (Ranged_Text_View, 2, 1, Bad_Context_Text_View);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "text context range rejects reversed bounds");
      Assert (not Shaping.Text.Has_Context_Range (Bad_Context_Text_View),
              "failed reversed context range clears context");
      Status :=
        Shaping.Text.With_Context_Range
          (Ranged_Text_View, 1, 1, Bad_Context_Text_View);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "text context range must contain item range");
      Assert (not Shaping.Text.Has_Context_Range (Bad_Context_Text_View),
              "failed contained context range clears context");
      Status :=
        Shaping.Text.With_Item_Range
          (Context_Text_View, 1, 1, Next_Context_Text_View);
      Assert (Shaping.Results.Is_Success (Status), "text item range remains inside context");
      Context_Text_View := Next_Context_Text_View;
      Status :=
        Shaping.Text.With_Item_Range
          (Context_Text_View, 1, 3, Bad_Context_Text_View);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "text item range must stay inside context");
      Assert (Shaping.Text.Has_Context_Range (Bad_Context_Text_View),
              "failed item range preserves existing context");

      Status :=
        Shaping.Shaping.Shape_Bounded
          (Font => Service_Font,
           Input_Text => Shape_UTF16_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Options,
           Workspace => Workspace,
           Output => Output,
           Count => Output_Count);
      Assert (Shaping.Results.Is_Success (Status), "bounded utf-16 shaping succeeds");
      Assert (Output (1).ID = 37, "bounded utf-16 first glyph");
      Assert (Output (2).ID = 38, "bounded utf-16 second glyph");
      Assert (Output (1).Cluster = 0, "bounded utf-16 first cluster");
      Assert (Output (2).Cluster = 1, "bounded utf-16 second cluster");

      Status :=
        Shaping.Shaping.Shape_Bounded
          (Font => Service_Font,
           Input_Text => Shape_UTF32_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Options,
           Workspace => Workspace,
           Output => Output,
           Count => Output_Count);
      Assert (Shaping.Results.Is_Success (Status), "bounded utf-32 shaping succeeds");
      Assert (Output (1).ID = 37, "bounded utf-32 first glyph");
      Assert (Output (2).ID = 38, "bounded utf-32 second glyph");

      Status :=
        Shaping.Shaping.Shape_Bounded
          (Font => Service_Font,
           Input_Text => Scalar_Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Options,
           Workspace => Workspace,
           Output => Output,
           Count => Output_Count);
      Assert (Shaping.Results.Is_Success (Status), "bounded scalar shaping succeeds");
      Assert (Output (1).Cluster = 42, "bounded scalar first cluster");
      Assert (Output (2).Cluster = 7, "bounded scalar second cluster");

      Shape_Result :=
        Shaping.Shaping.Shape
          (Font => Service_Font,
           Input_Text => Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Options);
      Assert (Shaping.Shape_Results.Is_Success (Shape_Result), "owned generic shaping succeeds");
      Assert (Shaping.Shape_Results.Glyph_Count (Shape_Result) = 2,
              "owned generic shaping count");
      Assert (Shaping.Shape_Results.Operation_Count (Shape_Result) = 2,
              "owned generic operation count");
      Usage := Shaping.Shape_Results.Usage (Shape_Result);
      Assert (Usage.Operations = 2, "owned generic usage records operations");
      Assert (Usage.Glyphs = 2, "owned generic usage records glyphs");
      Assert (Usage.Missing_Glyphs = 0, "owned generic usage records missing glyphs");
      Assert (Usage.Trace_Events = 0, "owned generic usage records trace events");
      Assert (Shaping.Shape_Results.Trace_Count (Shape_Result) = 0,
              "owned generic tracing is opt-in");
      Status :=
        Shaping.Faces.Fingerprints.SHA256
          (Shaping.Fonts.Source_Face (Service_Font), Expected_Fingerprint);
      Assert (Shaping.Results.Is_Success (Status), "owned generic face fingerprint succeeds");
      Result_Fingerprint := Shaping.Shape_Results.Font_Fingerprint (Shape_Result);
      Assert
        (Result_Fingerprint
         = Shaping.Shape_Results.Fingerprint_Bytes (Expected_Fingerprint),
         "owned generic result records font fingerprint");
      Plan_Fingerprint := Shaping.Shape_Results.Plan_Fingerprint (Shape_Result);
      Assert (Plan_Fingerprint /= [1 .. 32 => 0], "owned generic plan fingerprint is nonzero");
      Text_Fingerprint := Shaping.Shape_Results.Text_Fingerprint (Shape_Result);
      Assert (Text_Fingerprint /= [1 .. 32 => 0], "owned generic text fingerprint is nonzero");
      Second_Shape_Result :=
        Shaping.Shaping.Shape
          (Font => Service_Font,
           Input_Text => Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Options);
      Assert
        (Shaping.Shape_Results.Plan_Fingerprint (Second_Shape_Result) = Plan_Fingerprint,
         "owned generic plan fingerprint is deterministic");
      Assert
        (Shaping.Shape_Results.Text_Fingerprint (Second_Shape_Result) = Text_Fingerprint,
         "owned generic text fingerprint is deterministic");

      Ordered_Features := Shaping.Features.Empty;
      Status :=
        Shaping.Features.Include_Range
          (Set => Ordered_Features,
           Tag => Shaping.Tags.Feature_Rlig,
           Value => 1,
           First_Cluster => 8,
           Last_Cluster => 9,
           Result => Next_Features);
      Assert (Shaping.Results.Is_Success (Status), "ordered feature range include");
      Ordered_Features := Next_Features;
      Status :=
        Shaping.Features.Include
          (Set => Ordered_Features,
           Tag => Shaping.Tags.Feature_Liga,
           Value => 1,
           Result => Next_Features);
      Assert (Shaping.Results.Is_Success (Status), "ordered whole-run feature include");
      Ordered_Features := Next_Features;
      Reordered_Features := Shaping.Features.Empty;
      Status :=
        Shaping.Features.Include
          (Set => Reordered_Features,
           Tag => Shaping.Tags.Feature_Liga,
           Value => 1,
           Result => Next_Features);
      Assert (Shaping.Results.Is_Success (Status), "reordered whole-run feature include");
      Reordered_Features := Next_Features;
      Status :=
        Shaping.Features.Include_Range
          (Set => Reordered_Features,
           Tag => Shaping.Tags.Feature_Rlig,
           Value => 1,
           First_Cluster => 8,
           Last_Cluster => 9,
           Result => Next_Features);
      Assert (Shaping.Results.Is_Success (Status), "reordered feature range include");
      Reordered_Features := Next_Features;
      Ordered_Shape_Result :=
        Shaping.Shaping.Shape
          (Font => Service_Font,
           Input_Text => Text_View,
           Properties => Properties,
           Active_Features => Ordered_Features,
           Options => Options);
      Reordered_Shape_Result :=
        Shaping.Shaping.Shape
          (Font => Service_Font,
           Input_Text => Text_View,
           Properties => Properties,
           Active_Features => Reordered_Features,
           Options => Options);
      Assert
        (Shaping.Shape_Results.Plan_Fingerprint (Ordered_Shape_Result)
         = Shaping.Shape_Results.Plan_Fingerprint (Reordered_Shape_Result),
         "owned generic plan fingerprint uses normalized features");
      Assert
        (Shaping.Features.Is_Normalized (Shaping.Shape_Results.Feature_Set (Ordered_Shape_Result)),
         "owned generic result stores normalized features");
      Mandatory_Options :=
        Shaping.Shaping.With_Mandatory_Feature_Policy
          (Options, Shaping.Shaping.Allow_Mandatory_Feature_Overrides);
      Assert
        (Shaping.Shaping.Mandatory_Feature_Handling (Mandatory_Options)
         = Shaping.Shaping.Allow_Mandatory_Feature_Overrides,
         "mandatory feature override policy is recorded");
      Protected_Shape_Result :=
        Shaping.Shaping.Shape
          (Font => Service_Font,
           Input_Text => Text_View,
           Properties => Properties,
           Active_Features => Mandatory_Features,
           Options => Options);
      Assert
        (Shaping.Features.Value_At (Shaping.Shape_Results.Feature_Set (Protected_Shape_Result), 1) = 1,
         "owned generic protects mandatory feature by default");
      Override_Shape_Result :=
        Shaping.Shaping.Shape
          (Font => Service_Font,
           Input_Text => Text_View,
           Properties => Properties,
           Active_Features => Mandatory_Features,
           Options => Mandatory_Options);
      Assert
        (Shaping.Features.Value_At (Shaping.Shape_Results.Feature_Set (Override_Shape_Result), 1) = 0,
         "owned generic unsafe mandatory override is retained");
      Status :=
        Shaping.Serialization.Serialize_Shape_Result
          (Result => Shape_Result,
           Policy => Shaping.Serialization.Include_Content,
           Output => JSON_Output,
           Written => JSON_Written);
      Assert (Shaping.Results.Is_Success (Status), "shape result json serializes");
      Assert
        (Contains
           (JSON_Output (1 .. JSON_Written),
            """glyphs"""),
         "shape result json includes glyphs");
      Assert
        (Contains
           (JSON_Output (1 .. JSON_Written),
            """text_fingerprint"""),
         "shape result json includes text fingerprint");
      Assert
        (Contains
           (JSON_Output (1 .. JSON_Written),
            """resource_usage"":{""operations"":2,""glyph_count"":2"),
         "shape result json includes resource usage");
      Assert
        (Contains
           (JSON_Output (1 .. JSON_Written),
            """segment"":{""direction"":0,""direction_name"":""left-to-right"",""script"":1"),
         "shape result json includes segment properties");
      Assert
        (Contains
           (JSON_Output (1 .. JSON_Written),
            """error_code_name"":""ok"""),
         "shape result json includes error name");
      Assert
        (Contains
           (JSON_Output (1 .. JSON_Written),
            """redaction"":""include-content"""),
         "shape result json includes redaction name");
      Assert
        (Contains
           (JSON_Output (1 .. JSON_Written),
            """selected_pipeline_name"":""generic-opentype"""),
         "shape result json includes pipeline name");
      Assert
        (Contains
           (JSON_Output (1 .. JSON_Written),
            """compatibility_profile_name"":""portable"""),
         "shape result json includes compatibility name");
      Assert
        (Contains
           (JSON_Output (1 .. JSON_Written),
            """direction_name"":""left-to-right"""),
         "shape result json includes direction name");
      Assert
        (Contains
           (JSON_Output (1 .. JSON_Written),
            """features"":[{""tag_bytes"":[108,105,103,97],""value"":1"),
         "shape result json includes feature set");
      Assert
        (Contains
           (JSON_Output (1 .. JSON_Written),
            """diagnostic_count"":0"),
         "shape result json includes diagnostic count");
      Assert
        (Contains
           (JSON_Output (1 .. JSON_Written),
            """trace_ids"":[]"),
         "shape result json includes trace ids");
      Assert
        (Contains
           (JSON_Output (1 .. JSON_Written),
            """trace_family_names"":[]"),
         "shape result json includes trace family names");
      Status :=
        Shaping.Serialization.Serialize_Shape_Result
          (Result => Shape_Result,
           Policy => Shaping.Serialization.Include_Content,
           Output => Second_JSON_Output,
           Written => Second_JSON_Written);
      Assert (Shaping.Results.Is_Success (Status), "shape result json serializes again");
      Assert (Second_JSON_Written = JSON_Written, "shape result json length is deterministic");
      Assert
        (Second_JSON_Output (1 .. Second_JSON_Written) = JSON_Output (1 .. JSON_Written),
         "shape result json bytes are deterministic");
      Status :=
        Shaping.Serialization.Serialize_Shape_Result
          (Result => Shape_Result,
           Policy => Shaping.Serialization.Include_Fingerprints_Only,
           Output => Fingerprint_JSON_Output,
           Written => Fingerprint_JSON_Written);
      Assert (Shaping.Results.Is_Success (Status), "shape result fingerprint json serializes");
      Assert (Fingerprint_JSON_Written < JSON_Written,
              "shape result fingerprint json redacts glyphs");
      Assert
        (not Contains
           (Fingerprint_JSON_Output (1 .. Fingerprint_JSON_Written),
            """glyphs"""),
         "shape result fingerprint json omits glyphs");
      Assert
        (Contains
           (Fingerprint_JSON_Output (1 .. Fingerprint_JSON_Written),
            """text_fingerprint"""),
         "shape result fingerprint json keeps text fingerprint");
      Assert
        (Contains
           (Fingerprint_JSON_Output (1 .. Fingerprint_JSON_Written),
            """resource_usage"""),
         "shape result fingerprint json keeps resource usage");
      Assert
        (Contains
           (Fingerprint_JSON_Output (1 .. Fingerprint_JSON_Written),
            """redaction"":""include-fingerprints-only"""),
         "shape result fingerprint json records redaction");
      Status :=
        Shaping.Serialization.Serialize_Shape_Result
          (Result => Shape_Result,
           Policy => Shaping.Serialization.Redact_Content,
           Output => Redacted_JSON_Output,
           Written => Redacted_JSON_Written);
      Assert (Shaping.Results.Is_Success (Status), "shape result redacted json serializes");
      Assert (Redacted_JSON_Written < Fingerprint_JSON_Written,
              "shape result redacted json removes fingerprints");
      Assert
        (not Contains
           (Redacted_JSON_Output (1 .. Redacted_JSON_Written),
            """font_fingerprint"""),
         "shape result redacted json omits font fingerprint");
      Assert
        (not Contains
           (Redacted_JSON_Output (1 .. Redacted_JSON_Written),
            """text_fingerprint"""),
         "shape result redacted json omits text fingerprint");
      Assert
        (Contains
           (Redacted_JSON_Output (1 .. Redacted_JSON_Written),
            """resource_usage"""),
         "shape result redacted json keeps resource usage");
      Assert
        (Contains
           (Redacted_JSON_Output (1 .. Redacted_JSON_Written),
            """redaction"":""redact-content"""),
         "shape result redacted json records redaction");
      Status :=
        Shaping.Serialization.Serialize_Shape_Result
          (Result => Shape_Result,
           Policy => Shaping.Serialization.Include_Content,
           Output => Small_JSON_Output,
           Written => JSON_Written);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "shape result json capacity failure");
      Assert (JSON_Written = 0, "shape result json capacity clears written");
      Assert (Shaping.Shape_Results.Glyph_At (Shape_Result, 1).ID = 37,
              "owned generic glyph value");
      Assert
        (Shaping.Features.Count (Shaping.Shape_Results.Feature_Set (Shape_Result)) = 2,
         "owned generic result retains mandatory features");
      Assert
        (Shaping.Features.Tag_At (Shaping.Shape_Results.Feature_Set (Shape_Result), 2)
         = Shaping.Tags.Feature_Rlig,
         "owned generic result adds mandatory feature");
      Assert
        (Shaping.Features.Value_At (Shaping.Shape_Results.Feature_Set (Shape_Result), 2) = 1,
         "owned generic result protects mandatory feature");
      Assert
        (Shaping.Shape_Results.Properties (Shape_Result).Script = Shaping.Scripts.Latin_Script,
         "owned generic result retains script");
      Assert
        (Shaping.Shape_Results.Selected_Pipeline (Shape_Result)
         = Shaping.Scripts.Generic_OpenType,
         "owned generic result selected pipeline");
      Assert
        (Shaping.Shape_Results.Selected_Script (Shape_Result) = Shaping.Scripts.Latin_Script,
         "owned generic result selected script");
      Assert
        (Shaping.Shape_Results.Selected_Language (Shape_Result)
         = Shaping.Languages.Default_Language,
         "owned generic result selected language");
      Assert
        (Shaping.Shape_Results.Compatibility_Profile (Shape_Result) = Shaping.Portable,
         "owned generic result default compatibility profile");

      Trace_Options :=
        Shaping.Shaping.With_Trace_Level
          (Shaping.Shaping.Defaults, Shaping.Tracing.Operations);
      Shape_Result :=
        Shaping.Shaping.Shape
          (Font => Service_Font,
           Input_Text => Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Trace_Options);
      Assert (Shaping.Shape_Results.Is_Success (Shape_Result), "owned traced shaping succeeds");
      Assert (Shaping.Shape_Results.Trace_Count (Shape_Result) = 2,
              "owned traced shaping event count");
      Assert
        (Shaping.Shape_Results.Trace_Family_At (Shape_Result, 1)
         = Shaping.Tracing.Operation_Lifecycle,
         "owned traced shaping lifecycle event");
      Assert
        (Shaping.Shape_Results.Trace_ID_At (Shape_Result, 1) = 4_001,
         "owned traced shaping lifecycle event id");
      Assert
        (Shaping.Shape_Results.Trace_Family_At (Shape_Result, 2)
         = Shaping.Tracing.Resource_Accounting,
         "owned traced shaping resource event");
      Assert
        (Shaping.Shape_Results.Trace_ID_At (Shape_Result, 2) = 4_002,
         "owned traced shaping resource event id");
      Trace_Options :=
        Shaping.Shaping.With_Compatibility_Profile
          (Trace_Options, Shaping.HarfBuzz);
      Shape_Result :=
        Shaping.Shaping.Shape
          (Font => Service_Font,
           Input_Text => Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Trace_Options);
      Assert
        (Shaping.Shape_Results.Compatibility_Profile (Shape_Result) = Shaping.HarfBuzz,
         "owned generic result explicit compatibility profile");
      Assert
        (Shaping.Shape_Results.Plan_Fingerprint (Shape_Result) /= Plan_Fingerprint,
         "owned generic plan fingerprint includes profile");

      Status :=
        Shaping.Shaping.Shape_Bounded
          (Font => Service_Font,
           Input_Text => Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Options,
           Workspace => Workspace,
           Output => Small_Output,
           Count => Output_Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "bounded generic shaping capacity failure");
      Assert (Output_Count = 0, "bounded generic capacity clears count");

      Status :=
        Shaping.Shaping.Shape_Bounded
          (Font => Service_Font,
           Input_Text => Invalid_Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Options,
           Workspace => Workspace,
           Output => Output,
           Count => Output_Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "bounded generic shaping rejects invalid text");
      Assert (Output_Count = 0, "invalid text clears shaped count");
      Replacement_Options :=
        Shaping.Shaping.With_Invalid_Text_Policy
          (Options, Shaping.Shaping.Replace_Malformed_Text);
      Assert
        (Shaping.Shaping.Invalid_Text_Handling (Replacement_Options)
         = Shaping.Shaping.Replace_Malformed_Text,
         "replacement invalid-text policy is recorded");
      Status :=
        Shaping.Shaping.Shape_Bounded
          (Font => Service_Font,
           Input_Text => Invalid_Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Replacement_Options,
           Workspace => Workspace,
           Output => Output,
           Count => Output_Count);
      Assert (Shaping.Results.Is_Success (Status),
              "bounded generic shaping replaces invalid text");
      Assert (Output_Count = 2, "replacement invalid text produces two glyphs");
      Assert (Output (1).Flags.Missing, "replacement first glyph is missing");
      Assert (Output (1).Cluster = 0, "replacement first cluster");
      Assert (Output (2).Flags.Missing, "replacement second glyph is missing");
      Assert (Output (2).Cluster = 1, "replacement second cluster");
      Shape_Result :=
        Shaping.Shaping.Shape
          (Font => Service_Font,
           Input_Text => Invalid_Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Replacement_Options);
      Assert (Shaping.Shape_Results.Is_Success (Shape_Result),
              "owned generic shaping replaces invalid text");
      Assert (Shaping.Shape_Results.Glyph_Count (Shape_Result) = 2,
              "owned replacement invalid text glyph count");
      Assert (Shaping.Shape_Results.Missing_Glyph_Count (Shape_Result) = 2,
              "owned replacement invalid text missing count");
      Assert
        (Shaping.Shape_Results.Text_Fingerprint (Shape_Result) /= [1 .. 32 => 0],
         "owned replacement invalid text fingerprint");

      Status :=
        Shaping.Shaping.Shape_Bounded
          (Font => Service_Font,
           Input_Text => Missing_Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Options,
           Workspace => Workspace,
           Output => One_Output,
           Count => Output_Count);
      Assert (Shaping.Results.Is_Success (Status), "bounded missing glyph is nonfatal");
      Assert (Output_Count = 1, "bounded missing glyph count");
      Assert (One_Output (1).ID = 0, "bounded missing glyph id is zero");
      Assert (One_Output (1).Flags.Missing, "bounded missing glyph flag");

      Shape_Result :=
        Shaping.Shaping.Shape
          (Font => Service_Font,
           Input_Text => Missing_Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Options);
      Assert (Shaping.Shape_Results.Is_Success (Shape_Result), "owned missing glyph succeeds");
      Assert (Shaping.Shape_Results.Missing_Glyph_Count (Shape_Result) = 1,
              "owned missing glyph count");
      Assert (Shaping.Shape_Results.Diagnostic_Count (Shape_Result) = 1,
              "owned missing glyph diagnostic count");
      Diagnostic := Shaping.Shape_Results.Diagnostic_At (Shape_Result, 1);
      Assert (Shaping.Diagnostics.ID (Diagnostic) = 3_001,
              "owned missing glyph diagnostic id");
      Assert (Shaping.Diagnostics.Level (Diagnostic) = Shaping.Errors.Warning,
              "owned missing glyph diagnostic severity");
      Assert (Shaping.Diagnostics.Area (Diagnostic) = Shaping.Diagnostics.Shaping_Run,
              "owned missing glyph diagnostic subsystem");
      Status :=
        Shaping.Serialization.Serialize_Shape_Result
          (Result => Shape_Result,
           Policy => Shaping.Serialization.Include_Content,
           Output => JSON_Output,
           Written => JSON_Written);
      Assert (Shaping.Results.Is_Success (Status), "missing glyph diagnostic json serializes");
      Assert
        (Contains
           (JSON_Output (1 .. JSON_Written),
            """diagnostics"":[{""id"":3001,""severity"":1,""severity_name"":""warning"""),
         "missing glyph diagnostic json is structured");
      Assert
        (Contains
           (JSON_Output (1 .. JSON_Written),
            """severity_name"":""warning"""),
         "missing glyph diagnostic json includes severity name");
      Assert
        (Contains
           (JSON_Output (1 .. JSON_Written),
            """subsystem_name"":""shaping-run"""),
         "missing glyph diagnostic json includes subsystem name");
      Assert
        (Contains
           (JSON_Output (1 .. JSON_Written),
            """error_code_name"":""ok"""),
         "missing glyph diagnostic json includes error name");
      Assert
        (Contains
           (JSON_Output (1 .. JSON_Written),
            """has_source_range"":false"),
         "missing glyph diagnostic json carries source-range presence");
      Assert (Shaping.Shape_Results.Missing_Cluster_At (Shape_Result, 1) = 0,
              "owned missing glyph cluster");
      Missing_Record := Shaping.Shape_Results.Missing_Glyph_At (Shape_Result, 1);
      Assert (Missing_Record.Glyph_Index = 1, "owned missing glyph record index");
      Assert (Missing_Record.Cluster = 0, "owned missing glyph record cluster");
      Assert (Missing_Record.Glyph = 0, "owned missing glyph record glyph");
      Assert (Shaping.Shape_Results.Missing_Cluster_At (Shape_Result, 2) = 0,
              "owned missing glyph out-of-range cluster");
      Missing_Record := Shaping.Shape_Results.Missing_Glyph_At (Shape_Result, 2);
      Assert (Missing_Record.Glyph_Index = 0, "owned missing glyph record out-of-range index");
      Assert
        (Shaping.Shape_Results.Operation_Count
           (Shaping.Shape_Results.Failed (Shaping.Errors.Invalid_Text))
         = 0,
         "failed result operation count is zero");
      Assert
        (Shaping.Shape_Results.Trace_Count
           (Shaping.Shape_Results.Failed (Shaping.Errors.Invalid_Text))
         = 0,
         "failed result trace count is zero");
      Assert
        (Shaping.Shape_Results.Trace_ID_At
           (Shaping.Shape_Results.Failed (Shaping.Errors.Invalid_Text), 1)
         = 0,
         "failed result trace id is zero");
      Assert
        (Shaping.Shape_Results.Diagnostic_Count
           (Shaping.Shape_Results.Failed (Shaping.Errors.Invalid_Text))
         = 0,
         "failed result diagnostic count is zero");
      Usage := Shaping.Shape_Results.Usage
        (Shaping.Shape_Results.Failed (Shaping.Errors.Invalid_Text));
      Assert (Usage.Operations = 0, "failed result usage operations are zero");
      Assert (Usage.Glyphs = 0, "failed result usage glyphs are zero");
      Assert (Usage.Missing_Glyphs = 0, "failed result usage missing glyphs are zero");
      Assert (Usage.Trace_Events = 0, "failed result usage trace events are zero");
      Missing_Record := Shaping.Shape_Results.Missing_Glyph_At
        (Shaping.Shape_Results.Failed (Shaping.Errors.Invalid_Text), 1);
      Assert (Missing_Record.Glyph_Index = 0, "failed result missing glyph record index is zero");
      Assert
        (Shaping.Shape_Results.Selected_Pipeline
           (Shaping.Shape_Results.Failed (Shaping.Errors.Invalid_Text))
         = Shaping.Scripts.No_Pipeline,
         "failed result selected pipeline is empty");
      Assert
        (Shaping.Shape_Results.Compatibility_Profile
           (Shaping.Shape_Results.Failed (Shaping.Errors.Invalid_Text))
         = Shaping.Portable,
         "failed result compatibility profile defaults");
      Assert
        (Shaping.Shape_Results.Font_Fingerprint
           (Shaping.Shape_Results.Failed (Shaping.Errors.Invalid_Text))
         = [1 .. 32 => 0],
         "failed result font fingerprint is zero");
      Assert
        (Shaping.Shape_Results.Plan_Fingerprint
           (Shaping.Shape_Results.Failed (Shaping.Errors.Invalid_Text))
         = [1 .. 32 => 0],
         "failed result plan fingerprint is zero");
      Assert
        (Shaping.Shape_Results.Text_Fingerprint
           (Shaping.Shape_Results.Failed (Shaping.Errors.Invalid_Text))
         = [1 .. 32 => 0],
         "failed result text fingerprint is zero");
      Status :=
        Shaping.Serialization.Serialize_Shape_Result
          (Result => Shaping.Shape_Results.Failed (Shaping.Errors.Invalid_Text),
           Policy => Shaping.Serialization.Redact_Content,
           Output => Failed_JSON_Output,
           Written => Failed_JSON_Written);
      Assert (Shaping.Results.Is_Success (Status), "failed shape result json serializes");
      Assert (Failed_JSON_Written > 0, "failed shape result json writes");
      Assert
        (Contains
           (Failed_JSON_Output (1 .. Failed_JSON_Written),
            """resource_usage"":{""operations"":0,""glyph_count"":0"),
         "failed shape result json includes zero resource usage");

      Options := Shaping.Shaping.With_Operation_Limit (Shaping.Shaping.Defaults, 1);
      Status :=
        Shaping.Shaping.Shape_Bounded
          (Font => Service_Font,
           Input_Text => Text_View,
           Properties => Properties,
           Active_Features => Updated_Features,
           Options => Options,
           Workspace => Workspace,
           Output => Output,
           Count => Output_Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Resource_Limit_Exceeded,
              "bounded generic shaping honors operation limit");
      Assert (Output_Count = 0, "operation failure clears shaped count");
   end;

   declare
      Properties : constant Shaping.Shape_Results.Segment_Properties :=
        (Text_Direction => Shaping.Left_To_Right,
         Script => Shaping.Scripts.Latin_Script,
         Language => Shaping.Languages.Default_Language,
         Bidi_Level => 0);
      Reference_Glyphs : constant Shaping.Shape_Results.Glyph_Array :=
        [1 => (ID => 37,
               Cluster => 0,
               X_Advance => 10,
               Y_Advance => 0,
               X_Offset => 0,
               Y_Offset => 0,
               Flags => <>),
         2 => (ID => 38,
               Cluster => 1,
               X_Advance => 11,
               Y_Advance => 0,
               X_Offset => 0,
               Y_Offset => 0,
               Flags => <>)];
      Different_Glyphs : constant Shaping.Shape_Results.Glyph_Array :=
        [1 => (ID => 37,
               Cluster => 0,
               X_Advance => 10,
               Y_Advance => 0,
               X_Offset => 0,
               Y_Offset => 0,
               Flags => <>),
         2 => (ID => 39,
               Cluster => 1,
               X_Advance => 11,
               Y_Advance => 0,
               X_Offset => 0,
               Y_Offset => 0,
               Flags => <>)];
      Reference_Result : Shaping.Shape_Results.Shape_Result;
      Same_Result : Shaping.Shape_Results.Shape_Result;
      Different_Result : Shaping.Shape_Results.Shape_Result;
      Comparison : Shaping.Compatibility.Comparison;
      Registry_Source : aliased constant String :=
        "{""schema_version"": 1,""harfbuzz_version"": ""14.2.1"","
        & """approved_differences"": []}";
      Bad_Registry_Source : aliased constant String :=
        "{""schema_version"": 1,""harfbuzz_version"": ""14.2.1"","
        & """approved_differences"": [{""stable_difference_id"": ""diff-1"","
        & """approval_state"": ""Unclassified""}]}";
      Difference_Count : Natural;
   begin
      Status :=
        Shaping.Shape_Results.From_Glyphs
          (Properties => Properties,
           Features => Shaping.Features.Empty,
           Glyphs => Reference_Glyphs,
           Count => 2,
           Result => Reference_Result);
      Assert (Shaping.Results.Is_Success (Status), "compat reference result");
      Status :=
        Shaping.Shape_Results.From_Glyphs
          (Properties => Properties,
           Features => Shaping.Features.Empty,
           Glyphs => Reference_Glyphs,
           Count => 2,
           Result => Same_Result);
      Assert (Shaping.Results.Is_Success (Status), "compat same result");
      Status :=
        Shaping.Shape_Results.From_Glyphs
          (Properties => Properties,
           Features => Shaping.Features.Empty,
           Glyphs => Different_Glyphs,
           Count => 2,
           Result => Different_Result);
      Assert (Shaping.Results.Is_Success (Status), "compat different result");
      Comparison := Shaping.Compatibility.Compare (Reference_Result, Same_Result);
      Assert (Shaping.Compatibility.Is_Equivalent (Comparison), "compat equivalent result");
      Assert (Shaping.Compatibility.Image (Shaping.Compatibility.Equivalent) = "equivalent",
              "compat equivalent image");
      Assert
        (Shaping.Compatibility.Image (Shaping.Compatibility.Result_Status_Difference)
         = "result-status-difference",
         "compat status difference image");
      Assert
        (Shaping.Compatibility.Image (Shaping.Compatibility.Glyph_Count_Difference)
         = "glyph-count-difference",
         "compat glyph count difference image");
      Assert
        (Shaping.Compatibility.Image (Shaping.Compatibility.Glyph_ID_Difference)
         = "glyph-id-difference",
         "compat glyph id difference image");
      Assert
        (Shaping.Compatibility.Image (Shaping.Compatibility.Cluster_Difference)
         = "cluster-difference",
         "compat cluster difference image");
      Assert
        (Shaping.Compatibility.Image (Shaping.Compatibility.Position_Difference)
         = "position-difference",
         "compat position difference image");
      Assert
        (Shaping.Compatibility.Image (Shaping.Compatibility.Flag_Difference)
         = "flag-difference",
         "compat flag difference image");
      Comparison := Shaping.Compatibility.Compare (Reference_Result, Different_Result);
      Assert (Shaping.Compatibility.Kind (Comparison) = Shaping.Compatibility.Glyph_ID_Difference,
              "compat glyph difference kind");
      Assert (Shaping.Compatibility.Glyph_Index (Comparison) = 2,
              "compat glyph difference index");
      Status :=
        Shaping.Compatibility.Validate_Expected_Differences
          (Registry_Source'Unchecked_Access, Difference_Count);
      Assert (Shaping.Results.Is_Success (Status), "expected-difference registry validates");
      Assert (Difference_Count = 0, "expected-difference empty count");
      Status :=
        Shaping.Compatibility.Validate_Expected_Differences
          (Bad_Registry_Source'Unchecked_Access, Difference_Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "expected-difference registry rejects unclassified entry");
      Assert (Difference_Count = 0, "failed expected-difference count clears");
   end;

   declare
      Good_API_Manifest : aliased constant String :=
        "{""schema_version"": 1,""crate"": ""shaping"",""root_package"": ""Shaping"","
        & """api_language"": ""Ada"",""foreign_abi"": false,""public_packages"": ["
        & """Shaping.Faces"",""Shaping.OpenType.Color"",""Shaping.OpenType.Variations"","
        & """Shaping.Subsetting""],""private_patterns"": [""Shaping.Internal"","
        & """Shaping.Generated""]}";
      Bad_API_Manifest : aliased constant String :=
        "{""schema_version"": 1,""crate"": ""shaping"",""foreign_abi"": true}";
      Good_Contract_Summary : aliased constant String :=
        "{""schema_version"": 1,""crate"": ""shaping"",""language"": ""Ada 2022"","
        & """license"": ""MIT"",""api_language"": ""Ada only"",""c_abi"": false,"
        & """foreign_bindings"": false,""platform_text_engines"": false,"
        & """font_discovery"": false,""rendering"": false,""bidi_analysis"": false,"
        & """itemization"": false,""fallback"": false,""runtime_contracts"": []}";
      Bad_Contract_Summary : aliased constant String :=
        "{""schema_version"": 1,""crate"": ""shaping"",""c_abi"": true}";
      Good_DSL_Schema : aliased constant String :=
        "{""schema_version"": 1,""name"": ""Shaping Definition Language"","
        & """short_name"": ""Shaping-DSL"",""file_extension"": "".shaping"","
        & """current_schema"": 1,""case_insensitive_keywords"": true,"
        & """identifier_case_preserved"": true,""comments"": ""--"","
        & """declaration_terminator"": "";"",""numeric_literals"": [],"
        & """implemented_declarations"": [],""model_layers"": []}";
      Bad_DSL_Schema : aliased constant String :=
        "{""schema_version"": 1,""short_name"": ""Other-DSL""}";
      Good_File_Role_Map : aliased constant String :=
        "{""schema_version"": 1,""role_groups"": [""ROLE-ROOT-MANIFESTS"","
        & """ROLE-PUBLIC-API"",""ROLE-INTERNAL-RUNTIME"",""ROLE-DSL-TOOLING"","
        & """ROLE-DEFINITIONS"",""ROLE-GENERATED-SOURCES"",""ROLE-TESTS"","
        & """ROLE-TOOLS"",""ROLE-EXAMPLES"",""ROLE-BENCHMARKS"","
        & """ROLE-CONFORMANCE"",""ROLE-DOCUMENTATION"",""ROLE-AI-METADATA""]}";
      Bad_File_Role_Map : aliased constant String :=
        "{""schema_version"": 1,""role_groups"": [""ROLE-PUBLIC-API""]}";
      Good_Invariant_Registry : aliased constant String :=
        "{""schema_version"": 1,""invariants"": [{""id"": ""INV-BYTE-BOUNDS-001"","
        & """statement"": ""bounds"",""enforcing_package"": ""Shaping.Internal.Byte_Views"","
        & """aunit_coverage"": [],""proof_coverage"": ""ai/proof_manifest.json"","
        & """release_gate"": true,""failure_behavior"": ""structured failure""},"
        & "{""id"": ""INV-ARITH-001"",""statement"": ""arithmetic"","
        & """enforcing_package"": ""Shaping.Internal.Checked_Arithmetic"","
        & """aunit_coverage"": [],""proof_coverage"": ""ai/proof_manifest.json"","
        & """release_gate"": true,""failure_behavior"": ""structured failure""},"
        & "{""id"": ""INV-SFNT-DIRECTORY-001"",""statement"": ""sfnt"","
        & """enforcing_package"": ""Shaping.Internal.SFNT"",""aunit_coverage"": [],"
        & """proof_coverage"": ""ai/proof_manifest.json"",""release_gate"": true,"
        & """failure_behavior"": ""structured failure""}]}";
      Bad_Invariant_Registry : aliased constant String :=
        "{""schema_version"": 1,""invariants"": []}";
      Good_Package_Map : aliased constant String :=
        "{""schema_version"": 1,""public_packages"": [""Shaping"",""Shaping.Errors"","
        & """Shaping.Results"",""Shaping.Tags"",""Shaping.Unicode"",""Shaping.Scripts"","
        & """Shaping.Features"",""Shaping.Text"",""Shaping.Buffers"",""Shaping.Faces"","
        & """Shaping.Fonts"",""Shaping.Diagnostics"",""Shaping.Tracing"","
        & """Shaping.OpenType"",""Shaping.Containers"",""Shaping.Subsetting"","
        & """Shaping.Serialization""]}";
      Bad_Package_Map : aliased constant String :=
        "{""schema_version"": 1,""public_packages"": [""Shaping""]}";
      Good_Platform_Matrix : aliased constant String :=
        "{""schema_version"": 1,""platforms"": ["
        & "{""id"": ""linux"",""support_level"": ""V1 target"","
        & """portable_core_required"": true,""platform_text_engine_dependency"": false,"
        & """font_discovery_in_scope"": false,""rendering_in_scope"": false},"
        & "{""id"": ""macos"",""support_level"": ""V1 target"","
        & """portable_core_required"": true,""platform_text_engine_dependency"": false,"
        & """font_discovery_in_scope"": false,""rendering_in_scope"": false},"
        & "{""id"": ""windows"",""support_level"": ""V1 target"","
        & """portable_core_required"": true,""platform_text_engine_dependency"": false,"
        & """font_discovery_in_scope"": false,""rendering_in_scope"": false}]}";
      Bad_Platform_Matrix : aliased constant String :=
        "{""schema_version"": 1,""platforms"": [{""id"": ""linux""}]}";
      Good_Standards_Baseline : aliased constant String :=
        "{""schema_version"": 1,""unicode"": ""17.0.0"",""opentype"": ""1.9.1"","
        & """cldr"": ""48.2"",""harfbuzz_compatibility_reference"": ""14.2.1"","
        & """shaping_dsl"": 1,""semantic_model"": 1,""compatibility_profile"": 1,"
        & """diagnostic"": 1,""trace"": 1,""subset_report"": 1,"
        & """moving_terms_allowed_in_release_logic"": false,"
        & """standards_update_requires_explicit_ada_tooling"": true,"
        & """digest_provider"": ""cryptolib""}";
      Bad_Standards_Baseline : aliased constant String :=
        "{""schema_version"": 1,""unicode"": ""latest""}";
      Good_Dependency_Manifest : aliased constant String :=
        "{""schema_version"": 1,""build_system"": ""Alire"","
        & """project_logic_language"": ""Ada"",""normal_build_runs_generators"": false,"
        & """known_ada_crate_constraints_are_exact"": true,""dependencies"": ["
        & """cryptolib"",""zlib"",""project_tools"",""i18n"",""aunit 26.0.0""],"
        & """subordinate_crates"": [""shaping_tests"",""shaping_tools"","
        & """shaping_examples"",""shaping_benchmarks"",""shaping_conformance""],"
        & """prohibited_dependencies"": [""HarfBuzz runtime dependency"","
        & """FreeType"",""Core Text"",""DirectWrite"",""Uniscribe"",""Fontconfig"","
        & """non-Ada generator tooling"",""alternate compression library"","
        & """alternate cryptographic hash library""]}";
      Bad_Dependency_Manifest : aliased constant String :=
        "{""schema_version"": 1,""build_system"": ""CMake""}";
      Good_Provenance_Manifest : aliased constant String :=
        "{""schema_version"": 1,""code_license"": ""MIT"","
        & """cryptographic_hash_provider"": ""cryptolib"","
        & """normal_build_downloads_sources"": false,"
        & """upstream_sources_modified_in_place"": false,"
        & """digest_status"": ""directory-inventory"","
        & """source_areas"": [""sources/upstream"","
        & """sources/upstream/unicode-17.0.0.manifest"","
        & """sources/upstream/opentype-1.9.1.manifest""],"
        & """project_definitions"": [""definitions/schema1_foundation.shaping""],"
        & """generated_outputs"": [""generated/README.md"",""generated/shaping-generated.ads"","
        & """generated/shaping-generated-unicode_data.adb"","
        & """generated/shaping-generated-unicode_data.ads"","
        & """generated/shaping-generated-script_registry.adb"","
        & """generated/shaping-generated-script_registry.ads"","
        & """generated/shaping-generated-script_pipelines.adb"","
        & """generated/shaping-generated-script_pipelines.ads"","
        & """generated/shaping-generated-opentype_avar.adb"","
        & """generated/shaping-generated-opentype_cbdt.adb"","
        & """generated/shaping-generated-opentype_cblc.adb"","
        & """generated/shaping-generated-opentype_colr.adb"","
        & """generated/shaping-generated-opentype_cpal.adb"","
        & """generated/shaping-generated-opentype_fvar.adb"","
        & """generated/shaping-generated-opentype_gvar.adb"","
        & """generated/shaping-generated-opentype_head.adb"","
        & """generated/shaping-generated-opentype_hvar.adb"","
        & """generated/shaping-generated-opentype_mvar.adb"","
        & """generated/shaping-generated-opentype_sbix.adb"","
        & """generated/shaping-generated-opentype_svg.adb"","
        & """generated/shaping-generated-opentype_vvar.adb""],"
        & """sha256"": ""40092ff3d6bc894326e72ac504b81f4fe2d75cd0fd1ef288b50eb925b61a26aa"","
        & """digest_status"": ""verified-by-release-check""}";
      Bad_Provenance_Manifest : aliased constant String :=
        "{""schema_version"": 1,""code_license"": ""unknown""}";
      Good_Prohibited_Patterns : aliased constant String :=
        "{""schema_version"": 1,""patterns"": [""C API"",""foreign bindings"","
        & """non-Ada tooling"",""alternate compression dependency"","
        & """alternate cryptographic hashing dependency"","
        & """direct public access to generated internals"",""itemization"","
        & """bidi"",""fallback"",""layout"",""rendering"",""font discovery"","
        & """plugin architecture""]}";
      Bad_Prohibited_Patterns : aliased constant String :=
        "{""schema_version"": 1,""patterns"": [""C API""]}";
      Good_Proof_Manifest : aliased constant String :=
        "{""schema_version"": 1,""proof_tool"": ""GNATprove"",""release_gate"": true,"
        & """command"": ""alr exec -- gnatprove -P shaping.gpr --mode=flow --level=0"","
        & """command"": ""alr exec -- gnatprove -P shaping_tests.gpr --mode=flow --level=0"","
        & """status"": ""passed"",""flow_checks"": 1,""flow_checks_proved"": 1,"
        & """targets"": [{""proof_level"": ""flow"",""unproved_checks"": []}]}";
      Bad_Proof_Manifest : aliased constant String :=
        "{""schema_version"": 1,""proof_tool"": ""GNATprove"",""status"": ""failed""}";
      Good_License : aliased constant String :=
        "MIT License" & Character'Val (10)
        & "Permission is hereby granted" & Character'Val (10)
        & "THE SOFTWARE IS PROVIDED ""AS IS""";
      Bad_License : aliased constant String :=
        "Proprietary";
   begin
      Status :=
        Shaping.Internal.Release_Metadata.Validate_API_Manifest
          (Good_API_Manifest'Unchecked_Access);
      Assert (Shaping.Results.Is_Success (Status), "api manifest validates");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_API_Manifest
          (Bad_API_Manifest'Unchecked_Access);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "api manifest rejects foreign ABI");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_Contract_Summary
          (Good_Contract_Summary'Unchecked_Access);
      Assert (Shaping.Results.Is_Success (Status), "contract summary validates");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_Contract_Summary
          (Bad_Contract_Summary'Unchecked_Access);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "contract summary rejects C ABI");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_DSL_Schema_Summary
          (Good_DSL_Schema'Unchecked_Access);
      Assert (Shaping.Results.Is_Success (Status), "dsl schema summary validates");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_DSL_Schema_Summary
          (Bad_DSL_Schema'Unchecked_Access);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "dsl schema summary rejects wrong schema");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_File_Role_Map
          (Good_File_Role_Map'Unchecked_Access);
      Assert (Shaping.Results.Is_Success (Status), "file role map validates");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_File_Role_Map
          (Bad_File_Role_Map'Unchecked_Access);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "file role map rejects incomplete role groups");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_Invariant_Registry
          (Good_Invariant_Registry'Unchecked_Access);
      Assert (Shaping.Results.Is_Success (Status), "invariant registry validates");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_Invariant_Registry
          (Bad_Invariant_Registry'Unchecked_Access);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "invariant registry rejects missing invariant evidence");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_Package_Map
          (Good_Package_Map'Unchecked_Access);
      Assert (Shaping.Results.Is_Success (Status), "package map validates");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_Package_Map
          (Bad_Package_Map'Unchecked_Access);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "package map rejects incomplete public package list");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_Platform_Capability_Matrix
          (Good_Platform_Matrix'Unchecked_Access);
      Assert (Shaping.Results.Is_Success (Status), "platform matrix validates");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_Platform_Capability_Matrix
          (Bad_Platform_Matrix'Unchecked_Access);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "platform matrix rejects incomplete targets");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_Standards_Baseline
          (Good_Standards_Baseline'Unchecked_Access);
      Assert (Shaping.Results.Is_Success (Status), "standards baseline validates");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_Standards_Baseline
          (Bad_Standards_Baseline'Unchecked_Access);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "standards baseline rejects moving Unicode version");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_Dependency_Manifest
          (Good_Dependency_Manifest'Unchecked_Access);
      Assert (Shaping.Results.Is_Success (Status), "dependency manifest validates");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_Dependency_Manifest
          (Bad_Dependency_Manifest'Unchecked_Access);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "dependency manifest rejects wrong build policy");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_Provenance_Manifest
          (Good_Provenance_Manifest'Unchecked_Access);
      Assert (Shaping.Results.Is_Success (Status), "provenance manifest validates");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_Provenance_Manifest
          (Bad_Provenance_Manifest'Unchecked_Access);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "provenance manifest rejects unknown license");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_Prohibited_Patterns
          (Good_Prohibited_Patterns'Unchecked_Access);
      Assert (Shaping.Results.Is_Success (Status), "prohibited patterns validate");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_Prohibited_Patterns
          (Bad_Prohibited_Patterns'Unchecked_Access);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "prohibited patterns reject incomplete policy");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_Proof_Manifest
          (Good_Proof_Manifest'Unchecked_Access);
      Assert (Shaping.Results.Is_Success (Status), "proof manifest validates");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_Proof_Manifest
          (Bad_Proof_Manifest'Unchecked_Access);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "proof manifest rejects failed proof status");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_License_Text
          (Good_License'Unchecked_Access);
      Assert (Shaping.Results.Is_Success (Status), "MIT license validates");
      Status :=
        Shaping.Internal.Release_Metadata.Validate_License_Text
          (Bad_License'Unchecked_Access);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "license text rejects missing MIT grant");
   end;

   declare
      Good_Gate : aliased constant String :=
        "{""schema_version"": 1,""id"": ""REL-GATE-V1"","
        & """implemented_tool"": ""tools/bin/shaping_tool release-check"","
        & """status"": ""foundation-qualified"","
        & """current_checks"": [""generated OpenType schema family version-pinned"","
        & """AI API manifest contract and package-map validation"","
        & """AI standards DSL and platform baseline validation"","
        & """AI file-role invariant and proof manifest validation"","
        & """dependency subordinate crate and prohibited runtime validation"","
        & """subordinate benchmark crate entry-point validation"","
        & """subordinate conformance crate entry-point validation"","
        & """prohibited implementation shortcut policy validation"","
        & """cryptolib provenance file digest verification"","
        & """complete generated-output provenance digest verification"","
        & """expected-difference registry validation"","
        & """subordinate examples crate public API boundary"","
        & """subordinate examples build and executable checks""],"
        & """mandatory_v1_checks"": [""GNATprove"",""mandatory V1 capability closure""]}";
      Bad_Gate : aliased constant String :=
        "{""schema_version"": 1,""id"": ""REL-GATE-V1""}";
      Foundation_Capabilities : aliased constant String :=
        "{""schema_version"": 1,""capabilities"": [{""v1_complete"": false}]}";
      Complete_Capabilities : aliased constant String :=
        "{""schema_version"": 1,""capabilities"": [{""v1_complete"": true}]}";
      Evidenced_Capabilities : aliased constant String :=
        "{""schema_version"": 1,""capabilities"": [{""status"": ""production"","
        & """v1_complete"": true,"
        & """v1_evidence"": {""implementation"": [""Shaping.Results""],"
        & """aunit"": [""shaping_tests""],"
        & """proof"": [""gnatprove""],"
        & """conformance"": [""release-check""],"
        & """documentation"": [""docs/v1-qualification.md""],"
        & """release_gate"": [""tools/bin/shaping_tool release-check""]}}]}";
      Mixed_Capabilities : aliased constant String :=
        "{""schema_version"": 1,""capabilities"": ["
        & "{""status"": ""production"",""v1_complete"": true,""v1_evidence"": {"
        & """implementation"": [""Shaping.Results""],"
        & """aunit"": [""shaping_tests""],"
        & """proof"": [""gnatprove""],"
        & """conformance"": [""release-check""],"
        & """documentation"": [""docs/v1-qualification.md""],"
        & """release_gate"": [""tools/bin/shaping_tool release-check""]}},"
        & "{""v1_complete"": false}]}";
      Broken_Capabilities : aliased constant String :=
        "{""schema_version"": 1,""capability"": []}";
      Good_Report : aliased constant String :=
        "{""schema_version"": 1,""qualification_stage"": ""Foundation"","
        & """status"": ""foundation-qualified"",""v1_complete"": false,"
        & """release_gate"": ""tools/bin/shaping_tool release-check""}";
      Bad_Report : aliased constant String :=
        "{""schema_version"": 1,""qualification_stage"": ""Stage 14"","
        & """status"": ""v1-qualified"",""v1_complete"": true,"
        & """release_gate"": ""tools/bin/shaping_tool release-check""}";
      Qualification : Shaping.Internal.Release_Qualification.Qualification_Status;
   begin
      Status :=
        Shaping.Internal.Release_Qualification.Validate_Release_Gate
          (Good_Gate'Unchecked_Access);
      Assert (Shaping.Results.Is_Success (Status), "release gate metadata validates");
      Status :=
        Shaping.Internal.Release_Qualification.Validate_Release_Gate
          (Bad_Gate'Unchecked_Access);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "release gate metadata rejects missing checks");
      Status :=
        Shaping.Internal.Release_Qualification.Validate_Capability_Closure
          (Foundation_Capabilities'Unchecked_Access, Qualification);
      Assert (Shaping.Results.Is_Success (Status), "foundation capability closure validates");
      Assert
        (Qualification = Shaping.Internal.Release_Qualification.Foundation_Qualified,
         "foundation capability status");
      Status :=
        Shaping.Internal.Release_Qualification.Validate_Capability_Closure
          (Complete_Capabilities'Unchecked_Access, Qualification);
      Assert (Shaping.Results.Is_Success (Status), "unevidenced capability closure validates");
      Assert
        (Qualification = Shaping.Internal.Release_Qualification.Not_Qualified,
         "unevidenced v1 capability status");
      Status :=
        Shaping.Internal.Release_Qualification.Validate_Capability_Closure
          (Evidenced_Capabilities'Unchecked_Access, Qualification);
      Assert (Shaping.Results.Is_Success (Status), "v1 capability closure validates");
      Assert
        (Qualification = Shaping.Internal.Release_Qualification.V1_Qualified,
         "v1 capability status");
      Status :=
        Shaping.Internal.Release_Qualification.Validate_Capability_Closure
          (Mixed_Capabilities'Unchecked_Access, Qualification);
      Assert (Shaping.Results.Is_Success (Status), "mixed capability closure validates");
      Assert
        (Qualification = Shaping.Internal.Release_Qualification.Foundation_Qualified,
         "mixed capability status");
      Status :=
        Shaping.Internal.Release_Qualification.Validate_Capability_Closure
          (Broken_Capabilities'Unchecked_Access, Qualification);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "capability closure rejects malformed matrix");
      Assert
        (Qualification = Shaping.Internal.Release_Qualification.Not_Qualified,
         "failed capability status");
      Status :=
        Shaping.Internal.Release_Qualification.Validate_Qualification_Report
          (Good_Report'Unchecked_Access);
      Assert (Shaping.Results.Is_Success (Status), "qualification report validates");
      Status :=
        Shaping.Internal.Release_Qualification.Validate_Qualification_Report
          (Bad_Report'Unchecked_Access);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "qualification report rejects stale foundation claim");
   end;

   declare
      UTF8_Data : aliased constant Shaping.Byte_Array :=
        [1 => 16#41#, 2 => 16#C3#, 3 => 16#A9#,
         4 => 16#F0#, 5 => 16#9F#, 6 => 16#98#, 7 => 16#80#];
      Invalid_UTF8_Data : aliased constant Shaping.Byte_Array :=
        [1 => 16#C0#, 2 => 16#AF#];
      Short_UTF8_Data : aliased constant Shaping.Byte_Array :=
        [1 => 16#41#, 2 => 16#42#];
      UTF16_Data : aliased constant Shaping.UTF_16_Code_Unit_Array :=
        [1 => 16#0041#, 2 => 16#D83D#, 3 => 16#DE00#];
      Invalid_High_UTF16_Data : aliased constant Shaping.UTF_16_Code_Unit_Array :=
        [1 => 16#D83D#, 2 => 16#0041#];
      Invalid_Low_UTF16_Data : aliased constant Shaping.UTF_16_Code_Unit_Array :=
        [1 => 16#DE00#];
      UTF32_Data : aliased constant Shaping.UTF_32_Code_Unit_Array :=
        [1 => 16#0041#, 2 => 16#1F600#];
      Invalid_Range_UTF32_Data : aliased constant Shaping.UTF_32_Code_Unit_Array :=
        [1 => 16#11_0000#];
      Invalid_Surrogate_UTF32_Data : aliased constant Shaping.UTF_32_Code_Unit_Array :=
        [1 => 16#D800#];
      Text_View : constant Shaping.Text.Text_View :=
        Shaping.Text.From_UTF_8 (UTF8_Data'Unchecked_Access);
      Invalid_Text_View : constant Shaping.Text.Text_View :=
        Shaping.Text.From_UTF_8 (Invalid_UTF8_Data'Unchecked_Access);
      Short_Text_View : constant Shaping.Text.Text_View :=
        Shaping.Text.From_UTF_8 (Short_UTF8_Data'Unchecked_Access);
      UTF16_Text_View : constant Shaping.Text.Text_View :=
        Shaping.Text.From_UTF_16 (UTF16_Data'Unchecked_Access);
      Invalid_High_UTF16_Text_View : constant Shaping.Text.Text_View :=
        Shaping.Text.From_UTF_16 (Invalid_High_UTF16_Data'Unchecked_Access);
      Invalid_Low_UTF16_Text_View : constant Shaping.Text.Text_View :=
        Shaping.Text.From_UTF_16 (Invalid_Low_UTF16_Data'Unchecked_Access);
      UTF32_Text_View : constant Shaping.Text.Text_View :=
        Shaping.Text.From_UTF_32 (UTF32_Data'Unchecked_Access);
      Invalid_Range_UTF32_Text_View : constant Shaping.Text.Text_View :=
        Shaping.Text.From_UTF_32 (Invalid_Range_UTF32_Data'Unchecked_Access);
      Invalid_Surrogate_UTF32_Text_View : constant Shaping.Text.Text_View :=
        Shaping.Text.From_UTF_32 (Invalid_Surrogate_UTF32_Data'Unchecked_Access);
      Decoded : Shaping.Code_Point_Array (1 .. 3);
      Decoded_Clusters : Shaping.Cluster_ID_Array (1 .. 3);
      Short_Decoded : Shaping.Code_Point_Array (1 .. 1);
      Decoded_Count : Natural;
      Buffer : Shaping.Internal.Glyph_Buffers.Glyph_Buffer;
      Workspace : Shaping.Buffers.Shape_Workspace;
      Budget : Shaping.Internal.Operation_Budgets.Operation_Budget;
      Tiny_Budget : Shaping.Internal.Operation_Budgets.Operation_Budget;
      Glyph : Shaping.Glyphs.Positioned_Glyph;
      Before_Glyph : Shaping.Glyphs.Positioned_Glyph;
      Many : constant Shaping.Internal.Glyph_Buffers.Glyph_Run :=
        [1 => (ID => 20,
               Cluster => 20,
               X_Advance => 0,
               Y_Advance => 0,
               X_Offset => 0,
               Y_Offset => 0,
               Flags => <>),
         2 => (ID => 21,
               Cluster => 21,
               X_Advance => 0,
               Y_Advance => 0,
               X_Offset => 0,
               Y_Offset => 0,
               Flags => <>)];
   begin
      Status := Shaping.Text.Decode_UTF_8 (Text_View, Decoded, Decoded_Count);
      Assert (Shaping.Results.Is_Success (Status), "utf-8 decode succeeds");
      Assert (Decoded_Count = 3, "utf-8 decoded count");
      Assert (Decoded (1) = 16#0041#, "utf-8 ascii scalar");
      Assert (Decoded (2) = 16#00E9#, "utf-8 two-byte scalar");
      Assert (Decoded (3) = 16#1F600#, "utf-8 four-byte scalar");
      Shaping.Text.Decode_UTF_8_Checked
        (UTF8_Data, Decoded, Decoded_Count, Status);
      Assert (Shaping.Results.Is_Success (Status), "checked utf-8 decode succeeds");
      Assert (Decoded_Count = 3, "checked utf-8 decoded count");
      Status := Shaping.Text.Decode_UTF_8 (Invalid_Text_View, Decoded, Decoded_Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "utf-8 rejects overlong input");
      Assert (Decoded_Count = 0, "utf-8 failure clears count");
      Shaping.Text.Decode_UTF_8_Checked
        (Invalid_UTF8_Data, Decoded, Decoded_Count, Status);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "checked utf-8 rejects overlong input");
      Assert (Decoded_Count = 0, "checked utf-8 failure clears count");
      Status :=
        Shaping.Text.Decode_Replacing_Invalid
          (Invalid_Text_View, Decoded, Decoded_Clusters, Decoded_Count);
      Assert (Shaping.Results.Is_Success (Status), "utf-8 replacement decode succeeds");
      Assert (Decoded_Count = 2, "utf-8 replacement decoded count");
      Assert (Decoded (1) = 16#FFFD#, "utf-8 replacement first scalar");
      Assert (Decoded (2) = 16#FFFD#, "utf-8 replacement second scalar");
      Assert (Decoded_Clusters (1) = 0, "utf-8 replacement first cluster");
      Assert (Decoded_Clusters (2) = 1, "utf-8 replacement second cluster");
      Shaping.Text.Decode_UTF_8_Replacing_Checked
        (Invalid_UTF8_Data, Decoded, Decoded_Count, Status);
      Assert (Shaping.Results.Is_Success (Status),
              "checked utf-8 replacement decode succeeds");
      Assert (Decoded_Count = 2, "checked utf-8 replacement decoded count");
      Assert (Decoded (1) = 16#FFFD#, "checked utf-8 replacement first scalar");
      Assert (Decoded (2) = 16#FFFD#, "checked utf-8 replacement second scalar");
      Status := Shaping.Text.Decode_UTF_8 (Short_Text_View, Short_Decoded, Decoded_Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "utf-8 capacity failure");
      Assert (Decoded_Count = 0, "utf-8 capacity failure clears count");
      Shaping.Text.Decode_UTF_8_Checked
        (Short_UTF8_Data, Short_Decoded, Decoded_Count, Status);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "checked utf-8 capacity failure");
      Assert (Decoded_Count = 0, "checked utf-8 capacity failure clears count");
      Assert (Shaping.Text.Encoding (UTF16_Text_View) = Shaping.Text.UTF_16,
              "utf-16 view records encoding");
      Assert (Shaping.Text.Byte_Length (UTF16_Text_View) = 6,
              "utf-16 byte length");
      Status := Shaping.Text.Decode_UTF_16 (UTF16_Text_View, Decoded, Decoded_Count);
      Assert (Shaping.Results.Is_Success (Status), "utf-16 decode succeeds");
      Assert (Decoded_Count = 2, "utf-16 decoded count");
      Assert (Decoded (1) = 16#0041#, "utf-16 bmp scalar");
      Assert (Decoded (2) = 16#1F600#, "utf-16 surrogate pair scalar");
      Shaping.Text.Decode_UTF_16_Checked
        (UTF16_Data, Decoded, Decoded_Count, Status);
      Assert (Shaping.Results.Is_Success (Status), "checked utf-16 decode succeeds");
      Assert (Decoded_Count = 2, "checked utf-16 decoded count");
      Status :=
        Shaping.Text.Decode_UTF_16
          (Invalid_High_UTF16_Text_View, Decoded, Decoded_Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "utf-16 rejects unpaired high surrogate");
      Assert (Decoded_Count = 0, "utf-16 high-surrogate failure clears count");
      Shaping.Text.Decode_UTF_16_Checked
        (Invalid_High_UTF16_Data, Decoded, Decoded_Count, Status);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "checked utf-16 rejects unpaired high surrogate");
      Assert (Decoded_Count = 0, "checked utf-16 high-surrogate failure clears count");
      Status :=
        Shaping.Text.Decode_Replacing_Invalid
          (Invalid_High_UTF16_Text_View, Decoded, Decoded_Clusters, Decoded_Count);
      Assert (Shaping.Results.Is_Success (Status), "utf-16 replacement decode succeeds");
      Assert (Decoded_Count = 2, "utf-16 replacement decoded count");
      Assert (Decoded (1) = 16#FFFD#, "utf-16 replacement first scalar");
      Assert (Decoded (2) = 16#0041#, "utf-16 replacement keeps following scalar");
      Shaping.Text.Decode_UTF_16_Replacing_Checked
        (Invalid_High_UTF16_Data, Decoded, Decoded_Count, Status);
      Assert (Shaping.Results.Is_Success (Status),
              "checked utf-16 replacement decode succeeds");
      Assert (Decoded_Count = 2, "checked utf-16 replacement decoded count");
      Assert (Decoded (1) = 16#FFFD#, "checked utf-16 replacement first scalar");
      Assert (Decoded (2) = 16#0041#, "checked utf-16 replacement keeps following scalar");
      Status :=
        Shaping.Text.Decode_UTF_16
          (Invalid_Low_UTF16_Text_View, Decoded, Decoded_Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "utf-16 rejects unpaired low surrogate");
      Assert (Decoded_Count = 0, "utf-16 low-surrogate failure clears count");
      Status :=
        Shaping.Text.Decode_UTF_16
          (UTF16_Text_View, Short_Decoded, Decoded_Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "utf-16 capacity failure");
      Assert (Decoded_Count = 0, "utf-16 capacity failure clears count");
      Shaping.Text.Decode_UTF_16_Checked
        (UTF16_Data, Short_Decoded, Decoded_Count, Status);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "checked utf-16 capacity failure");
      Assert (Decoded_Count = 0, "checked utf-16 capacity failure clears count");
      Status := Shaping.Text.Decode_UTF_8 (UTF16_Text_View, Decoded, Decoded_Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "utf-8 decoder rejects utf-16 view");
      Status := Shaping.Text.Decode_UTF_16 (Text_View, Decoded, Decoded_Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "utf-16 decoder rejects utf-8 view");
      Assert (Shaping.Text.Encoding (UTF32_Text_View) = Shaping.Text.UTF_32,
              "utf-32 view records encoding");
      Assert (Shaping.Text.Byte_Length (UTF32_Text_View) = 8,
              "utf-32 byte length");
      Status := Shaping.Text.Decode_UTF_32 (UTF32_Text_View, Decoded, Decoded_Count);
      Assert (Shaping.Results.Is_Success (Status), "utf-32 decode succeeds");
      Assert (Decoded_Count = 2, "utf-32 decoded count");
      Assert (Decoded (1) = 16#0041#, "utf-32 bmp scalar");
      Assert (Decoded (2) = 16#1F600#, "utf-32 supplementary scalar");
      Shaping.Text.Decode_UTF_32_Checked
        (UTF32_Data, Decoded, Decoded_Count, Status);
      Assert (Shaping.Results.Is_Success (Status), "checked utf-32 decode succeeds");
      Assert (Decoded_Count = 2, "checked utf-32 decoded count");
      Status :=
        Shaping.Text.Decode_UTF_32
          (Invalid_Range_UTF32_Text_View, Decoded, Decoded_Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "utf-32 rejects out-of-range scalar");
      Assert (Decoded_Count = 0, "utf-32 range failure clears count");
      Shaping.Text.Decode_UTF_32_Checked
        (Invalid_Range_UTF32_Data, Decoded, Decoded_Count, Status);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "checked utf-32 rejects out-of-range scalar");
      Assert (Decoded_Count = 0, "checked utf-32 range failure clears count");
      Status :=
        Shaping.Text.Decode_Replacing_Invalid
          (Invalid_Range_UTF32_Text_View, Decoded, Decoded_Clusters, Decoded_Count);
      Assert (Shaping.Results.Is_Success (Status), "utf-32 replacement decode succeeds");
      Assert (Decoded_Count = 1, "utf-32 replacement decoded count");
      Assert (Decoded (1) = 16#FFFD#, "utf-32 replacement scalar");
      Shaping.Text.Decode_UTF_32_Replacing_Checked
        (Invalid_Range_UTF32_Data, Decoded, Decoded_Count, Status);
      Assert (Shaping.Results.Is_Success (Status),
              "checked utf-32 replacement decode succeeds");
      Assert (Decoded_Count = 1, "checked utf-32 replacement decoded count");
      Assert (Decoded (1) = 16#FFFD#, "checked utf-32 replacement scalar");
      Status :=
        Shaping.Text.Decode_UTF_32
          (Invalid_Surrogate_UTF32_Text_View, Decoded, Decoded_Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "utf-32 rejects surrogate scalar");
      Assert (Decoded_Count = 0, "utf-32 surrogate failure clears count");
      Status :=
        Shaping.Text.Decode_UTF_32
          (UTF32_Text_View, Short_Decoded, Decoded_Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "utf-32 capacity failure");
      Assert (Decoded_Count = 0, "utf-32 capacity failure clears count");
      Shaping.Text.Decode_UTF_32_Checked
        (UTF32_Data, Short_Decoded, Decoded_Count, Status);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "checked utf-32 capacity failure");
      Assert (Decoded_Count = 0, "checked utf-32 capacity failure clears count");
      Status := Shaping.Text.Decode_UTF_32 (Text_View, Decoded, Decoded_Count);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Text,
              "utf-32 decoder rejects utf-8 view");

      declare
         Ranged_Text : Shaping.Text.Text_View;
         Bad_Ranged_Text : Shaping.Text.Text_View;
         Decoded_Clusters : Shaping.Cluster_ID_Array (1 .. 3);
         Scalar_Data : constant Shaping.Code_Point_Array :=
           [1 => 16#41#, 2 => 16#42#];
         Scalar_Clusters : constant Shaping.Cluster_ID_Array := [1 => 10, 2 => 20];
         Short_Clusters : constant Shaping.Cluster_ID_Array := [1 => 10];
      begin
         Assert
           (Shaping.Text.Scalar_Cluster_Lengths_Match
              (Scalar_Data, Scalar_Clusters),
            "scalar cluster lengths match");
         Assert
           (not Shaping.Text.Scalar_Cluster_Lengths_Match
              (Scalar_Data, Short_Clusters),
            "scalar cluster length mismatch is detected");
         Assert (Shaping.Text.Valid_Range_Bounds (2, 2),
                 "text range bounds validate");
         Assert (not Shaping.Text.Valid_Range_Bounds (3, 2),
                 "text reversed range bounds fail");
         Assert (Shaping.Text.Range_Fits_Decoded_Count (2, 2, 3),
                 "text range fits decoded count");
         Assert (not Shaping.Text.Range_Fits_Decoded_Count (3, 4, 3),
                 "text range exceeding decoded count fails");
         Assert (Shaping.Text.Context_Contains_Item_Range (2, 2, 1, 3),
                 "text context contains item range");
         Assert (not Shaping.Text.Context_Contains_Item_Range (2, 3, 1, 2),
                 "text context must include item last");
         Status := Shaping.Text.With_Item_Range (UTF16_Text_View, 2, 2, Ranged_Text);
         Assert (Shaping.Results.Is_Success (Status), "utf-16 item range attaches");
         Status :=
           Shaping.Text.Decode
             (Text => Ranged_Text,
              Output => Decoded,
              Clusters => Decoded_Clusters,
              Count => Decoded_Count);
         Assert (Shaping.Results.Is_Success (Status), "utf-16 ranged decode succeeds");
         Assert (Decoded_Count = 1, "utf-16 ranged decode count");
         Assert (Decoded (1) = 16#1F600#, "utf-16 ranged decode scalar");
         Assert (Decoded_Clusters (1) = 1, "utf-16 ranged decode cluster");
         Status := Shaping.Text.With_Item_Range (UTF16_Text_View, 3, 2, Bad_Ranged_Text);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
                 "text item range rejects reversed bounds");
         Assert (not Shaping.Text.Has_Item_Range (Bad_Ranged_Text),
                 "failed text item range clears range");
         Status := Shaping.Text.With_Item_Range (UTF16_Text_View, 3, 3, Ranged_Text);
         Assert (Shaping.Results.Is_Success (Status), "utf-16 out-of-bounds range attaches");
         Status :=
           Shaping.Text.Decode
             (Text => Ranged_Text,
              Output => Decoded,
              Clusters => Decoded_Clusters,
              Count => Decoded_Count);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
                 "utf-16 ranged decode rejects out-of-bounds range");
      end;

      Shaping.Internal.Glyph_Buffers.Clear (Buffer);
      Shaping.Buffers.Reset (Workspace);
      Glyph :=
        (ID => 10,
         Cluster => 10,
         X_Advance => 0,
         Y_Advance => 0,
         X_Offset => 0,
         Y_Offset => 0,
         Flags => <>);
      Status :=
        Shaping.Internal.Glyph_Buffers.Append
          (Buffer => Buffer,
           Glyph => Glyph,
           First_Source => 1,
           Last_Source => 1,
           Workspace => Workspace);
      Assert (Shaping.Results.Is_Success (Status), "glyph append succeeds");
      Glyph.ID := 11;
      Glyph.Cluster := 11;
      Status :=
        Shaping.Internal.Glyph_Buffers.Append
          (Buffer => Buffer,
           Glyph => Glyph,
           First_Source => 2,
           Last_Source => 2,
           Workspace => Workspace);
      Assert (Shaping.Results.Is_Success (Status), "second glyph append succeeds");
      Glyph.ID := 12;
      Glyph.Cluster := 12;
      Status :=
        Shaping.Internal.Glyph_Buffers.Append
          (Buffer => Buffer,
           Glyph => Glyph,
           First_Source => 3,
           Last_Source => 3,
           Workspace => Workspace);
      Assert (Shaping.Results.Is_Success (Status), "third glyph append succeeds");
      Assert (Shaping.Internal.Glyph_Buffers.Length (Buffer) = 3, "glyph buffer length");
      Assert (Shaping.Buffers.Mutation_Count (Workspace) = 3, "workspace mutation count");

      Status :=
        Shaping.Internal.Glyph_Buffers.Replace_One_With_Many
          (Buffer => Buffer,
           Index => 2,
           Glyphs => Many,
           Workspace => Workspace);
      Assert (Shaping.Results.Is_Success (Status), "glyph replace one with many");
      Assert (Shaping.Internal.Glyph_Buffers.Length (Buffer) = 4, "expanded glyph length");
      Assert (Shaping.Internal.Glyph_Buffers.Source_First (Buffer, 2) = 2,
              "replacement preserves source start");
      Assert (Shaping.Internal.Glyph_Buffers.Source_Last (Buffer, 3) = 2,
              "replacement preserves source end");

      Status :=
        Shaping.Internal.Glyph_Buffers.Merge_Clusters
          (Buffer => Buffer,
           First => 1,
           Count => 3,
           Workspace => Workspace);
      Assert (Shaping.Results.Is_Success (Status), "glyph cluster merge succeeds");
      Assert (Shaping.Internal.Glyph_Buffers.Glyph_At (Buffer, 3).Cluster = 10,
              "glyph cluster merge uses minimum cluster");
      Assert (Shaping.Internal.Glyph_Buffers.Source_Last (Buffer, 1) = 2,
              "glyph cluster merge provenance");

      Status :=
        Shaping.Internal.Glyph_Buffers.Assign_Feature_Mask
          (Buffer => Buffer,
           First => 1,
           Count => 2,
           Mask => 16#0000_0003#,
           Workspace => Workspace);
      Assert (Shaping.Results.Is_Success (Status), "feature mask assignment");
      Assert (Shaping.Internal.Glyph_Buffers.Mask_At (Buffer, 2) = 16#0000_0003#,
              "feature mask is stored");

      Glyph.ID := 99;
      Glyph.Cluster := 99;
      Status :=
        Shaping.Internal.Glyph_Buffers.Insert_Synthetic
          (Buffer => Buffer,
           Before => 2,
           Glyph => Glyph,
           Source => 2,
           Workspace => Workspace);
      Assert (Shaping.Results.Is_Success (Status), "synthetic glyph insertion");
      Assert (Shaping.Internal.Glyph_Buffers.Glyph_At (Buffer, 2).Flags.Synthetic,
              "synthetic glyph flag is forced");

      Status :=
        Shaping.Internal.Glyph_Buffers.Move_Range
          (Buffer => Buffer,
           First => 2,
           Count => 1,
           Before => Shaping.Internal.Glyph_Buffers.Length (Buffer),
           Workspace => Workspace);
      Assert (Shaping.Results.Is_Success (Status), "stable range movement");

      Budget := Shaping.Internal.Operation_Budgets.Create (3);
      Status :=
        Shaping.Internal.Lookup_Kernel.Apply_Single_Substitution
          (Buffer => Buffer,
           Index => 1,
           Replacement => 77,
           Budget => Budget,
           Workspace => Workspace);
      Assert (Shaping.Results.Is_Success (Status), "single substitution lookup");
      Assert (Shaping.Internal.Glyph_Buffers.Glyph_At (Buffer, 1).ID = 77,
              "single substitution replacement");
      Status :=
        Shaping.Internal.Lookup_Kernel.Apply_Single_Adjustment
          (Buffer => Buffer,
           Index => 1,
           X_Advance => 10,
           Y_Advance => 0,
           X_Offset => 2,
           Y_Offset => 0,
           Budget => Budget,
           Workspace => Workspace);
      Assert (Shaping.Results.Is_Success (Status), "single adjustment lookup");
      Assert (Shaping.Internal.Glyph_Buffers.Glyph_At (Buffer, 1).X_Advance = 10,
              "single adjustment advance");
      Assert (Shaping.Internal.Operation_Budgets.Consumed (Budget) = 2,
              "lookup budget consumption");

      Before_Glyph := Shaping.Internal.Glyph_Buffers.Glyph_At (Buffer, 1);
      Tiny_Budget := Shaping.Internal.Operation_Budgets.Create (0);
      Status :=
        Shaping.Internal.Lookup_Kernel.Apply_Single_Substitution
          (Buffer => Buffer,
           Index => 1,
           Replacement => 88,
           Budget => Tiny_Budget,
           Workspace => Workspace);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Resource_Limit_Exceeded,
              "lookup budget failure");
      Assert (Shaping.Internal.Glyph_Buffers.Glyph_At (Buffer, 1).ID = Before_Glyph.ID,
              "lookup budget failure leaves glyph unchanged");

      Status :=
        Shaping.Internal.Attachments.Attach
          (Buffer => Buffer,
           Child => 2,
           Parent => 1,
           Workspace => Workspace);
      Assert (Shaping.Results.Is_Success (Status), "attachment setup");
      Status := Shaping.Internal.Attachments.Validate_Chains (Buffer);
      Assert (Shaping.Results.Is_Success (Status), "attachment validation succeeds");
      Status :=
        Shaping.Internal.Attachments.Attach
          (Buffer => Buffer,
           Child => 1,
           Parent => 2,
           Workspace => Workspace);
      Assert (Shaping.Results.Is_Success (Status), "attachment cycle setup");
      Status := Shaping.Internal.Attachments.Validate_Chains (Buffer);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Resource_Limit_Exceeded,
              "attachment cycle is rejected");
   end;

   declare
      Diagnostics : Shaping.Diagnostics.Diagnostic_Buffer;
      Context_Diagnostic : Shaping.Diagnostics.Diagnostic;
      Trace : Shaping.Tracing.Trace_Buffer;
      Plan : Shaping.Plans.Shaping_Plan;
   begin
      Shaping.Diagnostics.Reset (Diagnostics);
      Status :=
        Shaping.Diagnostics.Append
          (Buffer => Diagnostics,
           Item => Shaping.Diagnostics.Create
             (1, Shaping.Errors.Warning, Shaping.Diagnostics.Shaping_Run, Shaping.Errors.Ok));
      Assert (Shaping.Results.Is_Success (Status), "diagnostic append succeeds");
      Assert (Shaping.Diagnostics.Count (Diagnostics) = 1, "diagnostic count is bounded");
      Assert (Shaping.Diagnostics.ID (Shaping.Diagnostics.Diagnostic_At (Diagnostics, 1)) = 1,
              "diagnostic id is retained");
      Shaping.Diagnostics.Append_Checked
        (Buffer => Diagnostics,
         Item => Shaping.Diagnostics.Create
           (2, Shaping.Errors.Information, Shaping.Diagnostics.Definitions, Shaping.Errors.Ok),
         Status => Status);
      Assert (Shaping.Results.Is_Success (Status), "checked diagnostic append succeeds");
      Assert (Shaping.Diagnostics.Count (Diagnostics) = 2,
              "checked diagnostic count is bounded");
      Assert (Shaping.Diagnostics.ID (Shaping.Diagnostics.Diagnostic_At (Diagnostics, 2)) = 2,
              "checked diagnostic id is retained");
      Assert
         (not Shaping.Diagnostics.Has_Table_Tag
            (Shaping.Diagnostics.Diagnostic_At (Diagnostics, 1)),
         "diagnostic table tag is optional");
      Assert
        (not Shaping.Diagnostics.Has_Source_Range
           (Shaping.Diagnostics.Diagnostic_At (Diagnostics, 1)),
         "diagnostic source range is optional");
      Context_Diagnostic :=
        Shaping.Diagnostics.Create_With_Context
          (ID => 2,
           Level => Shaping.Errors.Error,
           Area => Shaping.Diagnostics.OpenType,
           Code => Shaping.Errors.Malformed_Font,
           Table_Tag => Shaping.Tags.Make ('G', 'S', 'U', 'B'),
           Source_First => 12,
           Source_Last => 31);
      Assert (Shaping.Diagnostics.Has_Table_Tag (Context_Diagnostic),
              "diagnostic context carries table tag");
      Assert
        (Shaping.Diagnostics.Table_Tag_Of (Context_Diagnostic)
         = Shaping.Tags.Make ('G', 'S', 'U', 'B'),
         "diagnostic context table tag is retained");
      Assert (Shaping.Diagnostics.Has_Source_Range (Context_Diagnostic),
              "diagnostic context carries source range");
      Assert (Shaping.Diagnostics.Source_First_Of (Context_Diagnostic) = 12,
              "diagnostic source first is retained");
      Assert (Shaping.Diagnostics.Source_Last_Of (Context_Diagnostic) = 31,
              "diagnostic source last is retained");
      Assert (Shaping.Diagnostics.Image (Shaping.Diagnostics.Core) = "core",
              "core subsystem image");
      Assert (Shaping.Diagnostics.Image (Shaping.Diagnostics.Unicode) = "unicode",
              "unicode subsystem image");
      Assert (Shaping.Diagnostics.Image (Shaping.Diagnostics.Containers) = "containers",
              "containers subsystem image");
      Assert (Shaping.Diagnostics.Image (Shaping.Diagnostics.OpenType) = "opentype",
              "opentype subsystem image");
      Assert (Shaping.Diagnostics.Image (Shaping.Diagnostics.Shaping_Run) = "shaping-run",
              "shaping run subsystem image");
      Assert (Shaping.Diagnostics.Image (Shaping.Diagnostics.Subsetting) = "subsetting",
              "subsetting subsystem image");
      Assert (Shaping.Diagnostics.Image (Shaping.Diagnostics.Definitions) = "definitions",
              "definitions subsystem image");
      Assert (Shaping.Diagnostics.Image (Shaping.Diagnostics.Generation) = "generation",
              "generation subsystem image");
      Assert (Shaping.Diagnostics.Image (Shaping.Diagnostics.Release) = "release",
              "release subsystem image");
      Shaping.Diagnostics.Reset (Diagnostics);
      for Diagnostic_Index in 1 .. Shaping.Diagnostics.Max_Diagnostics loop
         Status :=
           Shaping.Diagnostics.Append
             (Buffer => Diagnostics,
              Item => Shaping.Diagnostics.Create
                (Shaping.Diagnostics.Diagnostic_ID (Diagnostic_Index),
                 Shaping.Errors.Information,
                 Shaping.Diagnostics.Core,
                 Shaping.Errors.Ok));
         Assert (Shaping.Results.Is_Success (Status), "diagnostic fills bounded storage");
      end loop;
      Status :=
        Shaping.Diagnostics.Append
          (Buffer => Diagnostics,
           Item => Shaping.Diagnostics.Create
             (99, Shaping.Errors.Warning, Shaping.Diagnostics.Core, Shaping.Errors.Ok));
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "diagnostic capacity failure");

      Shaping.Tracing.Reset (Trace);
      Status :=
        Shaping.Tracing.Append
          (Buffer => Trace,
           Family => Shaping.Tracing.Operation_Lifecycle,
           ID => 9_001);
      Assert (Shaping.Results.Is_Success (Status), "trace append succeeds");
      Status :=
        Shaping.Tracing.Append
          (Buffer => Trace,
           Family => Shaping.Tracing.Buffer_Mutation,
           ID => 9_002);
      Assert (Shaping.Results.Is_Success (Status), "trace mutation append succeeds");
      Shaping.Tracing.Append_Checked
        (Buffer => Trace,
         Family => Shaping.Tracing.Resource_Accounting,
         ID => 9_003,
         Status => Status);
      Assert (Shaping.Results.Is_Success (Status), "checked trace append succeeds");
      Assert (Shaping.Tracing.Count (Trace) = 3, "trace count is bounded");
      Assert (Shaping.Tracing.Family_At (Trace, 2) = Shaping.Tracing.Buffer_Mutation,
              "trace family is retained");
      Assert (Shaping.Tracing.ID_At (Trace, 1) = 9_001, "trace id is retained");
      Assert (Shaping.Tracing.ID_At (Trace, 2) = 9_002, "second trace id is retained");
      Assert (Shaping.Tracing.ID_At (Trace, 3) = 9_003, "checked trace id is retained");
      Assert (Shaping.Tracing.ID_At (Trace, 4) = 0, "out-of-range trace id is zero");
      Assert (Shaping.Tracing.Image (Shaping.Tracing.None) = "none",
              "trace none level image");
      Assert (Shaping.Tracing.Image (Shaping.Tracing.Operations) = "operations",
              "trace operations level image");
      Assert (Shaping.Tracing.Image (Shaping.Tracing.Stages) = "stages",
              "trace stages level image");
      Assert (Shaping.Tracing.Image (Shaping.Tracing.Lookups) = "lookups",
              "trace lookups level image");
      Assert (Shaping.Tracing.Image (Shaping.Tracing.Mutations) = "mutations",
              "trace mutations level image");
      Assert (Shaping.Tracing.Image (Shaping.Tracing.Full) = "full",
              "trace full level image");
      Assert
        (Shaping.Tracing.Image (Shaping.Tracing.Operation_Lifecycle)
         = "operation-lifecycle",
         "operation lifecycle trace image");
      Assert (Shaping.Tracing.Image (Shaping.Tracing.Plan_Selection) = "plan-selection",
              "plan selection trace image");
      Assert (Shaping.Tracing.Image (Shaping.Tracing.Normalization) = "normalization",
              "normalization trace image");
      Assert
        (Shaping.Tracing.Image (Shaping.Tracing.Category_Assignment)
         = "category-assignment",
         "category assignment trace image");
      Assert
        (Shaping.Tracing.Image (Shaping.Tracing.Syllable_Recognition)
         = "syllable-recognition",
         "syllable recognition trace image");
      Assert (Shaping.Tracing.Image (Shaping.Tracing.Pipeline_Stage) = "pipeline-stage",
              "pipeline stage trace image");
      Assert
        (Shaping.Tracing.Image (Shaping.Tracing.Feature_Scheduling)
         = "feature-scheduling",
         "feature scheduling trace image");
      Assert (Shaping.Tracing.Image (Shaping.Tracing.Lookup_Matching) = "lookup-matching",
              "lookup matching trace image");
      Assert (Shaping.Tracing.Image (Shaping.Tracing.Buffer_Mutation) = "buffer-mutation",
              "buffer mutation trace image");
      Assert (Shaping.Tracing.Image (Shaping.Tracing.Positioning) = "positioning",
              "positioning trace image");
      Assert
        (Shaping.Tracing.Image (Shaping.Tracing.Attachment_Resolution)
         = "attachment-resolution",
         "attachment resolution trace image");
      Assert
        (Shaping.Tracing.Image (Shaping.Tracing.Compatibility_Rule)
         = "compatibility-rule",
         "compatibility rule trace image");
      Assert
        (Shaping.Tracing.Image (Shaping.Tracing.Resource_Accounting)
         = "resource-accounting",
         "resource accounting trace image");
      Assert
        (Shaping.Tracing.Image (Shaping.Tracing.Subsetting_Closure)
         = "subsetting-closure",
         "subsetting closure trace image");
      Assert
        (Shaping.Tracing.Image (Shaping.Tracing.WOFF_Reconstruction)
         = "woff-reconstruction",
         "woff reconstruction trace image");
      Assert (Shaping.Tracing.Image (Shaping.Tracing.Color_Traversal) = "color-traversal",
              "color traversal trace image");
      Shaping.Tracing.Reset (Trace);
      for Event_Index in 1 .. Shaping.Tracing.Max_Trace_Events loop
         Status :=
           Shaping.Tracing.Append
             (Buffer => Trace,
              Family => Shaping.Tracing.Lookup_Matching);
         Assert (Shaping.Results.Is_Success (Status), "trace fills bounded storage");
      end loop;
      Status :=
        Shaping.Tracing.Append
          (Buffer => Trace,
           Family => Shaping.Tracing.Lookup_Matching);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "trace capacity failure");

      Plan :=
        Shaping.Plans.Create
          (Font => Font,
           Script => Shaping.Scripts.Latin_Script,
           Language => Shaping.Languages.Default_Language,
           Text_Direction => Shaping.Right_To_Left,
           Active_Features => Shaping.Features.Empty);
      Assert (Shaping.Plans.Text_Direction (Plan) = Shaping.Right_To_Left,
              "plan stores direction");
      Assert (Shaping.Plans.Script (Plan) = Shaping.Scripts.Latin_Script,
              "plan stores script");
      Assert (Shaping.Plans.Language (Plan) = Shaping.Languages.Default_Language,
              "plan stores language");
   end;

   Status :=
     Shaping.Internal.Synthetic_SFNT.Build_Single_Table
       (Output => View_Owned_Data'Unchecked_Access,
       Table_Tag => 16#6865_6164#,
       Payload => Payload,
       Written => Written);
   Assert (Shaping.Results.Is_Success (Status), "retained table-view sfnt builds");
   Status :=
     Shaping.Faces.From_Owned_Bytes
       (View_Owned_Data'Unchecked_Access, View_Face);
   Assert (Shaping.Results.Is_Success (Status), "table-view face validates");
   Status := Shaping.Faces.Table (View_Face, 0, 1, Table_Info);
   Assert (Shaping.Results.Is_Success (Status), "table-view metadata succeeds");
   Assert (Shaping.Faces.Original_Length (Table_Info) = 4, "sfnt face original table length");
   Assert (Shaping.Faces.Transformed_Length (Table_Info) = 4, "sfnt face transformed table length");
   Assert (Shaping.Faces.Transform_Version (Table_Info) = 0, "sfnt face transform version");
   Assert (not Shaping.Faces.Is_Compressed (Table_Info), "sfnt face table is not compressed");
   Assert (not Shaping.Faces.Is_Transformed (Table_Info), "sfnt face table is not transformed");
   Status := Shaping.Faces.Table_Data (View_Face, Table_Info, Table_View);
   Assert (Shaping.Results.Is_Success (Status), "retained table view creation");
   declare
      Reconstructed_Table : Shaping.Byte_Array (1 .. 4) := [others => 0];
      Written : Natural;
   begin
      Status := Shaping.Faces.Reconstruct_Table_Data (View_Face, Table_Info, Reconstructed_Table, Written);
      Assert (Shaping.Results.Is_Success (Status), "retained sfnt face table reconstructs");
      Assert (Written = 4, "retained sfnt face reconstructed table length");
      Assert (Reconstructed_Table = Payload, "retained sfnt face reconstructed payload");
   end;
   View_Face := Shaping.Faces.Empty;
   Assert (not Shaping.Faces.Is_Valid (View_Face), "table-view source face cleared");
   View_Owned_Data (31) := 16#00#;
   Status := Shaping.Faces.Read_Byte (Table_View, 2, Byte_Value);
   Assert (Shaping.Results.Is_Success (Status), "retained table view read succeeds");
   Assert (Byte_Value = 16#56#, "owned table view retains face bytes");

   Status :=
     Shaping.Internal.Synthetic_SFNT.Build_Single_Table
       (Output => Font_Data'Unchecked_Access,
        Table_Tag => 16#6865_6164#,
        Payload => Payload,
        Written => Written);
   Assert (Shaping.Results.Is_Success (Status), "synthetic sfnt builds");
   Assert (Written = 32, "synthetic sfnt length");

   Status := Shaping.Faces.From_Owned_Bytes (Font_Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Is_Success (Status), "sfnt face validation succeeds");
   Assert (Shaping.Faces.Is_Valid (Face), "validated face is marked valid");
   Assert (Shaping.Faces.Source_Length (Face) = 32, "sfnt source length");
   Status := Shaping.Faces.Read_Source_Byte (Face, 31, Byte_Value);
   Assert (Shaping.Results.Is_Success (Status), "source byte read succeeds");
   Assert (Byte_Value = 16#78#, "source byte read value");
   Status := Shaping.Faces.Read_Source_Byte (Face, 32, Byte_Value);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "out-of-bounds source byte read fails");
   Assert (Byte_Value = 0, "failed source byte read clears output");
   Status := Shaping.Faces.Fingerprints.SHA256 (Face, Fingerprint);
   Assert (Shaping.Results.Is_Success (Status), "face fingerprint succeeds");
   Status := Shaping.Faces.Fingerprints.SHA256 (Face, Second_Fingerprint);
   Assert (Shaping.Results.Is_Success (Status), "second face fingerprint succeeds");
   Assert (Fingerprint = Second_Fingerprint, "face fingerprint is deterministic");
   Assert (Fingerprint /= [1 .. 32 => 0], "face fingerprint is nonzero");
   Assert (Shaping.Faces.Container (Face) = Shaping.Containers.SFNT_Format,
           "sfnt container format");
   Assert (Shaping.Faces.Container_Image (Face) = "SFNT",
           "sfnt face container image");
   Assert (Shaping.Containers.Is_Raw_SFNT (Shaping.Faces.Container (Face)),
           "sfnt container is raw sfnt");
   Assert (not Shaping.Containers.Is_Web_Font (Shaping.Faces.Container (Face)),
           "sfnt container is not web font");
   Assert (Shaping.Containers.Is_Collection (Shaping.Containers.TTC_Format),
           "ttc container is collection");
   Assert (Shaping.Containers.Is_Web_Font (Shaping.Containers.WOFF2_Format),
           "woff2 container is web font");
   Assert (Shaping.Containers.Image (Shaping.Containers.SFNT_Format) = "SFNT",
           "sfnt container image");
   Assert (Shaping.Containers.Image (Shaping.Containers.TTC_Format) = "TTC",
           "ttc container image");
   Assert (Shaping.Containers.Image (Shaping.Containers.OTC_Format) = "OTC",
           "otc container image");
   Assert (Shaping.Containers.Image (Shaping.Containers.WOFF_Format) = "WOFF",
           "woff container image");
   Assert (Shaping.Containers.Image (Shaping.Containers.WOFF2_Format) = "WOFF2",
           "woff2 container image");
   Assert (not Shaping.Faces.Is_Collection (Face), "sfnt is not collection");
   Assert (Shaping.Faces.Face_Count (Face) = 1, "sfnt face count");
   Assert (Shaping.Faces.First_Table_Count (Face) = 1, "sfnt table count");
   Status := Shaping.Faces.Table_Count (Face, 0, Count);
   Assert (Shaping.Results.Is_Success (Status), "public table count succeeds");
   Assert (Count = 1, "public table count");
   Assert (not Shaping.Containers.WOFF.Is_Inspected (Shaping.Containers.WOFF.Not_Inspected),
           "WOFF not-inspected status is not inspected");
   Assert (Shaping.Containers.WOFF.Is_Valid (Shaping.Containers.WOFF.Structurally_Valid),
           "WOFF valid status is valid");
   Assert (Shaping.Containers.WOFF.Is_Invalid (Shaping.Containers.WOFF.Structurally_Invalid),
           "WOFF invalid status is invalid");
   Assert (Shaping.Containers.WOFF.Image (Shaping.Containers.WOFF.Not_Inspected) = "not-inspected",
           "WOFF not-inspected status image");
   Assert (Shaping.Containers.WOFF.Image (Shaping.Containers.WOFF.Structurally_Valid) = "structurally-valid",
           "WOFF valid status image");
   Assert (Shaping.Containers.WOFF.Image (Shaping.Containers.WOFF.Structurally_Invalid) = "structurally-invalid",
           "WOFF invalid status image");
   Assert (not Shaping.Containers.WOFF2.Is_Inspected (Shaping.Containers.WOFF2.Not_Inspected),
           "WOFF2 not-inspected status is not inspected");
   Assert (Shaping.Containers.WOFF2.Is_Valid (Shaping.Containers.WOFF2.Structurally_Valid),
           "WOFF2 valid status is valid");
   Assert (Shaping.Containers.WOFF2.Is_Invalid (Shaping.Containers.WOFF2.Structurally_Invalid),
           "WOFF2 invalid status is invalid");
   Assert (Shaping.Containers.WOFF2.Image (Shaping.Containers.WOFF2.Not_Inspected) = "not-inspected",
           "WOFF2 not-inspected status image");
   Assert (Shaping.Containers.WOFF2.Image (Shaping.Containers.WOFF2.Structurally_Valid) = "structurally-valid",
           "WOFF2 valid status image");
   Assert (Shaping.Containers.WOFF2.Image (Shaping.Containers.WOFF2.Structurally_Invalid) = "structurally-invalid",
           "WOFF2 invalid status image");

   declare
      Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
        Shaping.Internal.Byte_Writers.Create (WOFF_Data'Unchecked_Access);
   begin
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#774F_4646#);
      Assert (Shaping.Results.Is_Success (Status), "woff signature");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0001_0000#);
      Assert (Shaping.Results.Is_Success (Status), "woff flavor");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 68);
      Assert (Shaping.Results.Is_Success (Status), "woff length");
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
      Assert (Shaping.Results.Is_Success (Status), "woff table count");
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "woff reserved");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 32);
      Assert (Shaping.Results.Is_Success (Status), "woff total sfnt size");
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "woff major version");
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "woff minor version");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "woff meta offset");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "woff meta length");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "woff meta original length");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "woff private offset");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "woff private length");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#6865_6164#);
      Assert (Shaping.Results.Is_Success (Status), "woff table tag");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 64);
      Assert (Shaping.Results.Is_Success (Status), "woff table offset");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 4);
      Assert (Shaping.Results.Is_Success (Status), "woff compressed length");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 4);
      Assert (Shaping.Results.Is_Success (Status), "woff original length");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#1234_5678#);
      Assert (Shaping.Results.Is_Success (Status), "woff checksum");
      Status := Shaping.Internal.Byte_Writers.Write_Bytes (Writer, Payload);
      Assert (Shaping.Results.Is_Success (Status), "woff payload");
      Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 68, "woff fixture length");
   end;

   Status :=
     Shaping.Containers.WOFF.Validate_Bytes
       (WOFF_Data'Unchecked_Access, Public_WOFF_Status, Public_Table_Count);
   Assert (Shaping.Results.Is_Success (Status), "public woff byte validation succeeds");
   Assert (Public_WOFF_Status = Shaping.Containers.WOFF.Structurally_Valid,
           "public woff byte validation status");
   Assert (Public_Table_Count = 1, "public woff table count");
   Status :=
     Shaping.Containers.WOFF.Header
       (WOFF_Data'Unchecked_Access, Public_WOFF_Header);
   Assert (Shaping.Results.Is_Success (Status), "public woff header metadata succeeds");
   Assert (Shaping.Containers.WOFF.Flavor (Public_WOFF_Header) = 16#0001_0000#,
           "public woff header flavor");
   Assert (Shaping.Containers.WOFF.Flavor_Category (Public_WOFF_Header) =
           Shaping.Containers.WOFF.TrueType_Flavor,
           "public woff header flavor category");
   Assert (Shaping.Containers.WOFF.Is_TrueType (Shaping.Containers.WOFF.Flavor (Public_WOFF_Header)),
           "public woff truetype predicate");
   Assert (Shaping.Containers.WOFF.Classify_Flavor (16#4F54_544F#) =
           Shaping.Containers.WOFF.CFF_Flavor,
           "public woff cff flavor category");
   Assert (not Shaping.Containers.WOFF.Is_CFF2 (16#4F54_544F#),
           "public woff cff2 is not inferred from otto");
   Assert (Shaping.Containers.WOFF.Classify_Flavor (16#4346_4632#) =
           Shaping.Containers.WOFF.Unknown_Flavor,
           "public woff unknown cff2 tag flavor category");
   Assert (Shaping.Containers.WOFF.Image (Shaping.Containers.WOFF.TrueType_Flavor) = "truetype",
           "public woff truetype flavor image");
   Assert (Shaping.Containers.WOFF.Image (Shaping.Containers.WOFF.CFF_Flavor) = "cff",
           "public woff cff flavor image");
   Assert (Shaping.Containers.WOFF.Image (Shaping.Containers.WOFF.CFF2_Flavor) = "cff2",
           "public woff cff2 flavor image");
   Assert (Shaping.Containers.WOFF.Image (Shaping.Containers.WOFF.Unknown_Flavor) = "unknown",
           "public woff unknown flavor image");
   Assert (Shaping.Containers.WOFF.Declared_Length (Public_WOFF_Header) = 68,
           "public woff declared length");
   Assert (Shaping.Containers.WOFF.Table_Count (Public_WOFF_Header) = 1,
           "public woff header table count");
   Assert (Shaping.Containers.WOFF.Total_SFNT_Size (Public_WOFF_Header) = 32,
           "public woff total sfnt size");
   Status :=
     Shaping.Containers.WOFF.Table
       (WOFF_Data'Unchecked_Access, 1, Public_WOFF_Table);
   Assert (Shaping.Results.Is_Success (Status), "public woff table metadata succeeds");
   Assert (Shaping.Tags.Image (Shaping.Tags.Tag_Value (Shaping.Containers.WOFF.Tag (Public_WOFF_Table))) = "head",
           "public woff table tag");
   Assert (Shaping.Containers.WOFF.Offset (Public_WOFF_Table) = 64,
           "public woff table payload offset");
   Assert (Shaping.Containers.WOFF.Length (Public_WOFF_Table) = 4,
           "public woff compressed table length");
   Assert (Shaping.Containers.WOFF.Original_Length (Public_WOFF_Table) = 4,
           "public woff original table length");
   Assert (not Shaping.Containers.WOFF.Is_Compressed (Public_WOFF_Table),
           "public woff direct table is not compressed");
   Assert (Shaping.Containers.WOFF.Has_Readable_Table_Data (Public_WOFF_Table),
           "public woff direct table is readable");
   Assert (Shaping.Containers.WOFF.Checksum (Public_WOFF_Table) = 16#1234_5678#,
           "public woff checksum");
   Status :=
     Shaping.Containers.WOFF.Read_Table_Byte
       (WOFF_Data'Unchecked_Access, Public_WOFF_Table, 0, Byte_Value);
   Assert (Shaping.Results.Is_Success (Status), "public woff table byte read succeeds");
   Assert (Byte_Value = 16#12#, "public woff first table byte");
   Status :=
     Shaping.Containers.WOFF.Read_Table_Byte
       (WOFF_Data'Unchecked_Access, Public_WOFF_Table, 4, Byte_Value);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
           "public woff table byte read rejects range");
   Assert (Byte_Value = 0, "public woff table byte failure clears value");
   declare
      Original_WOFF_Table : constant Shaping.Containers.WOFF.Table_Info := Public_WOFF_Table;
      WOFF_With_Compressed_Table : aliased Shaping.Byte_Array := WOFF_Data;
   begin
      WOFF_With_Compressed_Table (60) := 6;
      Status :=
        Shaping.Containers.WOFF.Read_Table_Byte
          (WOFF_With_Compressed_Table'Unchecked_Access, Original_WOFF_Table, 0, Byte_Value);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "public woff table byte read rejects stale metadata");
      Assert (Byte_Value = 0, "public woff stale table byte read clears value");
      Status :=
        Shaping.Containers.WOFF.Table
          (WOFF_With_Compressed_Table'Unchecked_Access, 1, Public_WOFF_Table);
      Assert (Shaping.Results.Is_Success (Status), "public woff compressed table metadata succeeds");
      Assert (Shaping.Containers.WOFF.Length (Public_WOFF_Table) = 4,
              "public woff compressed table metadata length");
      Assert (Shaping.Containers.WOFF.Original_Length (Public_WOFF_Table) = 6,
              "public woff compressed table metadata original length");
      Assert (Shaping.Containers.WOFF.Is_Compressed (Public_WOFF_Table),
              "public woff compressed table predicate");
      Assert (not Shaping.Containers.WOFF.Has_Readable_Table_Data (Public_WOFF_Table),
              "public woff compressed table is not readable");
      Status :=
        Shaping.Containers.WOFF.Read_Table_Byte
          (WOFF_With_Compressed_Table'Unchecked_Access, Public_WOFF_Table, 0, Byte_Value);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Unsupported_Format,
              "public woff table byte read rejects compressed table");
   end;
   declare
      Source_Table : constant Zlib.Byte_Array (0 .. 63) := [others => 16#41#];
      Compression_Status : Zlib.Status_Code;
      Compressed_Table : constant Zlib.Byte_Array :=
        Zlib.Deflate (Source_Table, Zlib.Auto, Compression_Status);
      Padded_Length : constant Natural :=
        ((Compressed_Table'Length + 3) / 4) * 4;
      WOFF_With_Compressed_Table : aliased Shaping.Byte_Array :=
        [1 .. 64 + Padded_Length => 0];
      Reconstructed_Table : Shaping.Byte_Array (1 .. 64) := [others => 0];
      Short_Reconstructed_Table : Shaping.Byte_Array (1 .. 63) := [others => 0];
      Written : Natural;
      Writer : Shaping.Internal.Byte_Writers.Byte_Writer;
   begin
      Assert (Compression_Status = Zlib.Ok, "woff compressed table fixture deflates");
      Assert (Compressed_Table'Length < Source_Table'Length, "woff compressed table fixture is smaller");
      Writer :=
        Shaping.Internal.Byte_Writers.Create (WOFF_With_Compressed_Table'Unchecked_Access);
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#774F_4646#);
      Assert (Shaping.Results.Is_Success (Status), "compressed woff signature writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0001_0000#);
      Assert (Shaping.Results.Is_Success (Status), "compressed woff flavor writes");
      Status :=
        Shaping.Internal.Byte_Writers.Write_U32_BE
          (Writer, Interfaces.Unsigned_32 (WOFF_With_Compressed_Table'Length));
      Assert (Shaping.Results.Is_Success (Status), "compressed woff length writes");
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
      Assert (Shaping.Results.Is_Success (Status), "compressed woff table count writes");
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "compressed woff reserved writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 92);
      Assert (Shaping.Results.Is_Success (Status), "compressed woff sfnt length writes");
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
      Assert (Shaping.Results.Is_Success (Status), "compressed woff major version writes");
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "compressed woff minor version writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "compressed woff metadata offset writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "compressed woff metadata length writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "compressed woff metadata original length writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "compressed woff private offset writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "compressed woff private length writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#6865_6164#);
      Assert (Shaping.Results.Is_Success (Status), "compressed woff table tag writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 64);
      Assert (Shaping.Results.Is_Success (Status), "compressed woff table offset writes");
      Status :=
        Shaping.Internal.Byte_Writers.Write_U32_BE
          (Writer, Interfaces.Unsigned_32 (Compressed_Table'Length));
      Assert (Shaping.Results.Is_Success (Status), "compressed woff table length writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 64);
      Assert (Shaping.Results.Is_Success (Status), "compressed woff table original length writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#4141_4141#);
      Assert (Shaping.Results.Is_Success (Status), "compressed woff table checksum writes");

      for Index in Compressed_Table'Range loop
         WOFF_With_Compressed_Table (65 + Index - Compressed_Table'First) :=
           Shaping.Byte (Compressed_Table (Index));
      end loop;

      Status :=
        Shaping.Containers.WOFF.Table
          (WOFF_With_Compressed_Table'Unchecked_Access, 1, Public_WOFF_Table);
      Assert (Shaping.Results.Is_Success (Status), "public woff compressed table reads");
      Assert (Shaping.Containers.WOFF.Is_Compressed (Public_WOFF_Table),
              "public woff compressed table is compressed");
      Status :=
        Shaping.Containers.WOFF.Reconstruction.Reconstruct_Table
          (WOFF_With_Compressed_Table'Unchecked_Access,
           Public_WOFF_Table,
           Reconstructed_Table,
           Written);
      Assert (Shaping.Results.Is_Success (Status), "woff compressed table reconstructs");
      Assert (Written = Source_Table'Length, "woff compressed table reconstructed length");
      for Index in Source_Table'Range loop
         Assert (Reconstructed_Table (Reconstructed_Table'First + Index - Source_Table'First) =
                 Shaping.Byte (Source_Table (Index)),
                 "woff compressed table reconstructed byte");
      end loop;

      Status :=
        Shaping.Containers.WOFF.Reconstruction.Reconstruct_Table
          (WOFF_With_Compressed_Table'Unchecked_Access,
           Public_WOFF_Table,
           Short_Reconstructed_Table,
           Written);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "woff compressed table reconstruct rejects short output");
      Assert (Written = 0, "woff compressed table short output clears written");

      declare
         Original_WOFF_Table : constant Shaping.Containers.WOFF.Table_Info := Public_WOFF_Table;
         Mutated_WOFF : aliased Shaping.Byte_Array := WOFF_With_Compressed_Table;
      begin
         Mutated_WOFF (57) := Shaping.Byte (Compressed_Table'Length + 1);
         Status :=
           Shaping.Containers.WOFF.Reconstruction.Reconstruct_Table
             (Mutated_WOFF'Unchecked_Access,
              Original_WOFF_Table,
              Reconstructed_Table,
              Written);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
                 "woff compressed table reconstruct rejects stale metadata");
      end;

      declare
         Broken_WOFF : aliased Shaping.Byte_Array := WOFF_With_Compressed_Table;
      begin
         Broken_WOFF (64 + Compressed_Table'Length) :=
           Broken_WOFF (64 + Compressed_Table'Length) xor 16#01#;
         Status :=
           Shaping.Containers.WOFF.Table
             (Broken_WOFF'Unchecked_Access, 1, Public_WOFF_Table);
         Assert (Shaping.Results.Is_Success (Status), "broken compressed woff still validates structurally");
         Status :=
           Shaping.Containers.WOFF.Reconstruction.Reconstruct_Table
             (Broken_WOFF'Unchecked_Access,
              Public_WOFF_Table,
              Reconstructed_Table,
              Written);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
                 "woff compressed table reconstruct rejects malformed stream");
      end;
   end;
   Status :=
     Shaping.Containers.WOFF.Find_Table
       (WOFF_Data'Unchecked_Access, Head_Tag, Public_WOFF_Table);
   Assert (Shaping.Results.Is_Success (Status), "public woff find table succeeds");
   Assert (Shaping.Containers.WOFF.Checksum (Public_WOFF_Table) = 16#1234_5678#,
           "public woff find table checksum");
   Assert (Shaping.Containers.WOFF.Contains_Table (WOFF_Data'Unchecked_Access, Head_Tag),
           "public woff contains head");
   Status :=
     Shaping.Containers.WOFF.Find_Table
       (WOFF_Data'Unchecked_Access, Shaping.Tags.Table_GDEF, Public_WOFF_Table);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
           "public woff find table rejects missing tag");
   Assert (not Shaping.Containers.WOFF.Has_Readable_Table_Data (Public_WOFF_Table),
           "public woff cleared table is not readable");
   Assert (not Shaping.Containers.WOFF.Contains_Table (WOFF_Data'Unchecked_Access, Shaping.Tags.Table_GDEF),
           "public woff does not contain gdef");
   Assert (Shaping.Containers.WOFF.Checksum (Public_WOFF_Table) = 0,
           "public woff missing tag clears checksum");
   Status :=
     Shaping.Containers.WOFF.Metadata_Block
       (WOFF_Data'Unchecked_Access, Public_WOFF_Block);
   Assert (Shaping.Results.Is_Success (Status), "public woff metadata block query succeeds");
   Assert (not Shaping.Containers.WOFF.Is_Present (Public_WOFF_Block),
           "public woff metadata block absent");
   Assert (not Shaping.Containers.WOFF.Is_Compressed (Public_WOFF_Block),
           "public woff absent metadata block not compressed");
   Status :=
     Shaping.Containers.WOFF.Private_Block
       (WOFF_Data'Unchecked_Access, Public_WOFF_Block);
   Assert (Shaping.Results.Is_Success (Status), "public woff private block query succeeds");
   Assert (not Shaping.Containers.WOFF.Is_Present (Public_WOFF_Block),
           "public woff private block absent");
   Assert (not Shaping.Containers.WOFF.Is_Compressed (Public_WOFF_Block),
           "public woff absent private block not compressed");
   declare
      WOFF_With_Metadata : aliased Shaping.Byte_Array := [1 .. 72 => 0];
   begin
      WOFF_With_Metadata (1 .. 68) := WOFF_Data;
      WOFF_With_Metadata (12) := 72;
      WOFF_With_Metadata (28) := 68;
      WOFF_With_Metadata (32) := 4;
      WOFF_With_Metadata (36) := 4;
      WOFF_With_Metadata (69 .. 72) := [16#41#, 16#42#, 16#43#, 16#44#];
      Status :=
        Shaping.Containers.WOFF.Metadata_Block
          (WOFF_With_Metadata'Unchecked_Access, Public_WOFF_Block);
      Assert (Shaping.Results.Is_Success (Status), "public woff metadata block present succeeds");
      Assert (Shaping.Containers.WOFF.Is_Present (Public_WOFF_Block),
              "public woff metadata block present");
      Assert (Shaping.Containers.WOFF.Offset (Public_WOFF_Block) = 68,
              "public woff metadata block offset");
      Assert (Shaping.Containers.WOFF.Length (Public_WOFF_Block) = 4,
              "public woff metadata block length");
      Assert (Shaping.Containers.WOFF.Original_Length (Public_WOFF_Block) = 4,
              "public woff metadata block original length");
      Assert (not Shaping.Containers.WOFF.Is_Compressed (Public_WOFF_Block),
              "public woff metadata block not compressed");
      Status :=
        Shaping.Containers.WOFF.Read_Block_Byte
          (WOFF_With_Metadata'Unchecked_Access, Public_WOFF_Block, 1, Byte_Value);
      Assert (Shaping.Results.Is_Success (Status), "public woff metadata byte read succeeds");
      Assert (Byte_Value = 16#42#, "public woff metadata byte value");
      declare
         Original_WOFF_Block : constant Shaping.Containers.WOFF.Block_Info := Public_WOFF_Block;
         WOFF_With_Changed_Metadata : aliased Shaping.Byte_Array := WOFF_With_Metadata;
      begin
         WOFF_With_Changed_Metadata (36) := 5;
         Status :=
           Shaping.Containers.WOFF.Read_Block_Byte
             (WOFF_With_Changed_Metadata'Unchecked_Access, Original_WOFF_Block, 0, Byte_Value);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
                 "public woff metadata byte read rejects stale block metadata");
         Assert (Byte_Value = 0, "public woff stale metadata byte read clears value");
      end;
      Status :=
        Shaping.Containers.WOFF.Read_Block_Byte
          (WOFF_With_Metadata'Unchecked_Access, Public_WOFF_Block, 4, Byte_Value);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "public woff metadata byte read rejects range");
      Assert (Byte_Value = 0, "public woff metadata byte read clears value");
   end;
   declare
      Source_Metadata : constant Zlib.Byte_Array (0 .. 63) := [others => 16#42#];
      Compression_Status : Zlib.Status_Code;
      Compressed_Metadata : constant Zlib.Byte_Array :=
        Zlib.Deflate (Source_Metadata, Zlib.Auto, Compression_Status);
      Padded_Length : constant Natural :=
        ((Compressed_Metadata'Length + 3) / 4) * 4;
      WOFF_With_Compressed_Metadata : aliased Shaping.Byte_Array :=
        [1 .. 68 + Padded_Length => 0];
      Reconstructed_Metadata : Shaping.Byte_Array (1 .. 64) := [others => 0];
      Short_Metadata : Shaping.Byte_Array (1 .. 63) := [others => 0];
      Written : Natural;
   begin
      Assert (Compression_Status = Zlib.Ok, "woff compressed metadata fixture deflates");
      Assert (Compressed_Metadata'Length < Source_Metadata'Length, "woff compressed metadata fixture is smaller");
      WOFF_With_Compressed_Metadata (1 .. 68) := WOFF_Data;
      WOFF_With_Compressed_Metadata (12) := Shaping.Byte (WOFF_With_Compressed_Metadata'Length);
      WOFF_With_Compressed_Metadata (28) := 68;
      WOFF_With_Compressed_Metadata (32) := Shaping.Byte (Compressed_Metadata'Length);
      WOFF_With_Compressed_Metadata (36) := Shaping.Byte (Source_Metadata'Length);
      for Index in Compressed_Metadata'Range loop
         WOFF_With_Compressed_Metadata (69 + Index - Compressed_Metadata'First) :=
           Shaping.Byte (Compressed_Metadata (Index));
      end loop;

      Status :=
        Shaping.Containers.WOFF.Metadata_Block
          (WOFF_With_Compressed_Metadata'Unchecked_Access, Public_WOFF_Block);
      Assert (Shaping.Results.Is_Success (Status), "public woff compressed metadata block reads");
      Assert (Shaping.Containers.WOFF.Is_Compressed (Public_WOFF_Block),
              "public woff compressed metadata block predicate");
      Status :=
        Shaping.Containers.WOFF.Read_Block_Byte
          (WOFF_With_Compressed_Metadata'Unchecked_Access, Public_WOFF_Block, 0, Byte_Value);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Unsupported_Format,
              "public woff compressed metadata byte read rejects compressed block");
      Assert (Byte_Value = 0, "public woff compressed metadata byte read clears value");
      declare
         Original_WOFF_Block : constant Shaping.Containers.WOFF.Block_Info := Public_WOFF_Block;
         Mutated_WOFF : aliased Shaping.Byte_Array := WOFF_With_Compressed_Metadata;
      begin
         Mutated_WOFF (36) := Shaping.Byte (Source_Metadata'Length - 1);
         Status :=
           Shaping.Containers.WOFF.Read_Block_Byte
             (Mutated_WOFF'Unchecked_Access, Original_WOFF_Block, 0, Byte_Value);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
                 "public woff compressed metadata byte read rejects stale block");
         Assert (Byte_Value = 0, "public woff compressed stale byte read clears value");
      end;
      Status :=
        Shaping.Containers.WOFF.Reconstruction.Reconstruct_Block
          (WOFF_With_Compressed_Metadata'Unchecked_Access,
           Public_WOFF_Block,
           Reconstructed_Metadata,
           Written);
      Assert (Shaping.Results.Is_Success (Status), "woff compressed metadata reconstructs");
      Assert (Written = Source_Metadata'Length, "woff compressed metadata reconstructed length");
      for Index in Source_Metadata'Range loop
         Assert (Reconstructed_Metadata (Reconstructed_Metadata'First + Index - Source_Metadata'First) =
                 Shaping.Byte (Source_Metadata (Index)),
                 "woff compressed metadata reconstructed byte");
      end loop;

      Status :=
        Shaping.Containers.WOFF.Reconstruction.Reconstruct_Block
          (WOFF_With_Compressed_Metadata'Unchecked_Access,
           Public_WOFF_Block,
           Short_Metadata,
           Written);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "woff compressed metadata reconstruct rejects short output");
      Assert (Written = 0, "woff compressed metadata short output clears written");

      declare
         Original_WOFF_Block : constant Shaping.Containers.WOFF.Block_Info := Public_WOFF_Block;
         Mutated_WOFF : aliased Shaping.Byte_Array := WOFF_With_Compressed_Metadata;
      begin
         Mutated_WOFF (36) := Shaping.Byte (Source_Metadata'Length - 1);
         Status :=
           Shaping.Containers.WOFF.Reconstruction.Reconstruct_Block
             (Mutated_WOFF'Unchecked_Access,
              Original_WOFF_Block,
              Reconstructed_Metadata,
              Written);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
                 "woff compressed metadata reconstruct rejects stale metadata");
      end;

      declare
         Broken_WOFF : aliased Shaping.Byte_Array := WOFF_With_Compressed_Metadata;
      begin
         Broken_WOFF (68 + Compressed_Metadata'Length) :=
           Broken_WOFF (68 + Compressed_Metadata'Length) xor 16#01#;
         Status :=
           Shaping.Containers.WOFF.Metadata_Block
             (Broken_WOFF'Unchecked_Access, Public_WOFF_Block);
         Assert (Shaping.Results.Is_Success (Status), "broken compressed metadata still validates");
         Status :=
           Shaping.Containers.WOFF.Reconstruction.Reconstruct_Block
             (Broken_WOFF'Unchecked_Access,
              Public_WOFF_Block,
              Reconstructed_Metadata,
              Written);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
                 "woff compressed metadata reconstruct rejects malformed stream");
      end;
   end;
   Status :=
     Shaping.Containers.WOFF.Table
       (WOFF_Data'Unchecked_Access, 2, Public_WOFF_Table);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
           "public woff table rejects bad index");
   Assert (Shaping.Containers.WOFF.Offset (Public_WOFF_Table) = 0,
           "public woff table failure clears offset");
   Assert (Shaping.Containers.WOFF.Original_Length (Public_WOFF_Table) = 0,
           "public woff table failure clears original length");
   Status :=
     Shaping.Containers.WOFF.Validate_Bytes
       (Font_Data'Unchecked_Access, Public_WOFF_Status, Public_Table_Count);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "public woff byte validation rejects sfnt");
   Assert (Public_WOFF_Status = Shaping.Containers.WOFF.Structurally_Invalid,
           "public woff mismatched format status");
   Assert (Public_Table_Count = 0, "public woff mismatch clears table count");
   Status :=
     Shaping.Containers.WOFF.Header
       (Font_Data'Unchecked_Access, Public_WOFF_Header);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "public woff header rejects sfnt");
   Assert (Shaping.Containers.WOFF.Declared_Length (Public_WOFF_Header) = 0,
           "public woff header mismatch clears length");
   Status :=
     Shaping.Containers.WOFF.Table
       (Font_Data'Unchecked_Access, 1, Public_WOFF_Table);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "public woff table rejects sfnt");
   Assert (Shaping.Containers.WOFF.Length (Public_WOFF_Table) = 0,
           "public woff table mismatch clears length");
   Status :=
     Shaping.Containers.WOFF.Metadata_Block
       (Font_Data'Unchecked_Access, Public_WOFF_Block);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "public woff metadata block rejects sfnt");
   Assert (Shaping.Containers.WOFF.Length (Public_WOFF_Block) = 0,
           "public woff metadata block mismatch clears length");
   Status :=
     Shaping.Containers.WOFF.Read_Block_Byte
       (Font_Data'Unchecked_Access, Public_WOFF_Block, 0, Byte_Value);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "public woff block byte read rejects sfnt");

   Status := Shaping.Faces.From_Owned_Bytes (WOFF_Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Is_Success (Status), "woff face validation succeeds");
   Assert (Shaping.Faces.Container (Face) = Shaping.Containers.WOFF_Format,
           "woff container format");
   Assert (Shaping.Faces.Container_Image (Face) = "WOFF",
           "woff face container image");
   Assert (Shaping.Faces.Face_Count (Face) = 1, "woff face count");
   Status := Shaping.Faces.Table_Count (Face, 0, Count);
   Assert (Shaping.Results.Is_Success (Status), "woff table count query");
   Assert (Count = 1, "woff table count value");
   Status := Shaping.Faces.Table (Face, 0, 1, Table_Info);
   Assert (Shaping.Results.Is_Success (Status), "woff table metadata");
   Assert (Shaping.Faces.Offset (Table_Info) = 64, "woff table offset");
   Assert (Shaping.Faces.Length (Table_Info) = 4, "woff face table length");
   Assert (Shaping.Faces.Original_Length (Table_Info) = 4, "woff face original table length");
   Assert (Shaping.Faces.Transformed_Length (Table_Info) = 4, "woff face transformed table length");
   Assert (not Shaping.Faces.Is_Compressed (Table_Info), "woff face direct table is not compressed");
   Assert (not Shaping.Faces.Is_Transformed (Table_Info), "woff face table is not transformed");
   Status := Shaping.Faces.Table_Data (Face, Table_Info, Table_View);
   Assert (Shaping.Results.Is_Success (Status), "woff table view");
   Status := Shaping.Faces.Read_U32_BE (Table_View, 0, U32_Value);
   Assert (Shaping.Results.Is_Success (Status), "woff uncompressed payload read");
   Assert (U32_Value = 16#1234_5678#, "woff payload value");
   declare
      Compressed_WOFF_Face : Shaping.Faces.Face;
      WOFF_With_Compressed_Table : aliased Shaping.Byte_Array := WOFF_Data;
   begin
      WOFF_With_Compressed_Table (60) := 6;
      Status :=
        Shaping.Faces.From_Owned_Bytes
          (WOFF_With_Compressed_Table'Unchecked_Access, Compressed_WOFF_Face);
      Assert (Shaping.Results.Is_Success (Status), "compressed woff face validation succeeds");
      Status := Shaping.Faces.Table (Compressed_WOFF_Face, 0, 1, Table_Info);
      Assert (Shaping.Results.Is_Success (Status), "compressed woff face table metadata");
      Assert (Shaping.Faces.Length (Table_Info) = 4, "compressed woff face stored table length");
      Assert (Shaping.Faces.Original_Length (Table_Info) = 6, "compressed woff face original table length");
      Assert (Shaping.Faces.Is_Compressed (Table_Info), "compressed woff face table predicate");
      Status := Shaping.Faces.Table_Data (Compressed_WOFF_Face, Table_Info, Table_View);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Unsupported_Format,
              "compressed woff face table data requires reconstruction");
      declare
         Reconstructed_Table : Shaping.Byte_Array (1 .. 6) := [others => 0];
         Written : Natural;
      begin
         Status :=
           Shaping.Faces.Reconstruct_Table_Data
             (Compressed_WOFF_Face, Table_Info, Reconstructed_Table, Written);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Unsupported_Format,
                 "compressed woff face reconstruction rejects unsupported stream");
      end;
   end;
   declare
      Source_Table : constant Zlib.Byte_Array (0 .. 63) := [others => 16#41#];
      Compression_Status : Zlib.Status_Code;
      Compressed_Table : constant Zlib.Byte_Array :=
        Zlib.Deflate (Source_Table, Zlib.Auto, Compression_Status);
      Padded_Length : constant Natural :=
        ((Compressed_Table'Length + 3) / 4) * 4;
      WOFF_With_Compressed_Table : aliased Shaping.Byte_Array :=
        [1 .. 64 + Padded_Length => 0];
      Compressed_WOFF_Face : Shaping.Faces.Face;
      Reconstructed_Table : Shaping.Byte_Array (1 .. 64) := [others => 0];
      Short_Table : Shaping.Byte_Array (1 .. 63) := [others => 0];
      Written : Natural;
      Writer : Shaping.Internal.Byte_Writers.Byte_Writer;
   begin
      Assert (Compression_Status = Zlib.Ok, "face compressed woff fixture deflates");
      Writer :=
        Shaping.Internal.Byte_Writers.Create (WOFF_With_Compressed_Table'Unchecked_Access);
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#774F_4646#);
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff signature writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0001_0000#);
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff flavor writes");
      Status :=
        Shaping.Internal.Byte_Writers.Write_U32_BE
          (Writer, Interfaces.Unsigned_32 (WOFF_With_Compressed_Table'Length));
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff length writes");
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff table count writes");
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff reserved writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 92);
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff sfnt length writes");
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff major version writes");
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff minor version writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff metadata offset writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff metadata length writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff metadata original length writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff private offset writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff private length writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#6865_6164#);
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff table tag writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 64);
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff table offset writes");
      Status :=
        Shaping.Internal.Byte_Writers.Write_U32_BE
          (Writer, Interfaces.Unsigned_32 (Compressed_Table'Length));
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff table length writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 64);
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff original length writes");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#4141_4141#);
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff checksum writes");
      for Index in Compressed_Table'Range loop
         WOFF_With_Compressed_Table (65 + Index - Compressed_Table'First) :=
           Shaping.Byte (Compressed_Table (Index));
      end loop;

      Status := Shaping.Faces.From_Owned_Bytes (WOFF_With_Compressed_Table'Unchecked_Access, Compressed_WOFF_Face);
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff validates");
      Status := Shaping.Faces.Table (Compressed_WOFF_Face, 0, 1, Table_Info);
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff metadata");
      Status :=
        Shaping.Faces.Reconstruct_Table_Data
          (Compressed_WOFF_Face, Table_Info, Reconstructed_Table, Written);
      Assert (Shaping.Results.Is_Success (Status), "face compressed woff table reconstructs");
      Assert (Written = Source_Table'Length, "face compressed woff reconstructed length");
      for Index in Source_Table'Range loop
         Assert (Reconstructed_Table (Reconstructed_Table'First + Index - Source_Table'First) =
                 Shaping.Byte (Source_Table (Index)),
                 "face compressed woff reconstructed byte");
      end loop;
      Status :=
        Shaping.Faces.Reconstruct_Table_Data
          (Compressed_WOFF_Face, Table_Info, Short_Table, Written);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "face compressed woff reconstruction rejects short output");
      Assert (Written = 0, "face compressed woff reconstruction clears written");

      declare
         Head_Tag : constant Shaping.Tags.Table_Tag :=
           Shaping.Tags.Table_Tag (Shaping.Tags.Make ('h', 'e', 'a', 'd'));
         Request : Shaping.Subsetting.Subset_Request :=
           Shaping.Subsetting.With_Table_Retention
             (Shaping.Subsetting.Defaults,
              Shaping.Subsetting.Retain_Requested_Tables);
         Updated_Request : Shaping.Subsetting.Subset_Request;
         Workspace : Shaping.Subsetting.Subset_Workspace;
         Result : Shaping.Subsetting.Subset_Result;
         Reopened_Subset : Shaping.Faces.Face;
         Required : Shaping.Byte_Count;
         SFNT_Output : aliased Shaping.Byte_Array := [1 .. 92 => 0];
         WOFF_Output : aliased Shaping.Byte_Array := [1 .. 128 => 0];
         WOFF2_Output : aliased Shaping.Byte_Array := [1 .. 114 => 0];
      begin
         Status := Shaping.Subsetting.Include_Table (Request, Head_Tag, Updated_Request);
         Assert (Shaping.Results.Is_Success (Status), "compressed woff subset includes head");
         Request := Updated_Request;

         Status :=
           Shaping.Subsetting.Estimate_SFNT_Output_Length
             (Compressed_WOFF_Face, Request, Required);
         Assert (Shaping.Results.Is_Success (Status), "compressed woff sfnt subset estimate");
         Assert (Required = SFNT_Output'Length, "compressed woff sfnt subset size");
         Status :=
           Shaping.Subsetting.Subset_To_SFNT
             (Source => Compressed_WOFF_Face,
              Request => Request,
              Workspace => Workspace,
              Output => SFNT_Output'Unchecked_Access,
              Result => Result);
         Assert (Shaping.Results.Is_Success (Status), "compressed woff subsets to sfnt");
         Reopened_Subset := Shaping.Subsetting.Reopened_Face (Result);
         Assert (Shaping.Faces.Is_Valid (Reopened_Subset), "compressed woff sfnt subset reopens");

         Status :=
           Shaping.Subsetting.Set_Output_Format
             (Request, Shaping.Containers.WOFF_Format, Updated_Request);
         Assert (Shaping.Results.Is_Success (Status), "compressed woff selects woff output");
         Request := Updated_Request;
         Status :=
           Shaping.Subsetting.Estimate_WOFF_Output_Length
             (Compressed_WOFF_Face, Request, Required);
         Assert (Shaping.Results.Is_Success (Status), "compressed woff woff subset estimate");
         Assert (Required = WOFF_Output'Length, "compressed woff woff subset size");
         Status :=
           Shaping.Subsetting.Subset_To_WOFF
             (Source => Compressed_WOFF_Face,
              Request => Request,
              Workspace => Workspace,
              Output => WOFF_Output'Unchecked_Access,
              Result => Result);
         Assert (Shaping.Results.Is_Success (Status), "compressed woff subsets to woff");
         Reopened_Subset := Shaping.Subsetting.Reopened_Face (Result);
         Assert (Shaping.Faces.Is_Valid (Reopened_Subset), "compressed woff woff subset reopens");

         Status :=
           Shaping.Subsetting.Set_Output_Format
             (Request, Shaping.Containers.WOFF2_Format, Updated_Request);
         Assert (Shaping.Results.Is_Success (Status), "compressed woff selects woff2 output");
         Request := Updated_Request;
         Status :=
           Shaping.Subsetting.Estimate_WOFF2_Output_Length
             (Compressed_WOFF_Face, Request, Required);
         Assert (Shaping.Results.Is_Success (Status), "compressed woff woff2 subset estimate");
         Assert (Required = WOFF2_Output'Length, "compressed woff woff2 subset size");
         Status :=
           Shaping.Subsetting.Subset_To_WOFF2
             (Source => Compressed_WOFF_Face,
              Request => Request,
              Workspace => Workspace,
              Output => WOFF2_Output'Unchecked_Access,
              Result => Result);
         Assert (Shaping.Results.Is_Success (Status), "compressed woff subsets to woff2");
         Reopened_Subset := Shaping.Subsetting.Reopened_Face (Result);
         Assert (Shaping.Faces.Is_Valid (Reopened_Subset), "compressed woff woff2 subset reopens");
      end;
   end;
   Broken_WOFF_Data := WOFF_Data;
   Broken_WOFF_Data (55) := 16#05#;
   Status :=
     Shaping.Containers.WOFF.Validate_Bytes
       (Broken_WOFF_Data'Unchecked_Access, Public_WOFF_Status, Public_Table_Count);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "public woff byte validation rejects bad lengths");
   Assert (Public_WOFF_Status = Shaping.Containers.WOFF.Structurally_Invalid,
           "public malformed woff status");
   Assert (Public_Table_Count = 0, "public malformed woff clears table count");
   Status := Shaping.Faces.From_Owned_Bytes (Broken_WOFF_Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "woff comp length larger than original fails");
   Assert (not Shaping.Faces.Is_Valid (Face), "failed woff output is invalid");

   declare
      Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
        Shaping.Internal.Byte_Writers.Create (WOFF2_Data'Unchecked_Access);
   begin
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#774F_4632#);
      Assert (Shaping.Results.Is_Success (Status), "woff2 signature");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0001_0000#);
      Assert (Shaping.Results.Is_Success (Status), "woff2 flavor");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 54);
      Assert (Shaping.Results.Is_Success (Status), "woff2 length");
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 1);
      Assert (Shaping.Results.Is_Success (Status), "woff2 table count");
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "woff2 reserved");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 32);
      Assert (Shaping.Results.Is_Success (Status), "woff2 total sfnt size");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 4);
      Assert (Shaping.Results.Is_Success (Status), "woff2 compressed size");
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "woff2 major version");
      Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "woff2 minor version");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "woff2 meta offset");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "woff2 meta length");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "woff2 meta original length");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "woff2 private offset");
      Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
      Assert (Shaping.Results.Is_Success (Status), "woff2 private length");
      Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 1);
      Assert (Shaping.Results.Is_Success (Status), "woff2 head tag flag");
      Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 4);
      Assert (Shaping.Results.Is_Success (Status), "woff2 orig length");
      Status := Shaping.Internal.Byte_Writers.Write_Bytes (Writer, Payload);
      Assert (Shaping.Results.Is_Success (Status), "woff2 compressed payload");
      Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 54, "woff2 fixture length");
   end;

   Status :=
     Shaping.Containers.WOFF2.Validate_Bytes
       (WOFF2_Data'Unchecked_Access, Public_WOFF2_Status, Public_Table_Count);
   Assert (Shaping.Results.Is_Success (Status), "public woff2 byte validation succeeds");
   Assert (Public_WOFF2_Status = Shaping.Containers.WOFF2.Structurally_Valid,
           "public woff2 byte validation status");
   Assert (Public_Table_Count = 1, "public woff2 table count");
   Status :=
     Shaping.Containers.WOFF2.Header
       (WOFF2_Data'Unchecked_Access, Public_WOFF2_Header);
   Assert (Shaping.Results.Is_Success (Status), "public woff2 header metadata succeeds");
   Assert (Shaping.Containers.WOFF2.Flavor (Public_WOFF2_Header) = 16#0001_0000#,
           "public woff2 header flavor");
   Assert (Shaping.Containers.WOFF2.Flavor_Category (Public_WOFF2_Header) =
           Shaping.Containers.WOFF2.TrueType_Flavor,
           "public woff2 header flavor category");
   Assert (Shaping.Containers.WOFF2.Is_TrueType (Shaping.Containers.WOFF2.Flavor (Public_WOFF2_Header)),
           "public woff2 truetype predicate");
   Assert (Shaping.Containers.WOFF2.Classify_Flavor (16#4F54_544F#) =
           Shaping.Containers.WOFF2.CFF_Flavor,
           "public woff2 cff flavor category");
   Assert (not Shaping.Containers.WOFF2.Is_CFF2 (16#4F54_544F#),
           "public woff2 cff2 is not inferred from otto");
   Assert (Shaping.Containers.WOFF2.Classify_Flavor (16#4346_4632#) =
           Shaping.Containers.WOFF2.Unknown_Flavor,
           "public woff2 unknown cff2 tag flavor category");
   Assert (Shaping.Containers.WOFF2.Image (Shaping.Containers.WOFF2.TrueType_Flavor) = "truetype",
           "public woff2 truetype flavor image");
   Assert (Shaping.Containers.WOFF2.Image (Shaping.Containers.WOFF2.CFF_Flavor) = "cff",
           "public woff2 cff flavor image");
   Assert (Shaping.Containers.WOFF2.Image (Shaping.Containers.WOFF2.CFF2_Flavor) = "cff2",
           "public woff2 cff2 flavor image");
   Assert (Shaping.Containers.WOFF2.Image (Shaping.Containers.WOFF2.Unknown_Flavor) = "unknown",
           "public woff2 unknown flavor image");
   Assert (Shaping.Containers.WOFF2.Declared_Length (Public_WOFF2_Header) = 54,
           "public woff2 declared length");
   Assert (Shaping.Containers.WOFF2.Table_Count (Public_WOFF2_Header) = 1,
           "public woff2 header table count");
   Assert (Shaping.Containers.WOFF2.Total_SFNT_Size (Public_WOFF2_Header) = 32,
           "public woff2 total sfnt size");
   Assert (Shaping.Containers.WOFF2.Total_Compressed_Size (Public_WOFF2_Header) = 4,
           "public woff2 total compressed size");
   Status :=
     Shaping.Containers.WOFF2.Table
       (WOFF2_Data'Unchecked_Access, 1, Public_WOFF2_Table);
   Assert (Shaping.Results.Is_Success (Status), "public woff2 table metadata succeeds");
   Assert (Shaping.Tags.Image (Shaping.Tags.Tag_Value (Shaping.Containers.WOFF2.Tag (Public_WOFF2_Table))) = "head",
           "public woff2 known tag expands");
   Assert (Shaping.Containers.WOFF2.Offset (Public_WOFF2_Table) = 50,
           "public woff2 table stream offset");
   Assert (Shaping.Containers.WOFF2.Length (Public_WOFF2_Table) = 4,
           "public woff2 original table length");
   Assert (Shaping.Containers.WOFF2.Original_Length (Public_WOFF2_Table) = 4,
           "public woff2 table original length accessor");
   Assert (Shaping.Containers.WOFF2.Transformed_Length (Public_WOFF2_Table) = 4,
           "public woff2 untransformed table transformed length");
   Assert (Shaping.Containers.WOFF2.Transform_Version (Public_WOFF2_Table) = 0,
           "public woff2 untransformed table transform version");
   Assert (not Shaping.Containers.WOFF2.Is_Transformed (Public_WOFF2_Table),
           "public woff2 untransformed table predicate");
   Assert (Shaping.Containers.WOFF2.Has_Readable_Table_Data (Public_WOFF2_Table),
           "public woff2 untransformed table is readable");
   Assert (Shaping.Containers.WOFF2.Checksum (Public_WOFF2_Table) = 0,
           "public woff2 checksum default");
   Status :=
     Shaping.Containers.WOFF2.Read_Table_Byte
       (WOFF2_Data'Unchecked_Access, Public_WOFF2_Table, 0, Byte_Value);
   Assert (Shaping.Results.Is_Success (Status), "public woff2 table byte read succeeds");
   Assert (Byte_Value = 16#12#, "public woff2 first table byte");
   Status :=
     Shaping.Containers.WOFF2.Read_Table_Byte
       (WOFF2_Data'Unchecked_Access, Public_WOFF2_Table, 4, Byte_Value);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
           "public woff2 table byte read rejects range");
   Assert (Byte_Value = 0, "public woff2 table byte failure clears value");
   declare
      Reconstructed_Table : Shaping.Byte_Array (1 .. 4) := [others => 0];
      Short_Reconstructed_Table : Shaping.Byte_Array (1 .. 3) := [others => 0];
      Written : Natural;
   begin
      Status :=
        Shaping.Containers.WOFF2.Reconstruction.Reconstruct_Table
          (WOFF2_Data'Unchecked_Access,
           Public_WOFF2_Table,
           Reconstructed_Table,
           Written);
      Assert (Shaping.Results.Is_Success (Status), "woff2 untransformed table reconstructs");
      Assert (Written = 4, "woff2 untransformed reconstructed length");
      Assert (Reconstructed_Table = Payload, "woff2 untransformed reconstructed payload");
      Status :=
        Shaping.Containers.WOFF2.Reconstruction.Reconstruct_Table
          (WOFF2_Data'Unchecked_Access,
           Public_WOFF2_Table,
           Short_Reconstructed_Table,
           Written);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "woff2 untransformed reconstruct rejects short output");
      Assert (Written = 0, "woff2 untransformed short output clears written");

      declare
         Original_WOFF2_Table : constant Shaping.Containers.WOFF2.Table_Info := Public_WOFF2_Table;
         Mutated_WOFF2 : aliased Shaping.Byte_Array := WOFF2_Data;
      begin
         Mutated_WOFF2 (49) := 0;
         Status :=
           Shaping.Containers.WOFF2.Reconstruction.Reconstruct_Table
             (Mutated_WOFF2'Unchecked_Access,
              Original_WOFF2_Table,
              Reconstructed_Table,
              Written);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
                 "woff2 untransformed reconstruct rejects stale metadata");
      end;
   end;
   declare
      Original_WOFF2_Table : constant Shaping.Containers.WOFF2.Table_Info := Public_WOFF2_Table;
      WOFF2_With_Transform : aliased Shaping.Byte_Array := WOFF2_Data;
      Reconstructed_Table : Shaping.Byte_Array (1 .. 4) := [others => 0];
      Written : Natural;
   begin
      WOFF2_With_Transform (24) := 3;
      WOFF2_With_Transform (49) := 16#41#;
      WOFF2_With_Transform (51) := 3;
      WOFF2_With_Transform (52 .. 54) := [16#12#, 16#34#, 16#56#];
      Status :=
        Shaping.Containers.WOFF2.Read_Table_Byte
          (WOFF2_With_Transform'Unchecked_Access, Original_WOFF2_Table, 0, Byte_Value);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "public woff2 table byte read rejects stale metadata");
      Assert (Byte_Value = 0, "public woff2 stale table byte read clears value");
      Status :=
        Shaping.Containers.WOFF2.Table
          (WOFF2_With_Transform'Unchecked_Access, 1, Public_WOFF2_Table);
      Assert (Shaping.Results.Is_Success (Status), "public woff2 transformed table metadata succeeds");
      Assert (Shaping.Containers.WOFF2.Length (Public_WOFF2_Table) = 4,
              "public woff2 transformed table original length");
      Assert (Shaping.Containers.WOFF2.Transformed_Length (Public_WOFF2_Table) = 3,
              "public woff2 transformed table transformed length");
      Assert (Shaping.Containers.WOFF2.Transform_Version (Public_WOFF2_Table) = 1,
              "public woff2 transformed table transform version");
      Assert (Shaping.Containers.WOFF2.Is_Transformed (Public_WOFF2_Table),
              "public woff2 transformed table predicate");
      Assert (not Shaping.Containers.WOFF2.Has_Readable_Table_Data (Public_WOFF2_Table),
              "public woff2 transformed table is not readable");
      Status :=
        Shaping.Containers.WOFF2.Read_Table_Byte
          (WOFF2_With_Transform'Unchecked_Access, Public_WOFF2_Table, 0, Byte_Value);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Unsupported_Format,
              "public woff2 table byte read rejects transformed table");
      Status :=
        Shaping.Containers.WOFF2.Reconstruction.Reconstruct_Table
          (WOFF2_With_Transform'Unchecked_Access,
           Public_WOFF2_Table,
           Reconstructed_Table,
           Written);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Unsupported_Format,
              "woff2 reconstruction rejects transformed table");
   end;
   Status :=
     Shaping.Containers.WOFF2.Find_Table
       (WOFF2_Data'Unchecked_Access, Head_Tag, Public_WOFF2_Table);
   Assert (Shaping.Results.Is_Success (Status), "public woff2 find table succeeds");
   Assert (Shaping.Containers.WOFF2.Length (Public_WOFF2_Table) = 4,
           "public woff2 find table length");
   Assert (Shaping.Containers.WOFF2.Contains_Table (WOFF2_Data'Unchecked_Access, Head_Tag),
           "public woff2 contains head");
   Status :=
     Shaping.Containers.WOFF2.Metadata_Block
       (WOFF2_Data'Unchecked_Access, Public_WOFF2_Block);
   Assert (Shaping.Results.Is_Success (Status), "public woff2 metadata block query succeeds");
   Assert (not Shaping.Containers.WOFF2.Is_Present (Public_WOFF2_Block),
           "public woff2 metadata block absent");
   Assert (not Shaping.Containers.WOFF2.Is_Compressed (Public_WOFF2_Block),
           "public woff2 absent metadata block not compressed");
   declare
      Two_Table_WOFF2 : aliased Shaping.Byte_Array := [1 .. 59 => 0];
      Two_Table_Face : Shaping.Faces.Face;
   begin
      declare
         Writer : Shaping.Internal.Byte_Writers.Byte_Writer :=
           Shaping.Internal.Byte_Writers.Create (Two_Table_WOFF2'Unchecked_Access);
      begin
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#774F_4632#);
         Assert (Shaping.Results.Is_Success (Status), "two-table woff2 signature");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 16#0001_0000#);
         Assert (Shaping.Results.Is_Success (Status), "two-table woff2 flavor");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 59);
         Assert (Shaping.Results.Is_Success (Status), "two-table woff2 length");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 2);
         Assert (Shaping.Results.Is_Success (Status), "two-table woff2 table count");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "two-table woff2 reserved");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 52);
         Assert (Shaping.Results.Is_Success (Status), "two-table woff2 total sfnt size");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 7);
         Assert (Shaping.Results.Is_Success (Status), "two-table woff2 compressed size");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "two-table woff2 major version");
         Status := Shaping.Internal.Byte_Writers.Write_U16_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "two-table woff2 minor version");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "two-table woff2 meta offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "two-table woff2 meta length");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "two-table woff2 meta original length");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "two-table woff2 private offset");
         Status := Shaping.Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "two-table woff2 private length");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 0);
         Assert (Shaping.Results.Is_Success (Status), "two-table woff2 cmap tag flag");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 3);
         Assert (Shaping.Results.Is_Success (Status), "two-table woff2 cmap length");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 1);
         Assert (Shaping.Results.Is_Success (Status), "two-table woff2 head tag flag");
         Status := Shaping.Internal.Byte_Writers.Write_Byte (Writer, 4);
         Assert (Shaping.Results.Is_Success (Status), "two-table woff2 head length");
         Status := Shaping.Internal.Byte_Writers.Write_Bytes (Writer, Cmap_Payload);
         Assert (Shaping.Results.Is_Success (Status), "two-table woff2 cmap payload");
         Status := Shaping.Internal.Byte_Writers.Write_Bytes (Writer, Payload);
         Assert (Shaping.Results.Is_Success (Status), "two-table woff2 head payload");
         Assert (Shaping.Internal.Byte_Writers.Length (Writer) = 59, "two-table woff2 fixture length");
      end;

      Status :=
        Shaping.Containers.WOFF2.Validate_Bytes
          (Two_Table_WOFF2'Unchecked_Access, Public_WOFF2_Status, Public_Table_Count);
      Assert (Shaping.Results.Is_Success (Status), "two-table public woff2 validates");
      Assert (Public_Table_Count = 2, "two-table public woff2 count");
      Status :=
        Shaping.Containers.WOFF2.Find_Table
          (Two_Table_WOFF2'Unchecked_Access, Cmap_Tag, Public_WOFF2_Table);
      Assert (Shaping.Results.Is_Success (Status), "two-table public woff2 finds cmap");
      Assert (Shaping.Containers.WOFF2.Offset (Public_WOFF2_Table) = 52,
              "two-table public woff2 cmap offset");
      Assert (Shaping.Containers.WOFF2.Length (Public_WOFF2_Table) = 3,
              "two-table public woff2 cmap length");
      Status :=
        Shaping.Containers.WOFF2.Find_Table
          (Two_Table_WOFF2'Unchecked_Access, Head_Tag, Public_WOFF2_Table);
      Assert (Shaping.Results.Is_Success (Status), "two-table public woff2 finds head");
      Assert (Shaping.Containers.WOFF2.Offset (Public_WOFF2_Table) = 55,
              "two-table public woff2 head offset");
      Status := Shaping.Faces.From_Owned_Bytes (Two_Table_WOFF2'Unchecked_Access, Two_Table_Face);
      Assert (Shaping.Results.Is_Success (Status), "two-table woff2 face validates");
      Status := Shaping.Faces.Find_Table (Two_Table_Face, 0, Head_Tag, Table_Info);
      Assert (Shaping.Results.Is_Success (Status), "two-table woff2 face finds head");
      Status := Shaping.Faces.Table_Data (Two_Table_Face, Table_Info, Table_View);
      Assert (Shaping.Results.Is_Success (Status), "two-table woff2 face head view succeeds");
      Status := Shaping.Faces.Read_U32_BE (Table_View, 0, U32_Value);
      Assert (Shaping.Results.Is_Success (Status), "two-table woff2 face head read succeeds");
      Assert (U32_Value = 16#1234_5678#, "two-table woff2 face head payload");
   end;
   Status :=
     Shaping.Containers.WOFF2.Find_Table
       (WOFF2_Data'Unchecked_Access, Shaping.Tags.Table_GDEF, Public_WOFF2_Table);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
           "public woff2 find table rejects missing tag");
   Assert (not Shaping.Containers.WOFF2.Contains_Table (WOFF2_Data'Unchecked_Access, Shaping.Tags.Table_GDEF),
           "public woff2 does not contain gdef");
   Assert (Shaping.Containers.WOFF2.Length (Public_WOFF2_Table) = 0,
           "public woff2 missing tag clears length");
   Status :=
     Shaping.Containers.WOFF2.Metadata_Block
       (WOFF2_Data'Unchecked_Access, Public_WOFF2_Block);
   Assert (Shaping.Results.Is_Success (Status), "public woff2 metadata block query succeeds");
   Assert (not Shaping.Containers.WOFF2.Is_Present (Public_WOFF2_Block),
           "public woff2 metadata block absent");
   Status :=
     Shaping.Containers.WOFF2.Private_Block
       (WOFF2_Data'Unchecked_Access, Public_WOFF2_Block);
   Assert (Shaping.Results.Is_Success (Status), "public woff2 private block query succeeds");
   Assert (not Shaping.Containers.WOFF2.Is_Present (Public_WOFF2_Block),
           "public woff2 private block absent");
   declare
      WOFF2_With_Uncompressed_Metadata : aliased Shaping.Byte_Array := [1 .. 58 => 0];
      Reconstructed_Metadata : Shaping.Byte_Array (1 .. 4) := [others => 0];
      Short_Metadata : Shaping.Byte_Array (1 .. 3) := [others => 0];
      Expected_Metadata : constant Shaping.Byte_Array :=
        [1 => 16#41#, 2 => 16#42#, 3 => 16#43#, 4 => 16#44#];
      Written : Natural;
   begin
      WOFF2_With_Uncompressed_Metadata (1 .. 54) := WOFF2_Data;
      WOFF2_With_Uncompressed_Metadata (12) := 58;
      WOFF2_With_Uncompressed_Metadata (32) := 54;
      WOFF2_With_Uncompressed_Metadata (36) := 4;
      WOFF2_With_Uncompressed_Metadata (40) := 4;
      WOFF2_With_Uncompressed_Metadata (55 .. 58) := Expected_Metadata;
      Status :=
        Shaping.Containers.WOFF2.Metadata_Block
          (WOFF2_With_Uncompressed_Metadata'Unchecked_Access, Public_WOFF2_Block);
      Assert (Shaping.Results.Is_Success (Status), "public woff2 uncompressed metadata reads");
      Assert (not Shaping.Containers.WOFF2.Is_Compressed (Public_WOFF2_Block),
              "public woff2 uncompressed metadata predicate");
      Status :=
        Shaping.Containers.WOFF2.Reconstruction.Reconstruct_Block
          (WOFF2_With_Uncompressed_Metadata'Unchecked_Access,
           Public_WOFF2_Block,
           Reconstructed_Metadata,
           Written);
      Assert (Shaping.Results.Is_Success (Status), "woff2 uncompressed metadata reconstructs");
      Assert (Written = 4, "woff2 uncompressed metadata reconstructed length");
      Assert (Reconstructed_Metadata = Expected_Metadata, "woff2 uncompressed metadata reconstructed payload");
      Status :=
        Shaping.Containers.WOFF2.Reconstruction.Reconstruct_Block
          (WOFF2_With_Uncompressed_Metadata'Unchecked_Access,
           Public_WOFF2_Block,
           Short_Metadata,
           Written);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "woff2 uncompressed metadata reconstruct rejects short output");
      Assert (Written = 0, "woff2 uncompressed metadata short output clears written");
   end;
   declare
      WOFF2_With_Metadata : aliased Shaping.Byte_Array := [1 .. 58 => 0];
      Reconstructed_Metadata : Shaping.Byte_Array (1 .. 6) := [others => 0];
      Written : Natural;
   begin
      WOFF2_With_Metadata (1 .. 54) := WOFF2_Data;
      WOFF2_With_Metadata (12) := 58;
      WOFF2_With_Metadata (32) := 54;
      WOFF2_With_Metadata (36) := 4;
      WOFF2_With_Metadata (40) := 4;
      WOFF2_With_Metadata (55 .. 58) := [16#41#, 16#42#, 16#43#, 16#44#];
      Status :=
        Shaping.Containers.WOFF2.Metadata_Block
          (WOFF2_With_Metadata'Unchecked_Access, Public_WOFF2_Block);
      Assert (Shaping.Results.Is_Success (Status), "public woff2 metadata block present succeeds");
      Assert (Shaping.Containers.WOFF2.Is_Present (Public_WOFF2_Block),
              "public woff2 metadata block present");
      Assert (Shaping.Containers.WOFF2.Offset (Public_WOFF2_Block) = 54,
              "public woff2 metadata block offset");
      Assert (Shaping.Containers.WOFF2.Length (Public_WOFF2_Block) = 4,
              "public woff2 metadata block length");
      Assert (Shaping.Containers.WOFF2.Original_Length (Public_WOFF2_Block) = 4,
              "public woff2 metadata block original length");
      Assert (not Shaping.Containers.WOFF2.Is_Compressed (Public_WOFF2_Block),
              "public woff2 metadata block not compressed");
      Status :=
        Shaping.Containers.WOFF2.Read_Block_Byte
          (WOFF2_With_Metadata'Unchecked_Access, Public_WOFF2_Block, 2, Byte_Value);
      Assert (Shaping.Results.Is_Success (Status), "public woff2 metadata byte read succeeds");
      Assert (Byte_Value = 16#43#, "public woff2 metadata byte value");
      declare
         Original_WOFF2_Block : constant Shaping.Containers.WOFF2.Block_Info := Public_WOFF2_Block;
         WOFF2_With_Changed_Metadata : aliased Shaping.Byte_Array := WOFF2_With_Metadata;
      begin
         WOFF2_With_Changed_Metadata (40) := 5;
         Status :=
           Shaping.Containers.WOFF2.Read_Block_Byte
             (WOFF2_With_Changed_Metadata'Unchecked_Access, Original_WOFF2_Block, 0, Byte_Value);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
                 "public woff2 metadata byte read rejects stale block metadata");
         Assert (Byte_Value = 0, "public woff2 stale metadata byte read clears value");
      end;
      Status :=
        Shaping.Containers.WOFF2.Read_Block_Byte
          (WOFF2_With_Metadata'Unchecked_Access, Public_WOFF2_Block, 4, Byte_Value);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "public woff2 metadata byte read rejects range");
      Assert (Byte_Value = 0, "public woff2 metadata byte read clears value");
      declare
         WOFF2_With_Compressed_Metadata : aliased Shaping.Byte_Array := WOFF2_With_Metadata;
      begin
         WOFF2_With_Compressed_Metadata (40) := 6;
         Status :=
           Shaping.Containers.WOFF2.Metadata_Block
             (WOFF2_With_Compressed_Metadata'Unchecked_Access, Public_WOFF2_Block);
         Assert (Shaping.Results.Is_Success (Status), "public woff2 compressed metadata reads");
         Assert (Shaping.Containers.WOFF2.Is_Compressed (Public_WOFF2_Block),
                 "public woff2 compressed metadata predicate");
         Status :=
           Shaping.Containers.WOFF2.Read_Block_Byte
             (WOFF2_With_Compressed_Metadata'Unchecked_Access, Public_WOFF2_Block, 0, Byte_Value);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Unsupported_Format,
                 "public woff2 compressed metadata byte read rejects compressed block");
         Assert (Byte_Value = 0, "public woff2 compressed metadata byte read clears value");
         declare
            Original_WOFF2_Block : constant Shaping.Containers.WOFF2.Block_Info := Public_WOFF2_Block;
            Mutated_WOFF2 : aliased Shaping.Byte_Array := WOFF2_With_Compressed_Metadata;
         begin
            Mutated_WOFF2 (40) := 5;
            Status :=
              Shaping.Containers.WOFF2.Read_Block_Byte
                (Mutated_WOFF2'Unchecked_Access, Original_WOFF2_Block, 0, Byte_Value);
            Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
                    "public woff2 compressed metadata byte read rejects stale block");
            Assert (Byte_Value = 0, "public woff2 compressed stale byte read clears value");
         end;
         Status :=
           Shaping.Containers.WOFF2.Reconstruction.Reconstruct_Block
             (WOFF2_With_Compressed_Metadata'Unchecked_Access,
              Public_WOFF2_Block,
              Reconstructed_Metadata,
              Written);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Unsupported_Format,
                 "woff2 compressed metadata reconstruct rejects unsupported compression");
      end;
   end;
   Status :=
     Shaping.Containers.WOFF2.Table
       (WOFF2_Data'Unchecked_Access, 2, Public_WOFF2_Table);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
           "public woff2 table rejects bad index");
   Assert (Shaping.Containers.WOFF2.Length (Public_WOFF2_Table) = 0,
           "public woff2 table failure clears length");
   Assert (Shaping.Containers.WOFF2.Original_Length (Public_WOFF2_Table) = 0,
           "public woff2 table failure clears original length");
   Assert (Shaping.Containers.WOFF2.Transformed_Length (Public_WOFF2_Table) = 0,
           "public woff2 table failure clears transformed length");
   Assert (Shaping.Containers.WOFF2.Transform_Version (Public_WOFF2_Table) = 0,
           "public woff2 table failure clears transform version");
   Status :=
     Shaping.Containers.WOFF2.Validate_Bytes
       (Font_Data'Unchecked_Access, Public_WOFF2_Status, Public_Table_Count);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "public woff2 byte validation rejects sfnt");
   Assert (Public_WOFF2_Status = Shaping.Containers.WOFF2.Structurally_Invalid,
           "public woff2 mismatched format status");
   Assert (Public_Table_Count = 0, "public woff2 mismatch clears table count");
   Status :=
     Shaping.Containers.WOFF2.Header
       (Font_Data'Unchecked_Access, Public_WOFF2_Header);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "public woff2 header rejects sfnt");
   Assert (Shaping.Containers.WOFF2.Total_Compressed_Size (Public_WOFF2_Header) = 0,
           "public woff2 header mismatch clears compressed size");
   Status :=
     Shaping.Containers.WOFF2.Table
       (Font_Data'Unchecked_Access, 1, Public_WOFF2_Table);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "public woff2 table rejects sfnt");
   Assert (Shaping.Containers.WOFF2.Offset (Public_WOFF2_Table) = 0,
           "public woff2 table mismatch clears offset");
   Status :=
     Shaping.Containers.WOFF2.Private_Block
       (Font_Data'Unchecked_Access, Public_WOFF2_Block);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "public woff2 private block rejects sfnt");
   Assert (Shaping.Containers.WOFF2.Length (Public_WOFF2_Block) = 0,
           "public woff2 private block mismatch clears length");
   Status :=
     Shaping.Containers.WOFF2.Read_Block_Byte
       (Font_Data'Unchecked_Access, Public_WOFF2_Block, 0, Byte_Value);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "public woff2 block byte read rejects sfnt");

   Status := Shaping.Faces.From_Owned_Bytes (WOFF2_Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Is_Success (Status), "woff2 face validation succeeds");
   Assert (Shaping.Faces.Container (Face) = Shaping.Containers.WOFF2_Format,
           "woff2 container format");
   Assert (Shaping.Faces.Container_Image (Face) = "WOFF2",
           "woff2 face container image");
   Status := Shaping.Faces.Table_Count (Face, 0, Count);
   Assert (Shaping.Results.Is_Success (Status), "woff2 table count query");
   Assert (Count = 1, "woff2 table count value");
   Status := Shaping.Faces.Table (Face, 0, 1, Table_Info);
   Assert (Shaping.Results.Is_Success (Status), "woff2 table metadata");
   Assert (Shaping.Tags.Image (Shaping.Tags.Tag_Value (Shaping.Faces.Tag (Table_Info))) = "head",
           "woff2 known tag expands");
   Assert (Shaping.Faces.Length (Table_Info) = 4, "woff2 original table length");
   Assert (Shaping.Faces.Original_Length (Table_Info) = 4, "woff2 face original table length");
   Assert (Shaping.Faces.Transformed_Length (Table_Info) = 4, "woff2 face transformed table length");
   Assert (not Shaping.Faces.Is_Compressed (Table_Info), "woff2 face table is not compressed");
   Assert (not Shaping.Faces.Is_Transformed (Table_Info), "woff2 face table is not transformed");
   Status := Shaping.Faces.Table_Data (Face, Table_Info, Table_View);
   Assert (Shaping.Results.Is_Success (Status), "untransformed woff2 face table data succeeds");
   declare
      Reconstructed_Table : Shaping.Byte_Array (1 .. 4) := [others => 0];
      Written : Natural;
   begin
      Status := Shaping.Faces.Reconstruct_Table_Data (Face, Table_Info, Reconstructed_Table, Written);
      Assert (Shaping.Results.Is_Success (Status), "untransformed woff2 face table reconstructs");
      Assert (Written = 4, "untransformed woff2 face reconstructed table length");
      Assert (Reconstructed_Table = Payload, "untransformed woff2 face reconstructed payload");
   end;
   Status := Shaping.Faces.Read_U32_BE (Table_View, 0, U32_Value);
   Assert (Shaping.Results.Is_Success (Status), "untransformed woff2 table payload read");
   Assert (U32_Value = 16#1234_5678#, "untransformed woff2 payload value");
   declare
      Transformed_WOFF2_Face : Shaping.Faces.Face;
      WOFF2_With_Transform : aliased Shaping.Byte_Array := WOFF2_Data;
   begin
      WOFF2_With_Transform (24) := 3;
      WOFF2_With_Transform (49) := 16#41#;
      WOFF2_With_Transform (51) := 3;
      WOFF2_With_Transform (52 .. 54) := [16#12#, 16#34#, 16#56#];
      Status :=
        Shaping.Faces.From_Owned_Bytes
          (WOFF2_With_Transform'Unchecked_Access, Transformed_WOFF2_Face);
      Assert (Shaping.Results.Is_Success (Status), "transformed woff2 face validation succeeds");
      Status := Shaping.Faces.Table (Transformed_WOFF2_Face, 0, 1, Table_Info);
      Assert (Shaping.Results.Is_Success (Status), "transformed woff2 face table metadata");
      Assert (Shaping.Faces.Transform_Version (Table_Info) = 1, "transformed woff2 face transform version");
      Assert (Shaping.Faces.Transformed_Length (Table_Info) = 3, "transformed woff2 face transformed length");
      Assert (Shaping.Faces.Is_Transformed (Table_Info), "transformed woff2 face table predicate");
      Status := Shaping.Faces.Table_Data (Transformed_WOFF2_Face, Table_Info, Table_View);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Unsupported_Format,
              "transformed woff2 face table data requires reconstruction");
      declare
         Reconstructed_Table : Shaping.Byte_Array (1 .. 4) := [others => 0];
         Written : Natural;
      begin
         Status :=
           Shaping.Faces.Reconstruct_Table_Data
             (Transformed_WOFF2_Face, Table_Info, Reconstructed_Table, Written);
         Assert (Shaping.Results.Code (Status) = Shaping.Errors.Unsupported_Format,
                 "transformed woff2 face reconstruction rejects transformed table");
         Assert (Written = 0, "transformed woff2 face reconstruction clears written");
      end;
   end;
   Broken_WOFF2_Data := WOFF2_Data;
   Broken_WOFF2_Data (50) := 0;
   Status :=
     Shaping.Containers.WOFF2.Validate_Bytes
       (Broken_WOFF2_Data'Unchecked_Access, Public_WOFF2_Status, Public_Table_Count);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "public woff2 byte validation rejects zero length");
   Assert (Public_WOFF2_Status = Shaping.Containers.WOFF2.Structurally_Invalid,
           "public malformed woff2 status");
   Assert (Public_Table_Count = 0, "public malformed woff2 clears table count");
   Status := Shaping.Faces.From_Owned_Bytes (Broken_WOFF2_Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "woff2 zero original length fails");
   Assert (not Shaping.Faces.Is_Valid (Face), "failed woff2 output is invalid");
   Status := Shaping.Faces.From_Owned_Bytes (Font_Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Is_Success (Status), "sfnt face restored after woff tests");

   Status := Shaping.Faces.Table (Face, 0, 1, Table_Info);
   Assert (Shaping.Results.Is_Success (Status), "table metadata by index");
   Assert (Shaping.Tags.Image (Shaping.Tags.Tag_Value (Shaping.Faces.Tag (Table_Info))) = "head",
           "table metadata tag");
   Assert (Shaping.Faces.Offset (Table_Info) = 28, "table metadata offset");
   Assert (Shaping.Faces.Length (Table_Info) = 4, "table metadata length");
   Assert (Shaping.Faces.Checksum (Table_Info) = 16#1234_5678#,
           "table metadata checksum");
   Status := Shaping.Faces.Table_Data (Face, Table_Info, Table_View);
   Assert (Shaping.Results.Is_Success (Status), "table view creation");
   Assert (Shaping.Faces.Byte_Length (Table_View) = 4, "table view length");

   Status := Shaping.Faces.Read_Byte (Table_View, 2, Byte_Value);
   Assert (Shaping.Results.Is_Success (Status), "table byte read succeeds");
   Assert (Byte_Value = 16#56#, "table byte read value");

   Status := Shaping.Faces.Read_U16_BE (Table_View, 1, U16_Value);
   Assert (Shaping.Results.Is_Success (Status), "table u16 read succeeds");
   Assert (U16_Value = 16#3456#, "table u16 read value");

   Status := Shaping.Faces.Read_U32_BE (Table_View, 0, U32_Value);
   Assert (Shaping.Results.Is_Success (Status), "table u32 read succeeds");
   Assert (U32_Value = 16#1234_5678#, "table u32 read value");

   Status := Shaping.Faces.Read_U32_BE (Table_View, 1, U32_Value);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "out-of-bounds table u32 fails");
   Assert (U32_Value = 0, "failed table u32 read clears output");

   Status :=
     Shaping.Faces.Find_Table
       (Item => Face,
        Face_Number => 0,
        Tag => Shaping.Tags.Table_Tag (Shaping.Tags.Make ('h', 'e', 'a', 'd')),
        Info => Table_Info);
   Assert (Shaping.Results.Is_Success (Status), "table metadata by tag");

   Status :=
     Shaping.Faces.Find_Table
       (Item => Face,
        Face_Number => 0,
        Tag => Shaping.Tags.Table_Tag (Shaping.Tags.Make ('c', 'm', 'a', 'p')),
        Info => Table_Info);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
           "missing table lookup fails");
   Assert (Shaping.Tags.Image (Shaping.Tags.Tag_Value (Shaping.Faces.Tag (Table_Info))) = "GDEF",
           "missing table lookup clears output");
   Assert
     (Shaping.Faces.Contains_Table
        (Item => Face,
         Face_Number => 0,
         Tag => Shaping.Tags.Table_Tag (Shaping.Tags.Make ('h', 'e', 'a', 'd'))),
      "contains existing table");
   Assert
     (not Shaping.Faces.Contains_Table
        (Item => Face,
         Face_Number => 0,
         Tag => Shaping.Tags.Table_Tag (Shaping.Tags.Make ('c', 'm', 'a', 'p'))),
      "does not contain missing table");

   Table_Cursor := Shaping.Faces.Iterate_Tables (Face, 0);
   Assert (Shaping.Faces.Has_Element (Table_Cursor), "table iterator has first element");
   Status := Shaping.Faces.Element (Table_Cursor, Table_Info);
   Assert (Shaping.Results.Is_Success (Status), "table iterator element succeeds");
   Assert (Shaping.Tags.Image (Shaping.Tags.Tag_Value (Shaping.Faces.Tag (Table_Info))) = "head",
           "table iterator element tag");
   Status := Shaping.Faces.Next (Table_Cursor);
   Assert (Shaping.Results.Is_Success (Status), "table iterator next succeeds");
   Assert (not Shaping.Faces.Has_Element (Table_Cursor), "table iterator reaches end");
   Status := Shaping.Faces.Element (Table_Cursor, Table_Info);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
           "table iterator end element fails");
   Assert (Shaping.Tags.Image (Shaping.Tags.Tag_Value (Shaping.Faces.Tag (Table_Info))) = "GDEF",
           "table iterator end clears output");

   Status :=
     Shaping.Internal.Synthetic_SFNT.Build_Single_Table
       (Output => Broken_Font_Data'Unchecked_Access,
        Table_Tag => 16#636D_6170#,
        Payload => Payload,
        Written => Written);
   Assert (Shaping.Results.Is_Success (Status), "synthetic cmap sfnt builds");
   Broken_Font_Data (18) := 16#FF#;
   Status :=
     Shaping.Faces.From_Owned_Bytes
       (Broken_Font_Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "non-head checksum mismatch fails");
   Assert (not Shaping.Faces.Is_Valid (Face), "failed face output is invalid");

   Status :=
     Shaping.Internal.Synthetic_SFNT.Build_Two_Tables
       (Output => Two_Table_Data'Unchecked_Access,
        First_Tag => 16#6865_6164#,
        First_Payload => Payload,
        Second_Tag => 16#636D_6170#,
        Second_Payload => Other_Payload,
        Duplicate_Tag => False,
        Overlap_Tables => False,
        Written => Written);
   Assert (Shaping.Results.Is_Success (Status), "two-table sfnt builds");
   Assert (Written = 52, "two-table sfnt length");

   Status := Shaping.Faces.From_Owned_Bytes (Two_Table_Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Is_Success (Status), "two-table face validates");
   Status := Shaping.Faces.Table_Count (Face, 0, Count);
   Assert (Shaping.Results.Is_Success (Status), "two-table count succeeds");
   Assert (Count = 2, "two-table count");
   Table_Cursor := Shaping.Faces.Iterate_Tables (Face, 0);
   Status := Shaping.Faces.Element (Table_Cursor, Table_Info);
   Assert (Shaping.Results.Is_Success (Status), "two-table first element");
   Assert (Shaping.Tags.Image (Shaping.Tags.Tag_Value (Shaping.Faces.Tag (Table_Info))) = "head",
           "two-table first tag");
   Status := Shaping.Faces.Next (Table_Cursor);
   Assert (Shaping.Results.Is_Success (Status), "two-table iterator advances");
   Status := Shaping.Faces.Element (Table_Cursor, Table_Info);
   Assert (Shaping.Results.Is_Success (Status), "two-table second element");
   Assert (Shaping.Tags.Image (Shaping.Tags.Tag_Value (Shaping.Faces.Tag (Table_Info))) = "cmap",
           "two-table second tag");
   Assert (Shaping.Faces.Offset (Table_Info) = 48, "two-table second offset");

   declare
      Request : Shaping.Subsetting.Subset_Request := Shaping.Subsetting.Defaults;
      Updated_Request : Shaping.Subsetting.Subset_Request;
      Axis_Request : Shaping.Subsetting.Subset_Request := Shaping.Subsetting.Defaults;
      Instance_Request : Shaping.Subsetting.Subset_Request := Shaping.Subsetting.Defaults;
      Pin_Request : Shaping.Subsetting.Subset_Request := Shaping.Subsetting.Defaults;
      Palette_Request : Shaping.Subsetting.Subset_Request := Shaping.Subsetting.Defaults;
      Feature_Request : Shaping.Subsetting.Subset_Request := Shaping.Subsetting.Defaults;
      Script_Request : Shaping.Subsetting.Subset_Request := Shaping.Subsetting.Defaults;
      Language_Request : Shaping.Subsetting.Subset_Request := Shaping.Subsetting.Defaults;
      Code_Point_Request : Shaping.Subsetting.Subset_Request := Shaping.Subsetting.Defaults;
      Glyph_Range_Request : Shaping.Subsetting.Subset_Request := Shaping.Subsetting.Defaults;
      Name_Request : Shaping.Subsetting.Subset_Request := Shaping.Subsetting.Defaults;
      Dependency_Request : Shaping.Subsetting.Subset_Request := Shaping.Subsetting.Defaults;
      Workspace : Shaping.Subsetting.Subset_Workspace;
      Subset_Result : Shaping.Subsetting.Subset_Result;
      Subset_Face : Shaping.Faces.Face;
      Subset_JSON : String (1 .. 3_072);
      Small_Subset_JSON : String (1 .. 16);
      Subset_JSON_Written : Natural;
      Estimated_Subset_Length : Shaping.Byte_Count;
      Output_Fingerprint : Shaping.Faces.Fingerprints.SHA256_Fingerprint;
      Expected_Output_Fingerprint : Shaping.Faces.Fingerprints.SHA256_Fingerprint;
      Source_Fingerprint : Shaping.Faces.Fingerprints.SHA256_Fingerprint;
      Expected_Source_Fingerprint : Shaping.Faces.Fingerprints.SHA256_Fingerprint;
      Axis_Pin : Shaping.Subsetting.Axis_Pin;
      Scalar_Range : Shaping.Subsetting.Code_Point_Range;
      Glyph_Range_Result : Shaping.Subsetting.Glyph_Range;
      Dependency_Result : Shaping.Subsetting.Explicit_Dependency;
      Closure_Edge_Result : Shaping.Subsetting.Closure_Edge;
      Atomic_Path : constant String := "/tmp/shaping_subset_atomic_output.sfnt";
      Atomic_Temporary_Path : constant String := "/tmp/shaping_subset_atomic_output.sfnt.tmp";
      Sink : Test_Output_Sink;
   begin
      Assert
        (Shaping.Subsetting.Requested_Output_Format (Request) = Shaping.Containers.SFNT_Format,
         "subset default output format");
      Assert
        (Shaping.Subsetting.Image (Shaping.Subsetting.Retain_Original_Glyph_IDs)
         = "retain-original-glyph-ids",
         "subset retain original glyph ids image");
      Assert
        (Shaping.Subsetting.Image (Shaping.Subsetting.Dense_Renumbering) = "dense-renumbering",
         "subset dense renumbering image");
      Assert
        (Shaping.Subsetting.Image (Shaping.Subsetting.Retain_All_Tables) = "retain-all-tables",
         "subset retain all tables image");
      Assert
        (Shaping.Subsetting.Image (Shaping.Subsetting.Retain_Requested_Tables)
         = "retain-requested-tables",
         "subset retain requested tables image");
      Assert
        (Shaping.Subsetting.Image (Shaping.Subsetting.Drop_Unknown_Tables)
         = "drop-unknown-tables",
         "subset drop unknown tables image");
      Assert
        (Shaping.Subsetting.Image (Shaping.Subsetting.Preserve_Unknown_Tables_When_Glyph_IDs_Stable)
         = "preserve-unknown-tables-when-glyph-ids-stable",
         "subset preserve stable unknown tables image");
      Assert
        (Shaping.Subsetting.Image (Shaping.Subsetting.Preserve_Unknown_Tables_Unconditionally)
         = "preserve-unknown-tables-unconditionally",
         "subset preserve unknown tables image");
      Assert
        (Shaping.Subsetting.Image (Shaping.Subsetting.Directly_Requested)
         = "directly-requested",
         "subset directly requested reason image");
      Assert
        (Shaping.Subsetting.Image (Shaping.Subsetting.Transitively_Required)
         = "transitively-required",
         "subset transitively required reason image");
      Assert
        (Shaping.Subsetting.Image (Shaping.Subsetting.Policy_Retained) = "policy-retained",
         "subset policy retained reason image");
      Assert
        (Shaping.Subsetting.Image (Shaping.Subsetting.Compatibility_Retained)
         = "compatibility-retained",
         "subset compatibility retained reason image");
      Assert (Shaping.Subsetting.Image (Shaping.Subsetting.Unicode_Dependency) = "unicode",
              "subset unicode dependency image");
      Assert (Shaping.Subsetting.Image (Shaping.Subsetting.Glyph_Dependency) = "glyph",
              "subset glyph dependency image");
      Assert (Shaping.Subsetting.Image (Shaping.Subsetting.Layout_Dependency) = "layout",
              "subset layout dependency image");
      Assert (Shaping.Subsetting.Image (Shaping.Subsetting.Color_Dependency) = "color",
              "subset color dependency image");
      Assert (Shaping.Subsetting.Image (Shaping.Subsetting.Variation_Dependency) = "variation",
              "subset variation dependency image");
      Assert (Shaping.Subsetting.Image (Shaping.Subsetting.Metadata_Dependency) = "metadata",
              "subset metadata dependency image");
      Assert (Shaping.Subsetting.Image (Shaping.Subsetting.Table_Dependency) = "table",
              "subset table dependency image");
      Assert
        (Shaping.Subsetting.Requested_Unknown_Table_Policy (Request)
         = Shaping.Subsetting.Preserve_Unknown_Tables_When_Glyph_IDs_Stable,
         "subset default unknown table policy");
      Assert
        (Shaping.Subsetting.Requested_Output_Length_Limit (Request)
         = Shaping.Subsetting.Default_Max_Subset_Output_Length,
         "subset default output length limit");
      Assert (Shaping.Subsetting.Requested_Source_Face_Index (Request) = 0,
              "subset default source face index");
      Status :=
        Shaping.Subsetting.Set_Output_Length_Limit
          (Request => Request,
           Limit => 0,
           Result => Updated_Request);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "subset rejects zero output length limit");
      Status :=
        Shaping.Subsetting.Set_Output_Format
          (Request => Request,
           Format => Shaping.Containers.TTC_Format,
           Result => Updated_Request);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "subset rejects collection output format");
      Assert
        (Shaping.Subsetting.Requested_Output_Format (Updated_Request) = Shaping.Containers.SFNT_Format,
         "subset rejected output format leaves request unchanged");
      Status :=
        Shaping.Subsetting.Include_Glyph
          (Request => Request,
           Glyph => 42,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset glyph include");
      Request := Shaping.Subsetting.With_Glyph_ID_Policy (Updated_Request,
                                                          Shaping.Subsetting.Dense_Renumbering);
      Status :=
        Shaping.Subsetting.Include_Glyph_Range
          (Request => Request,
           First => 50,
           Last => 55,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset glyph range include");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Include_Glyph_Range
          (Request => Request,
           First => 50,
           Last => 55,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset duplicate glyph range include");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Include_Glyph_Range
          (Request => Request,
           First => 55,
           Last => 50,
           Result => Updated_Request);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "subset rejects reversed glyph range");
      for Glyph_Range_Number in 1 .. Shaping.Subsetting.Max_Subset_Glyph_Ranges loop
         Status :=
           Shaping.Subsetting.Include_Glyph_Range
             (Request => Glyph_Range_Request,
              First => Shaping.Glyph_ID (Glyph_Range_Number * 2),
              Last => Shaping.Glyph_ID (Glyph_Range_Number * 2 + 1),
              Result => Updated_Request);
         Assert (Shaping.Results.Is_Success (Status), "subset glyph ranges fill");
         Glyph_Range_Request := Updated_Request;
      end loop;
      Status :=
        Shaping.Subsetting.Include_Glyph_Range
          (Request => Glyph_Range_Request,
           First => 16#1000#,
           Last => 16#1001#,
           Result => Updated_Request);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "subset glyph range capacity failure");
      Request := Shaping.Subsetting.With_Table_Retention
        (Request, Shaping.Subsetting.Retain_Requested_Tables);
      Status :=
        Shaping.Subsetting.Include_Table
          (Request => Request,
           Tag => Shaping.Tags.Table_Tag (Shaping.Tags.Make ('h', 'e', 'a', 'd')),
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset table include");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Include_Axis
          (Request => Request,
           Tag => Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'g', 'h', 't')),
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset axis include");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Include_Axis
          (Request => Request,
           Tag => Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'g', 'h', 't')),
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset duplicate axis include");
      Request := Updated_Request;
      for Axis_Index in 1 .. Shaping.Subsetting.Max_Subset_Axes loop
         Status :=
           Shaping.Subsetting.Include_Axis
             (Request => Axis_Request,
              Tag => Shaping.Tags.Axis_Tag
                (Shaping.Tags.Make
                   ('a',
                    Character'Val (64 + Axis_Index / 16),
                    Character'Val (64 + Axis_Index mod 16),
                    'x')),
              Result => Updated_Request);
         Assert (Shaping.Results.Is_Success (Status), "subset axis request fills");
         Axis_Request := Updated_Request;
      end loop;
      Status :=
        Shaping.Subsetting.Include_Axis
          (Request => Axis_Request,
           Tag => Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('o', 'v', 'r', 'f')),
           Result => Updated_Request);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "subset axis include capacity failure");
      Status :=
        Shaping.Subsetting.Include_Named_Instance
          (Request => Request,
           Instance => Shaping.Fonts.No_Named_Instance,
           Result => Updated_Request);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "subset rejects empty named instance");
      Status :=
        Shaping.Subsetting.Include_Named_Instance
          (Request => Request,
           Instance => 2,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset named instance include");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Include_Named_Instance
          (Request => Request,
           Instance => 2,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset duplicate named instance include");
      Request := Updated_Request;
      for Instance_Index in 1 .. Shaping.Subsetting.Max_Subset_Named_Instances loop
         Status :=
           Shaping.Subsetting.Include_Named_Instance
             (Request => Instance_Request,
              Instance => Shaping.Fonts.Named_Instance_ID (Instance_Index),
              Result => Updated_Request);
         Assert (Shaping.Results.Is_Success (Status), "subset named instance request fills");
         Instance_Request := Updated_Request;
      end loop;
      Status :=
        Shaping.Subsetting.Include_Named_Instance
          (Request => Instance_Request,
           Instance => Shaping.Fonts.Named_Instance_ID
             (Shaping.Subsetting.Max_Subset_Named_Instances + 1),
           Result => Updated_Request);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "subset named instance capacity failure");
      Status :=
        Shaping.Subsetting.Include_Axis_Pin
          (Request => Request,
           Pin => (Tag => Shaping.Tags.Axis_Tag'([others => 0]), Coordinate => 0),
           Result => Updated_Request);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "subset rejects empty axis pin");
      Status :=
        Shaping.Subsetting.Include_Axis_Pin
          (Request => Request,
           Pin =>
             (Tag => Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'd', 't', 'h')),
              Coordinate => 16#0001_0000#),
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset axis pin include");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Include_Axis_Pin
          (Request => Request,
           Pin =>
             (Tag => Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'd', 't', 'h')),
              Coordinate => 16#0002_0000#),
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset duplicate axis pin replaces");
      Request := Updated_Request;
      for Pin_Index in 1 .. Shaping.Subsetting.Max_Subset_Axis_Pins loop
         Status :=
           Shaping.Subsetting.Include_Axis_Pin
             (Request => Pin_Request,
              Pin =>
                (Tag => Shaping.Tags.Axis_Tag
                   (Shaping.Tags.Make
                      ('p',
                       Character'Val (64 + Pin_Index / 16),
                       Character'Val (64 + Pin_Index mod 16),
                       'x')),
                 Coordinate => Shaping.Variation_Coordinate (Pin_Index)),
              Result => Updated_Request);
         Assert (Shaping.Results.Is_Success (Status), "subset axis pin request fills");
         Pin_Request := Updated_Request;
      end loop;
      Status :=
        Shaping.Subsetting.Include_Axis_Pin
          (Request => Pin_Request,
           Pin =>
             (Tag => Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('o', 'v', 'r', 'p')),
              Coordinate => 0),
           Result => Updated_Request);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "subset axis pin capacity failure");
      Status :=
        Shaping.Subsetting.Include_Palette
          (Request => Request,
           Palette => 3,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset palette include");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Include_Palette
          (Request => Request,
           Palette => 3,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset duplicate palette include");
      Request := Updated_Request;
      for Palette_Number in 1 .. Shaping.Subsetting.Max_Subset_Palettes loop
         Status :=
           Shaping.Subsetting.Include_Palette
             (Request => Palette_Request,
              Palette => Shaping.Palette_Index (Palette_Number),
              Result => Updated_Request);
         Assert (Shaping.Results.Is_Success (Status), "subset palette request fills");
         Palette_Request := Updated_Request;
      end loop;
      Status :=
        Shaping.Subsetting.Include_Palette
          (Request => Palette_Request,
           Palette => Shaping.Palette_Index (Shaping.Subsetting.Max_Subset_Palettes + 1),
           Result => Updated_Request);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "subset palette capacity failure");
      Status :=
        Shaping.Subsetting.Include_Color_Glyph
          (Request => Request,
           Glyph => 42,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset color glyph include");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Include_Feature
          (Request => Request,
           Tag => Shaping.Tags.Feature_Liga,
           Value => 1,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset feature include");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Include_Feature
          (Request => Request,
           Tag => Shaping.Tags.Feature_Liga,
           Value => 0,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset duplicate feature replaces");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Include_Feature_Range
          (Request => Request,
           Tag => Shaping.Tags.Feature_Rlig,
           Value => 1,
           First_Cluster => 2,
           Last_Cluster => 5,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset ranged feature include");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Include_Feature_Range
          (Request => Request,
           Tag => Shaping.Tags.Feature_Rlig,
           Value => 1,
           First_Cluster => 5,
           Last_Cluster => 2,
           Result => Updated_Request);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "subset invalid ranged feature rejected");
      for Feature_Number in 1 .. Shaping.Subsetting.Max_Subset_Features loop
         Status :=
           Shaping.Subsetting.Include_Feature
             (Request => Feature_Request,
              Tag => Shaping.Tags.Feature_Tag
                (Shaping.Tags.Make
                   ('f',
                    Character'Val (64 + Feature_Number / 16),
                    Character'Val (64 + Feature_Number mod 16),
                    't')),
              Value => Shaping.Features.Feature_Value (Feature_Number),
              Result => Updated_Request);
         Assert (Shaping.Results.Is_Success (Status), "subset feature request fills");
         Feature_Request := Updated_Request;
      end loop;
      Status :=
        Shaping.Subsetting.Include_Feature
          (Request => Feature_Request,
           Tag => Shaping.Tags.Feature_Tag (Shaping.Tags.Make ('o', 'v', 'r', 'f')),
           Value => 1,
           Result => Updated_Request);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "subset feature capacity failure");
      Status :=
        Shaping.Subsetting.Include_Script
          (Request => Request,
           Script => Shaping.Scripts.Unknown_Script,
           Result => Updated_Request);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "subset rejects unknown script");
      Status :=
        Shaping.Subsetting.Include_Script
          (Request => Request,
           Script => Shaping.Scripts.Arabic_Script,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset script include");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Include_Script
          (Request => Request,
           Script => Shaping.Scripts.Arabic_Script,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset duplicate script include");
      Request := Updated_Request;
      for Script_Number in 1 .. Shaping.Subsetting.Max_Subset_Scripts loop
         Status :=
           Shaping.Subsetting.Include_Script
             (Request => Script_Request,
              Script => Shaping.Scripts.Script_ID (Script_Number),
              Result => Updated_Request);
         Assert (Shaping.Results.Is_Success (Status), "subset script request fills");
         Script_Request := Updated_Request;
      end loop;
      Status :=
        Shaping.Subsetting.Include_Script
          (Request => Script_Request,
           Script => Shaping.Scripts.Script_ID (Shaping.Subsetting.Max_Subset_Scripts + 1),
           Result => Updated_Request);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "subset script capacity failure");
      Status :=
        Shaping.Subsetting.Include_Language
          (Request => Request,
           Language => Shaping.Languages.Default_Language,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset default language include");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Include_Language
          (Request => Request,
           Language => Shaping.Languages.Default_Language,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset duplicate language include");
      Request := Updated_Request;
      for Language_Number in 0 .. Shaping.Subsetting.Max_Subset_Languages - 1 loop
         Status :=
           Shaping.Subsetting.Include_Language
             (Request => Language_Request,
              Language => Shaping.Languages.Language_ID (Language_Number),
              Result => Updated_Request);
         Assert (Shaping.Results.Is_Success (Status), "subset language request fills");
         Language_Request := Updated_Request;
      end loop;
      Status :=
        Shaping.Subsetting.Include_Language
          (Request => Language_Request,
           Language => Shaping.Languages.Language_ID (Shaping.Subsetting.Max_Subset_Languages),
           Result => Updated_Request);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "subset language capacity failure");
      Status :=
        Shaping.Subsetting.Include_Code_Point
          (Request => Request,
           Scalar => 16#0041#,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset code point include");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Include_Code_Point
          (Request => Request,
           Scalar => 16#0041#,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset duplicate code point include");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Include_Code_Point_Range
          (Request => Request,
           First => 16#0300#,
           Last => 16#036F#,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset code point range include");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Include_Code_Point_Range
          (Request => Request,
           First => 16#036F#,
           Last => 16#0300#,
           Result => Updated_Request);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "subset rejects reversed code point range");
      for Range_Number in 1 .. Shaping.Subsetting.Max_Subset_Code_Point_Ranges loop
         Status :=
           Shaping.Subsetting.Include_Code_Point_Range
             (Request => Code_Point_Request,
              First => Shaping.Code_Point (Range_Number * 2),
              Last => Shaping.Code_Point (Range_Number * 2 + 1),
              Result => Updated_Request);
         Assert (Shaping.Results.Is_Success (Status), "subset code point ranges fill");
         Code_Point_Request := Updated_Request;
      end loop;
      Status :=
        Shaping.Subsetting.Include_Code_Point
          (Request => Code_Point_Request,
           Scalar => 16#1000#,
           Result => Updated_Request);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "subset code point range capacity failure");
      Status :=
        Shaping.Subsetting.Include_Name
          (Request => Request,
           Name => Shaping.OpenType.Names.Full_Font_Name,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset name include");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Include_Name
          (Request => Request,
           Name => Shaping.OpenType.Names.Full_Font_Name,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset duplicate name include");
      Request := Updated_Request;
      for Name_Number in 1 .. Shaping.Subsetting.Max_Subset_Names loop
         Status :=
           Shaping.Subsetting.Include_Name
             (Request => Name_Request,
              Name => Shaping.OpenType.Names.Name_ID (Name_Number),
              Result => Updated_Request);
         Assert (Shaping.Results.Is_Success (Status), "subset name request fills");
         Name_Request := Updated_Request;
      end loop;
      Status :=
        Shaping.Subsetting.Include_Name
          (Request => Name_Request,
           Name => Shaping.OpenType.Names.Name_ID (Shaping.Subsetting.Max_Subset_Names + 1),
           Result => Updated_Request);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "subset name capacity failure");
      Status :=
        Shaping.Subsetting.Include_Dependency
          (Request => Request,
           Dependency => (Kind => Shaping.Subsetting.Color_Dependency, Identifier => 7),
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset dependency include");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Include_Dependency
          (Request => Request,
           Dependency => (Kind => Shaping.Subsetting.Color_Dependency, Identifier => 7),
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset duplicate dependency include");
      Request := Updated_Request;
      for Dependency_Number in 1 .. Shaping.Subsetting.Max_Subset_Dependencies loop
         Status :=
           Shaping.Subsetting.Include_Dependency
             (Request => Dependency_Request,
              Dependency =>
                (Kind => Shaping.Subsetting.Layout_Dependency,
                 Identifier => Shaping.Subsetting.Dependency_ID (Dependency_Number)),
              Result => Updated_Request);
         Assert (Shaping.Results.Is_Success (Status), "subset dependency request fills");
         Dependency_Request := Updated_Request;
      end loop;
      Status :=
        Shaping.Subsetting.Include_Dependency
          (Request => Dependency_Request,
           Dependency =>
             (Kind => Shaping.Subsetting.Layout_Dependency,
              Identifier => Shaping.Subsetting.Dependency_ID
                (Shaping.Subsetting.Max_Subset_Dependencies + 1)),
           Result => Updated_Request);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "subset dependency capacity failure");

      Shaping.Internal.Subset_Graphs.Clear (Subset_Graph);
      Shaping.Internal.Subset_Graphs.Include_Root
        (Graph => Subset_Graph,
         Node => (Kind => Shaping.Internal.Subset_Graphs.Glyph_Node, Identifier => 42),
         Added => Subset_Graph_Added,
         Status => Status);
      Assert (Shaping.Results.Is_Success (Status), "subset graph root succeeds");
      Assert (Subset_Graph_Added, "subset graph root reports added");
      Shaping.Internal.Subset_Graphs.Include_Root
        (Graph => Subset_Graph,
         Node => (Kind => Shaping.Internal.Subset_Graphs.Glyph_Node, Identifier => 42),
         Added => Subset_Graph_Added,
         Status => Status);
      Assert (Shaping.Results.Is_Success (Status), "subset graph duplicate root succeeds");
      Assert (not Subset_Graph_Added, "subset graph duplicate root reports unchanged");
      Shaping.Internal.Subset_Graphs.Include_Edge
        (Graph => Subset_Graph,
         From => (Kind => Shaping.Internal.Subset_Graphs.Glyph_Node, Identifier => 42),
         To => (Kind => Shaping.Internal.Subset_Graphs.Color_Node, Identifier => 7),
         Added => Subset_Graph_Added,
         Status => Status);
      Assert (Shaping.Results.Is_Success (Status), "subset graph edge succeeds");
      Assert (Subset_Graph_Added, "subset graph edge reports added");
      Shaping.Internal.Subset_Graphs.Include_Edge
        (Graph => Subset_Graph,
         From => (Kind => Shaping.Internal.Subset_Graphs.Color_Node, Identifier => 7),
         To => (Kind => Shaping.Internal.Subset_Graphs.Table_Node, Identifier => 1),
         Added => Subset_Graph_Added,
         Status => Status);
      Assert (Shaping.Results.Is_Success (Status), "subset graph transitive edge succeeds");
      Shaping.Internal.Subset_Graphs.Include_Edge
        (Graph => Subset_Graph,
         From => (Kind => Shaping.Internal.Subset_Graphs.Color_Node, Identifier => 7),
         To => (Kind => Shaping.Internal.Subset_Graphs.Table_Node, Identifier => 1),
         Added => Subset_Graph_Added,
         Status => Status);
      Assert (Shaping.Results.Is_Success (Status), "subset graph duplicate edge succeeds");
      Assert (not Subset_Graph_Added, "subset graph duplicate edge reports unchanged");
      Assert (Shaping.Internal.Subset_Graphs.Node_Count (Subset_Graph) = 3,
              "subset graph node count");
      Assert (Shaping.Internal.Subset_Graphs.Edge_Count (Subset_Graph) = 2,
              "subset graph edge count");
      Subset_Graph_Node := Shaping.Internal.Subset_Graphs.Node_At (Subset_Graph, 2);
      Assert (Subset_Graph_Node.Kind = Shaping.Internal.Subset_Graphs.Color_Node,
              "subset graph node kind");
      Assert (Subset_Graph_Node.Identifier = 7, "subset graph node identifier");
      Subset_Graph_Node := Shaping.Internal.Subset_Graphs.Node_At (Subset_Graph, 4);
      Assert (Subset_Graph_Node.Kind = Shaping.Internal.Subset_Graphs.Glyph_Node,
              "subset graph out-of-range node kind");
      Assert (Subset_Graph_Node.Identifier = 0, "subset graph out-of-range node identifier");
      Shaping.Internal.Subset_Graphs.Compute_Closure
        (Graph => Subset_Graph,
         Rounds => Subset_Graph_Rounds,
         Status => Status);
      Assert (Shaping.Results.Is_Success (Status), "subset graph closure succeeds");
      Assert (Subset_Graph_Rounds = 1, "subset graph closure rounds");
      Assert
        (Shaping.Internal.Subset_Graphs.Is_Reachable
           (Graph => Subset_Graph,
            Node => (Kind => Shaping.Internal.Subset_Graphs.Table_Node, Identifier => 1)),
         "subset graph transitive dependency is reachable");
      Assert
        (not Shaping.Internal.Subset_Graphs.Is_Reachable
           (Graph => Subset_Graph,
            Node => (Kind => Shaping.Internal.Subset_Graphs.Table_Node, Identifier => 2)),
         "subset graph absent dependency is unreachable");

      Status :=
        Shaping.Subsetting.Estimate_SFNT_Output_Length
          (Source => Face,
           Request => Request,
           Required => Estimated_Subset_Length);
      Assert (Shaping.Results.Is_Success (Status), "subset sfnt estimate succeeds");
      Assert (Estimated_Subset_Length = 32, "subset sfnt estimate value");
      Status :=
        Shaping.Subsetting.Subset_To_SFNT
          (Source => Face,
           Request => Request,
           Workspace => Workspace,
           Output => Subset_Output'Unchecked_Access,
           Result => Subset_Result);
      Assert (Shaping.Results.Is_Success (Status), "subset to sfnt succeeds");
      Assert (Shaping.Subsetting.Is_Success (Subset_Result), "subset result successful");
      Assert (Shaping.Subsetting.Output_Length (Subset_Result) = 32, "subset output length");
      Assert (Shaping.Subsetting.Output_Format (Subset_Result) = Shaping.Containers.SFNT_Format,
              "subset output format");
      Assert
        (Shaping.Subsetting.Output_Glyph_ID_Policy (Subset_Result)
         = Shaping.Subsetting.Dense_Renumbering,
         "subset glyph id policy");
      Assert
        (Shaping.Subsetting.Output_Table_Retention_Policy (Subset_Result)
         = Shaping.Subsetting.Retain_Requested_Tables,
         "subset table retention policy");
      Assert
        (Shaping.Subsetting.Output_Length_Limit (Subset_Result)
         = Shaping.Subsetting.Default_Max_Subset_Output_Length,
         "subset output length limit");
      Assert (Shaping.Subsetting.Output_Source_Face_Index (Subset_Result) = 0,
              "subset output source face index");
      Assert (Shaping.Subsetting.Closure_Node_Count (Subset_Result) = 18,
              "subset closure node count");
      Assert (Shaping.Subsetting.Closure_Edge_Count (Subset_Result) = 0,
              "subset closure edge count");
      Assert (Shaping.Subsetting.Closure_Round_Count (Subset_Result) = 0,
              "subset closure round count");
      Dependency_Result := Shaping.Subsetting.Closure_Node (Subset_Result, 1);
      Assert (Dependency_Result.Kind = Shaping.Subsetting.Table_Dependency,
              "subset closure first node kind");
      Assert (Dependency_Result.Identifier = 16#6865_6164#,
              "subset closure first node identifier");
      Closure_Edge_Result := Shaping.Subsetting.Closure_Graph_Edge (Subset_Result, 1);
      Assert (Closure_Edge_Result.From.Kind = Shaping.Subsetting.Glyph_Dependency,
              "subset closure out-of-range edge from kind");
      Assert (Closure_Edge_Result.From.Identifier = 0,
              "subset closure out-of-range edge from identifier");
      Assert (Shaping.Subsetting.Retained_Table_Count (Subset_Result) = 1,
              "subset retained table count");
      Assert
        (Shaping.Subsetting.Retained_Table (Subset_Result, 1)
         = Shaping.Tags.Table_Tag (Shaping.Tags.Make ('h', 'e', 'a', 'd')),
         "subset retained table tag accessor");
      Assert
        (Shaping.Subsetting.Retained_Table_Reason (Subset_Result, 1)
         = Shaping.Subsetting.Directly_Requested,
         "subset retained table reason is direct");
      Assert (Shaping.Subsetting.Retained_Table_Length (Subset_Result, 1) = 4,
              "subset retained table length");
      Assert
        (Shaping.Subsetting.Retained_Table_Checksum (Subset_Result, 1)
         = Shaping.Subsetting.Table_Checksum_Value (16#1234_5678#),
         "subset retained table checksum");
      Assert
        (Shaping.Subsetting.Retained_Table (Subset_Result, 2) = Shaping.Tags.Table_GDEF,
         "subset out-of-range table tag is sentinel");
      Assert
        (Shaping.Subsetting.Retained_Table_Reason (Subset_Result, 2)
         = Shaping.Subsetting.Policy_Retained,
         "subset out-of-range table reason is policy");
      Assert (Shaping.Subsetting.Retained_Table_Length (Subset_Result, 2) = 0,
              "subset out-of-range table length");
      Assert (Shaping.Subsetting.Retained_Table_Checksum (Subset_Result, 2) = 0,
              "subset out-of-range table checksum");
      Assert (Shaping.Subsetting.Retained_Glyph_Count (Subset_Result) = 1,
              "subset retained glyph count");
      Assert (Shaping.Subsetting.Retained_Glyph (Subset_Result, 1) = 42,
              "subset retained glyph value");
      Assert
        (Shaping.Subsetting.Retained_Glyph_Reason (Subset_Result, 1)
         = Shaping.Subsetting.Directly_Requested,
         "subset retained glyph reason");
      Assert (Shaping.Subsetting.Retained_Glyph (Subset_Result, 2) = 0,
              "subset out-of-range glyph is zero");
      Assert
        (Shaping.Subsetting.Retained_Glyph_Reason (Subset_Result, 2)
         = Shaping.Subsetting.Policy_Retained,
         "subset out-of-range glyph reason is policy");
      Assert (Shaping.Subsetting.Retained_Glyph_Range_Count (Subset_Result) = 1,
              "subset retained glyph range count");
      Glyph_Range_Result := Shaping.Subsetting.Retained_Glyph_Range (Subset_Result, 1);
      Assert (Glyph_Range_Result.First = 50, "subset retained glyph range first");
      Assert (Glyph_Range_Result.Last = 55, "subset retained glyph range last");
      Assert
        (Shaping.Subsetting.Retained_Glyph_Range_Reason (Subset_Result, 1)
         = Shaping.Subsetting.Directly_Requested,
         "subset retained glyph range reason");
      Glyph_Range_Result := Shaping.Subsetting.Retained_Glyph_Range (Subset_Result, 2);
      Assert (Glyph_Range_Result.First = 0, "subset out-of-range glyph range first");
      Assert (Glyph_Range_Result.Last = 0, "subset out-of-range glyph range last");
      Assert
        (Shaping.Subsetting.Retained_Glyph_Range_Reason (Subset_Result, 2)
         = Shaping.Subsetting.Policy_Retained,
         "subset out-of-range glyph range reason is policy");
      Assert (Shaping.Subsetting.Retained_Axis_Count (Subset_Result) = 1,
              "subset retained axis count");
      Assert
        (Shaping.Subsetting.Retained_Axis (Subset_Result, 1)
         = Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'g', 'h', 't')),
         "subset retained axis tag");
      Assert
        (Shaping.Subsetting.Retained_Axis (Subset_Result, 2)
         = Shaping.Tags.Axis_Tag'([others => 0]),
         "subset out-of-range axis is zero");
      Assert (Shaping.Subsetting.Retained_Named_Instance_Count (Subset_Result) = 1,
              "subset retained named instance count");
      Assert (Shaping.Subsetting.Retained_Named_Instance (Subset_Result, 1) = 2,
              "subset retained named instance value");
      Assert
        (Shaping.Subsetting.Retained_Named_Instance (Subset_Result, 2)
         = Shaping.Fonts.No_Named_Instance,
         "subset out-of-range named instance is empty");
      Assert (Shaping.Subsetting.Retained_Axis_Pin_Count (Subset_Result) = 1,
              "subset retained axis pin count");
      Axis_Pin := Shaping.Subsetting.Retained_Axis_Pin (Subset_Result, 1);
      Assert
        (Axis_Pin.Tag = Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'd', 't', 'h')),
         "subset retained axis pin tag");
      Assert (Axis_Pin.Coordinate = 16#0002_0000#, "subset retained axis pin coordinate");
      Axis_Pin := Shaping.Subsetting.Retained_Axis_Pin (Subset_Result, 2);
      Assert (Axis_Pin.Tag = Shaping.Tags.Axis_Tag'([others => 0]),
              "subset out-of-range axis pin is zero");
      Assert (Shaping.Subsetting.Retained_Palette_Count (Subset_Result) = 1,
              "subset retained palette count");
      Assert (Shaping.Subsetting.Retained_Palette (Subset_Result, 1) = 3,
              "subset retained palette value");
      Assert
        (Shaping.Subsetting.Retained_Palette (Subset_Result, 2) = Shaping.Palette_Index'Last,
         "subset out-of-range palette is sentinel");
      Assert (Shaping.Subsetting.Retained_Feature_Count (Subset_Result) = 2,
              "subset retained feature count");
      Assert (Shaping.Subsetting.Retained_Feature_Tag (Subset_Result, 1) = Shaping.Tags.Feature_Liga,
              "subset retained feature tag");
      Assert (Shaping.Subsetting.Retained_Feature_Value (Subset_Result, 1) = 0,
              "subset retained feature replacement value");
      Assert
        (Shaping.Subsetting.Retained_Feature_First_Cluster (Subset_Result, 1)
         = Shaping.Features.Whole_Run_First,
         "subset retained feature first cluster");
      Assert
        (Shaping.Subsetting.Retained_Feature_Last_Cluster (Subset_Result, 1)
         = Shaping.Features.Whole_Run_Last,
         "subset retained feature last cluster");
      Assert (Shaping.Subsetting.Retained_Feature_Tag (Subset_Result, 2) = Shaping.Tags.Feature_Rlig,
              "subset retained ranged feature tag");
      Assert (Shaping.Subsetting.Retained_Feature_Value (Subset_Result, 2) = 1,
              "subset retained ranged feature value");
      Assert (Shaping.Subsetting.Retained_Feature_First_Cluster (Subset_Result, 2) = 2,
              "subset retained ranged feature first cluster");
      Assert (Shaping.Subsetting.Retained_Feature_Last_Cluster (Subset_Result, 2) = 5,
              "subset retained ranged feature last cluster");
      Assert (Shaping.Subsetting.Retained_Feature_Tag (Subset_Result, 3) = Shaping.Tags.Feature_Liga,
              "subset out-of-range feature tag is sentinel");
      Assert (Shaping.Subsetting.Retained_Feature_Value (Subset_Result, 3) = 0,
              "subset out-of-range feature value is zero");
      Assert (Shaping.Subsetting.Retained_Script_Count (Subset_Result) = 1,
              "subset retained script count");
      Assert (Shaping.Subsetting.Retained_Script (Subset_Result, 1) = Shaping.Scripts.Arabic_Script,
              "subset retained script value");
      Assert
        (Shaping.Subsetting.Retained_Script (Subset_Result, 2) = Shaping.Scripts.Unknown_Script,
         "subset out-of-range script is unknown");
      Assert (Shaping.Subsetting.Retained_Language_Count (Subset_Result) = 1,
              "subset retained language count");
      Assert
        (Shaping.Subsetting.Retained_Language (Subset_Result, 1)
         = Shaping.Languages.Default_Language,
         "subset retained language value");
      Assert
        (Shaping.Subsetting.Retained_Language (Subset_Result, 2)
         = Shaping.Languages.Default_Language,
         "subset out-of-range language is default");
      Assert (Shaping.Subsetting.Retained_Code_Point_Range_Count (Subset_Result) = 2,
              "subset retained code point range count");
      Scalar_Range := Shaping.Subsetting.Retained_Code_Point_Range (Subset_Result, 1);
      Assert (Scalar_Range.First = 16#0041#, "subset retained code point first");
      Assert (Scalar_Range.Last = 16#0041#, "subset retained code point last");
      Scalar_Range := Shaping.Subsetting.Retained_Code_Point_Range (Subset_Result, 2);
      Assert (Scalar_Range.First = 16#0300#, "subset retained range first");
      Assert (Scalar_Range.Last = 16#036F#, "subset retained range last");
      Scalar_Range := Shaping.Subsetting.Retained_Code_Point_Range (Subset_Result, 3);
      Assert (Scalar_Range.First = 0, "subset out-of-range code point first");
      Assert (Scalar_Range.Last = 0, "subset out-of-range code point last");
      Assert (Shaping.Subsetting.Retained_Name_Count (Subset_Result) = 1,
              "subset retained name count");
      Assert
        (Shaping.Subsetting.Retained_Name (Subset_Result, 1)
         = Shaping.OpenType.Names.Full_Font_Name,
         "subset retained name value");
      Assert
        (Shaping.Subsetting.Retained_Name (Subset_Result, 2)
         = Shaping.OpenType.Names.Copyright_Notice,
         "subset out-of-range name is sentinel");
      Assert (Shaping.Subsetting.Retained_Dependency_Count (Subset_Result) = 2,
              "subset retained dependency count");
      Dependency_Result := Shaping.Subsetting.Retained_Dependency (Subset_Result, 1);
      Assert (Dependency_Result.Kind = Shaping.Subsetting.Color_Dependency,
              "subset retained dependency kind");
      Assert (Dependency_Result.Identifier = 42,
              "subset retained color glyph dependency identifier");
      Dependency_Result := Shaping.Subsetting.Retained_Dependency (Subset_Result, 2);
      Assert (Dependency_Result.Kind = Shaping.Subsetting.Color_Dependency,
              "subset retained explicit dependency kind");
      Assert (Dependency_Result.Identifier = 7,
              "subset retained explicit dependency identifier");
      Dependency_Result := Shaping.Subsetting.Retained_Dependency (Subset_Result, 3);
      Assert (Dependency_Result.Kind = Shaping.Subsetting.Glyph_Dependency,
              "subset out-of-range dependency kind");
      Assert (Dependency_Result.Identifier = 0,
              "subset out-of-range dependency identifier");
      Subset_Face := Shaping.Subsetting.Reopened_Face (Subset_Result);
      Assert (Shaping.Faces.Is_Valid (Subset_Face), "subset output reopens");
      Assert (Shaping.Faces.First_Table_Count (Subset_Face) = 1,
              "subset reopened table count");
      Output_Fingerprint := Shaping.Subsetting.Output_Fingerprint (Subset_Result);
      Status := Shaping.Faces.Fingerprints.SHA256 (Subset_Face, Expected_Output_Fingerprint);
      Assert (Shaping.Results.Is_Success (Status), "subset fingerprint computes");
      Assert (Output_Fingerprint = Expected_Output_Fingerprint,
              "subset output fingerprint matches reopened face");
      Assert (Output_Fingerprint /= [1 .. 32 => 0],
              "subset output fingerprint is nonzero");
      Source_Fingerprint := Shaping.Subsetting.Source_Fingerprint (Subset_Result);
      Status := Shaping.Faces.Fingerprints.SHA256 (Face, Expected_Source_Fingerprint);
      Assert (Shaping.Results.Is_Success (Status), "subset source fingerprint computes");
      Assert (Source_Fingerprint = Expected_Source_Fingerprint,
              "subset source fingerprint matches input face");
      Assert (Source_Fingerprint /= [1 .. 32 => 0],
              "subset source fingerprint is nonzero");
      Status :=
        Shaping.Subsetting.Write_Output
          (Result => Subset_Result,
           Output => Subset_Output'Unchecked_Access,
           Sink => Sink);
      Assert (Shaping.Results.Is_Success (Status), "subset sink write succeeds");
      Assert (Sink.Written = Natural (Shaping.Subsetting.Output_Length (Subset_Result)),
              "subset sink write length");
      Assert (Sink.Stored (1 .. Sink.Written) = Subset_Output (1 .. Sink.Written),
              "subset sink write bytes");
      Sink.Fail := True;
      Status :=
        Shaping.Subsetting.Write_Output
          (Result => Subset_Result,
           Output => Subset_Output'Unchecked_Access,
           Sink => Sink);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "subset sink write propagates sink failure");
      Sink.Fail := False;
      if Ada.Directories.Exists (Atomic_Path) then
         Ada.Directories.Delete_File (Atomic_Path);
      end if;
      if Ada.Directories.Exists (Atomic_Temporary_Path) then
         Ada.Directories.Delete_File (Atomic_Temporary_Path);
      end if;
      Status :=
        Shaping.Subsetting.Write_Output_File
          (Result => Subset_Result,
           Output => Subset_Output'Unchecked_Access,
           Path => Atomic_Path,
           Temporary_Path => Atomic_Temporary_Path);
      Assert (Shaping.Results.Is_Success (Status), "subset atomic file write succeeds");
      Assert (Ada.Directories.Exists (Atomic_Path), "subset atomic file exists");
      Assert
        (Ada.Directories.Size (Atomic_Path)
         = Ada.Directories.File_Size (Shaping.Subsetting.Output_Length (Subset_Result)),
         "subset atomic file size");
      Assert (not Ada.Directories.Exists (Atomic_Temporary_Path), "subset atomic temporary file removed");
      Ada.Directories.Delete_File (Atomic_Path);
      Status := Shaping.Faces.Table (Subset_Face, 0, 1, Table_Info);
      Assert (Shaping.Results.Is_Success (Status), "subset table metadata");
      Assert (Shaping.Tags.Image (Shaping.Tags.Tag_Value (Shaping.Faces.Tag (Table_Info))) = "head",
              "subset retained head tag");
      Status :=
        Shaping.Subsetting.Estimate_WOFF_Output_Length
          (Source => Face,
           Request => Request,
           Required => Estimated_Subset_Length);
      Assert (Shaping.Results.Is_Success (Status), "subset woff estimate succeeds");
      Assert (Estimated_Subset_Length = 68, "subset woff estimate value");
      Status :=
        Shaping.Subsetting.Subset_To_WOFF
          (Source => Face,
           Request => Request,
           Workspace => Workspace,
           Output => WOFF_Subset_Output'Unchecked_Access,
           Result => Subset_Result);
      Assert (Shaping.Results.Is_Success (Status), "subset to woff succeeds");
      Assert (Shaping.Subsetting.Is_Success (Subset_Result), "woff subset result successful");
      Assert (Shaping.Subsetting.Output_Length (Subset_Result) = 68, "woff subset output length");
      Assert (Shaping.Subsetting.Output_Format (Subset_Result) = Shaping.Containers.WOFF_Format,
              "woff subset output format");
      Assert
        (Shaping.Subsetting.Output_Glyph_ID_Policy (Subset_Result)
         = Shaping.Subsetting.Dense_Renumbering,
         "woff subset glyph id policy");
      Assert
        (Shaping.Subsetting.Output_Table_Retention_Policy (Subset_Result)
         = Shaping.Subsetting.Retain_Requested_Tables,
         "woff subset table retention policy");
      Assert (Shaping.Subsetting.Closure_Node_Count (Subset_Result) = 18,
              "woff subset closure node count");
      Assert (Shaping.Subsetting.Closure_Edge_Count (Subset_Result) = 0,
              "woff subset closure edge count");
      Assert (Shaping.Subsetting.Closure_Round_Count (Subset_Result) = 0,
              "woff subset closure round count");
      Subset_Face := Shaping.Subsetting.Reopened_Face (Subset_Result);
      Assert (Shaping.Faces.Is_Valid (Subset_Face), "woff subset output reopens");
      Assert (Shaping.Faces.Container (Subset_Face) = Shaping.Containers.WOFF_Format,
              "woff subset container");
      Assert (Shaping.Faces.First_Table_Count (Subset_Face) = 1,
              "woff subset reopened table count");
      Assert
        (Shaping.Subsetting.Retained_Table_Reason (Subset_Result, 1)
         = Shaping.Subsetting.Directly_Requested,
         "woff subset retained table reason is direct");
      Status := Shaping.Faces.Table (Subset_Face, 0, 1, Table_Info);
      Assert (Shaping.Results.Is_Success (Status), "woff subset table metadata");
      Assert (Shaping.Tags.Image (Shaping.Tags.Tag_Value (Shaping.Faces.Tag (Table_Info))) = "head",
              "woff subset retained head tag");
      Status :=
        Shaping.Subsetting.Estimate_WOFF2_Output_Length
          (Source => Face,
           Request => Request,
           Required => Estimated_Subset_Length);
      Assert (Shaping.Results.Is_Success (Status), "subset woff2 estimate succeeds");
      Assert (Estimated_Subset_Length = 54, "subset woff2 estimate value");
      Status :=
        Shaping.Subsetting.Subset_To_WOFF2
          (Source => Face,
           Request => Request,
           Workspace => Workspace,
           Output => WOFF2_Subset_Output'Unchecked_Access,
           Result => Subset_Result);
      Assert (Shaping.Results.Is_Success (Status), "subset to woff2 succeeds");
      Assert (Shaping.Subsetting.Is_Success (Subset_Result), "woff2 subset result successful");
      Assert (Shaping.Subsetting.Output_Length (Subset_Result) = 54, "woff2 subset output length");
      Assert (Shaping.Subsetting.Output_Format (Subset_Result) = Shaping.Containers.WOFF2_Format,
              "woff2 subset output format");
      Assert
        (Shaping.Subsetting.Output_Glyph_ID_Policy (Subset_Result)
         = Shaping.Subsetting.Dense_Renumbering,
         "woff2 subset glyph id policy");
      Assert
        (Shaping.Subsetting.Output_Table_Retention_Policy (Subset_Result)
         = Shaping.Subsetting.Retain_Requested_Tables,
         "woff2 subset table retention policy");
      Subset_Face := Shaping.Subsetting.Reopened_Face (Subset_Result);
      Assert (Shaping.Faces.Is_Valid (Subset_Face), "woff2 subset output reopens");
      Assert (Shaping.Faces.Container (Subset_Face) = Shaping.Containers.WOFF2_Format,
              "woff2 subset container");
      Assert (Shaping.Faces.First_Table_Count (Subset_Face) = 1,
              "woff2 subset reopened table count");
      Status := Shaping.Faces.Table (Subset_Face, 0, 1, Table_Info);
      Assert (Shaping.Results.Is_Success (Status), "woff2 subset table metadata");
      Assert (Shaping.Tags.Image (Shaping.Tags.Tag_Value (Shaping.Faces.Tag (Table_Info))) = "head",
              "woff2 subset retained head tag");
      Status :=
        Shaping.Subsetting.Set_Output_Format
          (Request => Request,
           Format => Shaping.Containers.WOFF2_Format,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset sets woff2 output format");
      Assert
        (Shaping.Subsetting.Requested_Output_Format (Updated_Request) = Shaping.Containers.WOFF2_Format,
         "subset requested woff2 output format");
      Status :=
        Shaping.Subsetting.Estimate_Output_Length
          (Source => Face,
           Request => Updated_Request,
           Required => Estimated_Subset_Length);
      Assert (Shaping.Results.Is_Success (Status), "subset generic estimate succeeds");
      Assert (Estimated_Subset_Length = 54, "subset generic estimate value");
      Status :=
        Shaping.Subsetting.Subset_To_Output
          (Source => Face,
           Request => Updated_Request,
           Workspace => Workspace,
           Output => WOFF2_Subset_Output'Unchecked_Access,
           Result => Subset_Result);
      Assert (Shaping.Results.Is_Success (Status), "subset generic output succeeds");
      Assert (Shaping.Subsetting.Is_Success (Subset_Result), "generic subset result successful");
      Assert (Shaping.Subsetting.Output_Length (Subset_Result) = 54,
              "generic subset output length");
      Assert (Shaping.Subsetting.Output_Format (Subset_Result) = Shaping.Containers.WOFF2_Format,
              "generic subset output format");
      Status :=
        Shaping.Subsetting.Serialize_Result
          (Result => Subset_Result,
           Output => Subset_JSON,
           Written => Subset_JSON_Written);
      Assert (Shaping.Results.Is_Success (Status), "subset result json serializes");
      Assert (Subset_JSON_Written > 0, "subset result json writes");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """kind"":""subset_result"""),
         "subset result json kind");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """success"":true"),
         "subset result json success");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """output_length"":54"),
         "subset result json output length");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """output_length_limit"":67108864"),
         "subset result json output length limit");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """source_face_index"":0"),
         "subset result json source face index");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """output_format"":4"),
         "subset result json output format");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """glyph_id_policy"":1"),
         "subset result json glyph id policy");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """table_retention_policy"":1"),
         "subset result json table retention policy");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """unknown_table_policy"":1"),
         "subset result json unknown table policy");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """output_fingerprint"":"""),
         "subset result json output fingerprint");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """source_fingerprint"":"""),
         "subset result json source fingerprint");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """closure_node_count"":18"),
         "subset result json closure nodes");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """closure_edge_count"":0"),
         "subset result json closure edges");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """closure_round_count"":0"),
         "subset result json closure rounds");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """closure_nodes"":[{""kind"":6"),
         "subset result json closure nodes");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """closure_edges"":[]"),
         "subset result json closure edges");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """glyph_count"":1"),
         "subset result json glyph count");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """dependency_count"":2"),
         "subset result json dependency count");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """tables"":[{""tag_bytes"":[104,101,97,100]"),
         "subset result json table bytes");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """reason"":0"),
         "subset result json table reason");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """length"":4,""checksum"":305419896"),
         "subset result json table metadata");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """glyphs"":[42]"),
         "subset result json glyphs");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """glyph_reasons"":[0]"),
         "subset result json glyph reasons");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """glyph_ranges"":[{""first"":50,""last"":55}]"),
         "subset result json glyph ranges");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """glyph_range_reasons"":[0]"),
         "subset result json glyph range reasons");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """glyph_map_entries"":"),
         "subset result json glyph map entries");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written),
                   """old_first"":42,""old_last"":42,""new_first"":0"),
         "subset result json explicit glyph map");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written),
                   """old_first"":50,""old_last"":55,""new_first"":1"),
         "subset result json glyph range map");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """code_point_ranges"":[{""first"":65,""last"":65}"),
         "subset result json code point ranges");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """axes"":[[119,103,104,116]]"),
         "subset result json axes");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """named_instances"":[2]"),
         "subset result json named instances");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """axis_pins"":[{""tag_bytes"":[119,100,116,104]"),
         "subset result json axis pins");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """coordinate"":131072"),
         "subset result json axis pin coordinate");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """palettes"":[3]"),
         "subset result json palettes");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """features"":[{""tag_bytes"":[108,105,103,97]"),
         "subset result json features");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """scripts"":[4]"),
         "subset result json scripts");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """languages"":[0]"),
         "subset result json languages");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """names"":[4]"),
         "subset result json names");
      Assert
        (Contains
           (Subset_JSON (1 .. Subset_JSON_Written),
            """dependencies"":[{""kind"":3,""identifier"":42},{""kind"":3,""identifier"":7}]"),
         "subset result json dependencies");
      Status :=
        Shaping.Subsetting.Serialize_Result
          (Result => Subset_Result,
           Output => Small_Subset_JSON,
           Written => Subset_JSON_Written);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "subset result json capacity failure");
      Assert (Subset_JSON_Written = 0, "subset result json capacity clears written");
      Status := Shaping.Subsetting.Old_To_New_Glyph (Subset_Result, 42, New_Glyph);
      Assert (Shaping.Results.Is_Success (Status), "subset glyph map succeeds");
      Assert (New_Glyph = 0, "subset dense glyph map");
      Status := Shaping.Subsetting.Old_To_New_Glyph (Subset_Result, 50, New_Glyph);
      Assert (Shaping.Results.Is_Success (Status), "subset first range glyph map succeeds");
      Assert (New_Glyph = 1, "subset first range glyph dense map");
      Status := Shaping.Subsetting.Old_To_New_Glyph (Subset_Result, 55, New_Glyph);
      Assert (Shaping.Results.Is_Success (Status), "subset last range glyph map succeeds");
      Assert (New_Glyph = 6, "subset last range glyph dense map");
      Status := Shaping.Subsetting.New_To_Old_Glyph (Subset_Result, 0, Old_Glyph);
      Assert (Shaping.Results.Is_Success (Status), "subset reverse explicit glyph map succeeds");
      Assert (Old_Glyph = 42, "subset reverse explicit glyph map");
      Status := Shaping.Subsetting.New_To_Old_Glyph (Subset_Result, 1, Old_Glyph);
      Assert (Shaping.Results.Is_Success (Status), "subset reverse first range glyph map succeeds");
      Assert (Old_Glyph = 50, "subset reverse first range glyph map");
      Status := Shaping.Subsetting.New_To_Old_Glyph (Subset_Result, 6, Old_Glyph);
      Assert (Shaping.Results.Is_Success (Status), "subset reverse last range glyph map succeeds");
      Assert (Old_Glyph = 55, "subset reverse last range glyph map");
      Status := Shaping.Subsetting.New_To_Old_Glyph (Subset_Result, 7, Old_Glyph);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "subset reverse missing glyph map fails");
      Assert (Old_Glyph = 0, "subset reverse missing glyph clears output");
      Status := Shaping.Subsetting.Old_To_New_Glyph (Subset_Result, 7, New_Glyph);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "subset missing glyph map fails");
      Assert (New_Glyph = 0, "subset missing glyph clears output");
      Status :=
        Shaping.Subsetting.Set_Output_Length_Limit
          (Request => Request,
           Limit => 31,
           Result => Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset sets low output length limit");
      Status :=
        Shaping.Subsetting.Estimate_SFNT_Output_Length
          (Source => Face,
           Request => Updated_Request,
           Required => Estimated_Subset_Length);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Resource_Limit_Exceeded,
              "subset estimate enforces output length limit");
      Assert (Estimated_Subset_Length = 32,
              "subset limited estimate still reports required length");
      Status :=
        Shaping.Subsetting.Subset_To_SFNT
          (Source => Face,
           Request => Updated_Request,
           Workspace => Workspace,
           Output => Subset_Output'Unchecked_Access,
           Result => Subset_Result);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Resource_Limit_Exceeded,
              "subset writer enforces output length limit");
      Assert (not Shaping.Subsetting.Is_Success (Subset_Result),
              "limited subset result is not successful");
      Assert (Shaping.Subsetting.Diagnostic_Count (Subset_Result) = 1,
              "limited subset records diagnostic");
      Diagnostic := Shaping.Subsetting.Diagnostic_At (Subset_Result, 1);
      Assert (Shaping.Diagnostics.ID (Diagnostic) = 12_002,
              "limited subset diagnostic id");
      Assert (Shaping.Diagnostics.Code (Diagnostic) = Shaping.Errors.Resource_Limit_Exceeded,
              "limited subset diagnostic code");
      Status :=
        Shaping.Subsetting.Subset_To_WOFF2
          (Source => Face,
           Request => Request,
           Workspace => Workspace,
           Output => Oversized_WOFF_Subset_Output'Unchecked_Access,
           Result => Subset_Result);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "woff2 subset oversized output requires exact length");
      Assert (not Shaping.Subsetting.Is_Success (Subset_Result),
              "failed oversized woff2 subset result not successful");
      Status :=
        Shaping.Subsetting.Subset_To_WOFF2
          (Source => Face,
           Request => Request,
           Workspace => Workspace,
           Output => Small_Subset_Output'Unchecked_Access,
           Result => Subset_Result);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "woff2 subset small output capacity failure");
      Assert (not Shaping.Subsetting.Is_Success (Subset_Result),
              "failed small woff2 subset result not successful");
      Status :=
        Shaping.Subsetting.Serialize_Result
          (Result => Subset_Result,
           Output => Subset_JSON,
           Written => Subset_JSON_Written);
      Assert (Shaping.Results.Is_Success (Status), "failed subset result json serializes");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """diagnostic_count"":1"),
         "failed subset result json diagnostic count");
      Assert
        (Contains (Subset_JSON (1 .. Subset_JSON_Written), """diagnostics"":[{""id"":12001"),
         "failed subset result json diagnostic id");

      Status :=
        Shaping.Subsetting.Subset_To_SFNT
          (Source => Face,
           Request => Request,
           Workspace => Workspace,
           Output => Small_Subset_Output'Unchecked_Access,
           Result => Subset_Result);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "subset bounded output capacity failure");
      Assert (not Shaping.Subsetting.Is_Success (Subset_Result),
              "failed subset result not successful");
      Assert (Shaping.Subsetting.Output_Length (Subset_Result) = 0,
              "failed subset clears output length");
      Assert (Shaping.Subsetting.Diagnostic_Count (Subset_Result) = 1,
              "failed subset records diagnostic");
      Diagnostic := Shaping.Subsetting.Diagnostic_At (Subset_Result, 1);
      Assert (Shaping.Diagnostics.ID (Diagnostic) = 12_001,
              "failed subset diagnostic id");
      Assert (Shaping.Diagnostics.Level (Diagnostic) = Shaping.Errors.Error,
              "failed subset diagnostic severity");
      Assert (Shaping.Diagnostics.Area (Diagnostic) = Shaping.Diagnostics.Subsetting,
              "failed subset diagnostic subsystem");
      Assert (Shaping.Diagnostics.Code (Diagnostic) = Shaping.Errors.Capacity_Exceeded,
              "failed subset diagnostic code");
      Assert
        (Shaping.Subsetting.Output_Glyph_ID_Policy (Subset_Result)
         = Shaping.Subsetting.Retain_Original_Glyph_IDs,
         "failed subset reports default glyph id policy");
      Assert
        (Shaping.Subsetting.Output_Table_Retention_Policy (Subset_Result)
         = Shaping.Subsetting.Retain_All_Tables,
         "failed subset reports default table retention policy");
      Assert (Shaping.Subsetting.Output_Fingerprint (Subset_Result) = [1 .. 32 => 0],
              "failed subset clears output fingerprint");
      Assert (Shaping.Subsetting.Source_Fingerprint (Subset_Result) = [1 .. 32 => 0],
              "failed subset clears source fingerprint");
      Status :=
        Shaping.Subsetting.Write_Output
          (Result => Subset_Result,
           Output => Subset_Output'Unchecked_Access,
           Sink => Sink);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "failed subset rejects sink write");
      Status :=
        Shaping.Subsetting.Write_Output_File
          (Result => Subset_Result,
           Output => Subset_Output'Unchecked_Access,
           Path => Atomic_Path,
           Temporary_Path => Atomic_Temporary_Path);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "failed subset rejects atomic file write");
      Assert (Shaping.Subsetting.Closure_Node_Count (Subset_Result) = 0,
              "failed subset clears closure nodes");
      Status :=
        Shaping.Subsetting.Subset_To_WOFF
          (Source => Face,
           Request => Request,
           Workspace => Workspace,
           Output => Oversized_WOFF_Subset_Output'Unchecked_Access,
           Result => Subset_Result);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "woff subset oversized output requires exact length");
      Assert (not Shaping.Subsetting.Is_Success (Subset_Result),
              "failed oversized woff subset result not successful");
      Status :=
        Shaping.Subsetting.Subset_To_WOFF
          (Source => Face,
           Request => Request,
           Workspace => Workspace,
           Output => Small_Subset_Output'Unchecked_Access,
           Result => Subset_Result);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Capacity_Exceeded,
              "woff subset small output capacity failure");
      Assert (not Shaping.Subsetting.Is_Success (Subset_Result),
              "failed small woff subset result not successful");
      Status :=
        Shaping.Subsetting.Subset_To_SFNT
          (Source => Face,
           Request => Shaping.Subsetting.Defaults,
           Workspace => Workspace,
           Output => Subset_Output'Unchecked_Access,
           Result => Subset_Result);
      Assert (Shaping.Results.Is_Success (Status), "policy subset succeeds");
      Assert
        (Shaping.Subsetting.Retained_Table_Reason (Subset_Result, 1)
         = Shaping.Subsetting.Policy_Retained,
         "policy subset retained table reason");
   end;

   declare
      Cmap_Format_4 : aliased Shaping.Byte_Array := [1 .. 44 => 0];
      Cmap_Font_Data : aliased Shaping.Byte_Array := [1 .. 72 => 0];
      Cmap_Subset_Output : aliased Shaping.Byte_Array := [1 .. 72 => 0];
      Request : Shaping.Subsetting.Subset_Request := Shaping.Subsetting.Defaults;
      Updated_Request : Shaping.Subsetting.Subset_Request;
      Dense_Request : Shaping.Subsetting.Subset_Request;
      Workspace : Shaping.Subsetting.Subset_Workspace;
      Result : Shaping.Subsetting.Subset_Result;
      Dense_Result : Shaping.Subsetting.Subset_Result;
      New_Glyph : Shaping.Glyph_ID;
      Old_Glyph : Shaping.Glyph_ID;
   begin
      Cmap_Format_4 (4) := 1;
      Cmap_Format_4 (5) := 0;
      Cmap_Format_4 (6) := 3;
      Cmap_Format_4 (8) := 1;
      Cmap_Format_4 (12) := 12;
      Cmap_Format_4 (14) := 4;
      Cmap_Format_4 (16) := 32;
      Cmap_Format_4 (20) := 4;
      Cmap_Format_4 (22) := 4;
      Cmap_Format_4 (24) := 1;
      Cmap_Format_4 (28) := 16#41#;
      Cmap_Format_4 (29) := 16#FF#;
      Cmap_Format_4 (30) := 16#FF#;
      Cmap_Format_4 (34) := 16#41#;
      Cmap_Format_4 (35) := 16#FF#;
      Cmap_Format_4 (36) := 16#FF#;
      Cmap_Format_4 (37) := 16#FF#;
      Cmap_Format_4 (38) := 16#E4#;
      Cmap_Format_4 (40) := 1;

      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Single_Table
          (Output => Cmap_Font_Data'Unchecked_Access,
           Table_Tag => 16#636D_6170#,
           Payload => Cmap_Format_4,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "subset cmap glyph-root sfnt builds");
      Status := Shaping.Faces.From_Owned_Bytes (Cmap_Font_Data'Unchecked_Access, Face);
      Assert (Shaping.Results.Is_Success (Status), "subset cmap glyph-root face validates");
      Status := Shaping.Subsetting.Include_Code_Point (Request, 16#0041#, Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset cmap glyph-root code point request");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Subset_To_SFNT
          (Source => Face,
           Request => Request,
           Workspace => Workspace,
           Output => Cmap_Subset_Output'Unchecked_Access,
           Result => Result);
      Assert (Shaping.Results.Is_Success (Status), "subset cmap glyph-root succeeds");
      Assert (Shaping.Subsetting.Retained_Code_Point_Range_Count (Result) = 1,
              "subset cmap glyph-root scalar range count");
      Assert (Shaping.Subsetting.Retained_Glyph_Count (Result) = 1,
              "subset cmap glyph-root glyph count");
      Assert (Shaping.Subsetting.Retained_Glyph (Result, 1) = 37,
              "subset cmap glyph-root glyph value");
      Assert
        (Shaping.Subsetting.Retained_Glyph_Reason (Result, 1)
         = Shaping.Subsetting.Transitively_Required,
         "subset cmap glyph-root glyph reason");
      Status := Shaping.Subsetting.Old_To_New_Glyph (Result, 37, New_Glyph);
      Assert (Shaping.Results.Is_Success (Status), "subset cmap glyph-root glyph map");
      Assert (New_Glyph = 37, "subset cmap glyph-root keeps glyph id");
      Dense_Request :=
        Shaping.Subsetting.With_Glyph_ID_Policy
          (Shaping.Subsetting.Defaults, Shaping.Subsetting.Dense_Renumbering);
      Status := Shaping.Subsetting.Include_Code_Point (Dense_Request, 16#0041#, Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "subset cmap dense glyph-root code point request");
      Dense_Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Subset_To_SFNT
          (Source => Face,
           Request => Dense_Request,
           Workspace => Workspace,
           Output => Cmap_Subset_Output'Unchecked_Access,
           Result => Dense_Result);
      Assert (Shaping.Results.Is_Success (Status), "subset cmap dense glyph-root succeeds");
      Assert (Shaping.Subsetting.Retained_Glyph (Dense_Result, 1) = 37,
              "subset cmap dense glyph-root glyph value");
      Status := Shaping.Subsetting.Old_To_New_Glyph (Dense_Result, 37, New_Glyph);
      Assert (Shaping.Results.Is_Success (Status), "subset cmap dense old-to-new glyph map");
      Assert (New_Glyph = 0, "subset cmap dense glyph-root maps to zero");
      Status := Shaping.Subsetting.New_To_Old_Glyph (Dense_Result, 0, Old_Glyph);
      Assert (Shaping.Results.Is_Success (Status), "subset cmap dense new-to-old glyph map");
      Assert (Old_Glyph = 37, "subset cmap dense glyph-root reverse map");
   end;

   declare
      Request : Shaping.Subsetting.Subset_Request :=
        Shaping.Subsetting.With_Table_Retention
          (Shaping.Subsetting.Defaults,
           Shaping.Subsetting.Retain_Requested_Tables);
      Updated_Request : Shaping.Subsetting.Subset_Request;
      Workspace : Shaping.Subsetting.Subset_Workspace;
      Result : Shaping.Subsetting.Subset_Result;
      Edge : Shaping.Subsetting.Closure_Edge;
      CBLC_Tag : constant Shaping.Tags.Table_Tag :=
        Shaping.Tags.Table_Tag (Shaping.Tags.Make ('C', 'B', 'L', 'C'));
      Maxp_Tag : constant Shaping.Tags.Table_Tag :=
        Shaping.Tags.Table_Tag (Shaping.Tags.Make ('m', 'a', 'x', 'p'));
   begin
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Two_Tables
          (Output => Dependency_Table_Data'Unchecked_Access,
           First_Tag => 16#4342_4C43#,
           First_Payload => Payload,
           Second_Tag => 16#6D61_7870#,
           Second_Payload => Other_Payload,
           Duplicate_Tag => False,
           Overlap_Tables => False,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "cblc-dependency sfnt builds");

      Status := Shaping.Faces.From_Owned_Bytes (Dependency_Table_Data'Unchecked_Access, Face);
      Assert (Shaping.Results.Is_Success (Status), "cblc-dependency face validates");
      Status := Shaping.Subsetting.Include_Table (Request, CBLC_Tag, Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "cblc dependency request includes table");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Subset_To_SFNT
          (Source => Face,
           Request => Request,
           Workspace => Workspace,
           Output => Subset_Output'Unchecked_Access,
           Result => Result);
      Assert (Shaping.Results.Is_Success (Status), "cblc dependency subset succeeds");
      Assert (Shaping.Subsetting.Retained_Table_Count (Result) = 2,
              "cblc dependency retains two tables");
      Assert (Shaping.Subsetting.Retained_Table (Result, 1) = CBLC_Tag,
              "cblc dependency direct table");
      Assert (Shaping.Subsetting.Retained_Table (Result, 2) = Maxp_Tag,
              "cblc dependency maxp table");
      Assert
        (Shaping.Subsetting.Retained_Table_Reason (Result, 2)
         = Shaping.Subsetting.Transitively_Required,
         "cblc dependency maxp reason");
      Assert (Shaping.Subsetting.Closure_Edge_Count (Result) = 1,
              "cblc dependency closure edge count");
      Edge := Shaping.Subsetting.Closure_Graph_Edge (Result, 1);
      Assert (Edge.From.Identifier = 16#4342_4C43#,
              "cblc dependency edge from cblc");
      Assert (Edge.To.Identifier = 16#6D61_7870#,
              "cblc dependency edge to maxp");
   end;

   declare
      Request : Shaping.Subsetting.Subset_Request :=
        Shaping.Subsetting.With_Table_Retention
          (Shaping.Subsetting.Defaults,
           Shaping.Subsetting.Retain_Requested_Tables);
      Updated_Request : Shaping.Subsetting.Subset_Request;
      Workspace : Shaping.Subsetting.Subset_Workspace;
      Result : Shaping.Subsetting.Subset_Result;
      Edge : Shaping.Subsetting.Closure_Edge;
      SVG_Tag : constant Shaping.Tags.Table_Tag :=
        Shaping.Tags.Table_Tag (Shaping.Tags.Make ('S', 'V', 'G', ' '));
      Maxp_Tag : constant Shaping.Tags.Table_Tag :=
        Shaping.Tags.Table_Tag (Shaping.Tags.Make ('m', 'a', 'x', 'p'));
   begin
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Two_Tables
          (Output => Dependency_Table_Data'Unchecked_Access,
           First_Tag => 16#5356_4720#,
           First_Payload => Payload,
           Second_Tag => 16#6D61_7870#,
           Second_Payload => Other_Payload,
           Duplicate_Tag => False,
           Overlap_Tables => False,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "svg-dependency sfnt builds");

      Status := Shaping.Faces.From_Owned_Bytes (Dependency_Table_Data'Unchecked_Access, Face);
      Assert (Shaping.Results.Is_Success (Status), "svg-dependency face validates");
      Status := Shaping.Subsetting.Include_Table (Request, SVG_Tag, Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "svg dependency request includes table");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Subset_To_SFNT
          (Source => Face,
           Request => Request,
           Workspace => Workspace,
           Output => Subset_Output'Unchecked_Access,
           Result => Result);
      Assert (Shaping.Results.Is_Success (Status), "svg dependency subset succeeds");
      Assert (Shaping.Subsetting.Retained_Table_Count (Result) = 2,
              "svg dependency retains two tables");
      Assert (Shaping.Subsetting.Retained_Table (Result, 1) = SVG_Tag,
              "svg dependency direct table");
      Assert (Shaping.Subsetting.Retained_Table (Result, 2) = Maxp_Tag,
              "svg dependency maxp table");
      Assert
        (Shaping.Subsetting.Retained_Table_Reason (Result, 2)
         = Shaping.Subsetting.Transitively_Required,
         "svg dependency maxp reason");
      Assert (Shaping.Subsetting.Closure_Edge_Count (Result) = 1,
              "svg dependency closure edge count");
      Edge := Shaping.Subsetting.Closure_Graph_Edge (Result, 1);
      Assert (Edge.From.Identifier = 16#5356_4720#,
              "svg dependency edge from svg");
      Assert (Edge.To.Identifier = 16#6D61_7870#,
              "svg dependency edge to maxp");
   end;

   declare
      Request : Shaping.Subsetting.Subset_Request :=
        Shaping.Subsetting.With_Table_Retention
          (Shaping.Subsetting.Defaults,
           Shaping.Subsetting.Retain_Requested_Tables);
      Updated_Request : Shaping.Subsetting.Subset_Request;
      Workspace : Shaping.Subsetting.Subset_Workspace;
      Result : Shaping.Subsetting.Subset_Result;
      Subset_Face : Shaping.Faces.Face;
      Edge : Shaping.Subsetting.Closure_Edge;
      Dependency_Result : Shaping.Subsetting.Explicit_Dependency;
      Estimated_Length : Shaping.Byte_Count;
      Cmap_Tag : constant Shaping.Tags.Table_Tag :=
        Shaping.Tags.Table_Tag (Shaping.Tags.Make ('c', 'm', 'a', 'p'));
      Maxp_Tag : constant Shaping.Tags.Table_Tag :=
        Shaping.Tags.Table_Tag (Shaping.Tags.Make ('m', 'a', 'x', 'p'));
   begin
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Two_Tables
          (Output => Dependency_Table_Data'Unchecked_Access,
           First_Tag => 16#636D_6170#,
           First_Payload => Payload,
           Second_Tag => 16#6D61_7870#,
           Second_Payload => Other_Payload,
           Duplicate_Tag => False,
           Overlap_Tables => False,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "dependency-table sfnt builds");

      Status := Shaping.Faces.From_Owned_Bytes (Dependency_Table_Data'Unchecked_Access, Face);
      Assert (Shaping.Results.Is_Success (Status), "dependency-table face validates");
      Status := Shaping.Subsetting.Include_Table (Request, Cmap_Tag, Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "dependency table request includes cmap");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Estimate_SFNT_Output_Length
          (Source => Face,
           Request => Request,
           Required => Estimated_Length);
      Assert (Shaping.Results.Is_Success (Status), "dependency subset estimate succeeds");
      Assert (Estimated_Length = 52, "dependency subset estimate includes maxp");
      Status :=
        Shaping.Subsetting.Subset_To_SFNT
          (Source => Face,
           Request => Request,
           Workspace => Workspace,
           Output => Subset_Output'Unchecked_Access,
           Result => Result);
      Assert (Shaping.Results.Is_Success (Status), "dependency subset succeeds");
      Assert (Shaping.Subsetting.Retained_Table_Count (Result) = 2,
              "dependency subset retains two tables");
      Assert (Shaping.Subsetting.Retained_Table (Result, 1) = Cmap_Tag,
              "dependency subset direct table");
      Assert
        (Shaping.Subsetting.Retained_Table_Reason (Result, 1)
         = Shaping.Subsetting.Directly_Requested,
         "dependency subset direct table reason");
      Assert (Shaping.Subsetting.Retained_Table (Result, 2) = Maxp_Tag,
              "dependency subset transitive table");
      Assert
        (Shaping.Subsetting.Retained_Table_Reason (Result, 2)
         = Shaping.Subsetting.Transitively_Required,
         "dependency subset transitive table reason");
      Assert (Shaping.Subsetting.Closure_Node_Count (Result) = 2,
              "dependency subset closure node count");
      Assert (Shaping.Subsetting.Closure_Edge_Count (Result) = 1,
              "dependency subset closure edge count");
      Assert (Shaping.Subsetting.Closure_Round_Count (Result) = 1,
              "dependency subset closure round count");
      Edge := Shaping.Subsetting.Closure_Graph_Edge (Result, 1);
      Assert (Edge.From.Kind = Shaping.Subsetting.Table_Dependency,
              "dependency subset edge from kind");
      Assert (Edge.From.Identifier = 16#636D_6170#,
              "dependency subset edge from cmap");
      Assert (Edge.To.Kind = Shaping.Subsetting.Table_Dependency,
              "dependency subset edge to kind");
      Assert (Edge.To.Identifier = 16#6D61_7870#,
              "dependency subset edge to maxp");
      Dependency_Result := Shaping.Subsetting.Closure_Node (Result, 3);
      Assert (Dependency_Result.Kind = Shaping.Subsetting.Glyph_Dependency,
              "dependency subset out-of-range closure node kind");
      Assert (Dependency_Result.Identifier = 0,
              "dependency subset out-of-range closure node identifier");
      Subset_Face := Shaping.Subsetting.Reopened_Face (Result);
      Assert (Shaping.Faces.Is_Valid (Subset_Face), "dependency subset reopens");
      Assert (Shaping.Faces.First_Table_Count (Subset_Face) = 2,
              "dependency subset reopened table count");
   end;

   declare
      Request : Shaping.Subsetting.Subset_Request :=
        Shaping.Subsetting.With_Table_Retention
          (Shaping.Subsetting.Defaults,
           Shaping.Subsetting.Retain_Requested_Tables);
      Updated_Request : Shaping.Subsetting.Subset_Request;
      Workspace : Shaping.Subsetting.Subset_Workspace;
      Result : Shaping.Subsetting.Subset_Result;
      Subset_Face : Shaping.Faces.Face;
      Estimated_Length : Shaping.Byte_Count;
      Explicit_Tag : constant Shaping.Tags.Table_Tag :=
        Shaping.Tags.Table_Tag (Shaping.Tags.Make ('Z', 'Z', 'Z', 'Z'));
   begin
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Single_Table
          (Output => Explicit_Tag_Font_Data'Unchecked_Access,
           Table_Tag => 16#5A5A_5A5A#,
           Payload => Payload,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "explicit-tag sfnt builds");
      Status := Shaping.Faces.From_Owned_Bytes (Explicit_Tag_Font_Data'Unchecked_Access, Face);
      Assert (Shaping.Results.Is_Success (Status), "explicit-tag face validates");
      Status := Shaping.Subsetting.Include_Table (Request, Explicit_Tag, Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "explicit-tag request includes table");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Estimate_WOFF2_Output_Length
          (Source => Face,
           Request => Request,
           Required => Estimated_Length);
      Assert (Shaping.Results.Is_Success (Status), "explicit-tag woff2 estimate succeeds");
      Assert (Estimated_Length = 58, "explicit-tag woff2 estimate value");
      Status :=
        Shaping.Subsetting.Subset_To_WOFF2
          (Source => Face,
           Request => Request,
           Workspace => Workspace,
           Output => Explicit_Tag_WOFF2_Output'Unchecked_Access,
           Result => Result);
      Assert (Shaping.Results.Is_Success (Status), "explicit-tag woff2 subset succeeds");
      Assert (Shaping.Subsetting.Output_Format (Result) = Shaping.Containers.WOFF2_Format,
              "explicit-tag woff2 subset format");
      Subset_Face := Shaping.Subsetting.Reopened_Face (Result);
      Assert (Shaping.Faces.Is_Valid (Subset_Face), "explicit-tag woff2 subset reopens");
      Status := Shaping.Faces.Table (Subset_Face, 0, 1, Table_Info);
      Assert (Shaping.Results.Is_Success (Status), "explicit-tag woff2 table metadata");
      Assert (Shaping.Faces.Tag (Table_Info) = Explicit_Tag,
              "explicit-tag woff2 table tag");
   end;

   declare
      Request : Shaping.Subsetting.Subset_Request := Shaping.Subsetting.Defaults;
      Workspace : Shaping.Subsetting.Subset_Workspace;
      Result : Shaping.Subsetting.Subset_Result;
      Subset_Face : Shaping.Faces.Face;
      Estimated_Length : Shaping.Byte_Count;
      Explicit_Tag : constant Shaping.Tags.Table_Tag :=
        Shaping.Tags.Table_Tag (Shaping.Tags.Make ('Z', 'Z', 'Z', 'Z'));
   begin
      Status := Shaping.Faces.From_Owned_Bytes (Explicit_Tag_Font_Data'Unchecked_Access, Face);
      Assert (Shaping.Results.Is_Success (Status), "unknown-policy face validates");
      Status :=
        Shaping.Subsetting.Estimate_SFNT_Output_Length
          (Source => Face,
           Request => Request,
           Required => Estimated_Length);
      Assert (Shaping.Results.Is_Success (Status), "unknown-policy stable estimate succeeds");
      Assert (Estimated_Length = 32, "unknown-policy stable estimate value");
      Request :=
        Shaping.Subsetting.With_Glyph_ID_Policy
          (Request, Shaping.Subsetting.Dense_Renumbering);
      Status :=
        Shaping.Subsetting.Estimate_SFNT_Output_Length
          (Source => Face,
           Request => Request,
           Required => Estimated_Length);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "unknown-policy dense default drops unknown table");
      Request :=
        Shaping.Subsetting.With_Unknown_Table_Policy
          (Request, Shaping.Subsetting.Preserve_Unknown_Tables_Unconditionally);
      Status :=
        Shaping.Subsetting.Subset_To_SFNT
          (Source => Face,
           Request => Request,
           Workspace => Workspace,
           Output => Subset_Output'Unchecked_Access,
           Result => Result);
      Assert (Shaping.Results.Is_Success (Status), "unknown-policy forced subset succeeds");
      Assert
        (Shaping.Subsetting.Output_Unknown_Table_Policy (Result)
         = Shaping.Subsetting.Preserve_Unknown_Tables_Unconditionally,
         "unknown-policy result reports forced preservation");
      Subset_Face := Shaping.Subsetting.Reopened_Face (Result);
      Assert (Shaping.Faces.Is_Valid (Subset_Face), "unknown-policy subset reopens");
      Status := Shaping.Faces.Table (Subset_Face, 0, 1, Table_Info);
      Assert (Shaping.Results.Is_Success (Status), "unknown-policy subset table metadata");
      Assert (Shaping.Faces.Tag (Table_Info) = Explicit_Tag,
              "unknown-policy subset preserves unknown tag");
   end;

   declare
      Large_Payload : aliased constant Shaping.Byte_Array := [1 .. 128 => 16#AB#];
      Large_Font_Data : aliased Shaping.Byte_Array := [1 .. 156 => 0];
      Large_WOFF2_Output : aliased Shaping.Byte_Array := [1 .. 179 => 0];
      Request : Shaping.Subsetting.Subset_Request :=
        Shaping.Subsetting.With_Table_Retention
          (Shaping.Subsetting.Defaults,
           Shaping.Subsetting.Retain_Requested_Tables);
      Updated_Request : Shaping.Subsetting.Subset_Request;
      Workspace : Shaping.Subsetting.Subset_Workspace;
      Result : Shaping.Subsetting.Subset_Result;
      Estimated_Length : Shaping.Byte_Count;
      Cmap_Tag : constant Shaping.Tags.Table_Tag :=
        Shaping.Tags.Table_Tag (Shaping.Tags.Make ('c', 'm', 'a', 'p'));
   begin
      Status :=
        Shaping.Internal.Synthetic_SFNT.Build_Single_Table
          (Output => Large_Font_Data'Unchecked_Access,
           Table_Tag => 16#636D_6170#,
           Payload => Large_Payload,
           Written => Written);
      Assert (Shaping.Results.Is_Success (Status), "large cmap sfnt builds");
      Status := Shaping.Faces.From_Owned_Bytes (Large_Font_Data'Unchecked_Access, Face);
      Assert (Shaping.Results.Is_Success (Status), "large cmap face validates");
      Status := Shaping.Subsetting.Include_Table (Request, Cmap_Tag, Updated_Request);
      Assert (Shaping.Results.Is_Success (Status), "large cmap request includes table");
      Request := Updated_Request;
      Status :=
        Shaping.Subsetting.Estimate_WOFF2_Output_Length
          (Source => Face,
           Request => Request,
           Required => Estimated_Length);
      Assert (Shaping.Results.Is_Success (Status), "large cmap woff2 estimate succeeds");
      Assert (Estimated_Length = 179, "large cmap woff2 estimate value");
      Status :=
        Shaping.Subsetting.Subset_To_WOFF2
          (Source => Face,
           Request => Request,
           Workspace => Workspace,
           Output => Large_WOFF2_Output'Unchecked_Access,
           Result => Result);
      Assert (Shaping.Results.Is_Success (Status), "large cmap woff2 subset succeeds");
      Assert (Large_WOFF2_Output (49) = 0, "large cmap woff2 compact cmap tag");
      Assert (Large_WOFF2_Output (50) = 16#81#, "large cmap woff2 base128 first byte");
      Assert (Large_WOFF2_Output (51) = 0, "large cmap woff2 base128 second byte");
      Assert (Shaping.Subsetting.Output_Length (Result) = 179,
              "large cmap woff2 subset output length");
   end;

   Status :=
     Shaping.Internal.Synthetic_SFNT.Build_Two_Tables
       (Output => Duplicate_Table_Data'Unchecked_Access,
        First_Tag => 16#6865_6164#,
        First_Payload => Payload,
        Second_Tag => 16#636D_6170#,
        Second_Payload => Other_Payload,
        Duplicate_Tag => True,
        Overlap_Tables => False,
        Written => Written);
   Assert (Shaping.Results.Is_Success (Status), "duplicate-table sfnt builds");
   Status :=
     Shaping.Faces.From_Owned_Bytes
       (Duplicate_Table_Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "duplicate table tag fails");
   Assert (not Shaping.Faces.Is_Valid (Face), "duplicate table output invalid");

   Status :=
     Shaping.Internal.Synthetic_SFNT.Build_Two_Tables
       (Output => Overlap_Table_Data'Unchecked_Access,
        First_Tag => 16#6865_6164#,
        First_Payload => Payload,
        Second_Tag => 16#636D_6170#,
        Second_Payload => Other_Payload,
        Duplicate_Tag => False,
        Overlap_Tables => True,
        Written => Written);
   Assert (Shaping.Results.Is_Success (Status), "overlap-table sfnt builds");
   Status :=
     Shaping.Faces.From_Owned_Bytes
       (Overlap_Table_Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "overlapping table payload fails");
   Assert (not Shaping.Faces.Is_Valid (Face), "overlap table output invalid");

   Status :=
     Shaping.Internal.Synthetic_SFNT.Build_Single_Table
       (Output => Second_Font_Data'Unchecked_Access,
        Table_Tag => 16#6865_6164#,
        Payload => Payload,
        Written => Written);
   Assert (Shaping.Results.Is_Success (Status), "second synthetic sfnt builds");

   Status :=
     Shaping.Internal.Synthetic_SFNT.Build_TTC_Two_Faces
       (Output => Collection_Data'Unchecked_Access,
        First_Face => Font_Data,
        Second_Face => Second_Font_Data,
        Duplicate_Offsets => False,
        Written => Written);
   Assert (Shaping.Results.Is_Success (Status), "synthetic ttc builds");
   Assert (Written = 84, "synthetic ttc length");

   Status :=
     Shaping.Faces.From_Owned_Bytes
       (Collection_Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Is_Success (Status), "ttc face validation succeeds");
   Assert (Shaping.Faces.Container (Face) = Shaping.Containers.TTC_Format,
           "ttc container format");
   Assert (Shaping.Faces.Is_Collection (Face), "ttc is collection");
   Assert (Shaping.Faces.Face_Count (Face) = 2, "ttc face count");
   Status := Shaping.Faces.Table_Count (Face, 1, Count);
   Assert (Shaping.Results.Is_Success (Status), "second ttc face table count");
   Assert (Count = 1, "second ttc face table count value");
   Font := Shaping.Fonts.Create (Face, 1);
   Assert (Shaping.Fonts.Face_Number (Font) = 1, "font selected ttc face number");
   Status := Shaping.Fonts.Units_Per_Em (Font, Count);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "font selected ttc face reads selected head table");
   declare
      Request : Shaping.Subsetting.Subset_Request :=
        Shaping.Subsetting.With_Source_Face_Index (Shaping.Subsetting.Defaults, 1);
      Workspace : Shaping.Subsetting.Subset_Workspace;
      Result : Shaping.Subsetting.Subset_Result;
      Subset_Face : Shaping.Faces.Face;
      Estimated_Length : Shaping.Byte_Count;
   begin
      Assert (Shaping.Subsetting.Requested_Source_Face_Index (Request) = 1,
              "ttc subset request source face");
      Status :=
        Shaping.Subsetting.Estimate_SFNT_Output_Length
          (Source => Face,
           Request => Request,
           Required => Estimated_Length);
      Assert (Shaping.Results.Is_Success (Status), "ttc second-face subset estimate succeeds");
      Assert (Estimated_Length = 32, "ttc second-face subset estimate value");
      Status :=
        Shaping.Subsetting.Subset_To_SFNT
          (Source => Face,
           Request => Request,
           Workspace => Workspace,
           Output => Subset_Output'Unchecked_Access,
           Result => Result);
      Assert (Shaping.Results.Is_Success (Status), "ttc second-face subset succeeds");
      Assert (Shaping.Subsetting.Output_Source_Face_Index (Result) = 1,
              "ttc subset result source face");
      Assert
        (Shaping.Subsetting.Retained_Table (Result, 1)
         = Shaping.Tags.Table_Tag (Shaping.Tags.Make ('h', 'e', 'a', 'd')),
         "ttc subset retains second-face table");
      Subset_Face := Shaping.Subsetting.Reopened_Face (Result);
      Status := Shaping.Faces.Table (Subset_Face, 0, 1, Table_Info);
      Assert (Shaping.Results.Is_Success (Status), "ttc subset reopened table metadata");
      Assert (Shaping.Faces.Tag (Table_Info) = Shaping.Subsetting.Retained_Table (Result, 1),
              "ttc subset reopened table tag");
      Request := Shaping.Subsetting.With_Source_Face_Index (Request, 2);
      Status :=
        Shaping.Subsetting.Estimate_SFNT_Output_Length
          (Source => Face,
           Request => Request,
           Required => Estimated_Length);
      Assert (Shaping.Results.Code (Status) = Shaping.Errors.Invalid_Argument,
              "ttc subset rejects missing source face");
   end;

   Status :=
     Shaping.Internal.Synthetic_SFNT.Build_TTC_Two_Faces
       (Output => Duplicate_Collection_Data'Unchecked_Access,
        First_Face => Font_Data,
        Second_Face => Second_Font_Data,
        Duplicate_Offsets => True,
        Written => Written);
   Assert (Shaping.Results.Is_Success (Status), "duplicate-offset ttc builds");

   Status :=
     Shaping.Faces.From_Owned_Bytes
       (Duplicate_Collection_Data'Unchecked_Access, Face);
   Assert (Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font,
           "duplicate ttc face offsets fail");
   Assert (not Shaping.Faces.Is_Valid (Face), "failed ttc output is invalid");
   Shaping_Ligature_Tests;
   Shaping_Indic_Tests;
   Shaping_Arabic_Tests;
   Shaping_Hangul_Tests;
   Shaping_Positioning_Tests;
   Shaping_USE_Tests;
   Shaping_Southeast_Tests;
   Shaping_Web_Font_Tests;
end Shaping_Tests;
