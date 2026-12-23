with Shaping.Fonts;
with Shaping.Indic;
with Shaping.Results;

--  Shaping of Korean text with the font's own GSUB, after HarfBuzz's Hangul
--  shaper. A modern leading, vowel and optional trailing jamo (U+1100 ..
--  U+1112, U+1161 .. U+1175, U+11A8 .. U+11C2) are composed into their
--  precomposed syllable when the font has a glyph for it, as is a
--  precomposed LV syllable and a trailing jamo after it. A precomposed
--  syllable the font has no glyph for, or one followed by a trailing jamo
--  it cannot take, such as an Old Hangul one, is decomposed into its jamo
--  when the font has theirs. The jamo of a syllable left uncomposed, Old
--  Hangul's among them (Hangul Jamo Extended-A and -B too), take the
--  font's ljmo, vjmo and tjmo, which form the syllable; then ccmp, locl,
--  rlig, calt, clig, liga and rclt apply to all of it, in one stage, under
--  the font's hang script, else DFLT.
--
--  Each syllable is one cluster, at its first scalar. A Hangul tone mark
--  (U+302E, U+302F) after a syllable joins its cluster and, unless its glyph
--  has no advance, moves before it, where it is written; one after no
--  syllable is shown on a dotted circle (U+25CC) when the font has one, the
--  circle before a mark without advance and after one with it.
package Shaping.Hangul is

   --  The most scalars Shape takes at once.
   Max_Text : constant := 256;

   --  Whether a scalar is shaped here: a jamo of Hangul Jamo or its
   --  Extended-A and -B blocks, or a precomposed syllable.
   --  @param Value Unicode scalar value.
   --  @return True for U+1100 .. U+11FF, U+A960 .. U+A97C, U+AC00 .. U+D7A3,
   --    U+D7B0 .. U+D7C6 and U+D7CB .. U+D7FB.
   function Is_Hangul (Value : Code_Point) return Boolean;

   --  Shape a run of Korean text in logical order.
   --  @param Font Font whose cmap, GSUB and GDEF are used.
   --  @param Text Scalars of the run, at most Max_Text.
   --  @param Output Shaped glyphs, in logical order, each with the index in
   --    Text of its syllable's first scalar.
   --  @param Count Number of glyphs written to Output.
   --  @return Success, Capacity_Exceeded when the text or Output is too
   --    small, Malformed_Font or Resource_Limit_Exceeded.
   function Shape
     (Font   : Fonts.Font;
      Text   : Code_Point_Array;
      Output : out Indic.Shaped_Glyph_Array;
      Count  : out Natural) return Results.Status;

end Shaping.Hangul;
