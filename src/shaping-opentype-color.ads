with Interfaces;
with Shaping.OpenType.Names;
with Shaping.Results;
with Shaping.Tags;

package Shaping.OpenType.Color
  with Pure, SPARK_Mode
is
   type Color_Format is
     (COLR_V0, COLR_V1, CPAL, CBDT_CBLC, Sbix, SVG);

   type Color_Extend_Mode is (Extend_Pad, Extend_Repeat, Extend_Reflect);

   Foreground_Palette_Entry : constant Palette_Index := Palette_Index'Last;
   Max_Palette_Override_Entries : constant Positive := 256;

   type Palette_Color is record
      Red : Byte := 0;
      Green : Byte := 0;
      Blue : Byte := 0;
      Alpha : Byte := 0;
   end record;

   Default_Foreground_Color : constant Palette_Color :=
     (Red => 0, Green => 0, Blue => 0, Alpha => 16#FF#);

   type Palette_Overrides is private;

   No_Palette_Label : constant Shaping.OpenType.Names.Name_ID := 16#FFFF#;

   type Palette_Metadata is record
      Type_Flags : Interfaces.Unsigned_32 := 0;
      Label : Shaping.OpenType.Names.Name_ID := No_Palette_Label;
   end record;

   type Variable_Value is record
      Base_Value : Position_Value := 0;
      Delta_Set_Outer_Index : Natural := 0;
      Delta_Set_Inner_Index : Natural := 0;
      Has_Variation : Boolean := False;
   end record;

   type COLR_V0_Layer is record
      Glyph : Glyph_ID := 0;
      Palette : Palette_Index := Foreground_Palette_Entry;
   end record;

   type Color_Stop is record
      Offset : Variable_Value := (Base_Value => 0,
                                  Delta_Set_Outer_Index => 0,
                                  Delta_Set_Inner_Index => 0,
                                  Has_Variation => False);
      Palette : Palette_Index := Foreground_Palette_Entry;
      Alpha : Interfaces.Unsigned_16 := 0;
      Alpha_Variation : Variable_Value := (Base_Value => 0,
                                           Delta_Set_Outer_Index => 0,
                                           Delta_Set_Inner_Index => 0,
                                           Has_Variation => False);
   end record;

   type Clip_Box is record
      First_Glyph : Glyph_ID := 0;
      Last_Glyph : Glyph_ID := 0;
      X_Min : Variable_Value := (Base_Value => 0,
                                 Delta_Set_Outer_Index => 0,
                                 Delta_Set_Inner_Index => 0,
                                 Has_Variation => False);
      Y_Min : Variable_Value := (Base_Value => 0,
                                 Delta_Set_Outer_Index => 0,
                                 Delta_Set_Inner_Index => 0,
                                 Has_Variation => False);
      X_Max : Variable_Value := (Base_Value => 0,
                                 Delta_Set_Outer_Index => 0,
                                 Delta_Set_Inner_Index => 0,
                                 Has_Variation => False);
      Y_Max : Variable_Value := (Base_Value => 0,
                                 Delta_Set_Outer_Index => 0,
                                 Delta_Set_Inner_Index => 0,
                                 Has_Variation => False);
   end record;

   type COLR_V1_Variation_Directory is record
      Delta_Set_Index_Map_Offset : Table_Offset := 0;
      Item_Variation_Store_Offset : Table_Offset := 0;
   end record;

   type Paint_Kind is
     (Paint_None,
      Paint_Layers,
      Paint_Solid,
      Paint_Linear_Gradient,
      Paint_Radial_Gradient,
      Paint_Sweep_Gradient,
      Paint_Transform,
      Paint_Translate,
      Paint_Scale,
      Paint_Rotate,
      Paint_Skew,
      Paint_Composite,
      Paint_Glyph,
      Paint_Color_Glyph);

   type Paint_Node is record
      Kind : Paint_Kind := Paint_None;
      Glyph : Glyph_ID := 0;
      Palette : Palette_Index := Foreground_Palette_Entry;
      Child : Paint_Node_Index := 0;
      Backdrop : Paint_Node_Index := 0;
      Composite_Mode : Natural := 0;
      First_Layer : Natural := 0;
      Layer_Count : Natural := 0;
      Extend_Mode : Color_Extend_Mode := Extend_Pad;
      First_Color_Stop : Natural := 0;
      Color_Stop_Count : Natural := 0;
      Alpha : Interfaces.Unsigned_16 := 0;
      Alpha_Variation : Variable_Value := (Base_Value => 0,
                                           Delta_Set_Outer_Index => 0,
                                           Delta_Set_Inner_Index => 0,
                                           Has_Variation => False);
      Transform_XX : Variable_Value := (Base_Value => 0,
                                        Delta_Set_Outer_Index => 0,
                                        Delta_Set_Inner_Index => 0,
                                        Has_Variation => False);
      Transform_YX : Variable_Value := (Base_Value => 0,
                                        Delta_Set_Outer_Index => 0,
                                        Delta_Set_Inner_Index => 0,
                                        Has_Variation => False);
      Transform_XY : Variable_Value := (Base_Value => 0,
                                        Delta_Set_Outer_Index => 0,
                                        Delta_Set_Inner_Index => 0,
                                        Has_Variation => False);
      Transform_YY : Variable_Value := (Base_Value => 0,
                                        Delta_Set_Outer_Index => 0,
                                        Delta_Set_Inner_Index => 0,
                                        Has_Variation => False);
      Transform_DX : Variable_Value := (Base_Value => 0,
                                        Delta_Set_Outer_Index => 0,
                                        Delta_Set_Inner_Index => 0,
                                        Has_Variation => False);
      Transform_DY : Variable_Value := (Base_Value => 0,
                                        Delta_Set_Outer_Index => 0,
                                        Delta_Set_Inner_Index => 0,
                                        Has_Variation => False);
      Gradient_X0 : Variable_Value := (Base_Value => 0,
                                       Delta_Set_Outer_Index => 0,
                                       Delta_Set_Inner_Index => 0,
                                       Has_Variation => False);
      Gradient_Y0 : Variable_Value := (Base_Value => 0,
                                       Delta_Set_Outer_Index => 0,
                                       Delta_Set_Inner_Index => 0,
                                       Has_Variation => False);
      Gradient_X1 : Variable_Value := (Base_Value => 0,
                                       Delta_Set_Outer_Index => 0,
                                       Delta_Set_Inner_Index => 0,
                                       Has_Variation => False);
      Gradient_Y1 : Variable_Value := (Base_Value => 0,
                                       Delta_Set_Outer_Index => 0,
                                       Delta_Set_Inner_Index => 0,
                                       Has_Variation => False);
      Gradient_X2 : Variable_Value := (Base_Value => 0,
                                       Delta_Set_Outer_Index => 0,
                                       Delta_Set_Inner_Index => 0,
                                       Has_Variation => False);
      Gradient_Y2 : Variable_Value := (Base_Value => 0,
                                       Delta_Set_Outer_Index => 0,
                                       Delta_Set_Inner_Index => 0,
                                       Has_Variation => False);
      Gradient_R0 : Variable_Value := (Base_Value => 0,
                                       Delta_Set_Outer_Index => 0,
                                       Delta_Set_Inner_Index => 0,
                                       Has_Variation => False);
      Gradient_R1 : Variable_Value := (Base_Value => 0,
                                       Delta_Set_Outer_Index => 0,
                                       Delta_Set_Inner_Index => 0,
                                       Has_Variation => False);
      Gradient_Start_Angle : Variable_Value := (Base_Value => 0,
                                                Delta_Set_Outer_Index => 0,
                                                Delta_Set_Inner_Index => 0,
                                                Has_Variation => False);
      Gradient_End_Angle : Variable_Value := (Base_Value => 0,
                                              Delta_Set_Outer_Index => 0,
                                              Delta_Set_Inner_Index => 0,
                                              Has_Variation => False);
      Translate_X : Variable_Value := (Base_Value => 0,
                                       Delta_Set_Outer_Index => 0,
                                       Delta_Set_Inner_Index => 0,
                                       Has_Variation => False);
      Translate_Y : Variable_Value := (Base_Value => 0,
                                       Delta_Set_Outer_Index => 0,
                                       Delta_Set_Inner_Index => 0,
                                       Has_Variation => False);
      Scale_X : Variable_Value := (Base_Value => 0,
                                   Delta_Set_Outer_Index => 0,
                                   Delta_Set_Inner_Index => 0,
                                   Has_Variation => False);
      Scale_Y : Variable_Value := (Base_Value => 0,
                                   Delta_Set_Outer_Index => 0,
                                   Delta_Set_Inner_Index => 0,
                                   Has_Variation => False);
      Scale_Center_X : Variable_Value := (Base_Value => 0,
                                          Delta_Set_Outer_Index => 0,
                                          Delta_Set_Inner_Index => 0,
                                          Has_Variation => False);
      Scale_Center_Y : Variable_Value := (Base_Value => 0,
                                          Delta_Set_Outer_Index => 0,
                                          Delta_Set_Inner_Index => 0,
                                          Has_Variation => False);
      Rotate_Angle : Variable_Value := (Base_Value => 0,
                                        Delta_Set_Outer_Index => 0,
                                        Delta_Set_Inner_Index => 0,
                                        Has_Variation => False);
      Rotate_Center_X : Variable_Value := (Base_Value => 0,
                                           Delta_Set_Outer_Index => 0,
                                           Delta_Set_Inner_Index => 0,
                                           Has_Variation => False);
      Rotate_Center_Y : Variable_Value := (Base_Value => 0,
                                           Delta_Set_Outer_Index => 0,
                                           Delta_Set_Inner_Index => 0,
                                           Has_Variation => False);
      Skew_X_Angle : Variable_Value := (Base_Value => 0,
                                        Delta_Set_Outer_Index => 0,
                                        Delta_Set_Inner_Index => 0,
                                        Has_Variation => False);
      Skew_Y_Angle : Variable_Value := (Base_Value => 0,
                                        Delta_Set_Outer_Index => 0,
                                        Delta_Set_Inner_Index => 0,
                                        Has_Variation => False);
      Skew_Center_X : Variable_Value := (Base_Value => 0,
                                         Delta_Set_Outer_Index => 0,
                                         Delta_Set_Inner_Index => 0,
                                         Has_Variation => False);
      Skew_Center_Y : Variable_Value := (Base_Value => 0,
                                         Delta_Set_Outer_Index => 0,
                                         Delta_Set_Inner_Index => 0,
                                         Has_Variation => False);
   end record;

   type SVG_Document_Range is record
      First_Glyph : Glyph_ID := 0;
      Last_Glyph : Glyph_ID := 0;
      Offset : Table_Offset := 0;
      Length : Table_Length := 0;
   end record;

   type Bitmap_Strike is record
      First_Glyph : Glyph_ID := 0;
      Last_Glyph : Glyph_ID := 0;
      Pixels_Per_Em_X : Natural := 0;
      Pixels_Per_Em_Y : Natural := 0;
      Pixels_Per_Inch : Natural := 0;
      Glyph_Count : Natural := 0;
      Bit_Depth : Natural := 0;
      Flags : Natural := 0;
   end record;

   type Bitmap_Payload_Range is record
      Offset : Table_Offset := 0;
      Length : Table_Length := 0;
   end record;

   type Bitmap_Glyph_Record is record
      Glyph : Glyph_ID := 0;
      X_Offset : Position_Value := 0;
      Y_Offset : Position_Value := 0;
      Graphic_Type : Tags.Table_Tag := Tags.Table_Tag (Tags.Make (' ', ' ', ' ', ' '));
      Payload : Bitmap_Payload_Range := (Offset => 0, Length => 0);
   end record;

   type Paint_Visitor is limited interface;

   --  Visit one validated COLR v1 paint node.
   --  @param Visitor Visitor object receiving paint nodes.
   --  @param Paint_Index One-based paint node index.
   --  @param Paint Validated paint node.
   --  @param Continue Set False by the visitor to stop traversal successfully.
   procedure Visit
     (Visitor     : in out Paint_Visitor;
      Paint_Index : Paint_Node_Index;
      Paint       : Paint_Node;
      Continue    : in out Boolean) is abstract;

   --  Return whether a palette index denotes application foreground color.
   --  @param Palette Palette index to inspect.
   --  @return True for the foreground sentinel.
   function Is_Foreground (Palette : Palette_Index) return Boolean;

   --  Return an empty immutable palette override set with the default foreground.
   --  @return Empty override set.
   function Default_Palette_Overrides return Palette_Overrides;

   --  Return a copy with a new application foreground color.
   --  @param Overrides Source override set.
   --  @param Color Application foreground color.
   --  @return Updated override set.
   function With_Foreground
     (Overrides : Palette_Overrides;
      Color     : Palette_Color) return Palette_Overrides;

   --  Return the application foreground color for an override set.
   --  @param Overrides Override set to inspect.
   --  @return Application foreground color.
   function Foreground_Color (Overrides : Palette_Overrides) return Palette_Color;

   --  Return a copy with one palette-entry override.
   --  @param Overrides Source override set.
   --  @param Palette Palette entry to override. The foreground sentinel is invalid.
   --  @param Color Replacement palette color.
   --  @param Updated Updated override set when successful.
   --  @return Success unless Palette is the foreground sentinel or capacity is exhausted.
   function With_Override
     (Overrides : Palette_Overrides;
      Palette   : Palette_Index;
      Color     : Palette_Color;
      Updated   : out Palette_Overrides) return Results.Status
      with SPARK_Mode => Off;

   --  Return whether a palette entry has an override color.
   --  @param Overrides Override set to inspect.
   --  @param Palette Palette entry to inspect.
   --  @return True when Palette has an explicit override.
   function Has_Override
     (Overrides : Palette_Overrides;
      Palette   : Palette_Index) return Boolean;

   --  Return a palette-entry override color.
   --  @param Overrides Override set to inspect.
   --  @param Palette Palette entry to inspect.
   --  @param Color Override color when present.
   --  @return True when Palette has an explicit override.
   function Override_Color
     (Overrides : Palette_Overrides;
      Palette   : Palette_Index;
      Color     : out Palette_Color) return Boolean
      with SPARK_Mode => Off;

   --  Return a zero variable-aware value with no variation index.
   --  @return Zero variable value.
   function Zero_Variable_Value return Variable_Value;

   --  Return whether a variable value references a variation delta-set index.
   --  @param Value Variable value to inspect.
   --  @return True when Value carries a delta-set index.
   function Has_Variation_Index (Value : Variable_Value) return Boolean;

   --  Return the canonical locale-neutral image for a color format.
   --  @param Format Color format to image.
   --  @return Stable color format name.
   function Image (Format : Color_Format) return String;

   --  Return the canonical locale-neutral image for a COLR paint kind.
   --  @param Kind Paint kind to image.
   --  @return Stable paint kind name.
   function Image (Kind : Paint_Kind) return String;

   --  Return the canonical locale-neutral image for a color-line extend mode.
   --  @param Mode Extend mode to image.
   --  @return Stable extend-mode name.
   function Image (Mode : Color_Extend_Mode) return String;

private
   type Palette_Override_Entry is record
      Palette : Palette_Index := 0;
      Color : Palette_Color := (Red => 0, Green => 0, Blue => 0, Alpha => 0);
   end record;

   type Palette_Override_Array is
     array (Positive range 1 .. Max_Palette_Override_Entries) of Palette_Override_Entry;

   type Palette_Overrides is record
      Foreground : Palette_Color := Default_Foreground_Color;
      Count : Natural range 0 .. Max_Palette_Override_Entries := 0;
      Entries : Palette_Override_Array := [others => <>];
   end record;
end Shaping.OpenType.Color;
