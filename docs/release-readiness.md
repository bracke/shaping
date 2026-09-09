# Release Readiness

The release-readiness foundation is enforced by `tools/bin/shaping_tool
release-check`.

The Ada release-check path validates:

* the MIT license text;
* dependency policy metadata;
* prohibited dependency declarations;
* subordinate crate and prohibited runtime dependency declarations;
* prohibited implementation shortcut policy metadata;
* source and generated-output provenance metadata;
* cryptolib-backed file digest checks for tracked provenance entries;
* complete generated Ada source digest coverage in provenance metadata;
* generated OpenType schema family version pinning;
* release-gate and V1 qualification metadata;
* AI API manifest, package map, and public contract metadata;
* AI standards baseline, DSL schema summary, and platform target metadata;
* AI file-role map, invariant registry, and proof manifest metadata;
* subordinate examples crate manifests, entry points, and public-API-only usage;
* subordinate benchmark and conformance crate entry points;
* expected-difference registry policy.

The current validator is intentionally structural.  It establishes an Ada-only
release metadata boundary and requires the capability matrix and qualification
report to agree on the foundation-qualified state.  Later archive and full
conformance checks can extend it without changing the public runtime API.
