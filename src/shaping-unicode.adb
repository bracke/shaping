with Shaping.Generated.Unicode_Data;

package body Shaping.Unicode is
   use type Interfaces.Unsigned_32;

   function Is_Valid_Scalar (Value : Interfaces.Unsigned_32) return Boolean is
   begin
      return Value <= 16#10_FFFF#
        and then not (Value in 16#D800# .. 16#DFFF#);
   end Is_Valid_Scalar;

   function Category_Of (Value : Code_Point) return General_Category_Kind is
   begin
      return Shaping.Generated.Unicode_Data.Category_Of (Value);
   end Category_Of;

   function Canonical_Combining_Class (Value : Code_Point) return Natural is
   begin
      return Shaping.Generated.Unicode_Data.Canonical_Combining_Class (Value);
   end Canonical_Combining_Class;

   function Script_Of (Value : Code_Point) return Script_Property is
   begin
      return Shaping.Generated.Unicode_Data.Script_Of (Value);
   end Script_Of;

   function Joining_Type_Of (Value : Code_Point) return Joining_Type_Kind is
   begin
      return Shaping.Generated.Unicode_Data.Joining_Type_Of (Value);
   end Joining_Type_Of;

   function Joining_Group_Of (Value : Code_Point) return Joining_Group_Kind is
   begin
      return Shaping.Generated.Unicode_Data.Joining_Group_Of (Value);
   end Joining_Group_Of;

   function Vertical_Orientation_Of (Value : Code_Point) return Vertical_Orientation_Kind is
   begin
      return Shaping.Generated.Unicode_Data.Vertical_Orientation_Of (Value);
   end Vertical_Orientation_Of;

   function Is_Default_Ignorable (Value : Code_Point) return Boolean is
   begin
      return Shaping.Generated.Unicode_Data.Is_Default_Ignorable (Value);
   end Is_Default_Ignorable;

   function Is_Variation_Selector (Value : Code_Point) return Boolean is
   begin
      return Shaping.Generated.Unicode_Data.Is_Variation_Selector (Value);
   end Is_Variation_Selector;

   function Is_Noncharacter (Value : Code_Point) return Boolean is
   begin
      return Shaping.Generated.Unicode_Data.Is_Noncharacter (Value);
   end Is_Noncharacter;

end Shaping.Unicode;
