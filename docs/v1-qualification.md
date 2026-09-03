# V1 Qualification

Stage 14 adds the release-qualification boundary.

The authoritative release gate remains `tools/bin/shaping_tool release-check`.
It now validates:

* release-gate manifest structure;
* capability matrix closure metadata;
* expected-difference registry approval policy;
* qualification report structure;
* existing source, generated, documentation, and AI metadata checks.

The project is V1-qualified.  The capability matrix records every V1
capability with `"v1_complete": true`.

Individual capabilities may move to `"v1_complete": true` only with
`"v1_evidence"` entries for implementation, AUnit coverage, proof coverage,
conformance, documentation, and release-gate evidence.  A mixed matrix remains
foundation-qualified until every capability is complete; the current
V1-qualified state requires that no incomplete capability records remain.
