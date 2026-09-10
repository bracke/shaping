with Shaping.Errors;

package body Shaping.OpenType.Color
  with SPARK_Mode
is
   function Is_Foreground (Palette : Palette_Index) return Boolean is
   begin
      return Palette = Foreground_Palette_Entry;
   end Is_Foreground;

   function Default_Palette_Overrides return Palette_Overrides is
   begin
      return
        (Foreground => Default_Foreground_Color,
         Count => 0,
         Entries => [others => <>]);
   end Default_Palette_Overrides;

   function With_Foreground
     (Overrides : Palette_Overrides;
      Color     : Palette_Color) return Palette_Overrides
   is
      Updated : Palette_Overrides := Overrides;
   begin
      Updated.Foreground := Color;
      return Updated;
   end With_Foreground;

   function Foreground_Color (Overrides : Palette_Overrides) return Palette_Color is
   begin
      return Overrides.Foreground;
   end Foreground_Color;

   function With_Override
     (Overrides : Palette_Overrides;
      Palette   : Palette_Index;
      Color     : Palette_Color;
      Updated   : out Palette_Overrides) return Results.Status
      with SPARK_Mode => Off
   is
   begin
      Updated := Overrides;

      if Is_Foreground (Palette) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      for Index in 1 .. Overrides.Count loop
         if Overrides.Entries (Index).Palette = Palette then
            Updated.Entries (Index).Color := Color;
            return Results.Success;
         end if;
      end loop;

      if Overrides.Count = Max_Palette_Override_Entries then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      Updated.Count := Overrides.Count + 1;
      Updated.Entries (Updated.Count) := (Palette => Palette, Color => Color);
      return Results.Success;
   end With_Override;

   function Has_Override
     (Overrides : Palette_Overrides;
      Palette   : Palette_Index) return Boolean
   is
   begin
      if Is_Foreground (Palette) then
         return False;
      end if;

      for Index in 1 .. Overrides.Count loop
         if Overrides.Entries (Index).Palette = Palette then
            return True;
         end if;
      end loop;

      return False;
   end Has_Override;

   function Override_Color
     (Overrides : Palette_Overrides;
      Palette   : Palette_Index;
      Color     : out Palette_Color) return Boolean
      with SPARK_Mode => Off
   is
   begin
      Color := (Red => 0, Green => 0, Blue => 0, Alpha => 0);

      if Is_Foreground (Palette) then
         return False;
      end if;

      for Index in 1 .. Overrides.Count loop
         if Overrides.Entries (Index).Palette = Palette then
            Color := Overrides.Entries (Index).Color;
            return True;
         end if;
      end loop;

      return False;
   end Override_Color;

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
