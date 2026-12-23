# Complex Scripts

Stage 8 establishes generated complex-script pipeline descriptors and public
classification hooks.  Indic and Arabic shaping are executed (see below); it
does not yet execute USE or Hangul shaping rules; it makes pipeline selection and category assignment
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
ISCII-derived blocks, Devanagari to Malayalam, and of Sinhala, after the
OpenType Indic model as HarfBuzz and Uniscribe apply it:

* split matras and nukta forms are decomposed; a Sinhala split vowel sign
  whose glyph the font's pstf changes is shaped, as Uniscribe does, as
  U+0DD9 and itself;
* text is split into consonant, vowel and other syllables, and a mark without
  a base is shaped on a dotted circle when the font maps U+25CC;
* in each consonant syllable the base consonant is found from the end,
  skipping consonants the font gives a below-base or post-base form (blwf,
  pstf); in Sinhala it is the last consonant not after a ZWJ, and those after
  it are below-base; a leading Ra and virama the font forms into a reph
  (rphf; in Telugu and Sinhala only with a ZWJ after them, which may be part
  of the reph) and any pre-base matra are moved before the others;
* the basic features apply in order, each under the glyphs' positions: locl,
  ccmp, nukt, akhn, rphf (the reph), rkrf, pref, blwf, abvf (after the base; blwf
  also before it except in Telugu and Kannada), half (before the base, not
  before a ZWNJ), pstf, vatu, cjct;
* final reordering moves the pre-base matra after the last virama left
  standing before the base and the reph, if it ligated and was not split
  again by a multiple substitution, to the script's place for it;
* init, pres, abvs, blws, psts, haln, then calt, clig, liga and rclt apply.

The script record is the script's version 2 tag (dev2, bng2, ...), else its
original tag, else DFLT. GSUB lookups of types 1 to 7 apply, with GDEF glyph
classes, mark attachment classes and mark filtering sets for the lookup flags.
Each syllable is one cluster, at its first scalar. Positioning is left to the
caller.

As HarfBuzz does, a consonant after the base owns the virama before it, a
ZWJ after a virama ends the base search (the consonants before it take their
half forms), vatu counts as a below-base form and pref as a post-base one,
the pre-base-reordering Ra that pref forms moves before the base, and init
applies to a pre-base matra that starts a word.

All ten scripts are checked against HarfBuzz 8.3, glyph for glyph, with the
Noto Sans and Serif fonts (regular and bold): every third consonant with
every matra and modifier, conjuncts with six consonants, reph, ZWJ and ZWNJ,
4,554 cases, and Sinhala with every consonant, yansaya, rakaransaya, repaya
and touching letters, 647 cases; and Hindi text in Noto Sans Devanagari and
GNU FreeSans, FreeSerif and FreeMono. They differ only in the glyph a
joiner takes (HarfBuzz draws joiners with the space glyph).

Not done: the Malayalam dot reph, the old-specification virama reordering,
and the Universal Shaping Engine scripts.

## Arabic Shaping

`Shaping.Arabic.Shape` shapes runs of the joining scripts in logical order:
the Arabic blocks (Arabic, Arabic Supplement, Arabic Extended-A and -B and
the presentation forms), Syriac and Syriac Supplement, N'Ko and Mandaic.

* Each letter's joining form follows from HarfBuzz's joining state machine
  over the Unicode joining types of `DerivedJoiningType.txt` (Unicode 15.1,
  in the private `Shaping.Joining`): join causing counts as dual joining,
  transparent marks are skipped, and ZWNJ, like any non-joining scalar,
  breaks the join. Syriac Alaph takes fin2 after a letter that does not
  join, fin3 after Dalath or Rish, and med2 between joined letters.
* ccmp and locl apply, then isol, fina, fin2, fin3, medi, med2 and init,
  each only to the letters of that form, then rlig, then calt, rclt, liga,
  clig and mset.

The script record is that of the run's first letter, syrc, nko or mand,
else arab, then DFLT; the GSUB engine is the one the Indic shaper uses
(`Shaping.OpenType_Engine`). A ligature takes the cluster of its first
scalar. The caller reverses the glyphs for display and positions them.
Checked against Noto Sans Syriac (Alaph's Fina2, Fina3 and Medi2 forms) and
Noto Sans Arabic (Persian beh and Farsi yeh, keheh across ZWNJ).

Not done: stretching (stch) and the reordering of modifier combining marks.

## Positioning

`Shaping.Positioning.Position` positions a run of glyphs with the font's own
GPOS, as HarfBuzz does: each glyph's advance comes from hmtx, then the
lookups of the abvm, blwm, curs, dist, kern, mark and mkmk features of the
script's language system apply in lookup order. All nine lookup types apply:
single and pair adjustment (a second glyph outside a class-based subtable's
classes, with nothing to apply, leaves the pair to later subtables), cursive
attachment (the lookup's right-to-left flag picks which glyph aligns), mark
to base, ligature (on its last component) and mark, contextual and chained
contextual positioning, and extensions. GDEF glyph classes, mark attachment
classes and mark filtering sets serve the lookup flags. Marks' advances are
zeroed after the lookups when asked (HarfBuzz does for Arabic and Latin, not
Indic), and attached glyphs' offsets then accumulate those of what they
attach to.

Glyphs are in logical order; each is drawn at the pen plus its offset and
the pen then moves by its advance, taking a right-to-left run's glyphs in
reverse. It is checked against HarfBuzz 8.3, advance and offset for every
glyph: the ten Indic scripts' 4,554 cases above, Arabic, Persian and Urdu in
Noto Sans, Naskh and Kufi Arabic, Syriac in Noto Sans Syriac, cursive chains
in a generated font, and Latin pairs, triples and combining marks in 105
installed fonts, among them Liberation and GNU FreeFont, whose kerning uses
chained contextual positioning. Where HarfBuzz splits a simple pair's kerning
between the two glyphs, the glyphs are drawn at the same places.

Not read: anchor contour points, device tables, variations, and the legacy
kern table, which HarfBuzz falls back to when a font's GPOS has no kern for
the script (Khmer OS kerns Latin that way).

## Current Scope

The Universal Shaping Engine is not executed yet; it is the next layer on
top of the pipeline and category boundary established here.
