package body Shaping.Containers.WOFF2
  with SPARK_Mode
is
   function Is_Inspected (Status : WOFF2_Status) return Boolean is
   begin
      return Status /= Not_Inspected;
   end Is_Inspected;

   function Is_Valid (Status : WOFF2_Status) return Boolean is
   begin
      return Status = Structurally_Valid;
   end Is_Valid;

   function Is_Invalid (Status : WOFF2_Status) return Boolean is
   begin
      return Status = Structurally_Invalid;
   end Is_Invalid;
end Shaping.Containers.WOFF2;
