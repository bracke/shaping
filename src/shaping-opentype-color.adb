package body Shaping.OpenType.Color
  with SPARK_Mode
is
   function Is_Foreground (Palette : Palette_Index) return Boolean is
   begin
      return Palette = Foreground_Palette_Entry;
   end Is_Foreground;

   function Zero_Variable_Value return Variable_Value is
   begin
      return
        (Base_Value => 0,
         Delta_Set_Outer_Index => 0,
         Delta_Set_Inner_Index => 0,
         Has_Variation => False);
   end Zero_Variable_Value;

   function Has_Variation_Index (Value : Variable_Value) return Boolean is
   begin
      return Value.Has_Variation;
   end Has_Variation_Index;
end Shaping.OpenType.Color;
