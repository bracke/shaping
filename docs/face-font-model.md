# Face And Font Model

Stage 5 establishes the public immutable font foundation above validated face
data.  A `Shaping.Faces.Face` owns or retains validated font bytes and exposes
bounded table metadata and table views.  A `Shaping.Fonts.Font` is an immutable
value derived from one face.

## Face Boundary

Faces are constructed through `Shaping.Faces` and validated before public table
metadata is exposed.  Public callers cannot construct a validated table view
directly.  Table payload access returns bounded immutable views and all reads
return explicit `Shaping.Results.Status` values.  For WOFF, table views are
available only for records whose stored and original lengths match; compressed
records fail with `Unsupported_Format` on the direct table-view path and are
reconstructed explicitly through `Shaping.Faces.Reconstruct_Table_Data` or
`Shaping.Containers.WOFF.Reconstruction`.
WOFF2 table views and explicit reconstruction are available for untransformed
records and fail with `Unsupported_Format` for transformed records until the
transformed stream reconstruction path publishes validated table bytes.
Generic face table metadata exposes stored length, original length, transformed
length, transform version, and predicates for compressed and transformed
records.  Faces also expose canonical locale-neutral container images for
diagnostics and deterministic reports.
`Reconstruct_Table_Data` copies direct SFNT/TTC/OTC tables, delegates WOFF
compressed-table reconstruction through the WOFF container package, delegates
untransformed WOFF2 tables through the WOFF2 container package, and rejects
stale table metadata before writing caller-owned output.

Owned faces retain their bytes independently of the caller input buffer.  The
borrowed path is treated as an advanced API with explicit lifetime obligations.

## Font Values

`Shaping.Fonts.Create` derives an immutable font from face 0 of a validated
container.  `Create (Source, Index)` selects another zero-based face in a
validated collection, and `Face_Number` reports the selected index.  The font
stores:

* the source face;
* the selected source face index;
* glyph count from `maxp` when requested;
* horizontal and vertical design-unit scales;
* a bounded variation coordinate set;
* an optional caller-owned Ada font service.

Update operations are functional.  `With_Scale`, `With_Variations`,
`With_Named_Instance`, and `With_Service` return a new font value, preserve the
selected source face index, and leave the input font unchanged.

## Variation Coordinates

Variation coordinates are stored in a bounded `Variation_Set`.  Entries are
keyed by an axis tag and use deterministic fixed-point integer coordinates.
Including an existing axis replaces that coordinate.  Capacity exhaustion is
reported through a structured status without mutating the input set.

## Metrics

`Units_Per_Em` reconstructs the original validated `head` table bytes and reads
them through the generated OpenType 1.9.1 head codec.  The public font package
does not inspect compressed font bytes directly and does not overlay Ada
records on untrusted data.

`Glyph_Count` reconstructs `maxp` source bytes, reads `maxp.numGlyphs` for
version 0.5 and 1.0 tables, and rejects unsupported versions or short data as
malformed font input.
When `maxp` is present, glyph-specific metric queries validate the requested
glyph against `numGlyphs` before reading metric, outline, origin, or name data.

`Shaping.OpenType.Names` classifies OpenType name IDs as predefined, reserved,
or font-specific and exposes canonical locale-neutral name-class images.

`Shaping.OpenType.Metrics` provides a renderer-neutral typed metric record,
classifies advance, vertical, and glyph-extents requests, and exposes canonical
locale-neutral metric-kind images.  Later generated table accessors and custom
font services can use that shared public vocabulary without exposing raw font
offsets.

`Horizontal_Advance` reconstructs validated `hhea` and `hmtx` table bytes.  It
uses `hhea.numberOfHMetrics` to select the long horizontal metric for a glyph,
uses the final long metric for glyphs covered by trailing left-side bearings,
and fails with a structured malformed-font status when `hmtx` does not bound
the requested glyph.

`Vertical_Advance` applies the same reconstructed-byte bounded model to `vhea`
and `vmtx`, using `vhea.numberOfLongVerMetrics` and the final long vertical
metric for glyphs covered by trailing top-side bearings.

`Horizontal_Origin` returns the horizontal baseline origin for a bounded glyph.
It is zero in design units and still observes `maxp` glyph bounds when present.

`Vertical_Origin` reconstructs validated `VORG` table bytes, returns
glyph-specific origins when present, and falls back to the table default origin
for other glyphs.  The reader rejects unsupported versions and unbounded origin
records.

`Glyph_Extents` reconstructs validated `head`, `loca`, and `glyf` table bytes.
It supports short and long `loca` formats, treats empty glyph ranges as
successful zero extents, rejects unbounded or non-monotonic glyph offsets, and
reports malformed glyph records instead of exposing partial metrics.

`Glyph_Metrics` returns one `Shaping.OpenType.Metrics.Metric_Record` populated
from the metric tables available in the face.  Absent optional tables leave
their fields at zero, while malformed present tables fail the whole query.

`Glyph_Name` reconstructs bounded `post` glyph-name data into caller-owned
string storage.  It supports format 1.0 standard Macintosh names, format 2.0
standard-name indices 0 through 257, format 2.0 custom Pascal-string names,
and format 2.5 signed-byte remapping to the standard Macintosh set.  Custom
names are limited to 63 ASCII bytes from the PostScript glyph name character
set.  The API reports capacity separately and rejects malformed name storage
without publishing partial output.

`Shaping.OpenType.Names` defines OpenType predefined name identifiers and
classifies font-specific IDs without rejecting unknown future identifiers.

## Font Services

The built-in mapping service reconstructs validated `cmap` table data from the
selected source face before parsing, so compressed WOFF cmap records follow the
same bounded parser path as direct SFNT tables.  It supports bounded OpenType
format 0, format 2, format 4, format 6, format 8, format 10, format 12, and
format 13 nominal glyph mapping.  It also exposes `Map_Variation_Glyph` for
bounded cmap format 14 non-default variation-selector mappings and default-UVS
fallback to nominal glyph mapping.  Unsupported cmap formats continue to report
`Unsupported_Mapping` until their generated codecs are added.  Nominal glyph
mapping returns a `Mapping_Status` rather than using glyph zero as the sole
missing-glyph signal.  `Shaping.Fonts.Image` provides canonical
locale-neutral names for mapping statuses.
When multiple supported `cmap` subtables are present, a mapped glyph is
returned immediately; a missing result from one supported subtable does not
prevent a later supported subtable from mapping the scalar.

A caller may attach a custom Ada `Font_Service` that must outlive the returned
font.  Service dispatch returns structured mapping statuses and clears the
output glyph on default failure paths.

## Current Scope

This foundation intentionally stops before variation-store resolution, metrics
interpolation, and shaping-plan construction.  Those systems build on the
immutable face and font contracts established here.
