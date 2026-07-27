# WOFF and WOFF2

Stage 11 adds checked WOFF and WOFF2 container directory validation to the same
face path used by SFNT and TTC.

## WOFF

`Shaping.Internal.SFNT` recognizes WOFF signatures and validates:

* header length and declared length;
* OpenType flavor;
* table count;
* total reconstructed SFNT size;
* metadata and private block byte ranges;
* table directory bounds;
* duplicate table tags;
* compressed table byte ranges;
* compressed length not exceeding original length;
* partial table overlap.

Uncompressed WOFF table payloads are exposed through ordinary immutable
`Shaping.Faces.Table_View` values.  Compressed payload bytes remain table-owned
container bytes until reconstruction support is added behind the same validated
boundary.

`Shaping.Containers.WOFF` exposes the public WOFF signature and status
predicates for inspected, valid, and invalid structural states.

## WOFF2

`Shaping.Internal.SFNT` recognizes WOFF2 signatures and validates:

* header length and declared length;
* OpenType flavor;
* table count;
* total reconstructed SFNT size;
* total compressed stream bounds;
* metadata and private block byte ranges;
* Base128 directory integer encoding;
* known-tag and explicit-tag table records;
* duplicate table tags;
* nonzero original and transformed lengths.

The WOFF2 reader exposes deterministic table metadata and known-tag expansion.
Transformed-table reconstruction and Brotli decompression remain isolated
behind the container boundary so later decompression work cannot bypass
directory validation.

`Shaping.Containers.WOFF2` exposes the public WOFF2 signature and status
predicates for inspected, valid, and invalid structural states.
