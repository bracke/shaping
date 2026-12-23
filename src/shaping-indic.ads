with Shaping.Fonts;
with Shaping.Positioning;
with Shaping.Results;
with Shaping.Scripts;

--  Shaping of the nine Indic scripts of Unicode's ISCII-derived blocks,
--  Devanagari to Malayalam, and of Sinhala, after the OpenType Indic model
--  as HarfBuzz and Uniscribe apply it: text is split into syllables; in each consonant
--  syllable the base consonant is found, a leading Ra and virama that the
--  font forms into a reph and any pre-base matra are moved, and the basic
--  features (locl, ccmp, nukt, akhn, rphf, rkrf, pref, blwf, abvf, half, pstf,
--  vatu, cjct) apply under each glyph's position in the syllable. The reph and the
--  pre-base matra are then moved to their final places and the presentation
--  features (init, pres, abvs, blws, psts, haln, calt, clig, liga, rclt) apply.
--
--  The font's GSUB lookups of types 1 to 7 are applied, with GDEF glyph
--  classes, mark attachment classes and mark filtering sets for the lookup
--  flags. Glyph positioning is left to the caller. Not done: the Malayalam
--  dot reph and the old-specification virama reordering.
package Shaping.Indic is

   --  The most scalars Shape takes at once.
   Max_Text : constant := 256;

   type Shaped_Glyph is record
      ID : Glyph_ID := 0;
      --  The index in the text of the first scalar of the glyph's syllable.
      Cluster : Positive := 1;
      --  Its ligature part, for Shaping.Positioning.
      Part : Positioning.Ligature_Part;
   end record;
   type Shaped_Glyph_Array is array (Positive range <>) of Shaped_Glyph;

   --  Whether Script is one of the scripts shaped here.
   --  @param Script Script identifier.
   --  @return True for Devanagari to Malayalam and Sinhala.
   function Supports (Script : Scripts.Script_ID) return Boolean is
     (Script in Scripts.Devanagari_Script .. Scripts.Sinhala_Script);

   --  The OpenType script tags of a script, the version 2 tag first.
   --  @param Script An Indic script.
   --  @return 4-letter tags one after another.
   function Script_Tags (Script : Scripts.Script_ID) return String is
     (case Script is
         when Scripts.Devanagari_Script => "dev2deva", when Scripts.Bengali_Script => "bng2beng",
         when Scripts.Gurmukhi_Script => "gur2guru", when Scripts.Gujarati_Script => "gjr2gujr",
         when Scripts.Oriya_Script => "ory2orya", when Scripts.Tamil_Script => "tml2taml",
         when Scripts.Telugu_Script => "tel2telu", when Scripts.Kannada_Script => "knd2knda",
         when Scripts.Sinhala_Script => "sinh", when others => "mlm2mlym")
     with Pre => Supports (Script);

   --  The Indic script whose block holds a scalar.
   --  @param Value Unicode scalar value.
   --  @return The script, or Unknown_Script outside U+0900 .. U+0DFF.
   function Script_Of (Value : Code_Point) return Scripts.Script_ID;

   --  Shape a run of one Indic script with the font's GSUB. Glyphs come out
   --  in visual order, each syllable's glyphs together with its first
   --  scalar's index as their cluster, syllables in text order. A mark
   --  without a base is shaped on a dotted circle when the font maps U+25CC.
   --  Joiners and other scalars of the run are kept as their own glyphs.
   --  @param Font Font whose cmap, GSUB and GDEF are used.
   --  @param Text Scalars of the run, at most Max_Text.
   --  @param Script The run's script.
   --  @param Output Shaped glyphs.
   --  @param Count Number of glyphs written to Output.
   --  @return Success, Capacity_Exceeded when the text or Output is too
   --  small, Malformed_Font or Resource_Limit_Exceeded.
   function Shape
     (Font   : Fonts.Font;
      Text   : Code_Point_Array;
      Script : Scripts.Script_ID;
      Output : out Shaped_Glyph_Array;
      Count  : out Natural) return Results.Status
     with Pre => Supports (Script);

end Shaping.Indic;
