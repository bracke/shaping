package body Shaping.Errors
  with SPARK_Mode
is

   function Is_Success (Code : Error_Code) return Boolean is
   begin
      return Code = Ok;
   end Is_Success;

   function Is_Failure (Code : Error_Code) return Boolean is
   begin
      return Code /= Ok;
   end Is_Failure;

end Shaping.Errors;
