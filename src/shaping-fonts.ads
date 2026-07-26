with Shaping.Faces;

package Shaping.Fonts
is
   type Font is private;

   --  Build a default immutable font from a validated face.
   --  @param Source Face used by the font.
   --  @return Font value.
   function Create (Source : Faces.Face) return Font;

private
   type Font is record
      Source_Face : Faces.Face;
      X_Scale : Design_Units := 0;
      Y_Scale : Design_Units := 0;
   end record;
end Shaping.Fonts;
