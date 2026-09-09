package Shaping.OpenType
  with Pure, SPARK_Mode
is
   type Table_Status is
     (Absent, Present_Raw, Validated, Preserved);

   --  Return True when a table is present in any form.
   --  @param Status Table status to classify.
   --  @return True for raw, validated, or preserved table status.
   function Is_Present (Status : Table_Status) return Boolean;

   --  Return True when a table can be used semantically by runtime code.
   --  @param Status Table status to classify.
   --  @return True for validated or preserved table status.
   function Is_Usable (Status : Table_Status) return Boolean;

   --  Return True when present raw data still needs validation.
   --  @param Status Table status to classify.
   --  @return True for Present_Raw.
   function Needs_Validation (Status : Table_Status) return Boolean;

   --  Return the canonical locale-neutral image for an OpenType table status.
   --  @param Status Table status to image.
   --  @return Stable table status name.
   function Image (Status : Table_Status) return String;
end Shaping.OpenType;
