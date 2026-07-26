# Color Fonts

Stage 10 establishes the first color-font inspection foundation.  Shaping still
returns ordinary glyph IDs and positioning.  Color data is exposed separately
through validated semantic table models.

## CPAL

`Shaping.Generated.OpenType_CPAL` reads OpenType 1.9.1 CPAL version 0 palette
data through checked byte views.  It validates:

* table version;
* palette count;
* entries per palette;
* color-record count;
* palette-to-color-record bounds.

CPAL color records are exposed as renderer-neutral RGBA values even though the
font table stores bytes in BGRA order.

## COLR Version 0

`Shaping.Generated.OpenType_COLR` reads OpenType COLR version 0 base glyph and
layer records.  It validates:

* version;
* base glyph count;
* layer count;
* base and layer array bounds;
* each base glyph's layer range.

Layer records expose glyph IDs and palette indices.  Palette index `16#FFFF#`
is converted to the public foreground-color sentinel.

## Public Color Values

`Shaping.OpenType.Color` defines renderer-neutral color records and COLR v0
layer records.  It does not expose raw table offsets.

## Current Scope

This stage does not yet implement COLR version 1 paint graphs, CPAL metadata,
bitmap color tables, SVG document ranges, color variation data, or color
subsetting.  Those build on this validated color table boundary.
