# Generic Shaping

Stage 7 introduces the first public shaping operation.  It is a generic
OpenType-independent foundation for non-complex script runs and for later
script-generated pipelines.

## Segment Contract

The caller supplies one resolved run with explicit segment properties:

* direction;
* primary script;
* language context;
* optional resolved bidi level.

The library does not perform bidi analysis, script itemization, fallback, line
breaking, layout, or rendering.

## Feature Sets

`Shaping.Features` stores bounded whole-run and cluster-ranged feature entries
and parses strict feature strings in these forms:

* `+tag`;
* `-tag`;
* `tag=n`, where `n` is a bounded signed decimal value.
* `+tag[first:last]`;
* `-tag[first:last]`;
* `tag[first:last]=n`, where bounds are decimal cluster IDs and `n` is signed.

Later entries replace earlier entries for the same feature tag and exact
cluster range.  `Shaping.Features.Normalize` lowers overlapping ranges into
deterministic non-overlapping intervals per feature tag while preserving
last-entry-wins semantics.  Owned shaping stores and fingerprints the normalized
feature set, so equivalent caller orderings share a stable plan identity.
Reversed or malformed ranges are rejected with structured invalid-argument
status.

Mandatory shaping features are protected by default.  The foundation currently
protects `rlig` as a required whole-run feature before owned result metadata and
plan fingerprints are computed.  `Shaping.Shaping.With_Mandatory_Feature_Policy`
can select the advanced unsafe override mode when a caller needs to retain an
explicit mandatory-feature override; results then record the relaxed feature
set.

`Shaping.Text.Image`, `Shaping.Buffers.Image`, and `Shaping.Shaping.Image`
provide canonical locale-neutral images for text encodings, cluster levels,
resource-limit profiles, and shaping policy enums.  Canonical reports and
localized tools use these values instead of Ada enumeration images.

## Shape Results

`Shaping.Shape_Results.Shape_Result` is immutable.  Failed results expose no
usable glyph sequence.  Successful results retain:

* glyph IDs and positioning values;
* source clusters;
* missing-glyph records for fallback coordination;
* operation count;
* bounded trace events when tracing is enabled;
* selected generated pipeline;
* selected script and language context;
* compatibility profile;
* font fingerprint;
* plan fingerprint;
* text fingerprint;
* structured resource usage;
* bounded structured diagnostics;
* effective segment properties;
* effective feature set.

Glyph arrays are emitted in visual traversal order for the supplied direction.
The generic foundation preserves logical source clusters while reversing output
for right-to-left and bottom-to-top runs.

## Generic Pipeline

`Shaping.Shaping.Shape_Bounded` decodes UTF-8, UTF-16, UTF-32, or caller-owned
scalar views, applies any explicit decoded item range, retains any validated
surrounding context range, consumes an operation budget per selected input
scalar, maps each scalar through the immutable font service, publishes horizontal
or vertical advances from bounded font metrics when available, and writes
caller-owned glyph output storage.  Missing mappings are nonfatal and emit glyph
ID zero with the source cluster preserved and the missing flag set.  Missing or
malformed metrics fall back to zero advances without changing the glyph mapping
result.

When a font has nonzero scale values, generic shaping converts design-unit
advances through the validated `head.unitsPerEm` value using deterministic
integer arithmetic before publishing positioned glyphs.  A zero scale preserves
raw design-unit advances.

`Shaping.Shaping.Shape` uses owned result storage and returns an immutable
result value.  Successful owned results record the generic pipeline operation
count and expose structured resource usage; failed results report zero usage.

## Resource Limits

`Shaping.Shaping.Shape_Options` exposes finite resource-limit profiles for
desktop, server, and bounded use.  The default uses the server profile.  Callers
may still set a specific operation limit and glyph-output limit, but the public
API does not provide an unrestricted production profile.  Glyph-output limit
failures occur before output publication and return `Resource_Limit_Exceeded`.

Shape options can also carry a caller-owned cancellation source.  The core
checks cancellation cooperatively before shaping and between scalar operations;
it does not create Ada tasks and does not depend on wall-clock timeouts.

Invalid text is rejected by default.  `Shaping.Shaping.With_Invalid_Text_Policy`
can select deterministic malformed-text replacement, which decodes malformed
UTF-8, UTF-16, and UTF-32 source units as U+FFFD before mapping, fingerprinting,
and shaping.  Replacement does not imply font fallback; if the font service has
no glyph for U+FFFD the result remains successful and records missing glyphs.

Default-ignorable characters are preserved by default.  The generic pipeline can
select a drop policy that removes droppable default-ignorables before glyph
mapping while preserving variation selectors, ZWJ, and ZWNJ so shaping controls
are not discarded merely because they are default-ignorable.

When a scalar is followed by a Unicode variation selector, the generic pipeline
first asks the font for a cmap format 14 variation glyph.  A successful
variation mapping emits one glyph for the sequence, keeps the base cluster, and
consumes the selector as part of the same provenance span.  Missing variation
mappings fall back to the ordinary nominal mapping path.

Broken leading mark clusters are preserved by default.  A dotted-circle policy
can insert a synthetic dotted-circle glyph before an initial nonspacing mark.
The synthetic glyph carries the mark cluster, is flagged synthetic and unsafe to
break, and is capacity-checked before output is published.

Tracing is opt-in through the shaping options.  Owned shape results copy bounded
locale-neutral trace event families with stable event IDs and expose no trace
events when tracing is disabled or when shaping fails.  `Shaping.Tracing.Image`
provides canonical trace-level and event-family names for deterministic
reports.

Owned shape results also copy bounded locale-neutral diagnostics.  Missing
glyph mappings are nonfatal, but emit a warning diagnostic with stable ID 3001
in the `Shaping_Run` subsystem so callers can distinguish clean shaping from a
successful run that still needs fallback coordination.  Diagnostic records can
also carry an optional table tag and source range for malformed-font and
definition validation paths.  `Shaping.Diagnostics.Image` provides canonical
subsystem names for deterministic diagnostic reports.

## Serialization

`Shaping.Serialization.Serialize_Shape_Result` writes canonical JSON into
caller-owned storage.  Field order is fixed, numeric values are locale-neutral,
and resource usage plus diagnostic counts are always included.  In content mode,
diagnostics are emitted as structured objects containing IDs, severity,
subsystem, error code, canonical severity/subsystem/error names, optional
table-tag bytes, and optional source ranges.  Serialized results also include
effective segment properties, normalized feature entries, canonical selected
pipeline, compatibility profile, direction, and redaction-policy names.
Redaction policies can include full content, include font, plan, and text
fingerprints only, or redact both glyph content and fingerprints.  Capacity
failure clears the written count.

## Failure Model

Bounded shaping clears the output count on failure and does not publish partial
public output.  Capacity exhaustion, invalid text, invalid fonts, cancellation,
and operation budget exhaustion are all reported through
`Shaping.Results.Status`.

## Current Scope

This is not yet full GSUB/GPOS shaping.  It establishes the public shape call,
result semantics, feature parsing, Unicode text input integration, cluster
preservation, and bounded execution needed by later script and OpenType
execution stages.
