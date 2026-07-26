package Shaping.OpenType.Color
  with Pure
is
   type Color_Format is
     (COLR_V0, COLR_V1, CPAL, CBDT_CBLC, Sbix, SVG);

   Foreground_Palette_Entry : constant Palette_Index := Palette_Index'Last;

   type Palette_Color is record
      Red : Byte := 0;
      Green : Byte := 0;
      Blue : Byte := 0;
      Alpha : Byte := 0;
   end record;

   type COLR_V0_Layer is record
      Glyph : Glyph_ID := 0;
      Palette : Palette_Index := Foreground_Palette_Entry;
   end record;

   --  Return whether a palette index denotes application foreground color.
   --  @param Palette Palette index to inspect.
   --  @return True for the foreground sentinel.
   function Is_Foreground (Palette : Palette_Index) return Boolean;
end Shaping.OpenType.Color;
