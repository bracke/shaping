with Interfaces;
with Shaping.Errors;

package body Shaping.Internal.Definition_Table_Schemas is

   function Field_Size
     (Kind : Definition_Semantics.Table_Field_Kind) return Table_Length;

   function Empty_Field return OpenType_Schemas.Field_Definition;

   function Field_Size
     (Kind : Definition_Semantics.Table_Field_Kind) return Table_Length
   is
   begin
      case Kind is
         when OpenType_Schemas.UInt16_Field | OpenType_Schemas.Int16_Field =>
            return 2;
         when OpenType_Schemas.UInt32_Field
            | OpenType_Schemas.Fixed_16_16_Field
            | OpenType_Schemas.Tag_Field =>
            return 4;
         when OpenType_Schemas.Long_Date_Time_Field =>
            return 8;
      end case;
   end Field_Size;

   function Empty_Field return OpenType_Schemas.Field_Definition is
   begin
      return
        (Stable_ID => 0,
         Kind => OpenType_Schemas.UInt16_Field,
         Offset => 0,
         Size => 0,
         Required => False,
         Ownership => OpenType_Schemas.No_Offset,
         Cycle_Behavior => OpenType_Schemas.No_Cycles,
         Traversal_Bound => 0);
   end Empty_Field;

   function Compile
     (Unit        : Definition_Semantics.Semantic_Unit;
      Table_Index : Positive;
      Schema      : out OpenType_Schemas.Compiled_Table_Schema) return Results.Status
   is
      Field_Count : constant Natural :=
        Definition_Semantics.Table_Field_Count (Unit, Table_Index);
      Fields : OpenType_Schemas.Field_Definition_Array
        (1 .. OpenType_Schemas.Max_Fields) := [others => Empty_Field];
   begin
      if Definition_Semantics.Table_Tag_Value (Unit, Table_Index) = 0
        or else Field_Count = 0
        or else Field_Count > OpenType_Schemas.Max_Fields
      then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      for Index in 1 .. Field_Count loop
         Fields (Index) :=
           (Stable_ID => Interfaces.Unsigned_32 (Index),
            Kind => Definition_Semantics.Table_Field_Kind_Value (Unit, Table_Index, Index),
            Offset => Definition_Semantics.Table_Field_Offset_Value (Unit, Table_Index, Index),
            Size =>
              Field_Size
                (Definition_Semantics.Table_Field_Kind_Value (Unit, Table_Index, Index)),
            Required => True,
            Ownership => OpenType_Schemas.No_Offset,
            Cycle_Behavior => OpenType_Schemas.No_Cycles,
            Traversal_Bound => 0);
      end loop;

      return
        OpenType_Schemas.Build
          (Tag => Definition_Semantics.Table_Tag_Value (Unit, Table_Index),
           Fields => Fields (1 .. Field_Count),
           Schema => Schema);
   end Compile;
end Shaping.Internal.Definition_Table_Schemas;
