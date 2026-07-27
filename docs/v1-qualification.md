# V1 Qualification

Stage 14 adds the release-qualification boundary.

The authoritative release gate remains `tools/bin/shaping_tool release-check`.
It now validates:

* release-gate manifest structure;
* capability matrix closure metadata;
* expected-difference registry approval policy;
* qualification report structure;
* existing source, generated, documentation, and AI metadata checks.

The project is foundation-qualified, not V1 complete.  The capability matrix
continues to record incomplete V1 capabilities explicitly with
`"v1_complete": false`.  A future V1 release may mark capabilities complete
only after implementation, AUnit coverage, proof coverage, conformance, docs,
and release-gate evidence are present.
