package Shaping.Errors
  with Pure, SPARK_Mode
is
   type Error_Code is
     (Ok,
      Invalid_Argument,
      Invalid_Text,
      Capacity_Exceeded,
      Unsupported_Format,
      Malformed_Font,
      Resource_Limit_Exceeded,
      Cancelled,
      Arithmetic_Overflow,
      Internal_Error);

   type Severity is
     (Information, Warning, Error, Fatal);

   --  Return True when Code denotes success.
   --  @param Code Result code to classify.
   --  @return True when Code is Ok.
   function Is_Success (Code : Error_Code) return Boolean;

   --  Return True when Code denotes failure.
   --  @param Code Result code to classify.
   --  @return True when Code is not Ok.
   function Is_Failure (Code : Error_Code) return Boolean;

   --  Return the canonical locale-neutral image for an error code.
   --  @param Code Error code to image.
   --  @return Stable error-code name.
   function Image (Code : Error_Code) return String;

   --  Return the canonical locale-neutral image for a diagnostic severity.
   --  @param Level Severity to image.
   --  @return Stable severity name.
   function Image (Level : Severity) return String;

end Shaping.Errors;
