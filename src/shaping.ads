with Interfaces;

package Shaping
  with Pure
is
   pragma Assertion_Policy (Check);

   type Byte is mod 2 ** 8
     with Size => 8;

   type Byte_Array is array (Positive range <>) of Byte
     with Pack;

   type Byte_Array_Access is access constant Byte_Array
     with Storage_Size => 0;

   type UTF_16_Code_Unit is mod 2 ** 16
     with Size => 16;

   type UTF_16_Code_Unit_Array is array (Positive range <>) of UTF_16_Code_Unit
     with Pack;

   type UTF_16_Code_Unit_Array_Access is access constant UTF_16_Code_Unit_Array
     with Storage_Size => 0;

   type UTF_32_Code_Unit is mod 2 ** 32
     with Size => 32;

   type UTF_32_Code_Unit_Array is array (Positive range <>) of UTF_32_Code_Unit
     with Pack;

   type UTF_32_Code_Unit_Array_Access is access constant UTF_32_Code_Unit_Array
     with Storage_Size => 0;

   type Code_Point is new Interfaces.Unsigned_32
     with Dynamic_Predicate =>
       Code_Point <= 16#10_FFFF#
       and then not (Code_Point in 16#D800# .. 16#DFFF#);

   type Code_Point_Array is array (Positive range <>) of Code_Point;

   type Code_Point_Array_Access is access constant Code_Point_Array
     with Storage_Size => 0;

   type Glyph_ID is new Interfaces.Unsigned_32;
   type Face_Index is new Interfaces.Unsigned_32;
   type Cluster_ID is new Interfaces.Unsigned_64;
   type Cluster_ID_Array is array (Positive range <>) of Cluster_ID;

   type Cluster_ID_Array_Access is access constant Cluster_ID_Array
     with Storage_Size => 0;

   type Source_Index is new Interfaces.Unsigned_32;
   type Byte_Count is new Interfaces.Unsigned_32;
   type Font_Offset is new Interfaces.Unsigned_32;
   type Table_Offset is new Interfaces.Unsigned_32;
   type Table_Length is new Interfaces.Unsigned_32;
   type Table_Tag is new Interfaces.Unsigned_32;
   type Lookup_Index is new Interfaces.Unsigned_16;
   type Feature_Index is new Interfaces.Unsigned_16;
   type Axis_Index is new Interfaces.Unsigned_16;
   type Palette_Index is new Interfaces.Unsigned_16;
   type Paint_Node_Index is new Interfaces.Unsigned_32;
   type Design_Units is new Interfaces.Integer_32;
   type Device_Units is new Interfaces.Integer_32;
   type Position_Value is new Interfaces.Integer_32;
   type Operation_Count is new Interfaces.Unsigned_64;
   type Recursion_Depth is new Interfaces.Unsigned_16;
   type Variation_Coordinate is new Interfaces.Integer_32;

   type Direction is
     (Left_To_Right, Right_To_Left, Top_To_Bottom, Bottom_To_Top);

   type Support_Level is
     (Dedicated, Universal, Generic_Support, Provisional, Unsupported);

   type Compatibility_Profile is
     (Portable, Strict, HarfBuzz);

   Unicode_Version : constant String := "17.0.0";
   OpenType_Version : constant String := "1.9.1";
   CLDR_Version : constant String := "48.2";
   HarfBuzz_Reference_Version : constant String := "14.2.1";

   --  Return the canonical locale-neutral image for a shaping direction.
   --  @param Value Direction to image.
   --  @return Stable direction name.
   function Image (Value : Direction) return String;

   --  Return the canonical locale-neutral image for a compatibility profile.
   --  @param Profile Compatibility profile to image.
   --  @return Stable compatibility-profile name.
   function Image (Profile : Compatibility_Profile) return String;

end Shaping;
