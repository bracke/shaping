# Unicode Data

The Unicode phase is pinned to Unicode 17.0.0. The checked source manifest is
`sources/upstream/unicode-17.0.0.manifest`; normal builds do not download source
data or run importers.

Generated runtime property data is checked into `generated/` under the
`Shaping.Generated` private namespace. Public callers use `Shaping.Unicode` and
`Shaping.Scripts`; generated packages are not part of the stable public API.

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
* algorithmic Hangul decomposition and composition.

Release tooling validates that the source manifest and generated Unicode files
are present and pinned to Unicode 17.0.0. Full upstream digest verification is
reserved for the Ada release tooling path that uses `cryptolib`.
