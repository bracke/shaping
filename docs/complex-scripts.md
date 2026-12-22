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

## Indic Shaping

`Shaping.Indic.Shape` shapes runs of the nine scripts of Unicode's
ISCII-derived blocks, Devanagari to Malayalam, after the OpenType Indic model
as HarfBuzz and Uniscribe apply it:

* split matras and nukta forms are decomposed;
* text is split into consonant, vowel and other syllables, and a mark without
  a base is shaped on a dotted circle when the font maps U+25CC;
* in each consonant syllable the base consonant is found from the end,
  skipping consonants the font gives a below-base or post-base form (blwf,
  pstf); a leading Ra and virama the font forms into a reph (rphf) and any
  pre-base matra are moved before the others;
* the basic features apply in order, each under the glyphs' positions: locl,
  ccmp, nukt, akhn, rphf (the reph), rkrf, blwf, abvf (after the base; blwf
  also before it except in Telugu and Kannada), half (before the base, not
  before a ZWNJ), pstf, vatu, cjct;
* final reordering moves the pre-base matra after the last virama left
  standing before the base and the reph to the script's place for it;
* pres, abvs, blws, psts, haln, then calt, clig, liga and rclt apply.

The script record is the script's version 2 tag (dev2, bng2, ...), else its
original tag, else DFLT. GSUB lookups of types 1 to 7 apply, with GDEF glyph
classes, mark attachment classes and mark filtering sets for the lookup flags.
Each syllable is one cluster, at its first scalar. Positioning is left to the
caller.

Not done: the pre-base reordering Ra (pref) of Malayalam and Telugu, the
Malayalam dot reph, the old-specification virama reordering, the init
feature, Sinhala, and the Universal Shaping Engine scripts.

## Current Scope

Arabic joining-form substitution and the Universal Shaping Engine are not
executed yet; they are the next layers on top of the pipeline and category
boundary established here.
