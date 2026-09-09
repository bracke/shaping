# OpenType Schema Compiler

The OpenType schema compiler phase is pinned to OpenType 1.9.1. The checked
source manifest is `sources/upstream/opentype-1.9.1.manifest`; normal builds do
not download source data or run generators.

The current foundation introduces a bounded compiled schema model in
`Shaping.Internal.OpenType_Schemas`. Generated schema fields carry stable IDs,
typed field kinds, byte offsets, sizes, required flags, offset ownership, cycle
behavior, and traversal bounds. Validation rejects empty schemas, zero stable
IDs, zero sizes, overlapping fields, and invalid offset traversal policy.

The first generated table codec is `Shaping.Generated.OpenType_Head`. It reads
the OpenType `head` table through `Shaping.Internal.Byte_Views`, validates table
length, version, magic number, `unitsPerEm`, and `indexToLocFormat`, and exposes
a semantic table object instead of raw offsets.

The public `Shaping.OpenType.Layout` package defines the V1 semantic GSUB and
GPOS lookup taxonomy, including extension lookup kinds.  Helper predicates
classify substitution, positioning, contextual, and extension lookup kinds
without exposing generated table internals.  Lookup-kind images are canonical
and locale-neutral for diagnostics, traces, and deterministic reports.

The parent `Shaping.OpenType` package defines table-status predicates and
canonical locale-neutral status images so callers can distinguish absent data,
present raw bytes, validated semantic data, and preserved tables without
inspecting private face caches.

This foundation establishes the generated-code boundary for later table schemas:
OpenType table readers and validators are generated from checked schemas and
operate on bounded byte views, never by overlaying Ada records onto font bytes.
