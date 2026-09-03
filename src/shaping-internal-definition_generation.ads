with Interfaces;
with Shaping.Internal.Definition_Semantics;
with Shaping.Internal.OpenType_Schemas;
with Shaping.Results;

package Shaping.Internal.Definition_Generation
  with Pure
is
   Max_Generated_Units : constant Positive :=
     Definition_Semantics.Max_Units;
   Max_Generated_Stable_IDs : constant Positive :=
     Definition_Semantics.Max_Stable_IDs;
   Max_Generated_Categories : constant Positive :=
     Definition_Semantics.Max_Categories;
   Max_Generated_Ranges : constant Positive :=
     Definition_Semantics.Max_Ranges;
   Max_Generated_Tables : constant Positive :=
     Definition_Semantics.Max_Tables;
   Max_Generated_Table_Fields : constant Positive :=
     Definition_Semantics.Max_Table_Fields;

   subtype Source_Span is Definition_Semantics.Source_Span;
   subtype Table_Field_Kind is Definition_Semantics.Table_Field_Kind;

   type Generation_Model is private;

   --  Lower validated semantic units into deterministic generation order.
   --  @param Source Source text backing all semantic spans.
   --  @param Units Semantic units to lower.
   --  @param Model Generation model returned on success.
   --  @return Success unless graph validation or lowering fails.
   function Lower
     (Source : not null access constant String;
      Units  : Definition_Semantics.Semantic_Unit_Array;
      Model  : out Generation_Model) return Results.Status;

   --  Return the number of generated unit plans.
   --  @param Model Generation model to inspect.
   --  @return Unit plan count.
   function Unit_Count (Model : Generation_Model) return Natural
      with SPARK_Mode;

   --  Return a generated unit's source name span.
   --  @param Model Generation model to inspect.
   --  @param Index One-based generation-order index.
   --  @return Unit name span, or zero span when Index is invalid.
   function Unit_Name_Span
     (Model : Generation_Model;
      Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the number of stable IDs in a generated unit.
   --  @param Model Generation model to inspect.
   --  @param Index One-based generation-order index.
   --  @return Stable-ID count, or zero when Index is invalid.
   function Stable_ID_Count
     (Model : Generation_Model;
      Index : Positive) return Natural
      with SPARK_Mode;

   --  Return the source span for one generated stable-ID target.
   --  @param Model Generation model to inspect.
   --  @param Unit_Index One-based generation-order unit index.
   --  @param Stable_ID_Index One-based stable-ID index in the selected unit.
   --  @return Target span, or zero span when an index is invalid.
   function Stable_ID_Target_Span
     (Model           : Generation_Model;
      Unit_Index      : Positive;
      Stable_ID_Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the source span for one generated stable-ID value.
   --  @param Model Generation model to inspect.
   --  @param Unit_Index One-based generation-order unit index.
   --  @param Stable_ID_Index One-based stable-ID index in the selected unit.
   --  @return Value span, or zero span when an index is invalid.
   function Stable_ID_Value_Span
     (Model           : Generation_Model;
      Unit_Index      : Positive;
      Stable_ID_Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the number of categories in a generated unit.
   --  @param Model Generation model to inspect.
   --  @param Index One-based generation-order index.
   --  @return Category count, or zero when Index is invalid.
   function Category_Count
     (Model : Generation_Model;
      Index : Positive) return Natural
      with SPARK_Mode;

   --  Return the source span for one generated category target.
   --  @param Model Generation model to inspect.
   --  @param Unit_Index One-based generation-order unit index.
   --  @param Category_Index One-based category index in the selected unit.
   --  @return Target span, or zero span when an index is invalid.
   function Category_Target_Span
     (Model          : Generation_Model;
      Unit_Index     : Positive;
      Category_Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the first value for one generated category range.
   --  @param Model Generation model to inspect.
   --  @param Unit_Index One-based generation-order unit index.
   --  @param Category_Index One-based category index in the selected unit.
   --  @return First value, or zero when an index is invalid.
   function Category_First_Value
     (Model          : Generation_Model;
      Unit_Index     : Positive;
      Category_Index : Positive) return Interfaces.Unsigned_32
      with SPARK_Mode;

   --  Return the last value for one generated category range.
   --  @param Model Generation model to inspect.
   --  @param Unit_Index One-based generation-order unit index.
   --  @param Category_Index One-based category index in the selected unit.
   --  @return Last value, or zero when an index is invalid.
   function Category_Last_Value
     (Model          : Generation_Model;
      Unit_Index     : Positive;
      Category_Index : Positive) return Interfaces.Unsigned_32
      with SPARK_Mode;

   --  Return the number of numeric ranges in a generated unit.
   --  @param Model Generation model to inspect.
   --  @param Index One-based generation-order index.
   --  @return Numeric range count, or zero when Index is invalid.
   function Range_Count
     (Model : Generation_Model;
      Index : Positive) return Natural
      with SPARK_Mode;

   --  Return the source span for one generated numeric range target.
   --  @param Model Generation model to inspect.
   --  @param Unit_Index One-based generation-order unit index.
   --  @param Range_Index One-based range index in the selected unit.
   --  @return Target span, or zero span when an index is invalid.
   function Range_Target_Span
     (Model       : Generation_Model;
      Unit_Index  : Positive;
      Range_Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the first value for one generated numeric range.
   --  @param Model Generation model to inspect.
   --  @param Unit_Index One-based generation-order unit index.
   --  @param Range_Index One-based range index in the selected unit.
   --  @return First value, or zero when an index is invalid.
   function Range_First_Value
     (Model       : Generation_Model;
      Unit_Index  : Positive;
      Range_Index : Positive) return Interfaces.Unsigned_32
      with SPARK_Mode;

   --  Return the last value for one generated numeric range.
   --  @param Model Generation model to inspect.
   --  @param Unit_Index One-based generation-order unit index.
   --  @param Range_Index One-based range index in the selected unit.
   --  @return Last value, or zero when an index is invalid.
   function Range_Last_Value
     (Model       : Generation_Model;
      Unit_Index  : Positive;
      Range_Index : Positive) return Interfaces.Unsigned_32
      with SPARK_Mode;

   --  Return the number of table schemas in a generated unit.
   --  @param Model Generation model to inspect.
   --  @param Index One-based generation-order index.
   --  @return Table count, or zero when Index is invalid.
   function Table_Count
     (Model : Generation_Model;
      Index : Positive) return Natural
      with SPARK_Mode;

   --  Return the source span for one generated table name.
   --  @param Model Generation model to inspect.
   --  @param Unit_Index One-based generation-order unit index.
   --  @param Table_Index One-based table index in the selected unit.
   --  @return Table name span, or zero span when an index is invalid.
   function Table_Name_Span
     (Model       : Generation_Model;
      Unit_Index  : Positive;
      Table_Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the tag for one generated table schema.
   --  @param Model Generation model to inspect.
   --  @param Unit_Index One-based generation-order unit index.
   --  @param Table_Index One-based table index in the selected unit.
   --  @return Table tag, or zero when an index is invalid.
   function Table_Tag_Value
     (Model       : Generation_Model;
      Unit_Index  : Positive;
      Table_Index : Positive) return Table_Tag
      with SPARK_Mode;

   --  Return the minimum length for one generated table schema.
   --  @param Model Generation model to inspect.
   --  @param Unit_Index One-based generation-order unit index.
   --  @param Table_Index One-based table index in the selected unit.
   --  @return Minimum table length, or zero when an index is invalid.
   function Table_Minimum_Length
     (Model       : Generation_Model;
      Unit_Index  : Positive;
      Table_Index : Positive) return Table_Length
      with SPARK_Mode;

   --  Return the number of fields for one generated table schema.
   --  @param Model Generation model to inspect.
   --  @param Unit_Index One-based generation-order unit index.
   --  @param Table_Index One-based table index in the selected unit.
   --  @return Field count, or zero when an index is invalid.
   function Table_Field_Count
     (Model       : Generation_Model;
      Unit_Index  : Positive;
      Table_Index : Positive) return Natural
      with SPARK_Mode;

private
   type Generated_Stable_ID is record
      Target : Source_Span := (First => 0, Last => 0);
      Value : Source_Span := (First => 0, Last => 0);
   end record;

   type Stable_ID_Array is array
     (Positive range 1 .. Max_Generated_Stable_IDs) of Generated_Stable_ID;

   type Generated_Range is record
      Target : Source_Span := (First => 0, Last => 0);
      First_Value : Interfaces.Unsigned_32 := 0;
      Last_Value : Interfaces.Unsigned_32 := 0;
   end record;

   type Category_Range_Array is array
     (Positive range 1 .. Max_Generated_Categories) of Generated_Range;

   type Range_Array is array
     (Positive range 1 .. Max_Generated_Ranges) of Generated_Range;

   type Generated_Table_Field is record
      Name : Source_Span := (First => 0, Last => 0);
      Kind : Table_Field_Kind := OpenType_Schemas.UInt16_Field;
      Offset : Table_Offset := 0;
      Size : Table_Length := 0;
      Stable_ID : Source_Span := (First => 0, Last => 0);
   end record;

   type Table_Field_Array is array
     (Positive range 1 .. Max_Generated_Table_Fields) of Generated_Table_Field;

   type Generated_Table is record
      Name : Source_Span := (First => 0, Last => 0);
      Tag : Table_Tag := 0;
      First_Field : Natural := 0;
      Field_Total : Natural := 0;
      Minimum : Table_Length := 0;
   end record;

   type Table_Array is array (Positive range 1 .. Max_Generated_Tables)
     of Generated_Table;

   type Unit_Plan is record
      Name : Source_Span := (First => 0, Last => 0);
      Stable_ID_Total : Natural := 0;
      Category_Total : Natural := 0;
      Range_Total : Natural := 0;
      Table_Total : Natural := 0;
      Stable_IDs : Stable_ID_Array :=
        [others => (Target => (First => 0, Last => 0),
                    Value => (First => 0, Last => 0))];
      Categories : Category_Range_Array :=
        [others => (Target => (First => 0, Last => 0),
                    First_Value => 0,
                    Last_Value => 0)];
      Ranges : Range_Array :=
        [others => (Target => (First => 0, Last => 0),
                    First_Value => 0,
                    Last_Value => 0)];
      Tables : Table_Array :=
        [others => (Name => (First => 0, Last => 0),
                    Tag => 0,
                    First_Field => 0,
                    Field_Total => 0,
                    Minimum => 0)];
      Table_Fields : Table_Field_Array :=
        [others => (Name => (First => 0, Last => 0),
                    Kind => OpenType_Schemas.UInt16_Field,
                    Offset => 0,
                    Size => 0,
                    Stable_ID => (First => 0, Last => 0))];
      Table_Field_Total : Natural := 0;
   end record;

   type Unit_Plan_Array is array (Positive range 1 .. Max_Generated_Units)
     of Unit_Plan;

   type Generation_Model is record
      Units : Unit_Plan_Array :=
        [others => (Name => (First => 0, Last => 0),
                    Stable_ID_Total => 0,
                    Category_Total => 0,
                    Range_Total => 0,
                    Table_Total => 0,
                    Stable_IDs =>
                      [others => (Target => (First => 0, Last => 0),
                                  Value => (First => 0, Last => 0))],
                    Categories =>
                      [others => (Target => (First => 0, Last => 0),
                                  First_Value => 0,
                                  Last_Value => 0)],
                    Ranges =>
                      [others => (Target => (First => 0, Last => 0),
                                  First_Value => 0,
                                  Last_Value => 0)],
                    Tables =>
                      [others => (Name => (First => 0, Last => 0),
                                  Tag => 0,
                                  First_Field => 0,
                                  Field_Total => 0,
                                  Minimum => 0)],
                    Table_Fields =>
                      [others => (Name => (First => 0, Last => 0),
                                  Kind => OpenType_Schemas.UInt16_Field,
                                  Offset => 0,
                                  Size => 0,
                                  Stable_ID => (First => 0, Last => 0))],
                    Table_Field_Total => 0)];
      Unit_Total : Natural := 0;
   end record;
end Shaping.Internal.Definition_Generation;
