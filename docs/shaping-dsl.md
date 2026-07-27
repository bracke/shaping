# Shaping-DSL

Shaping Definition Language files use the `.shaping` extension. The language is
Ada-like, deterministic, statically typed, and non-Turing-complete.

Stage 0 reserves the definition area and schema metadata. The lexer, parser,
semantic model, formatter, migration tooling, and generator are introduced in
Stage 2.

`Shaping.Internal.Definition_Schemas` owns the canonical Shaping-DSL schema
version constants used by migration, generated Ada emission, and generated Ada
verification.

## Lexer Foundation

The Stage 2 lexer is implemented in Ada as
`Shaping.Internal.Definition_Lexer`. It scans caller-owned source text without
building an AST or allocating semantic structures. Each token carries a
one-based inclusive source span so parser diagnostics can point back to the
original `.shaping` file.

Implemented token categories include identifiers, Ada reserved words, numeric
literals, `--` comments, semicolons, commas, colons, dots, `..`, `=>`, and
parentheses. Whitespace is skipped. Reserved words are recognized
case-insensitively and are not returned as identifiers; this lets the parser
accept Shaping-DSL keywords such as `with` in grammar positions while still
rejecting reserved words where declarations require user identifiers.

The current lexer intentionally does not validate full Ada numeric-literal
semantics. It preserves based literals such as `16#0627#` as single token
spans; numeric validation belongs to the typed semantic model.

## Numeric Literal Foundation

`Shaping.Internal.Definition_Numbers` parses nonnegative decimal and based
integer literals into checked unsigned 32-bit values. It supports underscores
between digits and bases from 2 through 16, for example `1_234`, `16#0627#`,
and `2#1010_1010#`.

Malformed underscores, invalid digits, missing hash delimiters, trailing text,
and values above `Interfaces.Unsigned_32'Last` return structured failures and
clear the output value.

## Parsed Model Foundation

The parsed model is implemented in `Shaping.Internal.Definition_Parser`. It
consumes lexer tokens and stores only bounded, span-preserving parsed data. The
model recognizes explicit `with` dependencies, stable-ID declarations, typed
numeric range declarations, and bounded OpenType table-schema declarations using
this syntax:

```ada
with Unicode.Arabic;
id Joining => unicode.arabic.joining;
category Joining_Letters => 16#0627# .. 16#064A#;
range Arabic_Letters => 16#0627# .. 16#064A#;
table Head tag 16#6865_6164# is
   field Major : uint16 at 0 id opentype.head.major;
   field Revision : uint32 at 4 id opentype.head.revision;
end table;
```

Qualified names are parsed as identifier segments separated by dots. Ada
reserved words are rejected where a dependency or stable-ID name requires an
identifier. Category and range declarations preserve the target identifier and
both numeric literal spans without interpreting their values in the parser.
Comments are preserved as source spans for documentation and migration tooling.
Table schemas preserve table names, numeric table tags, field names, field kind
spans, numeric field offsets, and field stable-ID spans. Syntax errors return a
structured failure and clear the parsed model so callers cannot observe
partially accepted declarations.

## Semantic Model Foundation

`Shaping.Internal.Definition_Semantics` validates parsed units into bounded
semantic units. The current semantic pass rejects duplicate dependency text,
duplicate stable-ID target names, duplicate stable-ID values, duplicate range
target names, invalid zero spans, malformed or overflowing range bounds,
reversed range bounds, unknown dependencies, duplicate unit names, duplicate
table names or tags, unknown table-field kinds, duplicate table-field names or
stable IDs, overlapping fixed fields, and dependency cycles. Caller-supplied
unit-name spans and parsed declaration spans must be inside the source text that
backs the semantic unit.

The semantic graph validator works from explicit semantic-unit inputs and never
infers dependencies from the filesystem. This keeps the eventual definition
loader responsible for choosing source units and keeps the semantic layer
focused on deterministic validation.

## Diagnostic Foundation

