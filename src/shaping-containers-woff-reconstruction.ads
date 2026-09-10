package Shaping.Containers.WOFF.Reconstruction
is
   --  Reconstruct a WOFF table payload into caller-provided storage.
   --  @param Data Immutable WOFF container bytes.
   --  @param Info Table metadata returned by WOFF.Table or WOFF.Find_Table.
   --  @param Output Caller-owned reconstructed table buffer.
   --  @param Written Number of reconstructed bytes written on success.
   --  @return Success when Info is current for Data and Output holds the full table.
   function Reconstruct_Table
     (Data    : not null Shaping.Byte_Array_Access;
      Info    : WOFF.Table_Info;
      Output  : in out Shaping.Byte_Array;
      Written : out Natural) return Shaping.Results.Status
      with SPARK_Mode => Off;

   --  Reconstruct a WOFF auxiliary metadata or private block into caller storage.
   --  @param Data Immutable WOFF container bytes.
   --  @param Info Block metadata returned by WOFF.Metadata_Block or WOFF.Private_Block.
   --  @param Output Caller-owned reconstructed block buffer.
   --  @param Written Number of reconstructed bytes written on success.
   --  @return Success when Info is current for Data and Output holds the full block.
   function Reconstruct_Block
     (Data    : not null Shaping.Byte_Array_Access;
      Info    : WOFF.Block_Info;
      Output  : in out Shaping.Byte_Array;
      Written : out Natural) return Shaping.Results.Status
      with SPARK_Mode => Off;
end Shaping.Containers.WOFF.Reconstruction;
