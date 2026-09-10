# Variable Fonts

Stage 9 establishes the first variable-font foundation.  It provides
deterministic axis math, generated-style `fvar`, `avar`, `MVAR`, `HVAR`,
`VVAR`, and `gvar` readers, and public inspection of immutable font variation
coordinates.

## Axis Coordinates

`Shaping.OpenType.Variations` defines:

* design-space coordinates;
* normalized OpenType 2.14 coordinates;
* axis records with minimum, default, and maximum values;
* deterministic clamping and normalization.
* bounded one-axis variation regions and stores;
* deterministic fixed-point variation adjustment evaluation.
* bounded `avar`-style segment maps over normalized coordinates.
* bounded delta-set index maps for HVAR/VVAR-style metric variation references.
* bounded feature variation condition sets over normalized axis coordinates.

Normalization uses integer arithmetic only.  Host floating-point behavior does
not affect results.

## fvar Foundation

`Shaping.Generated.OpenType_Fvar` reads the OpenType 1.9.1 `fvar` table header
and axis records through checked byte views.  It validates:

* table version;
* axis count;
* axis record size;
* table bounds;
* axis minimum, default, and maximum ordering.

The reader publishes parsed output only after full validation succeeds.
Stable face-level APIs expose the validated axis count and axis records without
requiring public callers to depend on generated packages or raw table offsets.
Face-level `fvar` inspection reconstructs original table bytes first, so
compressed WOFF records use the same generated validator as SFNT records.

## avar Foundation

`Shaping.Generated.OpenType_Avar` reads bounded OpenType 1.9.1 `avar` segment
maps through checked byte views.  It validates:

* table version;
* axis count;
* segment-map point count;
* table bounds;
* normalized S2.14 coordinate range;
* monotone segment-map ordering.

Parsed axis maps are published only after every segment map validates.
Stable face-level APIs expose the validated axis-map count and immutable axis
maps, so callers can use the public normalization-map evaluator without
depending on generated table packages.  The face boundary reconstructs original
`avar` bytes before generated validation.

## MVAR Foundation

`Shaping.Generated.OpenType_Mvar` reads OpenType 1.9.1 `MVAR` value records and
their item-variation-store offset through checked byte views.  It validates:

* table version;
* value-record size;
* bounded value-record count;
* table bounds;
* item variation store offset bounds.

The generated reader exposes strongly typed variation value tags and publishes
no value records until full validation succeeds.
Stable face-level APIs expose the value-record count, item variation store
offset, and validated value records through public variation value types.
Face-level `MVAR` inspection reconstructs original table bytes before generated
validation.

## HVAR and VVAR Foundation

`Shaping.Generated.OpenType_Hvar` and `Shaping.Generated.OpenType_Vvar` read the
OpenType 1.9.1 variable-metric table directories through checked byte views.
They validate:

* table version;
* required table length;
* item variation store offset bounds;
* optional delta-set index map offset bounds.

Each reader publishes no offsets until every declared Offset32 field validates.
Stable face-level APIs expose validated HVAR and VVAR directory records through
public variation types without exposing generated table packages.  The face
boundary reconstructs original `HVAR` and `VVAR` bytes before generated
validation.

## gvar Foundation

`Shaping.Generated.OpenType_Gvar` reads the OpenType 1.9.1 `gvar` table header
through checked byte views.  It validates:

* table version;
* bounded axis count;
* shared tuple offset bounds;
* glyph variation data offset bounds;
* required shared tuple offset presence when shared tuples are declared.

The reader publishes no tuple or glyph variation metadata until full validation
succeeds.
Stable face-level APIs expose the validated `gvar` directory as a public
immutable record containing counts, offsets, and flags.  Face-level inspection
reconstructs original `gvar` bytes before generated validation.

## Font Integration

`Shaping.Fonts` stores immutable variation coordinate sets and named-instance
selectors, and exposes one-based coordinate lookup functions.  Functional font
updates preserve the existing face, scale, named instance, variation set, and
service values except for the field being replaced.

## Current Scope

This stage does not yet implement feature variation substitution records,
variable color paints, static instancing, or variable subsetting.  Those build
on the named-instance, axis, normalized-coordinate, axis-map, delta-set index
map, feature variation condition, variation-store, MVAR value-record,
HVAR/VVAR directory, and gvar header boundary established here.
