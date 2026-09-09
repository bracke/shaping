with Ada.Command_Line;
with Ada.Directories;
with Ada.Streams;
with Ada.Streams.Stream_IO;
with Ada.Strings.Fixed;
with Ada.Text_IO;
with CryptoLib.Hashes;
with Shaping.Compatibility;
with Shaping.Diagnostics;
with Shaping.Errors;
with Shaping.Faces;
with Shaping.Features;
with Shaping.Internal.Definition_Formatter;
with Shaping.Internal.Definition_Lexer;
with Shaping.Internal.Definition_Parser;
with Shaping.Internal.Definition_Semantics;
with Shaping.Internal.OpenType_Manifests;
with Shaping.Internal.Release_Metadata;
with Shaping.Internal.Release_Qualification;
with Shaping.Internal.Unicode_Manifests;
with Shaping.Results;
with Shaping.Tags;

procedure Shaping_Tool is
   use type Ada.Streams.Stream_Element_Offset;
   use type Shaping.Errors.Error_Code;

   subtype SHA256_Image is String (1 .. 64);

   function AI_Metadata_Check return Boolean;

   function Benchmark_Check return Boolean;

   function Conformance_Check return Boolean;

   function Definition_Check return Boolean;

   function Definition_File_Check (Path : String) return Boolean;

   function Expected_Difference_Check return Boolean;

   function Examples_Check return Boolean;

   function Find_Unit_Name (Source : String) return Shaping.Internal.Definition_Parser.Source_Span;

   function File_Contains
     (Path   : String;
      Needle : String) return Boolean;

   function File_Does_Not_Contain
     (Path   : String;
      Needle : String) return Boolean;

   function File_SHA256_Image
     (Path  : String;
      Image : out SHA256_Image) return Boolean;

   function Manifest_Check return Boolean;

   function Metadata_Check return Boolean;

   function OpenType_Check return Boolean;

   function OpenType_Manifest_File_Check (Path : String) return Boolean;

   function Qualification_Check return Boolean;

   function Provenance_Digest_Check return Boolean;

   function Release_Metadata_Check return Boolean;

   function Read_File
     (Path   : String;
      Buffer : in out String;
      Last   : out Natural) return Boolean;

   function Smoke_Check return Boolean;

   function Selected_Command return String;

   function Unicode_Check return Boolean;

   function Unicode_Manifest_File_Check (Path : String) return Boolean;

   Font_Data : aliased constant Shaping.Byte_Array :=
     [1  => 16#00#, 2  => 16#01#, 3  => 16#00#, 4  => 16#00#,
      5  => 16#00#, 6  => 16#01#, 7  => 16#00#, 8  => 16#00#,
      9  => 16#00#, 10 => 16#00#, 11 => 16#00#, 12 => 16#00#,
      13 => 16#68#, 14 => 16#65#, 15 => 16#61#, 16 => 16#64#,
      17 => 16#00#, 18 => 16#00#, 19 => 16#00#, 20 => 16#00#,
      21 => 16#00#, 22 => 16#00#, 23 => 16#00#, 24 => 16#1C#,
      25 => 16#00#, 26 => 16#00#, 27 => 16#00#, 28 => 16#04#,
      29 => 16#12#, 30 => 16#34#, 31 => 16#56#, 32 => 16#78#];
   Status : constant Boolean :=
     Shaping.Errors.Is_Success (Shaping.Errors.Ok);
   Features : constant Shaping.Features.Feature_Set := Shaping.Features.Empty;
   Diagnostic : constant Shaping.Diagnostics.Diagnostic :=
     Shaping.Diagnostics.Create
       (ID => 1,
        Level => Shaping.Errors.Information,
        Area => Shaping.Diagnostics.Core,
        Code => Shaping.Errors.Ok);
   Tag : constant Shaping.Tags.Tag_Value :=
     Shaping.Tags.Make ('G', 'S', 'U', 'B');
   Face : Shaping.Faces.Face;
   Face_Status : constant Shaping.Results.Status :=
     Shaping.Faces.From_Owned_Bytes (Font_Data'Unchecked_Access, Face);

   pragma Unreferenced (Features, Diagnostic, Tag);

   function AI_Metadata_Check return Boolean is
      API_Buffer : String (1 .. 8_192) := [others => Character'Val (0)];
      Contract_Buffer : String (1 .. 4_096) := [others => Character'Val (0)];
      DSL_Buffer : String (1 .. 4_096) := [others => Character'Val (0)];
      File_Role_Buffer : String (1 .. 16_384) := [others => Character'Val (0)];
      Invariant_Buffer : String (1 .. 262_144) := [others => Character'Val (0)];
      Package_Buffer : String (1 .. 4_096) := [others => Character'Val (0)];
      Platform_Buffer : String (1 .. 4_096) := [others => Character'Val (0)];
      Proof_Buffer : String (1 .. 65_536) := [others => Character'Val (0)];
      Standards_Buffer : String (1 .. 4_096) := [others => Character'Val (0)];
      API_Last : Natural := 0;
      Contract_Last : Natural := 0;
      DSL_Last : Natural := 0;
      File_Role_Last : Natural := 0;
      Invariant_Last : Natural := 0;
      Package_Last : Natural := 0;
      Platform_Last : Natural := 0;
      Proof_Last : Natural := 0;
      Standards_Last : Natural := 0;
   begin
      if not Read_File ("ai/api_manifest.json", API_Buffer, API_Last)
        or else not Read_File ("ai/contract_summary.json", Contract_Buffer, Contract_Last)
        or else not Read_File ("ai/dsl_schema_summary.json", DSL_Buffer, DSL_Last)
        or else not Read_File ("ai/file_role_map.json", File_Role_Buffer, File_Role_Last)
        or else not Read_File ("ai/invariant_registry.json", Invariant_Buffer, Invariant_Last)
        or else not Read_File ("ai/package_map.json", Package_Buffer, Package_Last)
        or else not Read_File
          ("ai/platform_capability_matrix.json", Platform_Buffer, Platform_Last)
        or else not Read_File ("ai/proof_manifest.json", Proof_Buffer, Proof_Last)
        or else not Read_File ("ai/standards_baseline.json", Standards_Buffer, Standards_Last)
      then
         return False;
      end if;

      declare
         API_Source : aliased constant String := API_Buffer (1 .. API_Last);
         Contract_Source : aliased constant String := Contract_Buffer (1 .. Contract_Last);
         DSL_Source : aliased constant String := DSL_Buffer (1 .. DSL_Last);
         File_Role_Source : aliased constant String := File_Role_Buffer (1 .. File_Role_Last);
         Invariant_Source : aliased constant String := Invariant_Buffer (1 .. Invariant_Last);
         Package_Source : aliased constant String := Package_Buffer (1 .. Package_Last);
         Platform_Source : aliased constant String := Platform_Buffer (1 .. Platform_Last);
         Proof_Source : aliased constant String := Proof_Buffer (1 .. Proof_Last);
         Standards_Source : aliased constant String := Standards_Buffer (1 .. Standards_Last);
         API_Status : constant Shaping.Results.Status :=
           Shaping.Internal.Release_Metadata.Validate_API_Manifest
             (API_Source'Unchecked_Access);
         Contract_Status : constant Shaping.Results.Status :=
           Shaping.Internal.Release_Metadata.Validate_Contract_Summary
             (Contract_Source'Unchecked_Access);
         DSL_Status : constant Shaping.Results.Status :=
           Shaping.Internal.Release_Metadata.Validate_DSL_Schema_Summary
             (DSL_Source'Unchecked_Access);
         File_Role_Status : constant Shaping.Results.Status :=
           Shaping.Internal.Release_Metadata.Validate_File_Role_Map
             (File_Role_Source'Unchecked_Access);
         Invariant_Status : constant Shaping.Results.Status :=
           Shaping.Internal.Release_Metadata.Validate_Invariant_Registry
             (Invariant_Source'Unchecked_Access);
         Package_Status : constant Shaping.Results.Status :=
           Shaping.Internal.Release_Metadata.Validate_Package_Map
             (Package_Source'Unchecked_Access);
         Platform_Status : constant Shaping.Results.Status :=
           Shaping.Internal.Release_Metadata.Validate_Platform_Capability_Matrix
             (Platform_Source'Unchecked_Access);
         Proof_Status : constant Shaping.Results.Status :=
           Shaping.Internal.Release_Metadata.Validate_Proof_Manifest
             (Proof_Source'Unchecked_Access);
         Standards_Status : constant Shaping.Results.Status :=
           Shaping.Internal.Release_Metadata.Validate_Standards_Baseline
             (Standards_Source'Unchecked_Access);
      begin
         return Shaping.Results.Is_Success (API_Status)
           and then Shaping.Results.Is_Success (Contract_Status)
           and then Shaping.Results.Is_Success (DSL_Status)
           and then Shaping.Results.Is_Success (File_Role_Status)
           and then Shaping.Results.Is_Success (Invariant_Status)
           and then Shaping.Results.Is_Success (Package_Status)
           and then Shaping.Results.Is_Success (Platform_Status)
           and then Shaping.Results.Is_Success (Proof_Status)
           and then Shaping.Results.Is_Success (Standards_Status);
      end;
   end AI_Metadata_Check;

   function Benchmark_Check return Boolean is
   begin
      return Ada.Directories.Exists ("benchmarks/alire.toml")
        and then Ada.Directories.Exists ("benchmarks/shaping_benchmarks.gpr")
        and then Ada.Directories.Exists ("benchmarks/src/benchmark_runner.adb")
        and then File_Contains ("benchmarks/alire.toml", "name = ""shaping_benchmarks""")
        and then File_Contains ("benchmarks/alire.toml", "shaping = ""=0.1.0-dev""")
        and then File_Contains ("benchmarks/shaping_benchmarks.gpr", """benchmark_runner.adb""")
        and then File_Contains ("benchmarks/src/benchmark_runner.adb", "with Shaping;")
        and then File_Does_Not_Contain ("benchmarks/src/benchmark_runner.adb", "Shaping.Internal")
        and then File_Does_Not_Contain ("benchmarks/src/benchmark_runner.adb", "Shaping.Generated");
   end Benchmark_Check;

   function Conformance_Check return Boolean is
   begin
      return Ada.Directories.Exists ("conformance/alire.toml")
        and then Ada.Directories.Exists ("conformance/shaping_conformance.gpr")
        and then Ada.Directories.Exists ("conformance/src/conformance_runner.adb")
        and then File_Contains ("conformance/alire.toml", "name = ""shaping_conformance""")
        and then File_Contains ("conformance/alire.toml", "shaping = ""=0.1.0-dev""")
        and then File_Contains ("conformance/shaping_conformance.gpr", """conformance_runner.adb""")
        and then File_Contains ("conformance/src/conformance_runner.adb", "with Shaping;")
        and then File_Does_Not_Contain ("conformance/src/conformance_runner.adb", "Shaping.Internal")
        and then File_Does_Not_Contain ("conformance/src/conformance_runner.adb", "Shaping.Generated");
   end Conformance_Check;

   function Definition_File_Check (Path : String) return Boolean is
      File : Ada.Text_IO.File_Type;
      Buffer : String (1 .. 2_048) := [others => Character'Val (0)];
      Line : String (1 .. 160);
      Line_Last : Natural;
      Last : Natural := 0;
   begin
      if not Ada.Directories.Exists (Path) then
         return False;
      end if;

      Ada.Text_IO.Open
        (File => File,
         Mode => Ada.Text_IO.In_File,
         Name => Path);

      while not Ada.Text_IO.End_Of_File (File) loop
         Ada.Text_IO.Get_Line (File, Line, Line_Last);
         if Last + Line_Last + 1 > Buffer'Last then
            Ada.Text_IO.Close (File);
            return False;
         end if;

         Buffer (Last + 1 .. Last + Line_Last) := Line (1 .. Line_Last);
         Last := Last + Line_Last;
         Last := Last + 1;
         Buffer (Last) := Character'Val (10);
      end loop;
      Ada.Text_IO.Close (File);

      declare
         Source : aliased constant String := Buffer (1 .. Last);
         Parsed : Shaping.Internal.Definition_Parser.Parsed_Unit;
         Semantic : Shaping.Internal.Definition_Semantics.Semantic_Unit;
         Formatted : String (1 .. 512) := [others => Character'Val (0)];
         Written : Natural;
         Unit_Name : constant Shaping.Internal.Definition_Parser.Source_Span :=
           Find_Unit_Name (Source);
         Status : Shaping.Results.Status;
      begin
         Status :=
           Shaping.Internal.Definition_Parser.Parse
             (Source'Unchecked_Access, Parsed);
         if not Shaping.Results.Is_Success (Status) then
            return False;
         end if;

         Status :=
           Shaping.Internal.Definition_Semantics.Validate_Unit
             (Source => Source'Unchecked_Access,
              Unit_Name => Unit_Name,
              Parsed => Parsed,
              Semantic => Semantic);
         if not Shaping.Results.Is_Success (Status) then
            return False;
         end if;

         Status :=
           Shaping.Internal.Definition_Formatter.Format
             (Source'Unchecked_Access, Formatted, Written);
         return Shaping.Results.Is_Success (Status) and then Written > 0;
      end;
   end Definition_File_Check;

   function Definition_Check return Boolean is
      Search : Ada.Directories.Search_Type;
      Directory_Item : Ada.Directories.Directory_Entry_Type;
      File_Count : Natural := 0;
   begin
      if not Ada.Directories.Exists ("definitions") then
         return False;
      end if;

      Ada.Directories.Start_Search
        (Search => Search,
         Directory => "definitions",
         Pattern => "*.shaping",
         Filter => [Ada.Directories.Ordinary_File => True,
                    others => False]);

      while Ada.Directories.More_Entries (Search) loop
         Ada.Directories.Get_Next_Entry (Search, Directory_Item);
         File_Count := File_Count + 1;
         if not Definition_File_Check (Ada.Directories.Full_Name (Directory_Item)) then
            Ada.Directories.End_Search (Search);
            return False;
         end if;
      end loop;

      Ada.Directories.End_Search (Search);
      return File_Count > 0;
   end Definition_Check;

   function Find_Unit_Name (Source : String) return Shaping.Internal.Definition_Parser.Source_Span is
      Last : Natural;
   begin
      if Source'Length < 4
        or else Source (Source'First .. Source'First + 2) /= "-- "
      then
         return (First => 0, Last => 0);
      end if;

      Last := Source'First + 3;
      while Last <= Source'Last
        and then Source (Last) /= Character'Val (10)
        and then Source (Last) /= Character'Val (13)
        and then Source (Last) /= ' '
      loop
         Last := Last + 1;
      end loop;

      if Last = Source'First + 3 then
         return (First => 0, Last => 0);
      end if;

      return
        (First => Shaping.Internal.Definition_Lexer.Source_Position (Source'First + 3),
         Last => Shaping.Internal.Definition_Lexer.Source_Position (Last - 1));
   end Find_Unit_Name;

   function File_Contains
     (Path   : String;
      Needle : String) return Boolean
   is
      File : Ada.Text_IO.File_Type;
      Line : String (1 .. 240);
      Last : Natural;
   begin
      if not Ada.Directories.Exists (Path) then
         return False;
      end if;

      Ada.Text_IO.Open
        (File => File,
         Mode => Ada.Text_IO.In_File,
         Name => Path);

      while not Ada.Text_IO.End_Of_File (File) loop
         Ada.Text_IO.Get_Line (File, Line, Last);
         if Ada.Strings.Fixed.Index (Line (1 .. Last), Needle) /= 0 then
            Ada.Text_IO.Close (File);
            return True;
         end if;
      end loop;

      Ada.Text_IO.Close (File);
      return False;
   end File_Contains;

   function File_Does_Not_Contain
     (Path   : String;
      Needle : String) return Boolean
   is
   begin
      return Ada.Directories.Exists (Path)
        and then not File_Contains (Path, Needle);
   end File_Does_Not_Contain;

   function File_SHA256_Image
     (Path  : String;
      Image : out SHA256_Image) return Boolean
   is
      function Hex_Digit (Value : Natural) return Character;

      function Hex_Digit (Value : Natural) return Character is
      begin
         if Value < 10 then
            return Character'Val (Character'Pos ('0') + Value);
         end if;

         return Character'Val (Character'Pos ('a') + Value - 10);
      end Hex_Digit;

      File : Ada.Streams.Stream_IO.File_Type;
      Context : CryptoLib.Hashes.SHA256_Context;
      Digest : CryptoLib.Hashes.SHA256_Digest;
      Buffer : Ada.Streams.Stream_Element_Array (1 .. 4_096);
      Last : Ada.Streams.Stream_Element_Offset;
      Cursor : Positive := Image'First;
      Byte_Value : Natural;
   begin
      Image := [others => '0'];
      if not Ada.Directories.Exists (Path) then
         return False;
      end if;

      CryptoLib.Hashes.Initialize_SHA256 (Context);
      Ada.Streams.Stream_IO.Open
        (File => File,
         Mode => Ada.Streams.Stream_IO.In_File,
         Name => Path);

      while not Ada.Streams.Stream_IO.End_Of_File (File) loop
         Ada.Streams.Stream_IO.Read (File, Buffer, Last);
         if Last >= Buffer'First then
            CryptoLib.Hashes.Update (Context, Buffer (Buffer'First .. Last));
         end if;
      end loop;

      Ada.Streams.Stream_IO.Close (File);
      Digest := CryptoLib.Hashes.Finalize (Context);

      for Item of Digest loop
         Byte_Value := Natural (Item);
         Image (Cursor) := Hex_Digit (Byte_Value / 16);
         Cursor := Cursor + 1;
         Image (Cursor) := Hex_Digit (Byte_Value mod 16);
         Cursor := Cursor + 1;
      end loop;

      return True;
   end File_SHA256_Image;

   function Read_File
     (Path   : String;
      Buffer : in out String;
      Last   : out Natural) return Boolean
   is
      File : Ada.Text_IO.File_Type;
      Line : String (1 .. 240);
      Line_Last : Natural;
   begin
      Last := 0;
      if not Ada.Directories.Exists (Path) then
         return False;
      end if;

      Buffer := [others => Character'Val (0)];
      Ada.Text_IO.Open
        (File => File,
         Mode => Ada.Text_IO.In_File,
         Name => Path);

      while not Ada.Text_IO.End_Of_File (File) loop
         Ada.Text_IO.Get_Line (File, Line, Line_Last);
         if Last + Line_Last + 1 > Buffer'Last then
            Ada.Text_IO.Close (File);
            Last := 0;
            return False;
         end if;

         Buffer (Last + 1 .. Last + Line_Last) := Line (1 .. Line_Last);
         Last := Last + Line_Last;
         Last := Last + 1;
         Buffer (Last) := Character'Val (10);
      end loop;

      Ada.Text_IO.Close (File);
      return True;
   end Read_File;

   function Manifest_Check return Boolean is
   begin
      return File_Contains ("alire.toml", "zlib = ""*""")
        and then File_Contains ("alire.toml", "cryptolib = ""=0.1.0-dev""")
        and then File_Contains ("alire.toml", "project_tools = ""=0.1.0""")
        and then File_Contains ("alire.toml", "i18n = ""=1.1.0""")
        and then File_Contains ("tests/alire.toml", "aunit = ""=26.0.0""")
        and then File_Contains ("tests/alire.toml", "shaping = ""=0.1.0-dev""")
        and then File_Contains ("tools/alire.toml", "project_tools = ""=0.1.0""")
        and then File_Contains ("tools/alire.toml", "i18n = ""=1.1.0""")
        and then File_Contains ("tools/alire.toml", "cryptolib = ""=0.1.0-dev""")
        and then File_Contains ("tools/alire.toml", "shaping = ""=0.1.0-dev""")
        and then File_Contains ("examples/alire.toml", "shaping = ""=0.1.0-dev""")
        and then File_Contains ("benchmarks/alire.toml", "shaping = ""=0.1.0-dev""")
        and then File_Contains ("conformance/alire.toml", "shaping = ""=0.1.0-dev""");
   end Manifest_Check;

   function Smoke_Check return Boolean is
   begin
      return Shaping.Results.Is_Success (Face_Status)
        and then Shaping.Faces.Is_Valid (Face)
        and then Shaping.Faces.Face_Count (Face) = 1
        and then Shaping.Faces.First_Table_Count (Face) = 1;
   end Smoke_Check;

   function Metadata_Check return Boolean is
   begin
      return Ada.Directories.Exists ("LICENSE")
        and then Ada.Directories.Exists ("README.md")
        and then Ada.Directories.Exists ("PROJECT_INDEX.md")
        and then Ada.Directories.Exists ("SECURITY.md")
        and then Ada.Directories.Exists ("alire.toml")
        and then Ada.Directories.Exists ("tests/alire.toml")
        and then Ada.Directories.Exists ("tools/alire.toml")
        and then Ada.Directories.Exists ("examples/alire.toml")
        and then Ada.Directories.Exists ("benchmarks/alire.toml")
        and then Ada.Directories.Exists ("conformance/alire.toml")
        and then Manifest_Check
        and then Ada.Directories.Exists ("sources/upstream")
        and then Ada.Directories.Exists ("sources/normalized")
        and then Ada.Directories.Exists ("sources/patches")
        and then Ada.Directories.Exists ("fixtures")
        and then Ada.Directories.Exists ("definitions")
        and then Ada.Directories.Exists ("docs/architecture.md")
        and then Ada.Directories.Exists ("docs/color-fonts.md")
        and then Ada.Directories.Exists ("docs/compatibility.md")
        and then Ada.Directories.Exists ("docs/complex-scripts.md")
        and then Ada.Directories.Exists ("docs/face-font-model.md")
        and then Ada.Directories.Exists ("docs/generic-shaping.md")
        and then Ada.Directories.Exists ("docs/glyph-buffer-kernel.md")
        and then Ada.Directories.Exists ("docs/opentype-schema.md")
        and then Ada.Directories.Exists ("docs/release-readiness.md")
        and then Ada.Directories.Exists ("docs/subsetting.md")
        and then Ada.Directories.Exists ("docs/shaping-dsl.md")
        and then Ada.Directories.Exists ("docs/unicode-data.md")
        and then Ada.Directories.Exists ("docs/threat-model.md")
        and then Ada.Directories.Exists ("docs/variable-fonts.md")
        and then Ada.Directories.Exists ("docs/v1-qualification.md")
        and then Ada.Directories.Exists ("docs/woff-woff2.md")
        and then Ada.Directories.Exists ("ai/api_manifest.json")
        and then Ada.Directories.Exists ("ai/package_map.json")
        and then Ada.Directories.Exists ("ai/contract_summary.json")
        and then Ada.Directories.Exists ("ai/capability_matrix.json")
        and then Ada.Directories.Exists ("ai/invariant_registry.json")
        and then Ada.Directories.Exists ("ai/dependency_manifest.json")
        and then Ada.Directories.Exists ("ai/expected_differences.json")
        and then Ada.Directories.Exists ("ai/dsl_schema_summary.json")
        and then Ada.Directories.Exists ("ai/platform_capability_matrix.json")
        and then Ada.Directories.Exists ("ai/proof_manifest.json")
        and then Ada.Directories.Exists ("ai/qualification_report.json")
        and then Ada.Directories.Exists ("ai/release_gate_manifest.json")
        and then Ada.Directories.Exists ("ai/source_provenance_manifest.json")
        and then Ada.Directories.Exists ("ai/standards_baseline.json")
        and then Ada.Directories.Exists ("ai/prohibited_patterns.json")
        and then Ada.Directories.Exists ("ai/file_role_map.json")
        and then Ada.Directories.Exists ("generated/README.md");
   end Metadata_Check;

   function Expected_Difference_Check return Boolean is
      Buffer : String (1 .. 4_096) := [others => Character'Val (0)];
      Last : Natural := 0;
   begin
      if not Read_File ("ai/expected_differences.json", Buffer, Last) then
         return False;
      end if;

      declare
         Source : aliased constant String := Buffer (1 .. Last);
         Difference_Count : Natural;
         Status : constant Shaping.Results.Status :=
           Shaping.Compatibility.Validate_Expected_Differences
             (Source'Unchecked_Access, Difference_Count);
      begin
         return Shaping.Results.Is_Success (Status);
      end;
   end Expected_Difference_Check;

   function Examples_Check return Boolean is
   begin
      return Ada.Directories.Exists ("examples/alire.toml")
        and then Ada.Directories.Exists ("examples/shaping_examples.gpr")
        and then Ada.Directories.Exists ("examples/src/basic_shaping.adb")
        and then Ada.Directories.Exists ("examples/src/color_inspection.adb")
        and then Ada.Directories.Exists ("examples/src/variation_inspection.adb")
        and then File_Contains ("examples/alire.toml", "name = ""shaping_examples""")
        and then File_Contains ("examples/alire.toml", "shaping = ""=0.1.0-dev""")
        and then File_Contains ("examples/shaping_examples.gpr", """basic_shaping.adb""")
        and then File_Contains ("examples/shaping_examples.gpr", """color_inspection.adb""")
        and then File_Contains ("examples/shaping_examples.gpr", """variation_inspection.adb""")
        and then File_Contains ("examples/src/color_inspection.adb", "with Shaping.Faces;")
        and then File_Contains ("examples/src/color_inspection.adb", "with Shaping.OpenType.Color;")
        and then File_Contains ("examples/src/variation_inspection.adb", "with Shaping.Faces;")
        and then File_Contains ("examples/src/variation_inspection.adb", "with Shaping.OpenType.Variations;")
        and then File_Does_Not_Contain ("examples/src/basic_shaping.adb", "Shaping.Internal")
        and then File_Does_Not_Contain ("examples/src/basic_shaping.adb", "Shaping.Generated")
        and then File_Does_Not_Contain ("examples/src/color_inspection.adb", "Shaping.Internal")
        and then File_Does_Not_Contain ("examples/src/color_inspection.adb", "Shaping.Generated")
        and then File_Does_Not_Contain ("examples/src/variation_inspection.adb", "Shaping.Internal")
        and then File_Does_Not_Contain ("examples/src/variation_inspection.adb", "Shaping.Generated");
   end Examples_Check;

   function Qualification_Check return Boolean is
      use type Shaping.Internal.Release_Qualification.Qualification_Status;

      Gate_Buffer : String (1 .. 4_096) := [others => Character'Val (0)];
      Capability_Buffer : String (1 .. 262_144) := [others => Character'Val (0)];
      Report_Buffer : String (1 .. 4_096) := [others => Character'Val (0)];
      Gate_Last : Natural := 0;
      Capability_Last : Natural := 0;
      Report_Last : Natural := 0;
      Qualification : Shaping.Internal.Release_Qualification.Qualification_Status;
   begin
      if not Read_File ("ai/release_gate_manifest.json", Gate_Buffer, Gate_Last)
        or else not Read_File ("ai/capability_matrix.json", Capability_Buffer, Capability_Last)
        or else not Read_File ("ai/qualification_report.json", Report_Buffer, Report_Last)
      then
         return False;
      end if;

      declare
         Gate_Source : aliased constant String := Gate_Buffer (1 .. Gate_Last);
         Capability_Source : aliased constant String := Capability_Buffer (1 .. Capability_Last);
         Report_Source : aliased constant String := Report_Buffer (1 .. Report_Last);
         Gate_Status : constant Shaping.Results.Status :=
           Shaping.Internal.Release_Qualification.Validate_Release_Gate
             (Gate_Source'Unchecked_Access);
         Capability_Status : constant Shaping.Results.Status :=
           Shaping.Internal.Release_Qualification.Validate_Capability_Closure
             (Capability_Source'Unchecked_Access, Qualification);
         Report_Status : constant Shaping.Results.Status :=
           Shaping.Internal.Release_Qualification.Validate_Qualification_Report
             (Report_Source'Unchecked_Access);
      begin
         return Shaping.Results.Is_Success (Gate_Status)
           and then Shaping.Results.Is_Success (Capability_Status)
           and then Shaping.Results.Is_Success (Report_Status)
           and then Qualification = Shaping.Internal.Release_Qualification.Foundation_Qualified;
      end;
   end Qualification_Check;

   function Provenance_Digest_Check return Boolean is
      Manifest_Buffer : String (1 .. 65_536) := [others => Character'Val (0)];
      Manifest_Last : Natural := 0;
      Digest : SHA256_Image := [others => '0'];

      function Check_File_Digest (Path : String) return Boolean;

      function Check_File_Digest (Path : String) return Boolean is
      begin
         return File_SHA256_Image (Path, Digest)
           and then Ada.Strings.Fixed.Index (Manifest_Buffer (1 .. Manifest_Last), Path) /= 0
           and then Ada.Strings.Fixed.Index (Manifest_Buffer (1 .. Manifest_Last), Digest) /= 0;
      end Check_File_Digest;
   begin
      if not Read_File ("ai/source_provenance_manifest.json", Manifest_Buffer, Manifest_Last) then
         return False;
      end if;

      return Check_File_Digest ("sources/upstream/unicode-17.0.0.manifest")
        and then Check_File_Digest ("sources/upstream/opentype-1.9.1.manifest")
        and then Check_File_Digest ("definitions/schema1_foundation.shaping")
        and then Check_File_Digest ("generated/README.md")
        and then Check_File_Digest ("generated/shaping-generated.ads")
        and then Check_File_Digest ("generated/shaping-generated-unicode_data.adb")
        and then Check_File_Digest ("generated/shaping-generated-unicode_data.ads")
        and then Check_File_Digest ("generated/shaping-generated-script_registry.adb")
        and then Check_File_Digest ("generated/shaping-generated-script_registry.ads")
        and then Check_File_Digest ("generated/shaping-generated-script_pipelines.adb")
        and then Check_File_Digest ("generated/shaping-generated-script_pipelines.ads")
        and then Check_File_Digest ("generated/shaping-generated-opentype_avar.adb")
        and then Check_File_Digest ("generated/shaping-generated-opentype_avar.ads")
        and then Check_File_Digest ("generated/shaping-generated-opentype_cbdt.adb")
        and then Check_File_Digest ("generated/shaping-generated-opentype_cbdt.ads")
        and then Check_File_Digest ("generated/shaping-generated-opentype_cblc.adb")
        and then Check_File_Digest ("generated/shaping-generated-opentype_cblc.ads")
        and then Check_File_Digest ("generated/shaping-generated-opentype_colr.adb")
        and then Check_File_Digest ("generated/shaping-generated-opentype_colr.ads")
        and then Check_File_Digest ("generated/shaping-generated-opentype_cpal.adb")
        and then Check_File_Digest ("generated/shaping-generated-opentype_cpal.ads")
        and then Check_File_Digest ("generated/shaping-generated-opentype_fvar.adb")
        and then Check_File_Digest ("generated/shaping-generated-opentype_fvar.ads")
        and then Check_File_Digest ("generated/shaping-generated-opentype_gvar.adb")
        and then Check_File_Digest ("generated/shaping-generated-opentype_gvar.ads")
        and then Check_File_Digest ("generated/shaping-generated-opentype_head.adb")
        and then Check_File_Digest ("generated/shaping-generated-opentype_head.ads")
        and then Check_File_Digest ("generated/shaping-generated-opentype_hvar.adb")
        and then Check_File_Digest ("generated/shaping-generated-opentype_hvar.ads")
        and then Check_File_Digest ("generated/shaping-generated-opentype_mvar.adb")
        and then Check_File_Digest ("generated/shaping-generated-opentype_mvar.ads")
        and then Check_File_Digest ("generated/shaping-generated-opentype_sbix.adb")
        and then Check_File_Digest ("generated/shaping-generated-opentype_sbix.ads")
        and then Check_File_Digest ("generated/shaping-generated-opentype_svg.adb")
        and then Check_File_Digest ("generated/shaping-generated-opentype_svg.ads")
        and then Check_File_Digest ("generated/shaping-generated-opentype_vvar.adb")
        and then Check_File_Digest ("generated/shaping-generated-opentype_vvar.ads");
   end Provenance_Digest_Check;

   function Release_Metadata_Check return Boolean is
      License_Buffer : String (1 .. 4_096) := [others => Character'Val (0)];
      Dependency_Buffer : String (1 .. 8_192) := [others => Character'Val (0)];
      Provenance_Buffer : String (1 .. 65_536) := [others => Character'Val (0)];
      Prohibited_Buffer : String (1 .. 4_096) := [others => Character'Val (0)];
      License_Last : Natural := 0;
      Dependency_Last : Natural := 0;
      Provenance_Last : Natural := 0;
      Prohibited_Last : Natural := 0;
   begin
      if not Read_File ("LICENSE", License_Buffer, License_Last)
        or else not Read_File ("ai/dependency_manifest.json", Dependency_Buffer, Dependency_Last)
        or else not Read_File
          ("ai/source_provenance_manifest.json", Provenance_Buffer, Provenance_Last)
        or else not Read_File ("ai/prohibited_patterns.json", Prohibited_Buffer, Prohibited_Last)
      then
         return False;
      end if;

      declare
         License_Source : aliased constant String := License_Buffer (1 .. License_Last);
         Dependency_Source : aliased constant String := Dependency_Buffer (1 .. Dependency_Last);
         Provenance_Source : aliased constant String := Provenance_Buffer (1 .. Provenance_Last);
         Prohibited_Source : aliased constant String := Prohibited_Buffer (1 .. Prohibited_Last);
         License_Status : constant Shaping.Results.Status :=
           Shaping.Internal.Release_Metadata.Validate_License_Text
             (License_Source'Unchecked_Access);
         Dependency_Status : constant Shaping.Results.Status :=
           Shaping.Internal.Release_Metadata.Validate_Dependency_Manifest
             (Dependency_Source'Unchecked_Access);
         Provenance_Status : constant Shaping.Results.Status :=
           Shaping.Internal.Release_Metadata.Validate_Provenance_Manifest
             (Provenance_Source'Unchecked_Access);
         Prohibited_Status : constant Shaping.Results.Status :=
           Shaping.Internal.Release_Metadata.Validate_Prohibited_Patterns
             (Prohibited_Source'Unchecked_Access);
      begin
         return Shaping.Results.Is_Success (License_Status)
           and then Shaping.Results.Is_Success (Dependency_Status)
           and then Shaping.Results.Is_Success (Provenance_Status)
           and then Shaping.Results.Is_Success (Prohibited_Status);
      end;
   end Release_Metadata_Check;

   function OpenType_Check return Boolean is
   begin
      return OpenType_Manifest_File_Check ("sources/upstream/opentype-1.9.1.manifest")
        and then File_Contains
          ("generated/shaping-generated-opentype_head.ads", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_head.adb", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_fvar.ads", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_fvar.adb", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_avar.ads", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_avar.adb", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_gvar.ads", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_gvar.adb", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_hvar.ads", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_hvar.adb", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_mvar.ads", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_mvar.adb", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_vvar.ads", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_vvar.adb", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_cpal.ads", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_cpal.adb", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_colr.ads", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_colr.adb", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_svg.ads", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_svg.adb", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_cbdt.ads", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_cbdt.adb", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_cblc.ads", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_cblc.adb", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_sbix.ads", "OpenType source version: 1.9.1.")
        and then File_Contains
          ("generated/shaping-generated-opentype_sbix.adb", "OpenType source version: 1.9.1.");
   end OpenType_Check;

   function OpenType_Manifest_File_Check (Path : String) return Boolean is
      File : Ada.Text_IO.File_Type;
      Buffer : String (1 .. 2_048) := [others => Character'Val (0)];
      Line : String (1 .. 160);
      Line_Last : Natural;
      Last : Natural := 0;
   begin
      if not Ada.Directories.Exists (Path) then
         return False;
      end if;

      Ada.Text_IO.Open
        (File => File,
         Mode => Ada.Text_IO.In_File,
         Name => Path);

      while not Ada.Text_IO.End_Of_File (File) loop
         Ada.Text_IO.Get_Line (File, Line, Line_Last);
         if Last + Line_Last + 1 > Buffer'Last then
            Ada.Text_IO.Close (File);
            return False;
         end if;

         Buffer (Last + 1 .. Last + Line_Last) := Line (1 .. Line_Last);
         Last := Last + Line_Last;
         Last := Last + 1;
         Buffer (Last) := Character'Val (10);
      end loop;
      Ada.Text_IO.Close (File);

      declare
         Source : aliased constant String := Buffer (1 .. Last);
         Info : Shaping.Internal.OpenType_Manifests.Manifest_Info;
         Status : constant Shaping.Results.Status :=
           Shaping.Internal.OpenType_Manifests.Validate (Source'Unchecked_Access, Info);
      begin
         return Shaping.Results.Is_Success (Status)
           and then Shaping.Internal.OpenType_Manifests.Registry_Count (Info) >= 5
           and then Shaping.Internal.OpenType_Manifests.Table_Count (Info) >= 1;
      end;
   end OpenType_Manifest_File_Check;

   function Unicode_Check return Boolean is
   begin
      return Unicode_Manifest_File_Check ("sources/upstream/unicode-17.0.0.manifest")
        and then File_Contains
          ("generated/shaping-generated-unicode_data.ads", "Unicode source version: 17.0.0.")
        and then File_Contains
          ("generated/shaping-generated-unicode_data.adb", "Unicode source version: 17.0.0.")
        and then File_Contains
          ("generated/shaping-generated-script_registry.ads", "Unicode source version: 17.0.0.")
        and then File_Contains
          ("generated/shaping-generated-script_registry.adb", "Unicode source version: 17.0.0.")
        and then File_Contains
          ("generated/shaping-generated-script_pipelines.ads", "Unicode source version: 17.0.0.")
        and then File_Contains
          ("generated/shaping-generated-script_pipelines.adb", "Unicode source version: 17.0.0.");
   end Unicode_Check;

   function Unicode_Manifest_File_Check (Path : String) return Boolean is
      File : Ada.Text_IO.File_Type;
      Buffer : String (1 .. 2_048) := [others => Character'Val (0)];
      Line : String (1 .. 160);
      Line_Last : Natural;
      Last : Natural := 0;
   begin
      if not Ada.Directories.Exists (Path) then
         return False;
      end if;

      Ada.Text_IO.Open
        (File => File,
         Mode => Ada.Text_IO.In_File,
         Name => Path);

      while not Ada.Text_IO.End_Of_File (File) loop
         Ada.Text_IO.Get_Line (File, Line, Line_Last);
         if Last + Line_Last + 1 > Buffer'Last then
            Ada.Text_IO.Close (File);
            return False;
         end if;

         Buffer (Last + 1 .. Last + Line_Last) := Line (1 .. Line_Last);
         Last := Last + Line_Last;
         Last := Last + 1;
         Buffer (Last) := Character'Val (10);
      end loop;
      Ada.Text_IO.Close (File);

      declare
         Source : aliased constant String := Buffer (1 .. Last);
         Info : Shaping.Internal.Unicode_Manifests.Manifest_Info;
         Status : constant Shaping.Results.Status :=
           Shaping.Internal.Unicode_Manifests.Validate (Source'Unchecked_Access, Info);
      begin
         return Shaping.Results.Is_Success (Status)
           and then Shaping.Internal.Unicode_Manifests.File_Count (Info) >= 16;
      end;
   end Unicode_Manifest_File_Check;

   function Selected_Command return String is
   begin
      if Ada.Command_Line.Argument_Count = 0 then
         return "smoke";
      end if;

      return Ada.Command_Line.Argument (1);
   end Selected_Command;

begin
   if not Shaping.Results.Is_Success (Face_Status)
     or else not Shaping.Faces.Is_Valid (Face)
     or else Shaping.Faces.Face_Count (Face) /= 1
     or else Shaping.Faces.First_Table_Count (Face) /= 1
   then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
      return;
   end if;

   if Selected_Command = "smoke"
   then
      Ada.Command_Line.Set_Exit_Status
        (if Status and then Smoke_Check
         then Ada.Command_Line.Success
         else Ada.Command_Line.Failure);
   elsif Selected_Command = "release-check" then
      Ada.Command_Line.Set_Exit_Status
        (if Status
           and then Smoke_Check
           and then Definition_Check
           and then OpenType_Check
           and then Unicode_Check
           and then Examples_Check
           and then Expected_Difference_Check
           and then Qualification_Check
           and then Release_Metadata_Check
           and then AI_Metadata_Check
           and then Provenance_Digest_Check
           and then Benchmark_Check
           and then Conformance_Check
           and then Metadata_Check
         then Ada.Command_Line.Success
         else Ada.Command_Line.Failure);
   elsif Selected_Command = "provenance-digest"
     and then Ada.Command_Line.Argument_Count = 2
   then
      declare
         Digest : SHA256_Image;
      begin
         if File_SHA256_Image (Ada.Command_Line.Argument (2), Digest) then
            Ada.Text_IO.Put_Line (Digest);
            Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Success);
         else
            Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
         end if;
      end;
   else
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   end if;
end Shaping_Tool;
