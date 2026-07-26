package body Shaping.Fonts is

   function Create (Source : Faces.Face) return Font is
   begin
      return (Source_Face => Source, X_Scale => 0, Y_Scale => 0);
   end Create;

end Shaping.Fonts;
