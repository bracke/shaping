# Project Index

## Crates

* `shaping`: main runtime library crate.
* `shaping_tests`: subordinate AUnit test crate.
* `shaping_tools`: subordinate Ada tooling crate.
* `shaping_examples`: subordinate examples crate.
* `shaping_benchmarks`: subordinate benchmark crate.
* `shaping_conformance`: subordinate conformance crate.

## Primary Directories

* `src/`: handwritten public and private Ada runtime sources.
* `generated/`: checked-in generated Ada runtime sources.
* `definitions/`: project-owned `.shaping` definitions.
* `sources/`: upstream source manifests and normalized source data.
* `fixtures/`: test fonts and generated fixtures with provenance.
* `docs/`: human-readable project documentation.
* `ai/`: machine-readable project metadata.

## AI Metadata

* `ai/api_manifest.json`: public API manifest.
* `ai/package_map.json`: public package namespace inventory.
* `ai/contract_summary.json`: public contract and current foundation summary.
* `ai/capability_matrix.json`: current capability status records.
* `ai/invariant_registry.json`: stable invariant records.
* `ai/dependency_manifest.json`: dependency policy and crate dependency roles.
* `ai/expected_differences.json`: pinned HarfBuzz expected-difference registry.
* `ai/dsl_schema_summary.json`: Shaping-DSL schema 1 summary.
* `ai/platform_capability_matrix.json`: supported-platform capability matrix.
* `ai/proof_manifest.json`: GNATprove release-gate proof target manifest.
* `ai/qualification_report.json`: Stage 14 release-qualification report.
* `ai/release_gate_manifest.json`: machine-readable release gate inventory.
* `ai/source_provenance_manifest.json`: source and generated-output provenance
  inventory.
* `ai/standards_baseline.json`: pinned standards and schema baselines.
* `ai/prohibited_patterns.json`: prohibited shortcut inventory.
* `ai/file_role_map.json`: machine-readable file role groups.

## Tool Commands

* `tools/bin/shaping_tool`: runs the default smoke check.
* `tools/bin/shaping_tool smoke`: runs the explicit smoke check.
* `tools/bin/shaping_tool release-check`: validates public smoke behavior, all
  checked-in `.shaping` definitions, required crate manifests, source-data
  directories, expected differences, release-qualification metadata,
  documentation and metadata files, and the generated-source directory contract.

## Security Documentation

* `SECURITY.md`: reporting and supported-release policy foundation.
* `docs/color-fonts.md`: CPAL, COLR, SVG, and bitmap color inspection foundation.
* `docs/compatibility.md`: HarfBuzz comparison and expected-difference
  registry foundation.
* `docs/complex-scripts.md`: complex-script support registry, pipeline, and
  category foundation.
* `docs/examples.md`: subordinate examples crate and public example coverage.
* `docs/face-font-model.md`: validated face and immutable font model
  foundation.
* `docs/generic-shaping.md`: public generic shaping API and bounded result
  foundation.
* `docs/glyph-buffer-kernel.md`: bounded glyph buffer, lookup, attachment, and
  UTF-8 decoding kernel foundation.
* `docs/opentype-schema.md`: OpenType schema compiler foundation.
* `docs/release-readiness.md`: release metadata validation foundation.
* `docs/subsetting.md`: bounded subsetting request, output, and result
  foundation.
* `docs/threat-model.md`: current threat model foundation.
* `docs/unicode-data.md`: Unicode 17.0.0 data and generated-runtime boundary.
* `docs/v1-qualification.md`: release-qualification boundary and current V1
  status.
* `docs/variable-fonts.md`: variable axis, `fvar`, and font coordinate
  foundation.
* `docs/woff-woff2.md`: WOFF and WOFF2 container validation plus WOFF
  table reconstruction foundation.
