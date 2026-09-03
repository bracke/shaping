with Interfaces;
with Shaping.Results;

package Shaping.Internal.Checked_Arithmetic
  with Pure, SPARK_Mode
is
   subtype U32 is Interfaces.Unsigned_32;
   subtype U64 is Interfaces.Unsigned_64;

   --  Add two unsigned 32-bit values with overflow reporting.
   --  @param Left Left operand.
   --  @param Right Right operand.
   --  @param Value Sum when successful.
   --  @return Success unless the addition overflows.
   function Add_U32
     (Left, Right : U32;
      Value       : out U32) return Results.Status
      with SPARK_Mode => Off;

   procedure Add_U32_Checked
     (Left, Right : U32;
      Value       : out U32;
      Status      : out Results.Status);

   --  Multiply two unsigned 32-bit values with overflow reporting.
   --  @param Left Left operand.
   --  @param Right Right operand.
   --  @param Value Product when successful.
   --  @return Success unless the multiplication overflows.
   function Multiply_U32
     (Left, Right : U32;
      Value       : out U32) return Results.Status
      with SPARK_Mode => Off;

   procedure Multiply_U32_Checked
     (Left, Right : U32;
      Value       : out U32;
      Status      : out Results.Status);

end Shaping.Internal.Checked_Arithmetic;
