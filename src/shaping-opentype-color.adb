package body Shaping.OpenType.Color
  with SPARK_Mode
is
   function Is_Foreground (Palette : Palette_Index) return Boolean is
   begin
      return Palette = Foreground_Palette_Entry;
   end Is_Foreground;
end Shaping.OpenType.Color;
