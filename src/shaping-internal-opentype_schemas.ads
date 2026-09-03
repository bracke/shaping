with Interfaces;
with Shaping.Results;

package Shaping.Internal.OpenType_Schemas
  with Pure, SPARK_Mode
is
   Max_Fields : constant Positive := 32;

   type Field_Kind is
     (UInt16_Field,
      Int16_Field,
      UInt32_Field,
      Fixed_16_16_Field,
      Long_Date_Time_Field,
      Tag_Field);

   type Offset_Ownership is
     (No_Offset,
      Borrowed_Target,
      Owned_Target);

   type Offset_Cycle_Behavior is
     (No_Cycles,
      Explicitly_Shared,
      May_Cycle_With_Limit);

   type Field_Definition is record
      Stable_ID : Interfaces.Unsigned_32 := 0;
      Kind : Field_Kind := UInt16_Field;
      Offset : Table_Offset := 0;
      Size : Table_Length := 0;
      Required : Boolean := True;
      Ownership : Offset_Ownership := No_Offset;
      Cycle_Behavior : Offset_Cycle_Behavior := No_Cycles;
      Traversal_Bound : Operation_Count := 0;
   end record;

   type Field_Definition_Array is array (Positive range <>) of Field_Definition;

   type Compiled_Table_Schema is private;

   --  Build a checked table schema from generated field definitions.
   --  @param Tag OpenType table tag.
   --  @param Fields Generated field definitions.
   --  @param Schema Compiled schema returned on success.
   --  @return Success unless fields overlap, exceed capacity, or violate offset policy.
   function Build
     (Tag    : Table_Tag;
      Fields : Field_Definition_Array;
      Schema : out Compiled_Table_Schema) return Results.Status
      with SPARK_Mode => Off;

   procedure Build_Checked
     (Tag    : Table_Tag;
      Fields : Field_Definition_Array;
      Schema : out Compiled_Table_Schema;
      Status : out Results.Status);

   --  Return the table tag for a compiled schema.
   --  @param Schema Compiled schema to inspect.
   --  @return OpenType table tag.
   function Tag (Schema : Compiled_Table_Schema) return Table_Tag;

   --  Return the number of fields in a compiled schema.
   --  @param Schema Compiled schema to inspect.
   --  @return Field count.
   function Field_Count (Schema : Compiled_Table_Schema) return Natural;

   --  Return one checked field definition.
   --  @param Schema Compiled schema to inspect.
   --  @param Index One-based field index.
   --  @return Field definition, or a zero field when Index is invalid.
   function Field
     (Schema : Compiled_Table_Schema;
      Index  : Positive) return Field_Definition;

   --  Return the minimum byte length required by all fields.
   --  @param Schema Compiled schema to inspect.
   --  @return Minimum table length.
   function Minimum_Length (Schema : Compiled_Table_Schema) return Table_Length;

private
   type Field_Array is array (Positive range 1 .. Max_Fields) of Field_Definition;

   type Compiled_Table_Schema is record
      Table : Table_Tag := 0;
      Fields : Field_Array := [others => <>];
      Total : Natural range 0 .. Max_Fields := 0;
      Minimum : Table_Length := 0;
   end record;
end Shaping.Internal.OpenType_Schemas;
