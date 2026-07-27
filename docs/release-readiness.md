# Release Readiness

The release-readiness foundation is enforced by `tools/bin/shaping_tool
release-check`.

The Ada release-check path validates:

* the MIT license text;
* dependency policy metadata;
* prohibited dependency declarations;
* source and generated-output provenance metadata;
* release-gate and qualification metadata;
* expected-difference registry policy.

The current validator is intentionally structural.  It establishes an Ada-only
release metadata boundary that later digest, archive, and conformance checks can
extend without changing the public runtime API.
