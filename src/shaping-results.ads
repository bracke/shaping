with Shaping.Errors;

package Shaping.Results
  with Pure, SPARK_Mode
is
   type Status is private;

   --  Construct a successful status.
   --  @return Successful status.
   function Success return Status;

   --  Construct a failed status with an error code.
   --  @param Code Error code to store. Ok is converted to Internal_Error.
   --  @return Failed status.
   function Failure (Code : Errors.Error_Code) return Status;

   --  Return True when Item denotes success.
   --  @param Item Status to inspect.
   --  @return True when Item is successful.
   function Is_Success (Item : Status) return Boolean;

   --  Return the stored error code.
   --  @param Item Status to inspect.
   --  @return Ok for success, otherwise the failure code.
   function Code (Item : Status) return Errors.Error_Code;

private
   type Status is record
      Stored_Code : Errors.Error_Code := Errors.Ok;
   end record;
end Shaping.Results;
