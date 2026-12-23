# Complex Scripts

Stage 8 establishes generated complex-script pipeline descriptors and public
classification hooks.  Indic, Arabic, Universal Shaping Engine, Khmer,
Myanmar and Hangul shaping are executed (see below). Pipeline selection and category assignment are explicit so later
generated state machines have a stable runtime boundary.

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

Not done: the Malayalam dot reph and the old-specification virama
reordering.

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
to base, ligature and mark, contextual and chained
contextual positioning, and extensions. GDEF glyph classes, mark attachment
classes and mark filtering sets serve the lookup flags. Marks' advances are
zeroed when asked, before the lookups (`Zeroed_First`, as HarfBuzz's
Universal Shaping Engine does) or after them (`Zeroed_Last`, as it does for
Arabic and Latin; Indic keeps them), and attached glyphs' offsets then
accumulate those of what they attach to.

A mark on a ligature goes on the component it followed in the text, as
HarfBuzz records it while substituting: each shaper gives every glyph a
`Ligature_Part` (the ligature's id and its number of components, or a
mark's id of the ligature and its component), and a mark of no component
goes on the last. Mark-to-mark attachment asks for the same component.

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

## Universal Shaping Engine

`Shaping.USE_Engine.Shape` shapes a run of one of the scripts HarfBuzz 8.3
gives its Universal Shaping Engine: Tibetan, Sinhala, Mongolian, Balinese,
Javanese, Sundanese, Tai Tham, Batak, Chakma, Kharoshthi, Adlam, N'Ko and
the others of `hb_ot_shaper_categorize`, 77 script tags. `Script_Tag` names
a scalar's script, `Continues` says whether a scalar without a script of
its own (a joiner, variation selector or inherited mark) stays in the run,
and `Marks` says how `Shaping.Positioning.Position` must treat marks'
advances afterwards.

The package `Shaping.Universal_Data` is generated from the Unicode 15.1
Character Database with the Microsoft overrides HarfBuzz 8.3 applies
(`ms-use/IndicSyllabicCategory-Additional.txt` and
`IndicPositionalCategory-Additional.txt`) and the categorisation of its
`gen-use-table.py`. It holds each scalar's USE category, script and
whether it is a mark, the scripts' canonical combining classes, and their
canonical decompositions. The Ada tool `tools/bin/use_tables` writes it from
a Unicode Character Database directory (HarfBuzz 8.3 uses Unicode 15.1, the
version Ubuntu 24.04's `unicode-data` installs in `/usr/share/unicode`), and
with `--check` says whether the file is current:

    tools/bin/use_tables /usr/share/unicode src/shaping-universal_data.ads --check

The run is normalized as HarfBuzz's composed-diacritics mode without short
circuit does: every scalar is decomposed as far as the font has the parts,
each run of marks is sorted by combining class (with HarfBuzz's
reassignments for Tibetan and Tai Tham), and a mark is recomposed onto a
starter that is not itself a mark when the font has the composite. The
run then splits into syllables by USE's grammar: the longest match, ties
to the earlier rule, joiners skipped and a ZWNJ before a mark too. A
broken syllable takes a dotted circle after its repha. The font's GSUB
applies in USE's stages: locl, ccmp, nukt and akhn; rphf on a syllable's
first glyph if it is a repha, else its first three, whose substituted
result becomes a repha; pref, whose substituted result becomes a pre-base
vowel sign; rkrf, abvf, blwf, half, pstf, vatu and cjct; then a repha moves
before the first post-base glyph or halant and a pre-base vowel sign or
vowel modifier moves after the syllable's last halant; then isol, init,
medi and fina for the joining scripts; then abvs, blws, haln, pres, psts,
rlig, calt, clig, liga and rclt. A font with no record for the script but
a DFLT one is shaped as HarfBuzz's default shaper does it: no syllables,
only ccmp, locl, rlig, calt, clig, liga and rclt, marks zeroed late.
Joiners and other default ignorables that stay glyphs of their own are
left out.

It is checked against HarfBuzz 8.3, glyph and drawn position, on generated
syllables (valid and disordered, with joiners) in every installed Noto font
of these scripts, about 65 fonts with 200 or 300 lines each. Most match
every line; Balinese, Javanese and Tibetan differ in 4, 2 and 3 of 300,
where a joiner sits between a base and its mark (HarfBuzz keeps the
joiner in the buffer while positioning and substituting). The worst are
Khojki and Tirhuta, with 11 and 12 of 200.

## Khmer and Myanmar

`Shaping.USE_Engine.Shape` with the tags `khmr` and `mym2` follows
HarfBuzz's own Khmer and Myanmar shapers. Each scalar takes its Indic
syllabic category and position from the Unicode Character Database with
HarfBuzz's overrides (generated into `Shaping.Universal_Data` as
`Indic_Entries`), and the run splits into syllables by HarfBuzz's grammars.
Broken syllables take a dotted circle. The lookups of locl, ccmp and the
basic features stay inside a syllable.

Khmer: the split vowel signs decompose into U+17C1 and themselves; in each
syllable the glyphs after the first take blwf, abvf and pstf, a coeng and
ro move to the start and take pref, and what follows them cfar; a pre-base
vowel sign moves to the start. locl, ccmp, pref, blwf, abvf, pstf and cfar
apply together, then pres, abvs, blws, psts, rlig, calt, clig and rclt.
Marks keep their advances.

Myanmar: locl and ccmp apply first; then a kinzi (ra, asat and virama at
the start) moves after the base, medial ra and pre-base vowel signs before
it, and below-base signs keep their order; rphf, pref, blwf and pstf apply
one after another, then pres, abvs, blws, psts, rlig, calt, clig, liga and
rclt. Marks are zeroed before GPOS. A font whose Myanmar script is the old
`mymr`, or that has only DFLT, gets HarfBuzz's default shaper, marks
zeroed late.

They are checked against HarfBuzz 8.3, glyph and drawn position, on 300
generated Khmer lines (with coengs, robats, split vowels, joiners and
disordered syllables) in Noto Sans, Sans UI and Serif Khmer and in Khmer OS
and Khmer OS System, and on 300 Myanmar lines (kinzi, stacked consonants,
medials, vowels, tones and disordered syllables) in Noto Sans, Sans UI and
Serif Myanmar. Each Khmer font differs in one line, a joiner before a
robat; Noto Serif Myanmar differs in one, the others in none.

## Hangul

Shaping.Hangul follows HarfBuzz's Hangul shaper:

* Modern leading, vowel and optional trailing jamo (U+1100 .. U+1112,
  U+1161 .. U+1175, U+11A8 .. U+11C2) compose into their precomposed
  syllable when the font has its glyph, and so do an LV syllable and a
  trailing jamo after it.
* A precomposed syllable the font has no glyph for, or one followed by a
  trailing jamo it cannot take (an Old Hangul one, or one whose LVT the font
  lacks), is decomposed into its jamo when the font has theirs; the
  trailing jamo joins the syllable.
* The jamo of a syllable left uncomposed, Old Hangul's among them, take
  ljmo, vjmo and tjmo; then ccmp, locl, rlig, calt, clig, liga and rclt apply,
  all in one stage, under the hang script. A jamo outside a syllable takes
  no jamo feature. Each syllable is one cluster.

It is checked against HarfBuzz 8.3, glyph and cluster, on 1,910 cases: every
modern leading with every vowel, alone, with a modern trailing jamo and with
an Old Hangul one; every Old Hangul leading and vowel jamo of Hangul Jamo and
its Extended-A and -B blocks in a syllable; every 97th precomposed syllable
alone and before a modern and an Old Hangul trailing jamo; lone jamo; and a
line of three syllables. In Droid Sans Fallback (precomposed syllables, no
jamo features) all agree; in Noto Sans CJK KR (Old Hangul through ljmo, vjmo
and tjmo) all but one, a space between two syllables, which takes the glyph
HarfBuzz gives it under the Korean language rather than under English.
A tone mark (U+302E, U+302F) after a syllable joins its cluster and,
unless its glyph has no advance, moves before the syllable, where it is
written; after anything else it is shown on a dotted circle (U+25CC) when
the font has one, the circle before a mark without advance and after one
with it. A precomposed LVT syllable the font lacks, whose jamo it lacks too,
becomes its canonical pair, the LV syllable and the trailing jamo.

The tone marks are checked on 30 cases in both fonts, and every precomposed
syllable, alone, before a tone mark and before an Old Hangul trailing jamo
(33,516 cases), in Droid Sans Fallback: all agree with HarfBuzz.
