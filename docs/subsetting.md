# Subsetting

Stage 12 adds the first bounded public subsetting API.

`Shaping.Subsetting` exposes:

* immutable subset requests;
* explicit glyph-ID policy;
* explicit table-retention policy;
* requested Unicode scalar and range retention;
* requested glyph retention;
* requested glyph-range retention;
* requested table retention;
* requested variation-axis retention;
* requested named-instance retention;
* requested axis pinning;
* requested color-palette retention;
* requested color-glyph retention;
* requested feature retention, including cluster ranges;
* requested script retention;
* requested language-system retention;
* requested OpenType name retention;
* requested explicit dependency roots;
* requested output container format;
* requested unknown-table retention policy;
* requested maximum output length;
* requested source face index;
* canonical locale-neutral images for subset policies, retention reasons, and
  dependency kinds;
* typed internal subset dependency graphs;
* reusable subset workspace accounting;
* deterministic request-format output length estimation;
* deterministic SFNT and WOFF output length estimation;
* deterministic untransformed WOFF2 output length estimation;
* caller-owned request-format output storage;
* caller-owned SFNT output storage;
* caller-owned uncompressed WOFF output storage;
* caller-owned untransformed WOFF2 output storage;
* caller-owned output sinks for successful subset bytes;
* explicit temporary-file publication for successful subset bytes;
* immutable subset results;
* canonical subset-result JSON reports;
* output container format reporting;
* output glyph-ID policy reporting;
* output table-retention policy reporting;
* output unknown-table policy reporting;
* output length-limit reporting;
* output source-face reporting;
* cryptolib-backed output fingerprint reporting;
* cryptolib-backed source fingerprint reporting;
* structured subset diagnostics;
* closure graph node, edge, and round reporting;
* reopened output-face validation;
* retained table tags and retention reasons;
* retained table lengths and OpenType checksums;
* retained glyph queries;
* retained glyph and glyph-range reasons;
* compact glyph-map reporting;
* old-to-new and new-to-old glyph map queries.

The current implementation operates on already validated `Shaping.Faces.Face`
objects.  It retains all validated tables by default, or only explicitly
requested tables when `Retain_Requested_Tables` is selected.  Output is
serialized deterministically as SFNT, uncompressed WOFF, or untransformed
WOFF2, sorted by table tag, with table checksums handled by the same checked
byte primitives used elsewhere in the font container layer.  The writers use
validated face reconstruction, so compressed WOFF source tables are expanded
into original table bytes before checksum calculation, size estimation, and
payload serialization.  SFNT output writes `head.checkSumAdjustment`; WOFF
output records uncompressed table payloads; WOFF2 output records untransformed
table payloads with canonical Base128 lengths.  Web-font outputs validate by
reopening through the same face path.  In this foundation pass the WOFF and
WOFF2 output buffers are validated as whole borrowed containers, so callers
provide exact-size web-font storage for successful reopening.

Requests default to SFNT output.  `Set_Output_Format` accepts SFNT, WOFF, and
WOFF2 output targets and rejects collection formats with a structured
`Invalid_Argument` status.  `Estimate_Output_Length` and `Subset_To_Output`
dispatch through the request output format while preserving the same bounded
writer and reopening guarantees as the format-specific APIs.

Requests also carry an explicit unknown-table policy.  The default preserves
unknown tables only when glyph IDs remain stable.  Automatic retain-all
selection drops unknown tables when dense glyph renumbering is selected unless
the caller deliberately selects unconditional preservation.  Explicitly
requested table tags remain direct selections.

Requests carry a finite maximum output length.  Estimators return
`Resource_Limit_Exceeded` when the deterministic output size exceeds this
limit while leaving the computed required byte count available to the caller.
Writers enforce the same limit before touching output storage and record
diagnostic ID `12002` in the failed result.

Requests select one zero-based source face from the validated input container.
The default is face 0.  Collection inputs can be subset by choosing a different
source face; out-of-range source face indexes fail with `Invalid_Argument`
before table selection.

Unicode scalar selections are also resolved through the selected source face's
built-in `cmap` mapping service.  Successful mappings add glyph roots to the
retained glyph set with retention reason `Transitively_Required`; missing or
unsupported mappings leave the scalar request recorded without inventing a
glyph.

A successful subset result guarantees that the bytes written to caller storage
can be reopened by `shaping`.  Capacity or validation failures leave the result
unsuccessful and report zero output length.

`Write_Output` copies successful subset bytes from caller-owned output storage
into a caller-owned Ada sink interface.  The helper rejects unsuccessful
results and output buffers shorter than the successful result length, and it
propagates structured sink failures unchanged.

