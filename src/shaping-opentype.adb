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

   function Image (Status : Table_Status) return String is
   begin
      case Status is
         when Absent =>
            return "absent";
         when Present_Raw =>
            return "present-raw";
         when Validated =>
            return "validated";
         when Preserved =>
            return "preserved";
      end case;
   end Image;
end Shaping.OpenType;
