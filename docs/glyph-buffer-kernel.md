# Glyph Buffer Kernel

Stage 6 establishes the bounded runtime kernel that later generated script
pipelines and OpenType lookup models will use.  Generated code must call these
central primitives instead of manipulating glyph storage directly.

## Text Decoding

`Shaping.Text.Decode_UTF_8` decodes one immutable UTF-8 text view into
caller-owned scalar storage.  It rejects malformed and overlong byte sequences,
rejects surrogate encodings, reports capacity exhaustion explicitly, and clears
the decoded count on failure.

`Shaping.Text.Decode_UTF_16` decodes one immutable UTF-16 text view into
caller-owned scalar storage.  It validates surrogate pairs before publishing
output, rejects unpaired surrogates, reports capacity exhaustion explicitly, and
clears the decoded count on failure.

`Shaping.Text.Decode_UTF_32` decodes one immutable UTF-32 text view into
caller-owned scalar storage.  It rejects out-of-range values and surrogate code
points before publishing output, reports capacity exhaustion explicitly, and
clears the decoded count on failure.

`Shaping.Text.From_Code_Points` accepts caller-supplied Unicode scalar values
with caller-supplied cluster IDs.  The shared `Shaping.Text.Decode` entry point
returns decoded scalars and cluster IDs so bounded shaping can preserve opaque
caller clusters instead of assuming byte or scalar indexes.

Text views can also carry explicit one-based decoded item and surrounding
context ranges.  The shared decode path applies the item range after
deterministic decoding and before shaping, while preserving the selected source
clusters.  Context ranges must contain the item range and are retained for later
context-sensitive lookup and normalization behavior.

The decoders are deterministic and do not use platform text APIs.

## Workspace Accounting

`Shaping.Buffers.Shape_Workspace` records successful mutation counts and can be
reset for reuse.  This is a foundation for later workspace-owned scratch
storage, diagnostic storage, and allocation-free bounded shaping.

## Internal Glyph Buffer

`Shaping.Internal.Glyph_Buffers` owns the bounded mutation surface:

* append glyphs with source provenance;
* replace one glyph;
* replace one glyph with many;
* delete a range;
* insert synthetic glyphs;
* move a stable range;
* merge clusters and source provenance;
* assign feature masks;
* adjust advances and offsets;
* set glyph safety flags;
* establish attachment parents.

Range-changing operations preflight their bounds and capacity.  Operations that
need several writes build a local mutation plan and publish it only after
validation succeeds.

## Lookup Kernel

`Shaping.Internal.Lookup_Kernel` centralizes the first lookup executor
primitives:

* single GSUB replacement;
* single GPOS adjustment;
* operation-budget consumption before mutation.

These primitives are intentionally small.  Later OpenType semantic lookups and
generated script pipelines build on this executor rather than duplicating
storage mutation behavior.

## Plan Identity

`Shaping.Plans` stores immutable plan identity fields for explicit direction,
primary script, and language context.  Later plan construction will include
normalized feature sets, variation-dependent state, compatibility rules, and
semantic lookup schedules.

## Tracing

`Shaping.Tracing.Trace_Buffer` records bounded locale-neutral trace event
families.  It has no timestamps, uses caller-owned storage, reports capacity
failure explicitly, and is resettable for repeated shaping operations.

## Attachments

`Shaping.Internal.Attachments` establishes child-to-parent relationships and
validates attachment chains for cycles and maximum depth.  Final coordinate
attachment resolution is deliberately deferred until complete GPOS mark and
cursive semantics are present, but the failure model and cycle checks are in
place.

## Current Scope

This stage is a foundation kernel, not a complete shaping engine.  Full GSUB,
full GPOS, complete shaping-plan scheduling, script-generated feature
schedules, and public shape results are implemented in later stages on top of
these primitives.
