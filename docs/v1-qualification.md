# V1 Qualification

The current repository has a foundation release-qualification boundary.

The authoritative release gate remains `tools/bin/shaping_tool release-check`.
It now validates:

* release-gate manifest structure;
* capability matrix closure metadata;
* expected-difference registry approval policy;
* qualification report structure;
* existing source, generated, documentation, and AI metadata checks.

The project is foundation-qualified, not V1-qualified.  The current release
gate verifies metadata discipline, generated-source provenance, structural
tooling checks, proof manifests, and subordinate crate entry points.  Full V1
qualification still requires the unfinished shaping, OpenType layout, complex
script, color, variable-font, WOFF2, and subsetting work to be implemented and
validated.

Individual capabilities may move to `"v1_complete": true` only with
`"v1_evidence"` entries for implementation, AUnit coverage, proof coverage,
conformance, documentation, and release-gate evidence.  Foundation status must
not be used as a synonym for V1 acceptance.
