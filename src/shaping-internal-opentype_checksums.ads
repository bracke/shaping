with Interfaces;
with Shaping.Internal.Byte_Views;
with Shaping.Results;

package Shaping.Internal.OpenType_Checksums
  with Pure
is
   --  Compute an OpenType table checksum with zero padding to a four-byte word.
   --  @param View Font byte view.
   --  @param Offset Zero-based start offset.
   --  @param Length Table length in bytes.
   --  @param Value Computed modulo 2**32 checksum when successful.
   --  @return Success unless the requested range is out of bounds.
   function Table_Checksum
     (View   : Byte_Views.Byte_View;
      Offset : Shaping.Byte_Count;
      Length : Shaping.Byte_Count;
      Value  : out Interfaces.Unsigned_32) return Results.Status;

end Shaping.Internal.OpenType_Checksums;
