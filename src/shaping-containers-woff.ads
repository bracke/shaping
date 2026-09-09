with Shaping.Results;

package Shaping.Containers.WOFF
  with Pure, SPARK_Mode
is
   type WOFF_Status is
     (Not_Inspected, Structurally_Valid, Structurally_Invalid);

   Signature : constant Table_Tag := 16#774F_4646#;

   --  Return True when validation has inspected the WOFF container.
   --  @param Status WOFF status to classify.
   --  @return True when Status is not Not_Inspected.
   function Is_Inspected (Status : WOFF_Status) return Boolean;

   --  Return True when validation accepted the WOFF structure.
   --  @param Status WOFF status to classify.
   --  @return True when Status is Structurally_Valid.
   function Is_Valid (Status : WOFF_Status) return Boolean;

   --  Return True when validation rejected the WOFF structure.
   --  @param Status WOFF status to classify.
   --  @return True when Status is Structurally_Invalid.
   function Is_Invalid (Status : WOFF_Status) return Boolean;

   --  Validate a caller-owned WOFF byte buffer.
   --  @param Data Immutable WOFF container bytes.
   --  @param Status Structural status returned for the WOFF container.
   --  @return Success when Data is a structurally valid WOFF container.
   function Validate_Bytes
     (Data   : not null Shaping.Byte_Array_Access;
      Status : out WOFF_Status) return Shaping.Results.Status
      with SPARK_Mode => Off;

   --  Validate a caller-owned WOFF byte buffer and return its table count.
   --  @param Data Immutable WOFF container bytes.
   --  @param Status Structural status returned for the WOFF container.
   --  @param Table_Count Number of WOFF table records when validation succeeds.
   --  @return Success when Data is a structurally valid WOFF container.
   function Validate_Bytes
     (Data        : not null Shaping.Byte_Array_Access;
      Status      : out WOFF_Status;
      Table_Count : out Natural) return Shaping.Results.Status
      with SPARK_Mode => Off;
end Shaping.Containers.WOFF;
