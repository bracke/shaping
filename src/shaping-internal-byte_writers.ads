with Interfaces;
with Shaping.Results;

package Shaping.Internal.Byte_Writers
  with Pure
is
   type Writable_Byte_Array_Access is access all Shaping.Byte_Array
     with Storage_Size => 0;

   type Byte_Writer is private;

   --  Create a bounded writer over caller-owned mutable byte storage.
   --  @param Data Mutable output bytes.
   --  @return Writer positioned at the first byte.
   function Create (Data : not null Writable_Byte_Array_Access) return Byte_Writer;

   --  Return the number of bytes written so far.
   --  @param Writer Writer to inspect.
   --  @return Current zero-based cursor as a byte count.
   function Length (Writer : Byte_Writer) return Shaping.Byte_Count;

   function Has_Capacity_In
     (Data   : Shaping.Byte_Array;
      Cursor : Shaping.Byte_Count;
      Count  : Shaping.Byte_Count) return Boolean
      with SPARK_Mode;

   function Has_Bytes_At_In
     (Data   : Shaping.Byte_Array;
      Offset : Shaping.Byte_Count;
      Count  : Shaping.Byte_Count) return Boolean
      with SPARK_Mode;

   --  Write one byte at the current cursor.
   --  @param Writer Writer to update.
   --  @param Value Byte to write.
   --  @return Success unless capacity is exhausted.
   function Write_Byte
     (Writer : in out Byte_Writer;
      Value  : Shaping.Byte) return Results.Status
      with SPARK_Mode => Off;

   procedure Write_Byte_Checked
     (Writer : in out Byte_Writer;
      Value  : Shaping.Byte;
      Status : out Results.Status);

   procedure Write_Byte_Into_Checked
     (Data   : in out Shaping.Byte_Array;
      Cursor : in out Shaping.Byte_Count;
      Value  : Shaping.Byte;
      Status : out Results.Status)
      with SPARK_Mode;

   --  Write a big-endian unsigned 16-bit value at the current cursor.
   --  @param Writer Writer to update.
   --  @param Value Value to write.
   --  @return Success unless capacity is exhausted.
   function Write_U16_BE
     (Writer : in out Byte_Writer;
      Value  : Natural) return Results.Status
      with SPARK_Mode => Off;

   procedure Write_U16_BE_Checked
     (Writer : in out Byte_Writer;
      Value  : Natural;
      Status : out Results.Status);

   procedure Write_U16_BE_Into_Checked
     (Data   : in out Shaping.Byte_Array;
      Cursor : in out Shaping.Byte_Count;
      Value  : Natural;
      Status : out Results.Status)
      with SPARK_Mode;

   --  Write a big-endian unsigned 32-bit value at the current cursor.
   --  @param Writer Writer to update.
   --  @param Value Value to write.
   --  @return Success unless capacity is exhausted.
   function Write_U32_BE
     (Writer : in out Byte_Writer;
      Value  : Interfaces.Unsigned_32) return Results.Status
      with SPARK_Mode => Off;

   procedure Write_U32_BE_Checked
     (Writer : in out Byte_Writer;
      Value  : Interfaces.Unsigned_32;
      Status : out Results.Status);

   procedure Write_U32_BE_Into_Checked
     (Data   : in out Shaping.Byte_Array;
      Cursor : in out Shaping.Byte_Count;
      Value  : Interfaces.Unsigned_32;
      Status : out Results.Status)
      with SPARK_Mode;

   --  Write one byte at an absolute zero-based output offset.
   --  @param Writer Writer owning the output storage.
   --  @param Offset Zero-based output offset.
   --  @param Value Byte to write.
   --  @return Success unless Offset is out of bounds.
   function Write_Byte_At
     (Writer : Byte_Writer;
      Offset : Shaping.Byte_Count;
      Value  : Shaping.Byte) return Results.Status
      with SPARK_Mode => Off;

   procedure Write_Byte_At_Checked
     (Writer : Byte_Writer;
      Offset : Shaping.Byte_Count;
      Value  : Shaping.Byte;
      Status : out Results.Status);

   procedure Write_Byte_At_Into_Checked
     (Data   : in out Shaping.Byte_Array;
      Offset : Shaping.Byte_Count;
      Value  : Shaping.Byte;
      Status : out Results.Status)
      with SPARK_Mode;

   --  Write a big-endian unsigned 16-bit value at an absolute output offset.
   --  @param Writer Writer owning the output storage.
   --  @param Offset Zero-based output offset.
   --  @param Value Value to write.
   --  @return Success unless the write would exceed capacity.
   function Write_U16_BE_At
     (Writer : Byte_Writer;
      Offset : Shaping.Byte_Count;
      Value  : Natural) return Results.Status
      with SPARK_Mode => Off;

   procedure Write_U16_BE_At_Checked
     (Writer : Byte_Writer;
      Offset : Shaping.Byte_Count;
      Value  : Natural;
      Status : out Results.Status);

   procedure Write_U16_BE_At_Into_Checked
     (Data   : in out Shaping.Byte_Array;
      Offset : Shaping.Byte_Count;
      Value  : Natural;
      Status : out Results.Status)
      with SPARK_Mode;

   --  Write a big-endian unsigned 32-bit value at an absolute output offset.
   --  @param Writer Writer owning the output storage.
   --  @param Offset Zero-based output offset.
   --  @param Value Value to write.
   --  @return Success unless the write would exceed capacity.
   function Write_U32_BE_At
     (Writer : Byte_Writer;
      Offset : Shaping.Byte_Count;
      Value  : Interfaces.Unsigned_32) return Results.Status
      with SPARK_Mode => Off;

   procedure Write_U32_BE_At_Checked
     (Writer : Byte_Writer;
      Offset : Shaping.Byte_Count;
      Value  : Interfaces.Unsigned_32;
      Status : out Results.Status);

   procedure Write_U32_BE_At_Into_Checked
     (Data   : in out Shaping.Byte_Array;
      Offset : Shaping.Byte_Count;
      Value  : Interfaces.Unsigned_32;
      Status : out Results.Status)
      with SPARK_Mode;

   --  Write bytes from a source array at the current cursor.
   --  @param Writer Writer to update.
   --  @param Data Source bytes.
   --  @return Success unless capacity is exhausted.
   function Write_Bytes
     (Writer : in out Byte_Writer;
      Data   : Shaping.Byte_Array) return Results.Status
      with SPARK_Mode => Off;

   procedure Write_Bytes_Checked
     (Writer : in out Byte_Writer;
      Data   : Shaping.Byte_Array;
      Status : out Results.Status);

   procedure Write_Bytes_Into_Checked
     (Output : in out Shaping.Byte_Array;
      Cursor : in out Shaping.Byte_Count;
      Data   : Shaping.Byte_Array;
      Status : out Results.Status)
      with SPARK_Mode;

   --  Write zero bytes until the cursor is aligned to Alignment.
   --  @param Writer Writer to update.
   --  @param Alignment Alignment in bytes.
   --  @return Success unless capacity is exhausted.
   function Pad_To
     (Writer    : in out Byte_Writer;
      Alignment : Positive) return Results.Status
      with SPARK_Mode => Off;

   procedure Pad_To_Checked
     (Writer    : in out Byte_Writer;
      Alignment : Positive;
      Status    : out Results.Status);

   procedure Pad_To_Into_Checked
     (Data      : in out Shaping.Byte_Array;
      Cursor    : in out Shaping.Byte_Count;
      Alignment : Positive;
      Status    : out Results.Status)
      with SPARK_Mode;

private
   type Byte_Writer is record
      Data : Writable_Byte_Array_Access;
      Cursor : Shaping.Byte_Count := 0;
   end record;
end Shaping.Internal.Byte_Writers;
