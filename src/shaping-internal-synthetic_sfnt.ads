with Interfaces;
with Shaping.Internal.Byte_Writers;
with Shaping.Results;

package Shaping.Internal.Synthetic_SFNT
  with Pure
is
   --  Build a minimal deterministic SFNT with one table.
   --  @param Output Destination buffer.
   --  @param Table_Tag Four-byte table tag encoded as an unsigned 32-bit value.
   --  @param Payload Table payload bytes.
   --  @param Written Number of bytes written on success.
   --  @return Success unless Output capacity is insufficient.
   function Build_Single_Table
     (Output    : not null Byte_Writers.Writable_Byte_Array_Access;
      Table_Tag : Interfaces.Unsigned_32;
      Payload   : Shaping.Byte_Array;
      Written   : out Shaping.Byte_Count) return Results.Status;

   --  Build a minimal deterministic SFNT with two tables.
   --  @param Output Destination buffer.
   --  @param First_Tag First table tag encoded as an unsigned 32-bit value.
   --  @param First_Payload First table payload bytes.
   --  @param Second_Tag Second table tag encoded as an unsigned 32-bit value.
   --  @param Second_Payload Second table payload bytes.
   --  @param Duplicate_Tag True to deliberately reuse First_Tag for both records.
   --  @param Overlap_Tables True to deliberately overlap the second table payload.
   --  @param Written Number of bytes written on success.
   --  @return Success unless Output capacity is insufficient.
   function Build_Two_Tables
     (Output         : not null Byte_Writers.Writable_Byte_Array_Access;
      First_Tag      : Interfaces.Unsigned_32;
      First_Payload  : Shaping.Byte_Array;
      Second_Tag     : Interfaces.Unsigned_32;
      Second_Payload : Shaping.Byte_Array;
      Duplicate_Tag  : Boolean;
      Overlap_Tables : Boolean;
      Written        : out Shaping.Byte_Count) return Results.Status;

   --  Build a minimal TTC containing two serialized SFNT faces.
   --  @param Output Destination buffer.
   --  @param First_Face First serialized face bytes.
   --  @param Second_Face Second serialized face bytes.
   --  @param Duplicate_Offsets True to deliberately point both records at the first face.
   --  @param Written Number of bytes written on success.
   --  @return Success unless Output capacity is insufficient.
   function Build_TTC_Two_Faces
     (Output            : not null Byte_Writers.Writable_Byte_Array_Access;
      First_Face        : Shaping.Byte_Array;
      Second_Face       : Shaping.Byte_Array;
      Duplicate_Offsets : Boolean;
      Written           : out Shaping.Byte_Count) return Results.Status;

end Shaping.Internal.Synthetic_SFNT;
