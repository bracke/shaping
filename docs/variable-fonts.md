# Variable Fonts

Stage 9 establishes the first variable-font foundation.  It provides
deterministic axis math, a generated-style `fvar` reader, and public inspection
of immutable font variation coordinates.

## Axis Coordinates

`Shaping.OpenType.Variations` defines:

* design-space coordinates;
* normalized OpenType 2.14 coordinates;
* axis records with minimum, default, and maximum values;
* deterministic clamping and normalization.
* bounded one-axis variation regions and stores;
* deterministic fixed-point variation adjustment evaluation.
* bounded `avar`-style segment maps over normalized coordinates.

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

## Font Integration

`Shaping.Fonts` stores immutable variation coordinate sets and named-instance
selectors, and exposes one-based coordinate lookup functions.  Functional font
updates preserve the existing face, scale, named instance, variation set, and
service values except for the field being replaced.

## Current Scope

This stage does not yet implement generated `avar`, `gvar`, HVAR/VVAR/MVAR
table codecs, feature variations, variable color paints, static instancing, or
variable subsetting.  Those build on the named-instance, axis,
normalized-coordinate, axis-map, and variation-store boundary established here.
