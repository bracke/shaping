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

   function Image (Format : Color_Format) return String is
   begin
      case Format is
         when COLR_V0 =>
            return "COLR-v0";
         when COLR_V1 =>
            return "COLR-v1";
         when CPAL =>
            return "CPAL";
         when CBDT_CBLC =>
            return "CBDT-CBLC";
         when Sbix =>
            return "sbix";
         when SVG =>
            return "SVG";
      end case;
   end Image;

   function Image (Kind : Paint_Kind) return String is
   begin
      case Kind is
         when Paint_None =>
            return "none";
         when Paint_Layers =>
            return "layers";
         when Paint_Solid =>
            return "solid";
         when Paint_Linear_Gradient =>
            return "linear-gradient";
         when Paint_Radial_Gradient =>
            return "radial-gradient";
         when Paint_Sweep_Gradient =>
            return "sweep-gradient";
         when Paint_Transform =>
            return "transform";
         when Paint_Translate =>
            return "translate";
         when Paint_Scale =>
            return "scale";
         when Paint_Rotate =>
            return "rotate";
         when Paint_Skew =>
            return "skew";
         when Paint_Composite =>
            return "composite";
         when Paint_Glyph =>
            return "glyph";
         when Paint_Color_Glyph =>
            return "color-glyph";
      end case;
   end Image;

   function Image (Mode : Color_Extend_Mode) return String is
   begin
      case Mode is
         when Extend_Pad =>
            return "pad";
         when Extend_Repeat =>
            return "repeat";
         when Extend_Reflect =>
            return "reflect";
      end case;
   end Image;
end Shaping.OpenType.Color;
