# Agent instructions — shaping

Ada 2022 text shaping and font subsetting library.

This crate pins its GNAT toolchain via Alire. Build and test with `alr`, not
system GNAT / GPRBuild / GNATprove / GNATdoc tools on `PATH` — `alr exec -- gnatls --version` must report the pinned GNAT.

```sh
alr build
```
