# Architecture

`shaping` uses a layered architecture:

1. authoritative upstream data;
2. project-owned Shaping-DSL definitions;
3. parsed syntax model;
4. validated semantic model;
5. optimized generation model;
6. checked-in generated Ada runtime representations;
7. handwritten bounded runtime kernel;
8. public Ada API.

Generators must not emit Ada directly from partially parsed text. The canonical
meaning is represented as typed Ada semantic data before generation.

## Stage 1 Foundation

The handwritten byte foundation starts with immutable borrowed byte views,
checked big-endian readers, OpenType table checksum calculation, and SFNT/TTC
directory validation. The validator rejects unsupported signatures, empty table
directories, truncated directories, duplicate table tags, out-of-bounds table
payloads, partial table overlap, duplicate collection face offsets, and
non-`head` table checksum mismatches.

The borrowed view and writer objects keep compatibility with caller-owned
storage. Their SPARK-compatible checked kernels operate directly on bounded
byte arrays, proving range checks, big-endian reads, big-endian writes,
absolute patch writes, bulk copies, and alignment padding without depending on
access-valued wrapper state.

The same foundation includes bounded byte writers for deterministic
serialization. `Shaping.Internal.SFNT_Serialization` emits single-face SFNT
containers in sorted tag order, reports bounded capacity failures, and patches
`head.checkSumAdjustment` when the table payload exposes that field. Internal
synthetic SFNT and TTC fixtures, including multi-table and malformed directory
cases, are built through those writers and then reopened through the public face
validation path; tests do not need hand-counted font byte aggregates.

Validated faces expose immutable table-directory metadata by face index, table
index, and table tag. Public callers receive typed offsets, lengths, tags, and
stored checksums; raw table directory parsing remains internal.

The public `Shaping.Containers` package classifies raw SFNT, collection, and
web-font container formats without requiring callers to inspect signatures or
internal directory state.  Its format images are canonical and locale-neutral
for diagnostics, reports, and deterministic serialized artifacts.

The root `Shaping` package exposes canonical locale-neutral images for run
directions and compatibility profiles.  Presentation layers and canonical
serialized artifacts use these images instead of compiler-dependent enumeration
formatting.

`Shaping.Errors` exposes canonical locale-neutral images for error codes and
diagnostic severities.  User-facing wording is still localized by tools through
`i18n`; these images are stable machine values for diagnostics and reports.

Validated table payload views provide relative byte and big-endian integer
reads. A view is created only after the referenced table range is checked
against the validated face source, and every relative read is bounded by the
table length. Table views retain a controlled copy of the source face, so views
created from owned faces remain valid independently of the original face object
and caller input buffer.

Face table iteration is cursor-based and deterministic. It visits validated
directory entries in directory order and exposes table metadata through the
same private `Table_Info` type used by direct lookup.

Face source fingerprints live in `Shaping.Faces.Fingerprints`, a non-pure child
package that uses `cryptolib` for SHA-256. The core `Shaping.Faces` package
keeps cryptographic hashing out of the ownership and table-access path.

`Shaping.Faces.From_Owned_Bytes` copies caller bytes into controlled owned
storage, so a validated face remains independent of the input buffer.
`From_Borrowed_Bytes` is explicit and advanced: the caller must keep the source
bytes alive for the lifetime of the face. Unchecked owned-byte deallocation is
isolated in the private `Shaping.Faces.Storage` child package.

Checksum calculation is available as a primitive. Raw directory validation still
defers strict semantic `head` table enforcement to the generated table layer,
but deterministic serialization already writes the canonical whole-font
checksum adjustment for suitable `head` payloads.

## Subordinate Tools

The main library project exposes only public packages through its library
interface. Subordinate repository tools are allowed to compile against
repository source directories directly so Ada release tooling can validate
private DSL and generation packages without making those packages public API.
