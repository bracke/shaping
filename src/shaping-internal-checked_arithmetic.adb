with Shaping.Errors;

package body Shaping.Internal.Checked_Arithmetic is
   use type U64;

   function Add_U32
     (Left, Right : U32;
      Value       : out U32) return Results.Status
   is
      Sum : constant U64 := U64 (Left) + U64 (Right);
   begin
      if Sum > U64 (U32'Last) then
         Value := 0;
         return Results.Failure (Errors.Arithmetic_Overflow);
      end if;

      Value := U32 (Sum);
      return Results.Success;
   end Add_U32;

   function Multiply_U32
     (Left, Right : U32;
      Value       : out U32) return Results.Status
   is
      Product : constant U64 := U64 (Left) * U64 (Right);
   begin
      if Product > U64 (U32'Last) then
         Value := 0;
         return Results.Failure (Errors.Arithmetic_Overflow);
      end if;

      Value := U32 (Product);
      return Results.Success;
   end Multiply_U32;

end Shaping.Internal.Checked_Arithmetic;
