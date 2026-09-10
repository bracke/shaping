# Color Fonts

Stage 10 establishes the color-font inspection foundation.  Shaping still
returns ordinary glyph IDs and positioning.  Color data is exposed separately
through validated semantic table models and renderer-neutral value records.

## CPAL

`Shaping.Generated.OpenType_CPAL` reads OpenType 1.9.1 CPAL version 0 and 1
palette data through checked byte views.  It validates:

* table version;
* palette count;
* entries per palette;
* color-record count;
* palette-to-color-record bounds;
* CPAL v1 palette type array bounds;
* CPAL v1 palette label array bounds;
* CPAL v1 palette-entry label array bounds.

CPAL color records are exposed as renderer-neutral RGBA values even though the
font table stores bytes in BGRA order.
Stable face-level APIs expose the CPAL palette count, entry count, individual
colors, CPAL v1 palette type flags, palette label name IDs, and palette-entry
label name IDs without requiring public callers to depend on generated
packages.  Face-level inspection reconstructs original table bytes first, so
compressed WOFF CPAL records use the same generated validator as SFNT records.
`Shaping.OpenType.Color.Palette_Overrides` is an immutable bounded value for
renderer-supplied palette-entry overrides and application foreground color.
Override updates return explicit status values and reject the foreground
sentinel as a normal palette-entry key.

## COLR

`Shaping.Generated.OpenType_COLR` reads OpenType COLR version 0 base glyph and
layer records and a bounded COLR version 1 paint graph foundation.  It
validates:

* version;
* base glyph count;
* layer count;
* base and layer array bounds;
* each base glyph's layer range;
* COLR v1 base glyph lists;
* COLR v1 layer lists;
* COLR v1 clip lists and clip boxes;
* COLR v1 variation directory offsets;
* COLR v1 DeltaSetIndexMap format 0 and 1 entries;
* COLR v1 ItemVariationStore structure;
* COLR v1 paint node bounds;
* COLR v1 paint traversal depth.

Layer records expose glyph IDs and palette indices.  Palette index `16#FFFF#`
is converted to the public foreground-color sentinel.
Stable face-level APIs expose COLR v0 layer counts and layer records by base
glyph without requiring public callers to depend on generated packages or raw
base-record indexes.

COLR v1 paint nodes are exposed as immutable semantic values.  The current
generated reader supports solid paints, variable-alpha solid paints, layer
paints, linear, radial, and sweep gradient paints with bounded ColorLine and
VarColorLine stop records, affine transform paints, variable affine transform
paints, translate paints, variable translate paints, scale paints, uniform
scale paints, centered scale paints, variable scale paints, variable uniform
scale paints, variable centered scale paints, rotate paints, variable centered
rotate paints, skew paints, variable centered skew paints, glyph paints, nested
color glyph references, and composite paint nodes without exposing raw paint
offsets.
Stable face-level APIs expose paint node counts, base-glyph paint references,
layer-list paint references, color-stop records, clip boxes, variation
directory offsets, delta-set index map entries, immutable paint nodes, and a
renderer-neutral visitor that traverses validated paint nodes in deterministic
index order without exposing generated packages.
Face-level COLR inspection reconstructs original table bytes before generated
validation, including compressed WOFF COLR records.

## Variable Color Values