`Write_Output_File` publishes successful subset bytes from caller-owned output
storage to a final path by first writing a caller-specified temporary file and
then renaming it to a non-existing destination.  The helper rejects
unsuccessful results, empty paths, reused temporary paths, existing
destinations, and output buffers shorter than the successful result length.

`Shaping.Subsetting.Serialize_Result` writes a canonical JSON report with
schema version 1, success status, output length, output container format,
output length limit, source face index, glyph-ID policy,
table-retention policy, unknown-table policy, output fingerprint, closure
graph counters, retained table count, and retained selection counts.  The
report also includes the validated source fingerprint used to produce the
subset.  It also includes retained table tag bytes and typed retention reason codes, closure
graph nodes and edges, retained table lengths and OpenType checksums, explicit
glyph IDs, glyph ranges, compact glyph-map entries, glyph and glyph-range
reason arrays, and Unicode scalar ranges.  The same report includes retained
axes, named instances, axis pins, palettes, feature records, scripts,
language systems, names, color glyph roots, explicit dependency roots, and structured diagnostics.
The
serializer writes into caller-owned `String` storage and returns a structured
capacity failure with `Written = 0` when the buffer is too small.

Subset output capacity failures record diagnostic ID `12001` with subsystem
`Subsetting`, severity `Error`, and code `Capacity_Exceeded`.
Subset output resource-limit failures record diagnostic ID `12002` with
subsystem `Subsetting`, severity `Error`, and code `Resource_Limit_Exceeded`.

`Estimate_SFNT_Output_Length`, `Estimate_WOFF_Output_Length`, and
`Estimate_WOFF2_Output_Length` use the same table-retention policy and
table-dependency closure as the writers.  They return the exact byte count
required for deterministic output when the source face and request are valid.
Output writers preflight these sizes before writing; SFNT accepts storage at
least as large as the estimate, while current web-font reopening requires
storage exactly matching the estimate.

Successful results expose retained table tags and a typed retention reason.
Requested-table subsets currently mark selected tables as `Directly_Requested`;
retain-all subsets mark selected tables as `Policy_Retained`.  Requested-table
subsets also apply a bounded table-dependency closure for known structural
relationships and mark added companion tables as `Transitively_Required`.
Successful results also expose retained table payload lengths and OpenType
table checksums computed from reconstructed original source table bytes, with
`head.checkSumAdjustment` treated consistently with SFNT checksum calculation.
Current dependency rules cover common outline, metric, layout, color, bitmap,
and CFF relationships such as `cmap -> maxp`, `glyf -> loca`, `GSUB -> GDEF`,
`GPOS -> GDEF`, `COLR -> CPAL`, and `CBDT -> CBLC`.  Color glyph roots can be
added through `Include_Color_Glyph`, which records a typed color dependency
root for COLR, bitmap color, SVG, and later color-closure passes.  Later
closure passes can add compatibility-retained records without changing the
public result model.

Successful results also expose deterministic glyph ID maps for retained glyph
roots.  With `Dense_Renumbering`, individually requested glyphs are assigned
subset glyph IDs first in request order, followed by requested glyph ranges in
request order.  With `Retain_Original_Glyph_IDs`, retained glyphs map to
themselves.  Map queries outside the retained set return a structured
`Invalid_Argument` status and clear the output glyph.
Subset-result JSON reports publish the same mapping as compact
`glyph_map_entries` records containing an old glyph range and the first
corresponding output glyph ID.

`Shaping.Internal.Subset_Graphs` provides the bounded dependency graph kernel
used by later closure passes.  It stores typed retention nodes and directed
dependency edges, deduplicates roots and edges deterministically, and computes
reachability from direct roots with an explicit fixed-point closure pass.
`Subset_To_SFNT` and `Subset_To_WOFF` build this graph from retained direct
table roots, transitive table dependency edges, and explicit request roots
before publishing closure node, edge, and round counters in successful results.
The public Ada API exposes the same closure nodes and edges through bounded
one-based accessors with deterministic sentinel values for out-of-range
indexes.

Unicode scalar ranges, variation axis selections, named-instance selections,
glyph ranges, axis pins, color palette selections, color glyph selections,
feature selections, script selections, language-system selections, OpenType
name selections, and explicit dependency roots are stored in the request and
copied into successful results so later outline, layout, variable, color, and
metadata subsetting closure can retain, drop, pin, or restrict characters,
glyphs, axes, instances, palette data, color glyph data, feature records,
script systems, language systems, name records, and caller-declared dependency
roots without changing the public request/result ownership model.

This stage establishes the ownership, bounded output, deterministic
serialization, and result contracts.  Later passes will add full outline,
layout, color, variation, and WOFF/WOFF2 reconstruction closure on top of this
request/result boundary.
