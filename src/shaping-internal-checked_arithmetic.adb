with Shaping.Errors;

package body Shaping.Internal.Checked_Arithmetic
  with SPARK_Mode
is
   use type U64;

   function Add_U32
     (Left, Right : U32;
      Value       : out U32) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Add_U32_Checked (Left, Right, Value, Status);
      return Status;
   end Add_U32;

   procedure Add_U32_Checked
     (Left, Right : U32;
      Value       : out U32;
      Status      : out Results.Status)
   is
      Sum : constant U64 := U64 (Left) + U64 (Right);
   begin
      if Sum > U64 (U32'Last) then
         Value := 0;
         Status := Results.Failure (Errors.Arithmetic_Overflow);
         return;
      end if;

      Value := U32 (Sum);
      Status := Results.Success;
   end Add_U32_Checked;

   function Multiply_U32
     (Left, Right : U32;
      Value       : out U32) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Multiply_U32_Checked (Left, Right, Value, Status);
      return Status;
   end Multiply_U32;

   procedure Multiply_U32_Checked
     (Left, Right : U32;
      Value       : out U32;
      Status      : out Results.Status)
   is
      Product : constant U64 := U64 (Left) * U64 (Right);
   begin
      if Product > U64 (U32'Last) then
         Value := 0;
         Status := Results.Failure (Errors.Arithmetic_Overflow);
         return;
      end if;

      Value := U32 (Product);
      Status := Results.Success;
   end Multiply_U32_Checked;

end Shaping.Internal.Checked_Arithmetic;
