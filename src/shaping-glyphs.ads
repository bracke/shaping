package Shaping.Glyphs
  with Pure
is
   type Glyph_Flags is record
      Unsafe_To_Break : Boolean := False;
      Unsafe_To_Concatenate : Boolean := False;
      Safe_To_Insert_Tatweel : Boolean := False;
      Synthetic : Boolean := False;
      Missing : Boolean := False;
   end record;

   type Positioned_Glyph is record
      ID : Glyph_ID := 0;
      Cluster : Cluster_ID := 0;
      X_Advance : Position_Value := 0;
      Y_Advance : Position_Value := 0;
      X_Offset : Position_Value := 0;
      Y_Offset : Position_Value := 0;
      Flags : Glyph_Flags;
   end record;
end Shaping.Glyphs;
