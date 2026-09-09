# Complex Scripts

Stage 8 establishes generated complex-script pipeline descriptors and public
classification hooks.  It does not yet execute full Arabic, Indic, USE, or
Hangul shaping rules; it makes pipeline selection and category assignment
explicit so later generated state machines have a stable runtime boundary.

## Script Support Registry

The generated script registry now includes every required V1 complex-script
family currently named by the public API:

* Arabic, Syriac, Mongolian, and Hebrew;
* Devanagari, Bengali, Gurmukhi, Gujarati, Oriya, Tamil, Telugu, Kannada,
  Malayalam, Sinhala, and Tibetan;
* Thai, Lao, Khmer, and Myanmar;
* Hangul;
* generic Latin, Greek, and Cyrillic.

Unknown script identifiers remain unsupported.

## Pipeline Descriptors

`Shaping.Generated.Script_Pipelines` maps script identifiers to generated
pipeline kinds:

* generic OpenType;
* Arabic-family;
* Indic;
* Universal Shaping Engine;
* Hangul.

`Shaping.Scripts.Pipeline` exposes the selected kind without exposing generated
internals.  `Shaping.Scripts.Is_Complex` distinguishes generic shaping from
complex-script pipelines.  `Shaping.Scripts.Image` returns canonical
locale-neutral images for support levels and pipeline kinds so documentation,
diagnostics, traces, and canonical JSON do not depend on Ada enumeration images.

## Category Hooks

`Shaping.Complex` exposes deterministic category hooks for the shared runtime:

* Arabic joining form class from generated Unicode joining data;
* Indic consonant, matra, virama, nukta, number, and mark categories;
* USE base, mark, number, and joiner categories;
* Hangul L, V, T, LV, and LVT categories.

`Shaping.Complex.Image` exposes canonical locale-neutral category names for
these families.  Traces, diagnostics, generated test vectors, and canonical
JSON can report complex-script category decisions without depending on Ada
enumeration images.

The category hooks are intentionally small and table-driven where current
generated Unicode data is available.  Later generated definitions will expand
coverage and state-machine transitions without changing the shared executor
contract.

## Current Scope

This stage does not yet perform matra reordering, joining-form substitution,
syllable segmentation, feature scheduling, dotted-circle insertion, or
script-specific GSUB/GPOS execution.  Those are the next generated definition
layers on top of the pipeline and category boundary established here.
