with Shaping.Fonts;
with Shaping.Indic;
with Shaping.Positioning;
with Shaping.Results;

--  Shaping for the scripts HarfBuzz gives its Universal Shaping Engine:
--  Tibetan, Sinhala, Balinese, Javanese, Sundanese, Tai Tham, Batak,
--  Chakma, Mongolian, N'Ko and some seventy more. Each scalar takes its USE category from
--  the Unicode Character Database, the run splits into syllables as USE's
--  grammar says (broken ones get a dotted circle), and the font's GSUB
--  applies as USE orders it: locl, ccmp, nukt and akhn; rphf on a
--  syllable's first glyphs, whose result moves after the base as a repha;
--  pref, whose result moves before it; rkrf, abvf, blwf, half, pstf, vatu
--  and cjct; pre-base vowel signs move to the syllable's start; the
--  joining forms of the scripts that join; then abvs, blws, haln, pres,
--  psts, rlig, calt, clig, liga and rclt.
--
--  A font without a script record for the script is shaped as HarfBuzz's
--  default shaper does: no syllables, no reordering, and the default
--  features alone.
--
--  Khmer (khmr) and Myanmar (mym2) are shaped as HarfBuzz's own shapers for
--  them do: Indic categories, their syllable grammars, Khmer's coeng ro and
--  pre-base vowels moved to a syllable's start, Myanmar's kinzi after the
--  base and medial ra and pre-base vowels before it, then their features.
--  A Myanmar font of the old mymr script, or of DFLT alone, gets the
--  default shaper.
package Shaping.USE_Engine is

   --  The most scalars Shape takes at once.
   Max_Text : constant := 256;

   --  The OpenType script tag of a scalar of a script the engine shapes, or
   --  the empty string: four lower-case letters, such as "bali" or "tibt".
   function Script_Tag (Value : Code_Point) return String;

   --  Whether a scalar continues a run of any of those scripts: a joiner,
   --  variation selector or combining mark without a script of its own.
   function Continues (Value : Code_Point) return Boolean;

   --  How the font's GPOS treats marks' advances for a run of the script,
   --  as HarfBuzz does: zeroed before the lookups by the engine and for
   --  Myanmar, after them by the default shaper, kept for Khmer.
   function Marks (Font : Fonts.Font; Script_Tag : String) return Positioning.Mark_Widths;

   --  Shape a run of one script. Glyphs come out in the text's order, each
   --  syllable's glyphs together with the index in Text of its first
   --  scalar as their cluster; a right-to-left run is positioned and
   --  reversed by the caller. Joiners and other default ignorables that
   --  stay glyphs of their own are left out, as HarfBuzz hides them.
   --  @param Font Font whose cmap, GDEF and GSUB are used.
   --  @param Text Scalars of the run, at most Max_Text.
   --  @param Script_Tag The script's tag, as Script_Tag gives it.
   --  @param Output Shaped glyphs.
   --  @param Count Number of glyphs written.
   --  @return Success, Capacity_Exceeded, Malformed_Font or Resource_Limit_Exceeded.
   function Shape
     (Font       : Fonts.Font;
      Text       : Code_Point_Array;
      Script_Tag : String;
      Output     : out Indic.Shaped_Glyph_Array;
      Count      : out Natural) return Results.Status
     with Pre => Script_Tag'Length = 4;

end Shaping.USE_Engine;
