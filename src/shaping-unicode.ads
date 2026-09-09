with Interfaces;
with Shaping.Results;

package Shaping.Unicode
  with Pure, SPARK_Mode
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

   --  Return the canonical locale-neutral image for a Unicode general category.
   --  @param Kind General category to image.
   --  @return Stable general-category name.
   function Image (Kind : General_Category_Kind) return String;

   --  Return the canonical locale-neutral image for a Unicode script property.
   --  @param Script Script property to image.
   --  @return Stable script-property name.
   function Image (Script : Script_Property) return String;

   --  Return the canonical locale-neutral image for a Unicode joining type.
   --  @param Kind Joining type to image.
   --  @return Stable joining-type name.
   function Image (Kind : Joining_Type_Kind) return String;

   --  Return the canonical locale-neutral image for a Unicode joining group.
   --  @param Kind Joining group to image.
   --  @return Stable joining-group name.
   function Image (Kind : Joining_Group_Kind) return String;

   --  Return the canonical locale-neutral image for a Unicode vertical orientation.
   --  @param Kind Vertical orientation to image.
   --  @return Stable vertical-orientation name.
   function Image (Kind : Vertical_Orientation_Kind) return String;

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

   --  Return True when a scalar starts a canonical combining sequence.
   --  @param Value Unicode scalar value.
   --  @return True when the canonical combining class is zero.
   function Is_Normalization_Starter (Value : Code_Point) return Boolean;

   --  Reorder combining marks into canonical combining-class order in place.
   --  @param Text Caller-owned scalar buffer to reorder.
   procedure Reorder_Canonical (Text : in out Code_Point_Array);

   --  Return the canonical decomposition mapping length for a scalar value.
   --  @param Value Unicode scalar value.
   --  @return Decomposition length, or zero when no mapping exists.
   function Decomposition_Length (Value : Code_Point) return Natural;

   --  Return one scalar from a canonical decomposition mapping.
   --  @param Value Unicode scalar value.
   --  @param Index One-based decomposition scalar index.
   --  @return Decomposition scalar, or zero when no item exists.
   function Decomposition_Code
     (Value : Code_Point;
      Index : Positive) return Code_Point;

   --  Decompose one scalar canonically into caller-provided storage.
   --  @param Value Unicode scalar value.
   --  @param Output Caller-owned scalar storage.
   --  @param Written Number of scalars written on success.
   --  @param Required Required scalar capacity.
   --  @return Success unless Output capacity is insufficient.
   function Decompose_Canonical
     (Value    : Code_Point;
      Output   : in out Code_Point_Array;
      Written  : out Natural;
      Required : out Natural) return Results.Status
      with SPARK_Mode => Off;

   --  SPARK-compatible canonical decomposition entry point.
   procedure Decompose_Canonical_Checked
     (Value    : Code_Point;
      Output   : in out Code_Point_Array;
      Written  : out Natural;
      Required : out Natural;
      Status   : out Results.Status);

   --  Canonically decompose a scalar run into caller-provided storage.
   --  @param Input Input scalar run.
   --  @param Output Caller-owned scalar storage.
   --  @param Written Number of scalars written on success.
   --  @param Required Required scalar capacity.
   --  @return Success unless Output capacity is insufficient.
   function Decompose_Canonical_Run
     (Input    : Code_Point_Array;
      Output   : in out Code_Point_Array;
      Written  : out Natural;
      Required : out Natural) return Results.Status
      with SPARK_Mode => Off;

   --  SPARK-compatible canonical run decomposition entry point.
   procedure Decompose_Canonical_Run_Checked
     (Input    : Code_Point_Array;
      Output   : in out Code_Point_Array;
      Written  : out Natural;
      Required : out Natural;
      Status   : out Results.Status);

   --  Compose one canonical scalar pair.
   --  @param First First scalar in the canonical pair.
   --  @param Second Second scalar in the canonical pair.
   --  @param Composed Composed scalar returned on success.
   --  @return True when the pair composes.
   function Compose
     (First    : Code_Point;
      Second   : Code_Point;
      Composed : out Code_Point) return Boolean
      with SPARK_Mode => Off;

   --  SPARK-compatible canonical pair composition entry point.
   procedure Compose_Checked
     (First    : Code_Point;
      Second   : Code_Point;
      Composed : out Code_Point;
      Found    : out Boolean);

   --  Canonically compose a decomposed scalar run into caller-provided storage.
   --  @param Input Input scalar run in canonical order.
   --  @param Output Caller-owned scalar storage.
   --  @param Written Number of scalars written on success.
   --  @param Required Required scalar capacity.
   --  @return Success unless Output capacity is insufficient.
   function Compose_Canonical_Run
     (Input    : Code_Point_Array;
      Output   : in out Code_Point_Array;
      Written  : out Natural;
      Required : out Natural) return Results.Status
      with SPARK_Mode => Off;

   --  SPARK-compatible canonical run composition entry point.
   procedure Compose_Canonical_Run_Checked
     (Input    : Code_Point_Array;
      Output   : in out Code_Point_Array;
      Written  : out Natural;
      Required : out Natural;
      Status   : out Results.Status);

   --  Return True when a scalar is a precomposed Hangul syllable.
   --  @param Value Unicode scalar value.
   --  @return True for Hangul syllables in U+AC00..U+D7A3.
   function Is_Hangul_Syllable (Value : Code_Point) return Boolean;

   --  Decompose one precomposed Hangul syllable algorithmically.
   --  @param Value Unicode scalar value.
   --  @param First First decomposed scalar, or Value when not Hangul.
   --  @param Second Second decomposed scalar, or NUL when not present.
   --  @param Third Third decomposed scalar, or NUL when not present.
   --  @param Length Number of decomposed scalars.
   procedure Decompose_Hangul
     (Value  : Code_Point;
      First  : out Code_Point;
      Second : out Code_Point;
      Third  : out Code_Point;
      Length : out Natural);

   --  Compose one algorithmic Hangul sequence.
   --  @param First Leading Jamo or LV syllable.
   --  @param Second Vowel Jamo or trailing Jamo.
   --  @param Composed Composed Hangul syllable returned on success.
   --  @return True when First and Second compose.
   function Compose_Hangul
     (First    : Code_Point;
      Second   : Code_Point;
      Composed : out Code_Point) return Boolean
      with SPARK_Mode => Off;

   --  SPARK-compatible Hangul composition entry point.
   procedure Compose_Hangul_Checked
     (First    : Code_Point;
      Second   : Code_Point;
      Composed : out Code_Point;
      Found    : out Boolean);
end Shaping.Unicode;
