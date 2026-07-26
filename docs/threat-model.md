# Threat Model

`shaping` treats fonts, text input, source data, fixtures, and generated
artifacts as untrusted unless they have been explicitly validated.

## Current Protected Areas

* Byte views validate ranges before indexing.
* SFNT and collection parsing validates headers, table directories, duplicate
  tags, overlaps, bounds, and checksums.
* Owned face bytes are controlled and finalized through an isolated private
  storage package.
* Shaping-DSL parsing, semantic validation, definition-set validation, and
  generation use bounded caller-provided storage.
* Ordinary malformed input returns structured failures rather than relying on
  exceptions for normal control flow.

## Initial Threats

* Malformed font offsets and lengths.
* Duplicate or overlapping SFNT tables.
* Invalid collection face offsets.
* Generated-source drift.
* Definition dependency cycles and duplicate stable declarations.
* Capacity exhaustion in bounded parser and generator paths.

## Out Of Scope

Rendering, glyph rasterization, platform font discovery, bidi analysis,
fallback, layout, C interoperability, and foreign-language bindings are outside
the V1 library threat surface.
