# shaping

[![ci](https://github.com/bracke/shaping/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/bracke/shaping/actions/workflows/ci.yml)

`shaping` is an Ada 2022 text-shaping and font-subsetting library intended to
provide a practical Ada-native replacement for HarfBuzz in desktop and server
applications.

The project is foundation-qualified, not V1-qualified.  The repository now has
the crate layout, public package map, explicit result and diagnostic types,
bounded byte-view primitives, Shaping-DSL parsing and generation foundations,
Unicode and OpenType generated-source boundaries, immutable face/font
foundations, generic shaping and glyph-buffer foundations, color and variation
inspection foundations, WOFF and WOFF2 container foundations with unpacking
to SFNT (`Shaping.Web_Fonts`, transforms and Brotli included), deterministic
subsetting foundations, release metadata, and subordinate crates for tests,
tools, examples, benchmarks, and conformance.

Public examples live in the subordinate `shaping_examples` crate.  The current
examples cover basic text setup, public color-palette inspection, and public
variation-axis inspection without using generated or internal packages.

## Scope

The V1 scope is intentionally broad: Unicode shaping data, OpenType layout,
complex scripts, variable fonts, color fonts, SFNT/TTC/OTC/WOFF/WOFF2
containers, and deterministic subsetting.

Out of scope for the library are bidi analysis, itemization, font fallback,
font discovery, layout, rendering, glyph rasterization, GUI integration, C
bindings, and foreign-language bindings.

## Build

All project builds are coordinated by Alire. Generated runtime Ada sources are
checked in and normal library builds do not run generators.

```sh
alr build
```

Examples build through their subordinate Alire crate:

```sh
cd examples
alr build
```

## Standards Baseline

The initial implementation baselines are:

* Unicode 17.0.0
* OpenType 1.9.1
* CLDR 48.2
* HarfBuzz compatibility reference 14.2.1
* Shaping-DSL schema 1
* semantic model schema 1
* compatibility profile schema 1
* diagnostic schema 1
* trace schema 1
* subset-report schema 1

## License

MIT. See `LICENSE`.
