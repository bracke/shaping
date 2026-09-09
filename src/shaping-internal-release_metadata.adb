with Shaping.Errors;

package body Shaping.Internal.Release_Metadata
  with SPARK_Mode
is

   function Contains
     (Source : String;
      Needle : String) return Boolean;

   function Contains
     (Source : String;
      Needle : String) return Boolean
   is
   begin
      if Needle'Length > Source'Length then
         return False;
      end if;

      for Start in Source'First .. Source'Last - Needle'Length + 1 loop
         if Source (Start .. Start + Needle'Length - 1) = Needle then
            return True;
         end if;
      end loop;

      return False;
   end Contains;

   function Validate_API_Manifest
     (Source : not null access constant String) return Results.Status
   is
   begin
      if Contains (Source.all, """schema_version"": 1")
        and then Contains (Source.all, """crate"": ""shaping""")
        and then Contains (Source.all, """root_package"": ""Shaping""")
        and then Contains (Source.all, """api_language"": ""Ada""")
        and then Contains (Source.all, """foreign_abi"": false")
        and then Contains (Source.all, """public_packages""")
        and then Contains (Source.all, """Shaping.Faces""")
        and then Contains (Source.all, """Shaping.OpenType.Color""")
        and then Contains (Source.all, """Shaping.OpenType.Variations""")
        and then Contains (Source.all, """Shaping.Subsetting""")
        and then Contains (Source.all, """private_patterns""")
        and then Contains (Source.all, """Shaping.Internal""")
        and then Contains (Source.all, """Shaping.Generated""")
      then
         return Results.Success;
      end if;

      return Results.Failure (Errors.Invalid_Text);
   end Validate_API_Manifest;

   function Validate_Contract_Summary
     (Source : not null access constant String) return Results.Status
   is
   begin
      if Contains (Source.all, """schema_version"": 1")
        and then Contains (Source.all, """crate"": ""shaping""")
        and then Contains (Source.all, """language"": ""Ada 2022""")
        and then Contains (Source.all, """license"": ""MIT""")
        and then Contains (Source.all, """api_language"": ""Ada only""")
        and then Contains (Source.all, """c_abi"": false")
        and then Contains (Source.all, """foreign_bindings"": false")
        and then Contains (Source.all, """platform_text_engines"": false")
        and then Contains (Source.all, """font_discovery"": false")
        and then Contains (Source.all, """rendering"": false")
        and then Contains (Source.all, """bidi_analysis"": false")
        and then Contains (Source.all, """itemization"": false")
        and then Contains (Source.all, """fallback"": false")
        and then Contains (Source.all, """runtime_contracts""")
      then
         return Results.Success;
      end if;

      return Results.Failure (Errors.Invalid_Text);
   end Validate_Contract_Summary;

   function Validate_DSL_Schema_Summary
     (Source : not null access constant String) return Results.Status
   is
   begin
      if Contains (Source.all, """schema_version"": 1")
        and then Contains (Source.all, """name"": ""Shaping Definition Language""")
        and then Contains (Source.all, """short_name"": ""Shaping-DSL""")
        and then Contains (Source.all, """file_extension"": "".shaping""")
        and then Contains (Source.all, """current_schema"": 1")
        and then Contains (Source.all, """case_insensitive_keywords"": true")
        and then Contains (Source.all, """identifier_case_preserved"": true")
        and then Contains (Source.all, """comments"": ""--""")
        and then Contains (Source.all, """declaration_terminator"": "";""")
        and then Contains (Source.all, """numeric_literals""")
        and then Contains (Source.all, """implemented_declarations""")
        and then Contains (Source.all, """model_layers""")
      then
         return Results.Success;
      end if;

      return Results.Failure (Errors.Invalid_Text);
   end Validate_DSL_Schema_Summary;

   function Validate_File_Role_Map
     (Source : not null access constant String) return Results.Status
   is
   begin
      if Contains (Source.all, """schema_version"": 1")
        and then Contains (Source.all, """role_groups""")
        and then Contains (Source.all, """ROLE-ROOT-MANIFESTS""")
        and then Contains (Source.all, """ROLE-PUBLIC-API""")
        and then Contains (Source.all, """ROLE-INTERNAL-RUNTIME""")
        and then Contains (Source.all, """ROLE-DSL-TOOLING""")
        and then Contains (Source.all, """ROLE-DEFINITIONS""")
        and then Contains (Source.all, """ROLE-GENERATED-SOURCES""")
        and then Contains (Source.all, """ROLE-TESTS""")
        and then Contains (Source.all, """ROLE-TOOLS""")
        and then Contains (Source.all, """ROLE-EXAMPLES""")
        and then Contains (Source.all, """ROLE-BENCHMARKS""")
        and then Contains (Source.all, """ROLE-CONFORMANCE""")
        and then Contains (Source.all, """ROLE-DOCUMENTATION""")
        and then Contains (Source.all, """ROLE-AI-METADATA""")
      then
         return Results.Success;
      end if;

      return Results.Failure (Errors.Invalid_Text);
   end Validate_File_Role_Map;

   function Validate_Invariant_Registry
     (Source : not null access constant String) return Results.Status
   is
   begin
      if Contains (Source.all, """schema_version"": 1")
        and then Contains (Source.all, """invariants""")
        and then Contains (Source.all, """id""")
        and then Contains (Source.all, """statement""")
        and then Contains (Source.all, """enforcing_package""")
        and then Contains (Source.all, """aunit_coverage""")
        and then Contains (Source.all, """proof_coverage"": ""ai/proof_manifest.json""")
        and then Contains (Source.all, """release_gate"": true")
        and then Contains (Source.all, """failure_behavior""")
        and then Contains (Source.all, """INV-BYTE-BOUNDS-001""")
        and then Contains (Source.all, """INV-ARITH-001""")
        and then Contains (Source.all, """INV-SFNT-DIRECTORY-001""")
      then
         return Results.Success;
      end if;

      return Results.Failure (Errors.Invalid_Text);
   end Validate_Invariant_Registry;

   function Validate_Dependency_Manifest
     (Source : not null access constant String) return Results.Status
   is
   begin
      if Contains (Source.all, """schema_version"": 1")
        and then Contains (Source.all, """build_system"": ""Alire""")
        and then Contains (Source.all, """project_logic_language"": ""Ada""")
        and then Contains (Source.all, """normal_build_runs_generators"": false")
        and then Contains (Source.all, """known_ada_crate_constraints_are_exact"": true")
        and then Contains (Source.all, """cryptolib""")
        and then Contains (Source.all, """zlib""")
        and then Contains (Source.all, """project_tools""")
        and then Contains (Source.all, """i18n""")
        and then Contains (Source.all, """aunit 26.0.0""")
        and then Contains (Source.all, """shaping_tests""")
        and then Contains (Source.all, """shaping_tools""")
        and then Contains (Source.all, """shaping_examples""")
        and then Contains (Source.all, """shaping_benchmarks""")
        and then Contains (Source.all, """shaping_conformance""")
        and then Contains (Source.all, """HarfBuzz runtime dependency""")
        and then Contains (Source.all, """FreeType""")
        and then Contains (Source.all, """Core Text""")
        and then Contains (Source.all, """DirectWrite""")
        and then Contains (Source.all, """Uniscribe""")
        and then Contains (Source.all, """Fontconfig""")
        and then Contains (Source.all, """non-Ada generator tooling""")
        and then Contains (Source.all, """alternate compression library""")
        and then Contains (Source.all, """alternate cryptographic hash library""")
      then
         return Results.Success;
      end if;

      return Results.Failure (Errors.Invalid_Text);
   end Validate_Dependency_Manifest;

   function Validate_Package_Map
     (Source : not null access constant String) return Results.Status
   is
   begin
      if Contains (Source.all, """schema_version"": 1")
        and then Contains (Source.all, """public_packages""")
        and then Contains (Source.all, """Shaping""")
        and then Contains (Source.all, """Shaping.Errors""")
        and then Contains (Source.all, """Shaping.Results""")
        and then Contains (Source.all, """Shaping.Tags""")
        and then Contains (Source.all, """Shaping.Unicode""")
        and then Contains (Source.all, """Shaping.Scripts""")
        and then Contains (Source.all, """Shaping.Features""")
        and then Contains (Source.all, """Shaping.Text""")
        and then Contains (Source.all, """Shaping.Buffers""")
        and then Contains (Source.all, """Shaping.Faces""")
        and then Contains (Source.all, """Shaping.Fonts""")
        and then Contains (Source.all, """Shaping.Diagnostics""")
        and then Contains (Source.all, """Shaping.Tracing""")
        and then Contains (Source.all, """Shaping.OpenType""")
        and then Contains (Source.all, """Shaping.Containers""")
        and then Contains (Source.all, """Shaping.Subsetting""")
        and then Contains (Source.all, """Shaping.Serialization""")
      then
         return Results.Success;
      end if;

      return Results.Failure (Errors.Invalid_Text);
   end Validate_Package_Map;

   function Validate_Platform_Capability_Matrix
     (Source : not null access constant String) return Results.Status
   is
   begin
      if Contains (Source.all, """schema_version"": 1")
        and then Contains (Source.all, """platforms""")
        and then Contains (Source.all, """id"": ""linux""")
        and then Contains (Source.all, """id"": ""macos""")
        and then Contains (Source.all, """id"": ""windows""")
        and then Contains (Source.all, """support_level"": ""V1 target""")
        and then Contains (Source.all, """portable_core_required"": true")
        and then Contains (Source.all, """platform_text_engine_dependency"": false")
        and then Contains (Source.all, """font_discovery_in_scope"": false")
        and then Contains (Source.all, """rendering_in_scope"": false")
      then
         return Results.Success;
      end if;

      return Results.Failure (Errors.Invalid_Text);
   end Validate_Platform_Capability_Matrix;

   function Validate_Provenance_Manifest
     (Source : not null access constant String) return Results.Status
   is
   begin
      if Contains (Source.all, """schema_version"": 1")
        and then Contains (Source.all, """code_license"": ""MIT""")
        and then Contains (Source.all, """cryptographic_hash_provider"": ""cryptolib""")
        and then Contains (Source.all, """normal_build_downloads_sources"": false")
        and then Contains (Source.all, """upstream_sources_modified_in_place"": false")
        and then Contains (Source.all, """source_areas""")
        and then Contains (Source.all, """directory-inventory""")
        and then Contains (Source.all, """project_definitions""")
        and then Contains (Source.all, """generated_outputs""")
        and then Contains (Source.all, """sources/upstream""")
        and then Contains (Source.all, """sources/upstream/unicode-17.0.0.manifest""")
        and then Contains (Source.all, """sources/upstream/opentype-1.9.1.manifest""")
        and then Contains (Source.all, """definitions/schema1_foundation.shaping""")
        and then Contains (Source.all, """generated/README.md""")
        and then Contains (Source.all, """generated/shaping-generated.ads""")
        and then Contains (Source.all, """generated/shaping-generated-unicode_data.adb""")
        and then Contains (Source.all, """generated/shaping-generated-unicode_data.ads""")
        and then Contains (Source.all, """generated/shaping-generated-script_registry.adb""")
        and then Contains (Source.all, """generated/shaping-generated-script_registry.ads""")
        and then Contains (Source.all, """generated/shaping-generated-script_pipelines.adb""")
        and then Contains (Source.all, """generated/shaping-generated-script_pipelines.ads""")
        and then Contains (Source.all, """generated/shaping-generated-opentype_avar.adb""")
        and then Contains (Source.all, """generated/shaping-generated-opentype_cbdt.adb""")
        and then Contains (Source.all, """generated/shaping-generated-opentype_cblc.adb""")
        and then Contains (Source.all, """generated/shaping-generated-opentype_colr.adb""")
        and then Contains (Source.all, """generated/shaping-generated-opentype_cpal.adb""")
        and then Contains (Source.all, """generated/shaping-generated-opentype_fvar.adb""")
        and then Contains (Source.all, """generated/shaping-generated-opentype_gvar.adb""")
        and then Contains (Source.all, """generated/shaping-generated-opentype_head.adb""")
        and then Contains (Source.all, """generated/shaping-generated-opentype_hvar.adb""")
        and then Contains (Source.all, """generated/shaping-generated-opentype_mvar.adb""")
        and then Contains (Source.all, """generated/shaping-generated-opentype_sbix.adb""")
        and then Contains (Source.all, """generated/shaping-generated-opentype_svg.adb""")
        and then Contains (Source.all, """generated/shaping-generated-opentype_vvar.adb""")
        and then Contains (Source.all, """sha256""")
        and then Contains (Source.all, """digest_status""")
        and then Contains (Source.all, """verified-by-release-check""")
      then
         return Results.Success;
      end if;

      return Results.Failure (Errors.Invalid_Text);
   end Validate_Provenance_Manifest;

   function Validate_Prohibited_Patterns
     (Source : not null access constant String) return Results.Status
   is
   begin
      if Contains (Source.all, """schema_version"": 1")
        and then Contains (Source.all, """patterns""")
        and then Contains (Source.all, """C API""")
        and then Contains (Source.all, """foreign bindings""")
        and then Contains (Source.all, """non-Ada tooling""")
        and then Contains (Source.all, """alternate compression dependency""")
        and then Contains (Source.all, """alternate cryptographic hashing dependency""")
        and then Contains (Source.all, """direct public access to generated internals""")
        and then Contains (Source.all, """itemization""")
        and then Contains (Source.all, """bidi""")
        and then Contains (Source.all, """fallback""")
        and then Contains (Source.all, """layout""")
        and then Contains (Source.all, """rendering""")
        and then Contains (Source.all, """font discovery""")
        and then Contains (Source.all, """plugin architecture""")
      then
         return Results.Success;
      end if;

      return Results.Failure (Errors.Invalid_Text);
   end Validate_Prohibited_Patterns;

   function Validate_Proof_Manifest
     (Source : not null access constant String) return Results.Status
   is
   begin
      if Contains (Source.all, """schema_version"": 1")
        and then Contains (Source.all, """proof_tool"": ""GNATprove""")
        and then Contains (Source.all, """release_gate"": true")
        and then Contains
          (Source.all, """command"": ""alr exec -- gnatprove -P shaping.gpr --mode=flow --level=0""")
        and then Contains
          (Source.all, """command"": ""alr exec -- gnatprove -P shaping_tests.gpr --mode=flow --level=0""")
        and then Contains (Source.all, """status"": ""passed""")
        and then Contains (Source.all, """flow_checks""")
        and then Contains (Source.all, """flow_checks_proved""")
        and then Contains (Source.all, """targets""")
        and then Contains (Source.all, """proof_level"": ""flow""")
        and then Contains (Source.all, """unproved_checks"": []")
      then
         return Results.Success;
      end if;

      return Results.Failure (Errors.Invalid_Text);
   end Validate_Proof_Manifest;

   function Validate_Standards_Baseline
     (Source : not null access constant String) return Results.Status
   is
   begin
      if Contains (Source.all, """schema_version"": 1")
        and then Contains (Source.all, """unicode"": ""17.0.0""")
        and then Contains (Source.all, """opentype"": ""1.9.1""")
        and then Contains (Source.all, """cldr"": ""48.2""")
        and then Contains (Source.all, """harfbuzz_compatibility_reference"": ""14.2.1""")
        and then Contains (Source.all, """shaping_dsl"": 1")
        and then Contains (Source.all, """semantic_model"": 1")
        and then Contains (Source.all, """compatibility_profile"": 1")
        and then Contains (Source.all, """diagnostic"": 1")
        and then Contains (Source.all, """trace"": 1")
        and then Contains (Source.all, """subset_report"": 1")
        and then Contains (Source.all, """moving_terms_allowed_in_release_logic"": false")
        and then Contains (Source.all, """standards_update_requires_explicit_ada_tooling"": true")
        and then Contains (Source.all, """digest_provider"": ""cryptolib""")
      then
         return Results.Success;
      end if;

      return Results.Failure (Errors.Invalid_Text);
   end Validate_Standards_Baseline;

   function Validate_License_Text
     (Source : not null access constant String) return Results.Status
   is
   begin
      if Contains (Source.all, "MIT License")
        and then Contains (Source.all, "Permission is hereby granted")
        and then Contains (Source.all, "THE SOFTWARE IS PROVIDED ""AS IS""")
      then
         return Results.Success;
      end if;

      return Results.Failure (Errors.Invalid_Text);
   end Validate_License_Text;
end Shaping.Internal.Release_Metadata;
