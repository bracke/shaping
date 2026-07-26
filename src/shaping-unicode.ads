with Interfaces;

package Shaping.Unicode
  with Pure
is
   type General_Category_Kind is
     (Other_Category,
      Uppercase_Letter,
      Lowercase_Letter,
      Other_Letter,
      Nonspacing_Mark,
      Decimal_Number,
      Space_Separator,
      Format);

   type Script_Property is
     (Unknown_Script_Property,
      Common,
      Inherited,
      Latin,
      Greek,
      Cyrillic,
      Hebrew,
      Arabic,
      Devanagari,
      Bengali,
      Thai,
      Lao,
      Tibetan,
      Hangul);

   type Joining_Type_Kind is
     (Non_Joining,
      Right_Joining,
      Left_Joining,
      Dual_Joining,
      Join_Causing,
      Transparent_Joining);

   type Joining_Group_Kind is
     (No_Joining_Group,
      Alef_Group,
      Beh_Group,
      Dal_Group,
      Heh_Group,
      Lam_Group,
      Reh_Group,
      Yeh_Group);

   type Vertical_Orientation_Kind is
     (Upright,
      Rotated,
      Transformed_Upright,
      Transformed_Rotated);

   --  Return True when Value is a valid Unicode scalar value.
   --  @param Value Code point candidate.
   --  @return True for valid scalar values.
   function Is_Valid_Scalar (Value : Interfaces.Unsigned_32) return Boolean;

   --  Return the Unicode general category for a scalar value.
   --  @param Value Unicode scalar value.
   --  @return General category kind.
   function Category_Of (Value : Code_Point) return General_Category_Kind;

   --  Return the Unicode canonical combining class for a scalar value.
   --  @param Value Unicode scalar value.
   --  @return Canonical combining class.
   function Canonical_Combining_Class (Value : Code_Point) return Natural;

   --  Return the primary Unicode script property for a scalar value.
   --  @param Value Unicode scalar value.
   --  @return Script property.
   function Script_Of (Value : Code_Point) return Script_Property;

   --  Return the Arabic joining type for a scalar value.
   --  @param Value Unicode scalar value.
   --  @return Joining type kind.
   function Joining_Type_Of (Value : Code_Point) return Joining_Type_Kind;

   --  Return the Arabic joining group for a scalar value.
   --  @param Value Unicode scalar value.
   --  @return Joining group kind.
   function Joining_Group_Of (Value : Code_Point) return Joining_Group_Kind;

   --  Return the Unicode vertical orientation for a scalar value.
   --  @param Value Unicode scalar value.
   --  @return Vertical orientation kind.
   function Vertical_Orientation_Of (Value : Code_Point) return Vertical_Orientation_Kind;

   --  Return True when a scalar value is default ignorable.
   --  @param Value Unicode scalar value.
   --  @return True for default-ignorable values.
   function Is_Default_Ignorable (Value : Code_Point) return Boolean;

   --  Return True when a scalar value is a Unicode variation selector.
   --  @param Value Unicode scalar value.
   --  @return True for variation selectors.
   function Is_Variation_Selector (Value : Code_Point) return Boolean;

   --  Return True when a scalar value is a Unicode noncharacter.
   --  @param Value Unicode scalar value.
   --  @return True for noncharacters.
   function Is_Noncharacter (Value : Code_Point) return Boolean;
end Shaping.Unicode;
