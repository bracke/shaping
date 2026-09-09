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

   function Image (Code : Error_Code) return String is
   begin
      case Code is
         when Ok =>
            return "ok";
         when Invalid_Argument =>
            return "invalid-argument";
         when Invalid_Text =>
            return "invalid-text";
         when Capacity_Exceeded =>
            return "capacity-exceeded";
         when Unsupported_Format =>
            return "unsupported-format";
         when Malformed_Font =>
            return "malformed-font";
         when Resource_Limit_Exceeded =>
            return "resource-limit-exceeded";
         when Cancelled =>
            return "cancelled";
         when Arithmetic_Overflow =>
            return "arithmetic-overflow";
         when Internal_Error =>
            return "internal-error";
      end case;
   end Image;

   function Image (Level : Severity) return String is
   begin
      case Level is
         when Information =>
            return "information";
         when Warning =>
            return "warning";
         when Error =>
            return "error";
         when Fatal =>
            return "fatal";
      end case;
   end Image;

end Shaping.Errors;
