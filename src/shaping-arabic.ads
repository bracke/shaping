with Shaping.Fonts;
with Shaping.Positioning;
with Shaping.Results;

--  Shaping of the joining scripts, Arabic, Syriac, N'Ko and Mandaic, with
--  the font's own GSUB, after the OpenType Arabic model as HarfBuzz applies
--  it: each letter's joining form (isolated, initial, medial or final, and
--  Syriac Alaph's fin2, fin3 and med2) follows from the Unicode joining
--  types of its neighbours, transparent marks skipped, through HarfBuzz's
--  joining state machine; then ccmp and locl, isol, fina, fin2, fin3, medi,
--  med2 and init each under the letters given that form, rlig, and calt,
--  rclt, liga, clig and mset apply in turn.
--
--  The font's GSUB lookups of types 1 to 7 apply, with GDEF glyph classes,
--  mark attachment classes and mark filtering sets for the lookup flags.
--  Glyphs come out in logical order; the caller reverses them for display
--  and positions them. Not done: stretching (stch) and the reordering of
--  modifier combining marks.
package Shaping.Arabic is

   --  The most scalars Shape takes at once.
   Max_Text : constant := 256;

   type Shaped_Glyph is record
      ID : Glyph_ID := 0;
      --  The index in the text of the first scalar the glyph stands for.
      Cluster : Positive := 1;
      --  Its ligature part, for Shaping.Positioning.
      Part : Positioning.Ligature_Part;
   end record;
   type Shaped_Glyph_Array is array (Positive range <>) of Shaped_Glyph;

   --  Whether a scalar is in a block of a script shaped here: Arabic, Arabic
   --  Supplement, Arabic Extended-A and -B, the Arabic presentation forms,
   --  Syriac and Syriac Supplement, N'Ko and Mandaic.
   --  @param Value Unicode scalar value.
   --  @return True for U+0600 .. U+08FF but Samaritan (U+0800 .. U+083F) and
   --  Thaana (U+0780 .. U+07BF), U+FB50 .. U+FDFF and U+FE70 .. U+FEFF.
   function Is_Arabic (Value : Code_Point) return Boolean is
     (Value in 16#600# .. 16#77F# | 16#7C0# .. 16#7FF# | 16#840# .. 16#8FF# | 16#FB50# .. 16#FDFF#
        | 16#FE70# .. 16#FEFF#);

   --  The OpenType script tag of the first letter of Text that names one:
   --  syrc, nko or mand, else arab.
   --  @param Text Scalars.
   --  @return A 4-letter tag.
   function Script_Tag (Text : Code_Point_Array) return String;

   --  Shape a run of Arabic-script text in logical order with the font's
   --  GSUB under its arab script record, else DFLT. A ligature takes the
   --  cluster of its first scalar; other glyphs keep their scalar's.
   --  @param Font Font whose cmap, GSUB and GDEF are used.
   --  @param Text Scalars of the run, at most Max_Text.
   --  @param Output Shaped glyphs, in logical order.
   --  @param Count Number of glyphs written to Output.
   --  @return Success, Capacity_Exceeded when the text or Output is too
   --  small, Malformed_Font or Resource_Limit_Exceeded.
   function Shape
     (Font   : Fonts.Font;
      Text   : Code_Point_Array;
      Output : out Shaped_Glyph_Array;
      Count  : out Natural) return Results.Status;

end Shaping.Arabic;
