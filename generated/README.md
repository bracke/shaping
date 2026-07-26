# Generated Sources

This directory is reserved for checked-in Ada runtime sources emitted by
Ada-based shaping generation tools.

Normal library builds include this directory but do not invoke generators.
Generated files must be byte-for-byte reproducible from checked source inputs,
project-owned `.shaping` definitions, and pinned source manifests.

The Stage 2 generator foundation is currently exercised through AUnit output
buffers. Runtime generated Ada tables will be checked in here when the
definition set starts emitting runtime data packages.
