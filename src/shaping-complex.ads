package Shaping.Complex
  with Pure, SPARK_Mode
is
   type Arabic_Joining_Form is
     (No_Joining_Form,
      Isolated_Form,
      Initial_Form,
      Medial_Form,
      Final_Form,
      Transparent_Form);

   type Indic_Category is
     (Not_Indic,
      Indic_Consonant,
      Indic_Matra,
      Indic_Virama,
      Indic_Nukta,
      Indic_Number,
      Indic_Mark);

   type USE_Category is
     (Not_USE,
      USE_Base,
      USE_Mark,
      USE_Number,
      USE_Joiner);

   type Hangul_Category is
     (Not_Hangul,
      Hangul_L,
      Hangul_V,
      Hangul_T,
      Hangul_LV,
      Hangul_LVT);

   --  Return the Arabic joining form class for a scalar.
   --  @param Value Unicode scalar value.
   --  @return Joining form class.
   function Arabic_Form (Value : Code_Point) return Arabic_Joining_Form;

   --  Return the Indic shaping category for a scalar.
   --  @param Value Unicode scalar value.
   --  @return Indic shaping category.
   function Indic_Class (Value : Code_Point) return Indic_Category;

   --  Return the Universal Shaping Engine category for a scalar.
   --  @param Value Unicode scalar value.
   --  @return USE shaping category.
   function USE_Class (Value : Code_Point) return USE_Category;

   --  Return the Hangul shaping category for a scalar.
   --  @param Value Unicode scalar value.
   --  @return Hangul shaping category.
   function Hangul_Class (Value : Code_Point) return Hangul_Category;

   --  Return the canonical locale-neutral image for an Arabic joining form.
   --  @param Form Arabic joining form to image.
   --  @return Stable Arabic joining form name.
   function Image (Form : Arabic_Joining_Form) return String;

   --  Return the canonical locale-neutral image for an Indic category.
   --  @param Category Indic category to image.
   --  @return Stable Indic category name.
   function Image (Category : Indic_Category) return String;

   --  Return the canonical locale-neutral image for a USE category.
   --  @param Category USE category to image.
   --  @return Stable USE category name.
   function Image (Category : USE_Category) return String;

   --  Return the canonical locale-neutral image for a Hangul category.
   --  @param Category Hangul category to image.
   --  @return Stable Hangul category name.
   function Image (Category : Hangul_Category) return String;
end Shaping.Complex;
