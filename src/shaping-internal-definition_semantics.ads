with Interfaces;
with Shaping.Internal.OpenType_Schemas;
with Shaping.Internal.Definition_Parser;
with Shaping.Results;

package Shaping.Internal.Definition_Semantics
  with Pure
is
   Max_Units : constant Positive := 32;
   Max_Stable_IDs : constant Positive := Definition_Parser.Max_Stable_IDs;
   Max_Categories : constant Positive := Definition_Parser.Max_Categories;
   Max_Ranges : constant Positive := Definition_Parser.Max_Ranges;
   Max_Tables : constant Positive := Definition_Parser.Max_Tables;
   Max_Table_Fields : constant Positive := Definition_Parser.Max_Table_Fields;

   subtype Source_Span is Definition_Parser.Source_Span;
   subtype Table_Field_Kind is OpenType_Schemas.Field_Kind;

   type Semantic_Unit is private;

   type Semantic_Unit_Array is array (Positive range <>) of Semantic_Unit;

   --  Validate one parsed Shaping-DSL unit into a semantic model fragment.
   --  @param Source Source text backing Parsed spans.
   --  @param Unit_Name Source span naming this source unit.
   --  @param Parsed Parsed unit to validate.
   --  @param Semantic Validated semantic unit returned on success.
   --  @return Success unless semantic validation fails.
   function Validate_Unit
     (Source    : not null access constant String;
      Unit_Name : Source_Span;
      Parsed    : Definition_Parser.Parsed_Unit;
      Semantic  : out Semantic_Unit) return Results.Status;

   --  Return an empty invalid semantic unit for failed bounded accessors.
   --  @return Empty semantic unit.
   function Empty_Unit return Semantic_Unit;

   --  Validate that semantic unit dependencies form a closed acyclic graph.
   --  @param Source Source text backing all semantic spans.
   --  @param Units Semantic units to validate.
   --  @return Success unless a dependency is unknown or a cycle is detected.
   function Validate_Dependency_Graph
     (Source : not null access constant String;
      Units  : Semantic_Unit_Array) return Results.Status;

   --  Return the source span naming this semantic unit.
   --  @param Unit Semantic unit to inspect.
   --  @return Unit name source span.
   function Unit_Name_Span (Unit : Semantic_Unit) return Source_Span
      with SPARK_Mode;

   --  Return the number of validated dependencies.
   --  @param Unit Semantic unit to inspect.
   --  @return Dependency count.
   function Dependency_Count (Unit : Semantic_Unit) return Natural
      with SPARK_Mode;

   --  Return one validated dependency source span.
   --  @param Unit Semantic unit to inspect.
   --  @param Index One-based dependency index.
   --  @return Dependency span, or zero span when Index is invalid.
   function Dependency_Span
     (Unit  : Semantic_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the number of validated stable IDs.
   --  @param Unit Semantic unit to inspect.
   --  @return Stable-ID count.
   function Stable_ID_Count (Unit : Semantic_Unit) return Natural
      with SPARK_Mode;

   --  Return the source span for one validated stable-ID target.
   --  @param Unit Semantic unit to inspect.
   --  @param Index One-based stable-ID index.
   --  @return Target span, or zero span when Index is invalid.
   function Stable_ID_Target_Span
     (Unit  : Semantic_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the source span for one validated stable-ID value.
   --  @param Unit Semantic unit to inspect.
   --  @param Index One-based stable-ID index.
   --  @return Value span, or zero span when Index is invalid.
   function Stable_ID_Value_Span
     (Unit  : Semantic_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the number of validated categories.
   --  @param Unit Semantic unit to inspect.
   --  @return Category count.
   function Category_Count (Unit : Semantic_Unit) return Natural
      with SPARK_Mode;

   --  Return the source span for one validated category target.
   --  @param Unit Semantic unit to inspect.
   --  @param Index One-based category index.
   --  @return Target span, or zero span when Index is invalid.
   function Category_Target_Span
     (Unit  : Semantic_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the first value for one validated category.
   --  @param Unit Semantic unit to inspect.
   --  @param Index One-based category index.
   --  @return First value, or zero when Index is invalid.
   function Category_First_Value
     (Unit  : Semantic_Unit;
      Index : Positive) return Interfaces.Unsigned_32
      with SPARK_Mode;

   --  Return the last value for one validated category.
   --  @param Unit Semantic unit to inspect.
   --  @param Index One-based category index.
   --  @return Last value, or zero when Index is invalid.
   function Category_Last_Value
     (Unit  : Semantic_Unit;
      Index : Positive) return Interfaces.Unsigned_32
      with SPARK_Mode;

   --  Return the number of validated numeric ranges.
   --  @param Unit Semantic unit to inspect.
   --  @return Numeric range count.
   function Range_Count (Unit : Semantic_Unit) return Natural
      with SPARK_Mode;

   --  Return the source span for one validated numeric range target.
   --  @param Unit Semantic unit to inspect.
   --  @param Index One-based range index.
   --  @return Target span, or zero span when Index is invalid.
   function Range_Target_Span
     (Unit  : Semantic_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the first value for one validated numeric range.
   --  @param Unit Semantic unit to inspect.
   --  @param Index One-based range index.
   --  @return First value, or zero when Index is invalid.
   function Range_First_Value
     (Unit  : Semantic_Unit;
      Index : Positive) return Interfaces.Unsigned_32
      with SPARK_Mode;

   --  Return the last value for one validated numeric range.
   --  @param Unit Semantic unit to inspect.
   --  @param Index One-based range index.
   --  @return Last value, or zero when Index is invalid.
   function Range_Last_Value
     (Unit  : Semantic_Unit;
      Index : Positive) return Interfaces.Unsigned_32
      with SPARK_Mode;

   --  Return the number of validated table schemas.
   --  @param Unit Semantic unit to inspect.
   --  @return Table schema count.
   function Table_Count (Unit : Semantic_Unit) return Natural
      with SPARK_Mode;

   --  Return one validated table name span.
   --  @param Unit Semantic unit to inspect.
   --  @param Index One-based table index.
   --  @return Table name span, or zero span when Index is invalid.
   function Table_Name_Span
     (Unit  : Semantic_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return one validated table tag.
   --  @param Unit Semantic unit to inspect.
   --  @param Index One-based table index.
   --  @return Table tag, or zero when Index is invalid.
   function Table_Tag_Value
     (Unit  : Semantic_Unit;
      Index : Positive) return Table_Tag
      with SPARK_Mode;

   --  Return one validated table minimum byte length.
   --  @param Unit Semantic unit to inspect.
   --  @param Index One-based table index.
   --  @return Minimum byte length, or zero when Index is invalid.
   function Table_Minimum_Length
     (Unit  : Semantic_Unit;
      Index : Positive) return Table_Length
      with SPARK_Mode;

   --  Return the number of fields in one validated table schema.
   --  @param Unit Semantic unit to inspect.
   --  @param Table_Index One-based table index.
   --  @return Field count, or zero when Table_Index is invalid.
   function Table_Field_Count
     (Unit        : Semantic_Unit;
      Table_Index : Positive) return Natural
      with SPARK_Mode;

   --  Return one validated table-field name span.
   --  @param Unit Semantic unit to inspect.
   --  @param Table_Index One-based table index.
   --  @param Field_Index One-based field index.
   --  @return Field name span, or zero span when indexes are invalid.
   function Table_Field_Name_Span
     (Unit        : Semantic_Unit;
      Table_Index : Positive;
      Field_Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return one validated table-field kind.
   --  @param Unit Semantic unit to inspect.
   --  @param Table_Index One-based table index.
   --  @param Field_Index One-based field index.
   --  @return Field kind, or UInt16_Field when indexes are invalid.
   function Table_Field_Kind_Value
     (Unit        : Semantic_Unit;
      Table_Index : Positive;
      Field_Index : Positive) return Table_Field_Kind
      with SPARK_Mode;

   --  Return one validated table-field offset.
   --  @param Unit Semantic unit to inspect.
   --  @param Table_Index One-based table index.
   --  @param Field_Index One-based field index.
   --  @return Field offset, or zero when indexes are invalid.
   function Table_Field_Offset_Value
     (Unit        : Semantic_Unit;
      Table_Index : Positive;
      Field_Index : Positive) return Table_Offset
      with SPARK_Mode;

   --  Return one validated table-field stable-ID span.
   --  @param Unit Semantic unit to inspect.
   --  @param Table_Index One-based table index.
   --  @param Field_Index One-based field index.
   --  @return Field stable-ID span, or zero span when indexes are invalid.
   function Table_Field_ID_Span
     (Unit        : Semantic_Unit;
      Table_Index : Positive;
      Field_Index : Positive) return Source_Span
      with SPARK_Mode;

private
   type Dependency_Array is array
     (Positive range 1 .. Definition_Parser.Max_Dependencies) of Source_Span;

   type Semantic_Stable_ID is record
      Target : Source_Span := (First => 0, Last => 0);
      Value : Source_Span := (First => 0, Last => 0);
   end record;

   type Stable_ID_Array is array
     (Positive range 1 .. Definition_Parser.Max_Stable_IDs) of Semantic_Stable_ID;

   type Semantic_Range is record
      Target : Source_Span := (First => 0, Last => 0);
      First_Value : Interfaces.Unsigned_32 := 0;
      Last_Value : Interfaces.Unsigned_32 := 0;
   end record;

   type Range_Array is array (Positive range 1 .. Definition_Parser.Max_Ranges)
     of Semantic_Range;

   type Category_Array is array
     (Positive range 1 .. Definition_Parser.Max_Categories) of Semantic_Range;

   type Semantic_Table_Field is record
      Name : Source_Span := (First => 0, Last => 0);
      Kind : Table_Field_Kind := OpenType_Schemas.UInt16_Field;
      Offset : Table_Offset := 0;
      Size : Table_Length := 0;
      Stable_ID : Source_Span := (First => 0, Last => 0);
   end record;

   type Table_Field_Array is array
     (Positive range 1 .. Definition_Parser.Max_Table_Fields) of Semantic_Table_Field;

   type Semantic_Table is record
      Name : Source_Span := (First => 0, Last => 0);
      Tag : Table_Tag := 0;
      First_Field : Natural := 0;
      Field_Total : Natural := 0;
      Minimum : Table_Length := 0;
   end record;

   type Table_Array is array (Positive range 1 .. Definition_Parser.Max_Tables)
     of Semantic_Table;

   type Semantic_Unit is record
      Name : Source_Span := (First => 0, Last => 0);
      Dependencies : Dependency_Array := [others => (First => 0, Last => 0)];
      Dependency_Total : Natural := 0;
      Stable_IDs : Stable_ID_Array :=
        [others => (Target => (First => 0, Last => 0),
                    Value => (First => 0, Last => 0))];
      Stable_ID_Total : Natural := 0;
      Ranges : Range_Array :=
        [others => (Target => (First => 0, Last => 0),
                    First_Value => 0,
                    Last_Value => 0)];
      Range_Total : Natural := 0;
      Categories : Category_Array :=
        [others => (Target => (First => 0, Last => 0),
                    First_Value => 0,
                    Last_Value => 0)];
      Category_Total : Natural := 0;
      Tables : Table_Array :=
        [others => (Name => (First => 0, Last => 0),
                    Tag => 0,
                    First_Field => 0,
                    Field_Total => 0,
                    Minimum => 0)];
      Table_Total : Natural := 0;
      Table_Fields : Table_Field_Array :=
        [others => (Name => (First => 0, Last => 0),
                    Kind => OpenType_Schemas.UInt16_Field,
                    Offset => 0,
                    Size => 0,
                    Stable_ID => (First => 0, Last => 0))];
      Table_Field_Total : Natural := 0;
   end record;
end Shaping.Internal.Definition_Semantics;
