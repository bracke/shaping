with Shaping.Results;

package Shaping.Containers.WOFF2
  with Pure, SPARK_Mode
is
   type WOFF2_Status is
     (Not_Inspected, Structurally_Valid, Structurally_Invalid);

   Signature : constant Table_Tag := 16#774F_4632#;

   --  Return True when validation has inspected the WOFF2 container.
   --  @param Status WOFF2 status to classify.
   --  @return True when Status is not Not_Inspected.
   function Is_Inspected (Status : WOFF2_Status) return Boolean;

   --  Return True when validation accepted the WOFF2 structure.
   --  @param Status WOFF2 status to classify.
   --  @return True when Status is Structurally_Valid.
   function Is_Valid (Status : WOFF2_Status) return Boolean;

   --  Return True when validation rejected the WOFF2 structure.
   --  @param Status WOFF2 status to classify.
   --  @return True when Status is Structurally_Invalid.
   function Is_Invalid (Status : WOFF2_Status) return Boolean;

   --  Validate a caller-owned WOFF2 byte buffer.
   --  @param Data Immutable WOFF2 container bytes.
   --  @param Status Structural status returned for the WOFF2 container.
   --  @return Success when Data is a structurally valid WOFF2 container.
   function Validate_Bytes
     (Data   : not null Shaping.Byte_Array_Access;
      Status : out WOFF2_Status) return Shaping.Results.Status
      with SPARK_Mode => Off;

   --  Validate a caller-owned WOFF2 byte buffer and return its table count.
   --  @param Data Immutable WOFF2 container bytes.
   --  @param Status Structural status returned for the WOFF2 container.
   --  @param Table_Count Number of WOFF2 table records when validation succeeds.
   --  @return Success when Data is a structurally valid WOFF2 container.
   function Validate_Bytes
     (Data        : not null Shaping.Byte_Array_Access;
      Status      : out WOFF2_Status;
      Table_Count : out Natural) return Shaping.Results.Status
      with SPARK_Mode => Off;
end Shaping.Containers.WOFF2;