`Shaping.Internal.Definition_Diagnostics` defines the first stable diagnostic
IDs for Shaping-DSL tooling. It maps result statuses into locale-neutral
`Shaping.Diagnostics.Diagnostic` records in the `Definitions` subsystem. Message
wording remains outside the core and will be localized by presentation tools.

## Generation Model Foundation

`Shaping.Internal.Definition_Generation` lowers validated semantic units into a
bounded generation model. The current model stores deterministic unit plans:
unit name spans plus stable-ID, category, range, and table-schema counts in
dependency-before-dependent order. Stable-ID declarations are carried as target
and value spans. Category and range declarations are carried as target spans
plus checked unsigned bounds. Table schemas are carried as validated numeric tags,
minimum table lengths, and checked field counts so generated codecs and
documentation can be emitted from typed generation data rather than reparsing
source text.

Lowering revalidates the semantic dependency graph before emitting any plan
entries. If validation fails, the generation model is cleared. Units with no
dependency relationship are ordered by case-insensitive source text so output
does not depend on caller array order or hash-table iteration.

## Table Schema Compiler

`Shaping.Internal.Definition_Table_Schemas` compiles validated table-schema
declarations into `Shaping.Internal.OpenType_Schemas.Compiled_Table_Schema`
values. The compiler consumes only semantic units, not parsed text. It maps
validated field kinds and offsets to fixed OpenType field definitions, rejects
invalid table indexes, and delegates final overlap and bounds checks to the
shared OpenType schema model.

## Definition Set Foundation

`Shaping.Internal.Definition_Sets` builds a bounded definition set from
separate source units. It parses and validates each unit, retains the source
reference needed for stable spans, and rejects duplicate unit names, unknown
dependencies, dependency cycles, and duplicate stable-ID targets or values before
generation-model lowering. It also rejects duplicate category and range targets
across separate source units.

## Formatter Foundation

`Shaping.Internal.Definition_Formatter` provides the first bounded canonical
formatter. It formats explicit dependencies, stable-ID declarations, numeric
range declarations, and table-schema declarations recognized by the parsed model.
Keywords are emitted in canonical lowercase, identifier casing is preserved from
the source spans, associations are written as ` => `, ranges use ` .. `, table
fields are indented by three spaces, and each declaration is terminated with `;`
plus LF. Preserved comments are emitted in their original source spelling after
canonical declarations.

The formatter parses before writing and preflights the required output length.
When capacity is insufficient, it returns a structured capacity failure, reports
zero characters written, and leaves the caller's output buffer unchanged.

## Migration Foundation

`Shaping.Internal.Definition_Migration` provides explicit schema migration
entry points. Schema 1 migration is a deterministic no-op schema migration that
parses and emits canonical text through the formatter, returns a structured
report, and rejects unsupported source schema versions instead of silently
reinterpreting input.

## Definition Fixtures

`definitions/schema1_foundation.shaping` is the first checked-in project-owned
definition fixture. It exercises explicit dependencies, stable IDs, categories,
ranges, table schemas, and preserved comments under schema 1, and the AUnit
suite parses and semantically validates it directly from disk.

## Ada Generator Foundation

`Shaping.Internal.Definition_Ada_Generator` emits the first deterministic Ada
source text from the generation model. The current emitter writes a generated
package specification skeleton under `Shaping.Generated`, including generator
and schema headers plus stable-ID, category, range, and table count constants.
It also emits stable-ID, category, and range target text pools with typed text
spans, plus typed `Interfaces.Unsigned_32` bound arrays for category and range
declarations, including deterministic null arrays when a unit has no entries.

This package is intentionally still a foundation: it does not yet emit runtime
tables. It establishes the bounded output contract and the rule that Ada source
is emitted only from the generation model, not directly from parsed text.

## Generated Verification Foundation

`Shaping.Internal.Definition_Generated_Verifier` validates the current generated
Ada skeleton contract. It checks the generated-file header, Shaping-DSL schema
header, package declaration, stable-ID, category, range, and table count lines,
matching manifest aggregate entry counts, and matching `end` name.

This verifier is intentionally narrow. It is not a general Ada parser; it is a
release-tooling foundation for checking that generated files conform to the
exact deterministic shape emitted by the current generator.
