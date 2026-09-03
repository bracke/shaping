with Shaping.Internal.Definition_Lexer;
with Shaping.Results;

package Shaping.Internal.Definition_Parser
  with Pure
is
   Max_Dependencies : constant Positive := 32;
   Max_Stable_IDs : constant Positive := 128;
   Max_Ranges : constant Positive := 128;
   Max_Categories : constant Positive := 128;
   Max_Tables : constant Positive := 32;
   Max_Table_Fields : constant Positive := 256;
   Max_Comments : constant Positive := 256;

   subtype Source_Span is Definition_Lexer.Source_Span;

   type Parsed_Unit is private;

   --  Parse a Shaping-DSL source unit into a span-preserving parsed model.
   --  @param Source Source text to parse.
   --  @param Unit Parsed model returned on success.
   --  @return Success unless syntax is invalid or fixed parsed-model capacity is exceeded.
   function Parse
     (Source : not null access constant String;
      Unit   : out Parsed_Unit) return Results.Status;

   --  Return the number of explicit with dependencies.
   --  @param Unit Parsed unit to inspect.
   --  @return Dependency count.
   function Dependency_Count (Unit : Parsed_Unit) return Natural
      with SPARK_Mode;

   --  Return the source span for one explicit dependency.
   --  @param Unit Parsed unit to inspect.
   --  @param Index One-based dependency index.
   --  @return Dependency source span, or a zero span when Index is invalid.
   function Dependency_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the number of preserved comments.
   --  @param Unit Parsed unit to inspect.
   --  @return Preserved comment count.
   function Comment_Count (Unit : Parsed_Unit) return Natural
      with SPARK_Mode;

   --  Return the source span for one preserved comment.
   --  @param Unit Parsed unit to inspect.
   --  @param Index One-based comment index.
   --  @return Comment source span, or a zero span when Index is invalid.
   function Comment_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the number of parsed stable-ID declarations.
   --  @param Unit Parsed unit to inspect.
   --  @return Stable-ID declaration count.
   function Stable_ID_Count (Unit : Parsed_Unit) return Natural
      with SPARK_Mode;

   --  Return the source span for one stable-ID declaration target.
   --  @param Unit Parsed unit to inspect.
   --  @param Index One-based stable-ID declaration index.
   --  @return Target source span, or a zero span when Index is invalid.
   function Stable_ID_Target_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the source span for one stable identifier value.
   --  @param Unit Parsed unit to inspect.
   --  @param Index One-based stable-ID declaration index.
   --  @return Stable identifier source span, or a zero span when Index is invalid.
   function Stable_ID_Value_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the number of parsed category declarations.
   --  @param Unit Parsed unit to inspect.
   --  @return Category declaration count.
   function Category_Count (Unit : Parsed_Unit) return Natural
      with SPARK_Mode;

   --  Return the source span for one category declaration target.
   --  @param Unit Parsed unit to inspect.
   --  @param Index One-based category declaration index.
   --  @return Target source span, or a zero span when Index is invalid.
   function Category_Target_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the first numeric literal span for one category declaration.
   --  @param Unit Parsed unit to inspect.
   --  @param Index One-based category declaration index.
   --  @return First numeric literal span, or a zero span when Index is invalid.
   function Category_First_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the last numeric literal span for one category declaration.
   --  @param Unit Parsed unit to inspect.
   --  @param Index One-based category declaration index.
   --  @return Last numeric literal span, or a zero span when Index is invalid.
   function Category_Last_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the number of parsed numeric range declarations.
   --  @param Unit Parsed unit to inspect.
   --  @return Numeric range declaration count.
   function Range_Count (Unit : Parsed_Unit) return Natural
      with SPARK_Mode;

   --  Return the source span for one numeric range declaration target.
   --  @param Unit Parsed unit to inspect.
   --  @param Index One-based numeric range declaration index.
   --  @return Target source span, or a zero span when Index is invalid.
   function Range_Target_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the first numeric literal span for one range declaration.
   --  @param Unit Parsed unit to inspect.
   --  @param Index One-based numeric range declaration index.
   --  @return First numeric literal span, or a zero span when Index is invalid.
   function Range_First_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the last numeric literal span for one range declaration.
   --  @param Unit Parsed unit to inspect.
   --  @param Index One-based numeric range declaration index.
   --  @return Last numeric literal span, or a zero span when Index is invalid.
   function Range_Last_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the number of parsed table-schema declarations.
   --  @param Unit Parsed unit to inspect.
   --  @return Table-schema declaration count.
   function Table_Count (Unit : Parsed_Unit) return Natural
      with SPARK_Mode;

   --  Return the source span for one parsed table-schema name.
   --  @param Unit Parsed unit to inspect.
   --  @param Index One-based table index.
   --  @return Table name span, or zero span when Index is invalid.
   function Table_Name_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the tag literal span for one parsed table-schema declaration.
   --  @param Unit Parsed unit to inspect.
   --  @param Index One-based table index.
   --  @return Tag literal span, or zero span when Index is invalid.
   function Table_Tag_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return the number of fields in one parsed table-schema declaration.
   --  @param Unit Parsed unit to inspect.
   --  @param Table_Index One-based table index.
   --  @return Field count, or zero when Table_Index is invalid.
   function Table_Field_Count
     (Unit        : Parsed_Unit;
      Table_Index : Positive) return Natural
      with SPARK_Mode;

   --  Return one parsed table-field name span.
   --  @param Unit Parsed unit to inspect.
   --  @param Table_Index One-based table index.
   --  @param Field_Index One-based field index in the table.
   --  @return Field name span, or zero span when indexes are invalid.
   function Table_Field_Name_Span
     (Unit        : Parsed_Unit;
      Table_Index : Positive;
      Field_Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return one parsed table-field kind span.
   --  @param Unit Parsed unit to inspect.
   --  @param Table_Index One-based table index.
   --  @param Field_Index One-based field index in the table.
   --  @return Field kind span, or zero span when indexes are invalid.
   function Table_Field_Kind_Span
     (Unit        : Parsed_Unit;
      Table_Index : Positive;
      Field_Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return one parsed table-field offset literal span.
   --  @param Unit Parsed unit to inspect.
   --  @param Table_Index One-based table index.
   --  @param Field_Index One-based field index in the table.
   --  @return Field offset span, or zero span when indexes are invalid.
   function Table_Field_Offset_Span
     (Unit        : Parsed_Unit;
      Table_Index : Positive;
      Field_Index : Positive) return Source_Span
      with SPARK_Mode;

   --  Return one parsed table-field stable-ID span.
   --  @param Unit Parsed unit to inspect.
   --  @param Table_Index One-based table index.
   --  @param Field_Index One-based field index in the table.
   --  @return Field stable-ID span, or zero span when indexes are invalid.
   function Table_Field_ID_Span
     (Unit        : Parsed_Unit;
      Table_Index : Positive;
      Field_Index : Positive) return Source_Span
      with SPARK_Mode;

private
   type Dependency_Array is array (Positive range 1 .. Max_Dependencies) of Source_Span;

   type Comment_Array is array (Positive range 1 .. Max_Comments) of Source_Span;

   type Stable_ID_Declaration is record
      Target : Source_Span := (First => 0, Last => 0);
      Value : Source_Span := (First => 0, Last => 0);
   end record;

   type Stable_ID_Array is array (Positive range 1 .. Max_Stable_IDs)
     of Stable_ID_Declaration;

   type Range_Declaration is record
      Target : Source_Span := (First => 0, Last => 0);
      First_Value : Source_Span := (First => 0, Last => 0);
      Last_Value : Source_Span := (First => 0, Last => 0);
   end record;

   type Range_Array is array (Positive range 1 .. Max_Ranges)
     of Range_Declaration;

   type Category_Array is array (Positive range 1 .. Max_Categories)
     of Range_Declaration;

   type Table_Field_Declaration is record
      Name : Source_Span := (First => 0, Last => 0);
      Kind : Source_Span := (First => 0, Last => 0);
      Offset : Source_Span := (First => 0, Last => 0);
      Stable_ID : Source_Span := (First => 0, Last => 0);
   end record;

   type Table_Field_Array is array (Positive range 1 .. Max_Table_Fields)
     of Table_Field_Declaration;

   type Table_Declaration is record
      Name : Source_Span := (First => 0, Last => 0);
      Tag : Source_Span := (First => 0, Last => 0);
      First_Field : Natural := 0;
      Field_Total : Natural := 0;
   end record;

   type Table_Array is array (Positive range 1 .. Max_Tables)
     of Table_Declaration;

   type Parsed_Unit is record
      Dependencies : Dependency_Array := [others => (First => 0, Last => 0)];
      Dependency_Total : Natural := 0;
      Comments : Comment_Array := [others => (First => 0, Last => 0)];
      Comment_Total : Natural := 0;
      Stable_IDs : Stable_ID_Array :=
        [others => (Target => (First => 0, Last => 0),
                    Value => (First => 0, Last => 0))];
      Stable_ID_Total : Natural := 0;
      Ranges : Range_Array :=
        [others => (Target => (First => 0, Last => 0),
                    First_Value => (First => 0, Last => 0),
                    Last_Value => (First => 0, Last => 0))];
      Range_Total : Natural := 0;
      Categories : Category_Array :=
        [others => (Target => (First => 0, Last => 0),
                    First_Value => (First => 0, Last => 0),
                    Last_Value => (First => 0, Last => 0))];
      Category_Total : Natural := 0;
      Tables : Table_Array :=
        [others => (Name => (First => 0, Last => 0),
                    Tag => (First => 0, Last => 0),
                    First_Field => 0,
                    Field_Total => 0)];
      Table_Total : Natural := 0;
      Table_Fields : Table_Field_Array :=
        [others => (Name => (First => 0, Last => 0),
                    Kind => (First => 0, Last => 0),
                    Offset => (First => 0, Last => 0),
                    Stable_ID => (First => 0, Last => 0))];
      Table_Field_Total : Natural := 0;
   end record;
end Shaping.Internal.Definition_Parser;
