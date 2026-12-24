with Interfaces;
with Shaping.Results;

package Shaping.Internal.Byte_Views
  with Pure
is
   type Byte_View is private;

   --  Create an immutable byte view over caller-owned storage.
   --  @param Data Referenced immutable byte array.
   --  @return Byte view. The caller must keep Data alive while the view is used.
   function Borrow (Data : not null Shaping.Byte_Array_Access) return Byte_View;

   --  A view of Count bytes of Data from Offset (zero-based) on, read in
   --  place: offsets into it count from that first byte.
   function Borrow_Slice
     (Data   : not null Shaping.Byte_Array_Access;
      Offset : Shaping.Byte_Count;
      Count  : Shaping.Byte_Count) return Byte_View
     with Pre => Offset <= Shaping.Byte_Count (Data'Length)
                 and then Count <= Shaping.Byte_Count (Data'Length) - Offset;

   --  Return the number of bytes in a view.
   --  @param View Byte view to inspect.
   --  @return Byte count.
   function Length (View : Byte_View) return Shaping.Byte_Count;

   --  Return True when a byte range is fully contained in a view.
   --  @param View Byte view to inspect.
   --  @param Offset Zero-based byte offset.
   --  @param Count Number of bytes required.
   --  @return True when Offset .. Offset + Count - 1 is in bounds.
   function Has_Bytes
     (View   : Byte_View;
      Offset : Shaping.Byte_Count;
      Count  : Shaping.Byte_Count) return Boolean;

   --  Return True when a byte range is fully contained in caller storage.
   function Has_Bytes_In
     (Data   : Shaping.Byte_Array;
      Offset : Shaping.Byte_Count;
      Count  : Shaping.Byte_Count) return Boolean
      with SPARK_Mode;

   --  Read one byte at a zero-based byte offset.
   --  @param View Byte view to read.
   --  @param Offset Zero-based byte offset.
   --  @param Value Byte value when successful.
   --  @return Success unless Offset is out of bounds.
   function Read_Byte
     (View   : Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Shaping.Byte) return Results.Status
      with SPARK_Mode => Off;

   procedure Read_Byte_Checked
     (View   : Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Shaping.Byte;
      Status : out Results.Status);

   procedure Read_Byte_From_Checked
     (Data   : Shaping.Byte_Array;
      Offset : Shaping.Byte_Count;
      Value  : out Shaping.Byte;
      Status : out Results.Status)
      with SPARK_Mode;

   --  Read an OpenType big-endian unsigned 16-bit value.
   --  @param View Byte view to read.
   --  @param Offset Zero-based byte offset.
   --  @param Value Value when successful.
   --  @return Success unless the read would exceed View bounds.
   function Read_U16_BE
     (View   : Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Natural) return Results.Status
      with SPARK_Mode => Off;

   procedure Read_U16_BE_Checked
     (View   : Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Natural;
      Status : out Results.Status);

   procedure Read_U16_BE_From_Checked
     (Data   : Shaping.Byte_Array;
      Offset : Shaping.Byte_Count;
      Value  : out Natural;
      Status : out Results.Status)
      with SPARK_Mode;

   --  Read an OpenType big-endian unsigned 32-bit value.
   --  @param View Byte view to read.
   --  @param Offset Zero-based byte offset.
   --  @param Value Value when successful.
   --  @return Success unless the read would exceed View bounds.
   function Read_U32_BE
     (View   : Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Interfaces.Unsigned_32) return Results.Status
      with SPARK_Mode => Off;

   procedure Read_U32_BE_Checked
     (View   : Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Interfaces.Unsigned_32;
      Status : out Results.Status);

   procedure Read_U32_BE_From_Checked
     (Data   : Shaping.Byte_Array;
      Offset : Shaping.Byte_Count;
      Value  : out Interfaces.Unsigned_32;
      Status : out Results.Status)
      with SPARK_Mode;

private
   type Byte_View is record
      Data : Shaping.Byte_Array_Access;
      --  For a slice: its first byte's zero-based offset in Data, and its length.
      Sliced : Boolean := False;
      Base : Shaping.Byte_Count := 0;
      Count : Shaping.Byte_Count := 0;
   end record;
end Shaping.Internal.Byte_Views;
