with Shaping.Fonts;
with Shaping.Results;

--  Glyph positioning with the font's own GPOS, as HarfBuzz applies it: each
--  glyph's advance comes from hmtx, then the lookups of the abvm, blwm, curs,
--  dist, kern, mark and mkmk features of the script's language system apply
--  in lookup order: single and pair adjustment, cursive attachment, mark to
--  base, ligature and mark, contextual and chained contextual positioning and
--  extensions, with GDEF glyph classes, mark attachment classes and mark
--  filtering sets for the lookup flags. Attached glyphs' offsets accumulate
--  those of what they attach to.
--
--  Glyphs are in logical order. A glyph is drawn at the pen plus its offset,
--  and the pen then moves by its advance; for a right-to-left run the pen
--  takes the glyphs in reverse order. Not read: anchor contour points,
--  device tables and variations. A mark on a ligature goes on the
--  component its Part names, else on the last.
package Shaping.Positioning is

   type Mark_Widths is (Kept, Zeroed_First, Zeroed_Last);

   --  The most glyphs Position takes at once.
   Max_Glyphs : constant := 784;

   --  Where a glyph stands in the ligatures substitution made, as HarfBuzz
   --  records it: a ligature's id and number of components, or a mark's id
   --  of the ligature it sits in and the component (from 1) it follows; 0
   --  for none. A shaper gives it with each glyph, and mark-to-ligature and
   --  mark-to-mark attachment use it.
   type Ligature_Part is record
      Id, Components, Component : Natural := 0;
   end record;

   type Positioned_Glyph is record
      ID : Glyph_ID := 0;
      Part : Ligature_Part;
      --  In design units, y up.
      X_Advance, X_Offset, Y_Offset : Integer := 0;
   end record;
   type Positioned_Glyph_Array is array (Positive range <>) of Positioned_Glyph;

   --  Position glyphs whose IDs are set.
   --  @param Font Font whose hmtx, GPOS and GDEF are used.
   --  @param Script_Tags The script records to try, 4-letter tags one after
   --  another, before DFLT.
   --  @param Right_To_Left The run's direction, which cursive attachment follows.
   --  @param Marks Whether GDEF marks' advances are kept, zeroed before the
   --  lookups (HarfBuzz's Universal Shaping Engine and Myanmar) or after
   --  them (Arabic and Latin); Indic and Khmer keep them.
   --  @param Glyphs The glyphs, whose advances and offsets are written.
   --  @param Positioned Whether the font has a GPOS language system for the
   --  script: when not, only the hmtx advances are written.
   --  @return Success, Capacity_Exceeded past Max_Glyphs, Malformed_Font or
   --  Resource_Limit_Exceeded.
   function Position
     (Font             : Fonts.Font;
      Script_Tags      : String;
      Right_To_Left    : Boolean;
      Marks            : Mark_Widths;
      Glyphs           : in out Positioned_Glyph_Array;
      Positioned       : out Boolean) return Results.Status;

end Shaping.Positioning;
