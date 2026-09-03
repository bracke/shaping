with Interfaces;
with Shaping.Results;

package Shaping.Internal.Definition_Numbers
  with Pure, SPARK_Mode
is
   --  Parse an Ada-style nonnegative integer literal into an unsigned value.
   --  @param Text Numeric literal text.
   --  @param Value Parsed value on success.
   --  @return Success unless Text is malformed or the value overflows.
   function Parse_U32
     (Text  : String;
      Value : out Interfaces.Unsigned_32) return Results.Status
      with SPARK_Mode => Off;

   procedure Parse_U32_Checked
     (Text   : String;
      Value  : out Interfaces.Unsigned_32;
      Status : out Results.Status);

end Shaping.Internal.Definition_Numbers;
