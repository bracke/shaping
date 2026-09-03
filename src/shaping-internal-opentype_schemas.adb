with Shaping.Errors;

package body Shaping.Internal.OpenType_Schemas
  with SPARK_Mode
is
   use type Interfaces.Unsigned_32;
   use type Interfaces.Unsigned_64;

   function Empty_Field return Field_Definition;

   function Overlaps
     (Left  : Field_Definition;
      Right : Field_Definition) return Boolean;

   function Empty_Field return Field_Definition is
   begin
      return
        (Stable_ID => 0,
         Kind => UInt16_Field,
         Offset => 0,
         Size => 0,
         Required => False,
         Ownership => No_Offset,
         Cycle_Behavior => No_Cycles,
         Traversal_Bound => 0);
   end Empty_Field;

   function Overlaps
     (Left  : Field_Definition;
      Right : Field_Definition) return Boolean
   is
      Left_Start : constant Interfaces.Unsigned_64 :=
        Interfaces.Unsigned_64 (Left.Offset);
      Right_Start : constant Interfaces.Unsigned_64 :=
        Interfaces.Unsigned_64 (Right.Offset);
      Left_End : Interfaces.Unsigned_64;
      Right_End : Interfaces.Unsigned_64;
   begin
      if Left.Size = 0 or else Right.Size = 0 then
         return False;
      end if;

      Left_End := Left_Start + Interfaces.Unsigned_64 (Left.Size) - 1;
      Right_End := Right_Start + Interfaces.Unsigned_64 (Right.Size) - 1;
      return Left_Start <= Right_End and then Right_Start <= Left_End;
   end Overlaps;

   function Build
     (Tag    : Table_Tag;
      Fields : Field_Definition_Array;
      Schema : out Compiled_Table_Schema) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Build_Checked (Tag, Fields, Schema, Status);
      return Status;
   end Build;

   procedure Build_Checked
     (Tag    : Table_Tag;
      Fields : Field_Definition_Array;
      Schema : out Compiled_Table_Schema;
      Status : out Results.Status)
   is
      Field_End : Interfaces.Unsigned_64;
   begin
      Schema := (Table => 0, Fields => [others => Empty_Field], Total => 0, Minimum => 0);

      if Tag = 0 or else Fields'Length = 0 or else Fields'Length > Max_Fields then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      for Index in Fields'Range loop
         if Fields (Index).Stable_ID = 0 or else Fields (Index).Size = 0 then
            Status := Results.Failure (Errors.Invalid_Argument);
            return;
         end if;

         Field_End :=
           Interfaces.Unsigned_64 (Fields (Index).Offset)
           + Interfaces.Unsigned_64 (Fields (Index).Size);
         if Field_End > Interfaces.Unsigned_64 (Table_Length'Last) then
            Status := Results.Failure (Errors.Invalid_Argument);
            return;
         end if;

         if Fields (Index).Ownership = No_Offset
           and then
             (Fields (Index).Cycle_Behavior /= No_Cycles
              or else Fields (Index).Traversal_Bound /= 0)
         then
            Status := Results.Failure (Errors.Invalid_Argument);
            return;
         end if;

         if Fields (Index).Ownership /= No_Offset
           and then Fields (Index).Traversal_Bound = 0
         then
            Status := Results.Failure (Errors.Invalid_Argument);
            return;
         end if;

         if Schema.Total > 0 then
            for Previous in 1 .. Schema.Total loop
               if Overlaps (Schema.Fields (Previous), Fields (Index)) then
                  Schema := (Table => 0,
                             Fields => [others => Empty_Field],
                             Total => 0,
                             Minimum => 0);
                  Status := Results.Failure (Errors.Invalid_Argument);
                  return;
               end if;
            end loop;
         end if;

         if Table_Length (Field_End) > Schema.Minimum then
            Schema.Minimum := Table_Length (Field_End);
         end if;

         Schema.Total := Schema.Total + 1;
         Schema.Fields (Schema.Total) := Fields (Index);
      end loop;

      Schema.Table := Tag;
      Status := Results.Success;
   end Build_Checked;

   function Tag (Schema : Compiled_Table_Schema) return Table_Tag is
   begin
      return Schema.Table;
   end Tag;

   function Field_Count (Schema : Compiled_Table_Schema) return Natural is
   begin
      return Schema.Total;
   end Field_Count;

   function Field
     (Schema : Compiled_Table_Schema;
      Index  : Positive) return Field_Definition
   is
   begin
      if Index > Schema.Total then
         return Empty_Field;
      end if;

      return Schema.Fields (Index);
   end Field;

   function Minimum_Length (Schema : Compiled_Table_Schema) return Table_Length is
   begin
      return Schema.Minimum;
   end Minimum_Length;

end Shaping.Internal.OpenType_Schemas;
