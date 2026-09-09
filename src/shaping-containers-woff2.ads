with Interfaces;
with Shaping.Results;
with Shaping.Tags;

package Shaping.Containers.WOFF2
  with Pure, SPARK_Mode
is
   type WOFF2_Status is
     (Not_Inspected, Structurally_Valid, Structurally_Invalid);
   type Flavor_Value is new Interfaces.Unsigned_32;
   type Flavor_Kind is
     (TrueType_Flavor, CFF_Flavor, CFF2_Flavor, Unknown_Flavor);
   type Header_Info is private;
   type Table_Info is private;
   type Block_Info is private;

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

   --  Return the canonical locale-neutral image for a WOFF2 validation status.
   --  @param Status WOFF2 status to image.
   --  @return Stable WOFF2 status name.
   function Image (Status : WOFF2_Status) return String;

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

   --  Return validated WOFF2 header metadata.
   --  @param Data Immutable WOFF2 container bytes.
   --  @param Info Header metadata when successful.
   --  @return Success when Data is a structurally valid WOFF2 container.
   function Header
     (Data : not null Shaping.Byte_Array_Access;
      Info : out Header_Info) return Shaping.Results.Status
      with SPARK_Mode => Off;

   --  Return the wrapped SFNT flavor value.
   --  @param Info Header metadata to inspect.
   --  @return SFNT flavor value from the WOFF2 header.
   function Flavor (Info : Header_Info) return Flavor_Value;

   --  Classify a WOFF2 SFNT flavor value.
   --  @param Value Flavor value to classify.
   --  @return Semantic flavor kind.
   function Classify_Flavor (Value : Flavor_Value) return Flavor_Kind;

   --  Return the classified wrapped SFNT flavor.
   --  @param Info Header metadata to inspect.
   --  @return Semantic flavor kind.
   function Flavor_Category (Info : Header_Info) return Flavor_Kind;

   --  Return whether a WOFF2 flavor denotes a TrueType-outline font.
   --  @param Value Flavor value to classify.
   --  @return True for TrueType-flavored OpenType.
   function Is_TrueType (Value : Flavor_Value) return Boolean;

   --  Return whether a WOFF2 flavor denotes a CFF-outline font.
   --  @param Value Flavor value to classify.
   --  @return True for CFF-flavored OpenType.
   function Is_CFF (Value : Flavor_Value) return Boolean;

   --  Return whether a WOFF2 flavor denotes a CFF2-outline font.
   --  @param Value Flavor value to classify.
   --  @return True for CFF2-flavored OpenType.
   function Is_CFF2 (Value : Flavor_Value) return Boolean;

   --  Return the canonical locale-neutral image for a WOFF2 flavor kind.
   --  @param Kind Flavor kind to image.
   --  @return Stable WOFF2 flavor kind name.
   function Image (Kind : Flavor_Kind) return String;

   --  Return the declared WOFF2 container length.
   --  @param Info Header metadata to inspect.
   --  @return Declared WOFF2 length.
   function Declared_Length (Info : Header_Info) return Byte_Count;

   --  Return the WOFF2 table count.
   --  @param Info Header metadata to inspect.
   --  @return Table count from the WOFF2 header.
   function Table_Count (Info : Header_Info) return Natural;

   --  Return the declared reconstructed SFNT size.
   --  @param Info Header metadata to inspect.
   --  @return Reconstructed SFNT byte count.
   function Total_SFNT_Size (Info : Header_Info) return Byte_Count;

   --  Return the WOFF2 compressed font stream size.
   --  @param Info Header metadata to inspect.
   --  @return Compressed stream byte count.
   function Total_Compressed_Size (Info : Header_Info) return Byte_Count;

   --  Return one validated WOFF2 table-directory record.
   --  @param Data Immutable WOFF2 container bytes.
   --  @param Index One-based table index.
   --  @param Info Table metadata when successful.
   --  @return Success when Data is a structurally valid WOFF2 container and Index exists.
   function Table
     (Data  : not null Shaping.Byte_Array_Access;
      Index : Positive;
      Info  : out Table_Info) return Shaping.Results.Status
      with SPARK_Mode => Off;

   --  Return validated WOFF2 table metadata by tag.
   --  @param Data Immutable WOFF2 container bytes.
   --  @param Tag Table tag to find.
   --  @param Info Table metadata when successful.
   --  @return Success when Data is a structurally valid WOFF2 container and Tag exists.
   function Find_Table
     (Data : not null Shaping.Byte_Array_Access;
      Tag  : Shaping.Tags.Table_Tag;
      Info : out Table_Info) return Shaping.Results.Status
      with SPARK_Mode => Off;

   --  Return whether a table tag exists in a structurally valid WOFF2 container.
   --  @param Data Immutable WOFF2 container bytes.
   --  @param Tag Table tag to find.
   --  @return True when Data validates as WOFF2 and contains Tag.
   function Contains_Table
     (Data : not null Shaping.Byte_Array_Access;
      Tag  : Shaping.Tags.Table_Tag) return Boolean
      with SPARK_Mode => Off;

   --  Return the validated WOFF2 metadata block range.
   --  @param Data Immutable WOFF2 container bytes.
   --  @param Info Block metadata when successful.
   --  @return Success when Data is a structurally valid WOFF2 container.
   function Metadata_Block
     (Data : not null Shaping.Byte_Array_Access;
      Info : out Block_Info) return Shaping.Results.Status
      with SPARK_Mode => Off;

   --  Return the validated WOFF2 private block range.
   --  @param Data Immutable WOFF2 container bytes.
   --  @param Info Block metadata when successful.
   --  @return Success when Data is a structurally valid WOFF2 container.
   function Private_Block
     (Data : not null Shaping.Byte_Array_Access;
      Info : out Block_Info) return Shaping.Results.Status
      with SPARK_Mode => Off;

   --  Return whether a WOFF2 auxiliary block is present.
   --  @param Info Block metadata to inspect.
   --  @return True when the block has a nonzero byte length.
   function Is_Present (Info : Block_Info) return Boolean;

   --  Return the auxiliary block offset in the WOFF2 source.
   --  @param Info Block metadata to inspect.
   --  @return Block byte offset.
   function Offset (Info : Block_Info) return Table_Offset;

   --  Return the compressed auxiliary block length in the WOFF2 source.
   --  @param Info Block metadata to inspect.
   --  @return Block byte length.
   function Length (Info : Block_Info) return Table_Length;

   --  Return the original auxiliary block length.
   --  @param Info Block metadata to inspect.
   --  @return Original block byte length.
   function Original_Length (Info : Block_Info) return Table_Length;

   --  Return whether the WOFF2 auxiliary block payload is compressed.
   --  @param Info Block metadata to inspect.
   --  @return True when the stored payload length is shorter than the original length.
   function Is_Compressed (Info : Block_Info) return Boolean;

   --  Read one byte from a validated WOFF2 auxiliary block.
   --  @param Data Immutable WOFF2 container bytes.
   --  @param Info Block metadata returned by Metadata_Block or Private_Block.
   --  @param Offset Relative byte offset inside the block.
   --  @param Value Byte value when successful.
   --  @return Success when Data validates and Offset is inside Info.
   function Read_Block_Byte
     (Data   : not null Shaping.Byte_Array_Access;
      Info   : Block_Info;
      Offset : Table_Offset;
      Value  : out Byte) return Shaping.Results.Status
      with SPARK_Mode => Off;

   --  Read one byte from an untransformed validated WOFF2 table stream payload.
   --  @param Data Immutable WOFF2 container bytes.
   --  @param Info Table metadata returned by Table or Find_Table.
   --  @param Offset Relative byte offset inside the reconstructed table payload.
   --  @param Value Byte value when successful.
   --  @return Success when Data validates, Info is untransformed, and Offset is inside Info.
   function Read_Table_Byte
     (Data   : not null Shaping.Byte_Array_Access;
      Info   : Table_Info;
      Offset : Table_Offset;
      Value  : out Byte) return Shaping.Results.Status
      with SPARK_Mode => Off;

   --  Return the table tag.
   --  @param Info Table metadata to inspect.
   --  @return Table tag.
   function Tag (Info : Table_Info) return Shaping.Tags.Table_Tag;

   --  Return the reconstructed table stream offset when available.
   --  @param Info Table metadata to inspect.
   --  @return Reconstructed stream offset, or zero for untransformed records.
   function Offset (Info : Table_Info) return Table_Offset;

   --  Return the reconstructed table length.
   --  @param Info Table metadata to inspect.
   --  @return Reconstructed table length.
   function Length (Info : Table_Info) return Table_Length;

   --  Return the original reconstructed table length.
   --  @param Info Table metadata to inspect.
   --  @return Reconstructed table length from the WOFF2 directory.
   function Original_Length (Info : Table_Info) return Table_Length;

   --  Return the transformed table stream length.
   --  @param Info Table metadata to inspect.
   --  @return Transformed table length, or reconstructed length when no transform is used.
   function Transformed_Length (Info : Table_Info) return Table_Length;

   --  Return the WOFF2 transform version.
   --  @param Info Table metadata to inspect.
   --  @return Transform version from the WOFF2 table flags.
   function Transform_Version (Info : Table_Info) return Natural;

   --  Return whether the WOFF2 table uses a transformed representation.
   --  @param Info Table metadata to inspect.
   --  @return True when the table record declares a nonzero transform version.
   function Is_Transformed (Info : Table_Info) return Boolean;

   --  Return whether the WOFF2 table payload can be read without reconstruction.
   --  @param Info Table metadata to inspect.
   --  @return True when the payload is nonempty and untransformed.
   function Has_Readable_Table_Data (Info : Table_Info) return Boolean;

   --  Return the stored checksum when the container records one.
   --  @param Info Table metadata to inspect.
   --  @return Zero for WOFF2 directory records.
   function Checksum (Info : Table_Info) return Interfaces.Unsigned_32;

private
   type Header_Info is record
      Stored_Flavor : Flavor_Value;
      Stored_Declared_Length : Byte_Count;
      Stored_Table_Count : Natural;
      Stored_Total_SFNT_Size : Byte_Count;
      Stored_Total_Compressed_Size : Byte_Count;
   end record;

   type Table_Info is record
      Stored_Tag : Shaping.Tags.Table_Tag;
      Stored_Offset : Table_Offset;
      Stored_Length : Table_Length;
      Stored_Original_Length : Table_Length;
      Stored_Transformed_Length : Table_Length;
      Stored_Transform_Version : Natural;
      Stored_Checksum : Interfaces.Unsigned_32;
   end record;

   type Block_Info is record
      Stored_Offset : Table_Offset;
      Stored_Length : Table_Length;
      Stored_Original_Length : Table_Length;
   end record;
end Shaping.Containers.WOFF2;
