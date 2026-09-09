# Unicode Data

The Unicode phase is pinned to Unicode 17.0.0. The checked source manifest is
`sources/upstream/unicode-17.0.0.manifest`; normal builds do not download source
data or run importers.

Generated runtime property data is checked into `generated/` under the
`Shaping.Generated` private namespace. Public callers use `Shaping.Unicode` and
`Shaping.Scripts`; generated packages are not part of the stable public API.
Compatibility functions are retained for existing callers, while
SPARK-compatible checked procedures expose the bounded decomposition,
composition, and Hangul composition paths used for V1 flow evidence.

The current generated Unicode data covers the phase foundation:

* scalar validation for raw code-point candidates;
* general category lookup for shaping-relevant ranges;
* canonical combining class lookup for representative combining marks;
* primary script lookup for initial V1 scripts;
* Arabic joining type and joining group lookup for core Arabic letters;
* vertical-orientation lookup for representative horizontal and upright scripts;
* default-ignorable, variation-selector, and noncharacter predicates;
* generated script support classification;
* canonical combining-class reordering;
* canonical decomposition and canonical composition lookup for representative
  mappings;
* bounded canonical scalar decomposition with required-capacity reporting;
* bounded canonical run decomposition with post-expansion canonical ordering;
* bounded canonical run composition with pre-composition capacity reporting;
* algorithmic Hangul decomposition and composition.

Release tooling validates that the source manifest and generated Unicode files
are present and pinned to Unicode 17.0.0. Full upstream digest verification is
reserved for the Ada release tooling path that uses `cryptolib`.

## Property Range Importer

`Shaping.Internal.Unicode_Property_Importer` imports UCD property range files
such as `Scripts.txt` into a bounded internal model. It strips comments, accepts
single code points and `First..Last` ranges, records source spans for property
names, and rejects malformed, surrogate, reversed, overlapping, or over-capacity
input before publishing output.

The importer is allocation-free and returns explicit `Shaping.Results.Status`
values. It is the checked ingestion boundary used before later semantic property
models and generated lookup tables.

## UnicodeData Importer

`Shaping.Internal.Unicode_Data_Importer` imports `UnicodeData.txt` rows into a
bounded source model. It validates scalar values, field counts, sorted unique
records, general-category spans, canonical combining class bounds, and
decomposition-field spans.

The importer rejects surrogate scalar values, duplicate or unsorted records, and
canonical combining classes outside the Unicode byte-sized range. Failures clear
the output model and return structured status values.

`Shaping.Internal.Unicode_Data_Generation` lowers those imported records into a
typed generation model. It resolves Unicode general-category abbreviations into
`Shaping.Unicode.General_Category_Kind`, carries canonical combining classes,
and provides deterministic scalar lookup defaults for missing records.

Unknown category abbreviations fail before any generated lookup table can be
emitted.

`Shaping.Unicode.Image` returns canonical locale-neutral images for public
general categories, script properties, joining types, joining groups, and
vertical-orientation values.  These names are stable report and diagnostic
values; localized wording remains a tool presentation responsibility.

The same model can compile canonical decomposition mappings from the imported
decomposition field. It accepts scalar-only canonical mappings, rejects
compatibility-tagged mappings, bounds the mapping length, and clears the output
model on failure. This forms the validated input boundary for generated
normalization tables.

## Code Point Set Importer

`Shaping.Internal.Unicode_Set_Importer` imports UCD code-point set files such as
`CompositionExclusions.txt`. It accepts sorted scalar and range lines, strips
comments, rejects malformed, surrogate, reversed, overlapping, or over-capacity
input, and provides deterministic containment lookup.

The importer supplies the checked ingestion boundary for composition-exclusion
data used by generated canonical composition tables.

## Composition Generation Model

`Shaping.Internal.Unicode_Composition_Generation` compiles canonical composition
pairs from typed UnicodeData decompositions and imported composition exclusions.
Only two-scalar canonical decompositions are published, and excluded composed
scalars are omitted before generated composition lookup tables are emitted.

## Property Generation Model

`Shaping.Internal.Unicode_Property_Generation` lowers imported UCD ranges into
typed generation models. The current foundation compiler resolves script
property names into `Shaping.Unicode.Script_Property`, preserves deterministic
range order, and provides a total lookup that returns
`Unknown_Script_Property` when no compiled range matches.

Unknown script names fail with structured status and clear the output model. This
keeps generated Unicode tables downstream of validated, typed data rather than
partially parsed source text.

## Ada Generation

`Shaping.Internal.Unicode_Ada_Generator` emits deterministic Ada source from
typed Unicode generation models. The foundation emitters write script lookup,
general-category lookup, canonical-combining-class lookup, and canonical
decomposition and composition lookup package bodies into caller-provided
storage. Each emitter preflights capacity and leaves the output buffer unchanged
on capacity failure.

Generated output includes the generator header, schema version, Unicode source
version, manifest-digest policy, and reproduction command required by the
project generated-code policy.
