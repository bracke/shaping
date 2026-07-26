# Security Policy

`shaping` treats fonts, text input, Shaping-DSL definitions, fixtures, and
serialized artifacts as untrusted input.

## Supported Releases

During pre-V1 development, only the main development branch receives security
fixes. A supported-release policy will be published before V1.

## Reporting

Report suspected vulnerabilities privately to the maintainers before public
disclosure. Reports should include:

* affected version or commit;
* minimized input if available;
* observed behavior;
* expected security boundary;
* whether user text, fonts, traces, or generated artifacts are involved.

## Security Requirements

The release process must validate:

* malformed-font regression coverage;
* bounded decompression;
* offset, size, index, and arithmetic checks;
* cycle and recursion limits;
* no partial public shaping or subset output after failure;
* license and provenance manifests;
* expected-difference governance.

Security fixes should add stable diagnostics and regression tests where
practical.