`Shaping.OpenType.Color` exposes variable-aware scalar values for COLR v1 paint
parameters.  A value carries a deterministic base coordinate and, when present,
a typed delta-set outer and inner index.  The value does not expose raw table
offsets and does not depend on host floating-point behavior.  PaintVarSolid
nodes publish the alpha value both as the raw F2DOT14 value and as a
variable-aware alpha scalar.  PaintVarLinearGradient nodes publish all three
gradient points as variable-aware scalars.  PaintVarRadialGradient nodes
publish two centers and two radii as variable-aware scalars.
PaintVarSweepGradient nodes publish the center and sweep angles as
variable-aware scalars.  VarColorLine stops publish variable-aware stop offsets
and alpha values.  PaintVarTransform nodes publish all six Fixed matrix
components as variable-aware scalars.
PaintVarTranslate nodes publish signed design-unit translations as
variable-aware X and Y scalars.  PaintVarScale nodes publish F2DOT14 scale
factors as variable-aware X and Y scalars.  PaintVarScaleUniform nodes publish
one variable-aware F2DOT14 scalar through both scale axes.  Centered scale
nodes additionally publish variable-aware center X and Y coordinates.
PaintVarRotateAroundCenter nodes publish variable-aware F2DOT14 angles plus
variable-aware center coordinates.  PaintVarSkewAroundCenter nodes publish
variable-aware X and Y skew angles plus center coordinates.
Variable paint records reject malformed variation-index bases that would wrap
while deriving per-parameter delta-set indexes.  Composite paint nodes publish
source and backdrop paint references plus a bounded composite-mode value.
The COLR v1 variation directory is exposed separately as validated table
offsets to the DeltaSetIndexMap and ItemVariationStore structures.  When a
DeltaSetIndexMap is present, formats 0 and 1 are decoded into typed outer and
inner delta-set indexes with bounded entry counts and reserved-bit validation.
COLR v1 ItemVariationStore validation covers the store format, region-list
offset, bounded axis, region, and ItemVariationData counts, F2DOT14 coordinate
bounds, subtable offsets, and computed delta-row sizes.

## SVG

`Shaping.Generated.OpenType_SVG` reads the OpenType SVG document index.  It
validates the table version, document record count, glyph ranges, and payload
byte ranges.  Stable face-level APIs expose document payloads as immutable
payload-only `Table_View` values when the container can safely borrow
validated original bytes.  SVG payload bytes remain opaque renderer-owned
data; the library does not parse XML, CSS, scripts, URLs, entities, or pixels.
Stable face-level APIs expose document counts and validated document ranges
without exposing generated packages or raw table internals.  SVG table
inspection uses reconstructed original table bytes at the face boundary;
direct payload views report unsupported format when they would otherwise
expose transient reconstructed storage.

## Bitmap Color

`Shaping.Generated.OpenType_CBLC` reads OpenType 1.9.1 CBLC bitmap strike
metadata through checked byte views.  It validates:

* table version;
* bounded strike count;
* bitmap size table bounds;
* index subtable array bounds;
* index table bounds;
* glyph range ordering.

`Shaping.Generated.OpenType_Sbix` reads OpenType 1.9.1 sbix strike metadata
through the same checked byte-view boundary.  It validates table version,
bounded strike count, strike offset array bounds, and every strike offset before
publishing ppem, ppi, and table flags.  With a validated `maxp` glyph count,
it also validates each glyph-data offset pair, signed glyph origins, graphic
type tags, and opaque image payload ranges.

`Shaping.Generated.OpenType_CBDT` validates the CBDT version and exposes the
post-header bitmap data as an immutable opaque payload range.  The public
face API can also expose directly stored CBDT payload bytes through an
immutable payload-only `Table_View` after the same generated validation.  It
does not decode PNG, JPEG, TIFF, or raw bitmap payload bytes.

`Shaping.OpenType.Color` defines renderer-neutral bitmap strike metadata for
CBDT/CBLC and sbix inspection APIs.  Bitmap payload decoding remains outside
the shaping core; generated table readers expose immutable payload metadata
through the same validated boundary.  Stable face-level APIs expose CBLC and
sbix strike counts and records, sbix glyph image records, plus CBDT opaque
payload ranges and direct payload byte views where the container can safely
borrow validated original bytes.  Face-level bitmap color inspection
reconstructs original table bytes before generated validation; compressed WOFF
payload byte views report an explicit unsupported-format status instead of
publishing transient reconstruction storage.

## Public Color Values

`Shaping.OpenType.Color` defines renderer-neutral palette colors, COLR v0
layer records, COLR v1 paint nodes, variable-aware scalar values, SVG document
ranges, bitmap strike metadata, and canonical locale-neutral color-format and
paint-kind images.  It does not expose raw table offsets.
