package Shaping.Containers.WOFF2.Reconstruction
  with Pure
is
   --  Reconstruct an untransformed WOFF2 table stream into caller-provided storage.
   --  @param Data Immutable WOFF2 container bytes.
   --  @param Info Table metadata returned by WOFF2.Table or WOFF2.Find_Table.
   --  @param Output Caller-owned reconstructed table buffer.
   --  @param Written Number of reconstructed bytes written on success.
   --  @return Success when Info is current, untransformed, and Output holds the full table.
   function Reconstruct_Table
     (Data    : not null Shaping.Byte_Array_Access;
      Info    : WOFF2.Table_Info;
      Output  : in out Shaping.Byte_Array;
      Written : out Natural) return Shaping.Results.Status
      with SPARK_Mode => Off;

   --  Reconstruct an uncompressed WOFF2 metadata or private block into caller storage.
   --  @param Data Immutable WOFF2 container bytes.
   --  @param Info Block metadata returned by WOFF2.Metadata_Block or WOFF2.Private_Block.
   --  @param Output Caller-owned reconstructed block buffer.
   --  @param Written Number of reconstructed bytes written on success.
   --  @return Success when Info is current, uncompressed, and Output holds the full block.
   function Reconstruct_Block
     (Data    : not null Shaping.Byte_Array_Access;
      Info    : WOFF2.Block_Info;
      Output  : in out Shaping.Byte_Array;
      Written : out Natural) return Shaping.Results.Status
      with SPARK_Mode => Off;
end Shaping.Containers.WOFF2.Reconstruction;
