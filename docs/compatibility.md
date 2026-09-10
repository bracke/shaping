# Compatibility

Stage 13 establishes the compatibility-comparison and expected-difference
registry foundation for the pinned HarfBuzz 14.2.1 reference.

`Shaping.Compatibility` compares two `Shaping.Shape_Results.Shape_Result`
values by the material V1 fields:

* result status;
* glyph count;
* glyph IDs;
* clusters;
* advances and offsets;
* glyph safety flags.

The comparison reports the first material difference and the one-based glyph
index where applicable.  `Shaping.Compatibility.Image` provides canonical
locale-neutral difference names for deterministic reports.  This package is
Ada-only and does not call HarfBuzz at runtime.

The canonical expected-difference registry is `ai/expected_differences.json`.
Release checks validate its schema version, pinned HarfBuzz version, and
approval state.  Unclassified or expired difference entries fail validation.

The current registry is empty, which means no approved material differences are
accepted by default.
