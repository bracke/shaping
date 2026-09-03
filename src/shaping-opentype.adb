package body Shaping.OpenType
  with SPARK_Mode
is
   function Is_Present (Status : Table_Status) return Boolean is
   begin
      return Status /= Absent;
   end Is_Present;

   function Is_Usable (Status : Table_Status) return Boolean is
   begin
      return Status in Validated | Preserved;
   end Is_Usable;

   function Needs_Validation (Status : Table_Status) return Boolean is
   begin
      return Status = Present_Raw;
   end Needs_Validation;
end Shaping.OpenType;
