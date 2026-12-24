with Shaping.Errors;

package body Shaping.Internal.Byte_Views is

   function Borrow (Data : not null Shaping.Byte_Array_Access) return Byte_View is
   begin
      return (Data => Data, others => <>);
   end Borrow;

   function Borrow_Slice
     (Data   : not null Shaping.Byte_Array_Access;
      Offset : Shaping.Byte_Count;
      Count  : Shaping.Byte_Count) return Byte_View is
   begin
      return (Data => Data, Sliced => True, Base => Offset, Count => Count);
   end Borrow_Slice;

   --  The first and last index into View.Data a slice covers.
   function First (View : Byte_View) return Integer is (View.Data'First + Natural (View.Base));
   function Last (View : Byte_View) return Integer is (First (View) + Natural (View.Count) - 1);

   function Length (View : Byte_View) return Shaping.Byte_Count is
   begin
      return (if View.Sliced then View.Count else Shaping.Byte_Count (View.Data'Length));
   end Length;

   function Has_Bytes
     (View   : Byte_View;
      Offset : Shaping.Byte_Count;
      Count  : Shaping.Byte_Count) return Boolean
   is
   begin
      return Offset <= Length (View)
        and then Count <= Length (View) - Offset;
   end Has_Bytes;

   function Has_Bytes_In
     (Data   : Shaping.Byte_Array;
      Offset : Shaping.Byte_Count;
      Count  : Shaping.Byte_Count) return Boolean
      with SPARK_Mode
   is
      Data_Length : constant Shaping.Byte_Count := Shaping.Byte_Count (Data'Length);
   begin
      return Offset <= Data_Length
        and then Count <= Data_Length - Offset;
   end Has_Bytes_In;

   function Byte_In_At
     (Data   : Shaping.Byte_Array;
      Offset : Shaping.Byte_Count) return Shaping.Byte
      with SPARK_Mode;

   function Byte_In_At
     (Data   : Shaping.Byte_Array;
      Offset : Shaping.Byte_Count) return Shaping.Byte
      with SPARK_Mode
   is
   begin
      return Data (Data'First + Natural (Offset));
   end Byte_In_At;

   function Read_Byte
     (View   : Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Shaping.Byte) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Read_Byte_Checked (View, Offset, Value, Status);
      return Status;
   end Read_Byte;

   procedure Read_Byte_Checked
     (View   : Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Shaping.Byte;
      Status : out Results.Status)
   is
   begin
      if View.Sliced then
         Read_Byte_From_Checked (View.Data (First (View) .. Last (View)), Offset, Value, Status);
      else
         Read_Byte_From_Checked (View.Data.all, Offset, Value, Status);
      end if;
   end Read_Byte_Checked;

   procedure Read_Byte_From_Checked
     (Data   : Shaping.Byte_Array;
      Offset : Shaping.Byte_Count;
      Value  : out Shaping.Byte;
      Status : out Results.Status)
      with SPARK_Mode
   is
   begin
      if not Has_Bytes_In (Data, Offset, 1) then
         Value := 0;
         Status := Results.Failure (Errors.Malformed_Font);
         return;
      end if;

      Value := Byte_In_At (Data, Offset);
      Status := Results.Success;
   end Read_Byte_From_Checked;

   function Read_U16_BE
     (View   : Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Natural) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Read_U16_BE_Checked (View, Offset, Value, Status);
      return Status;
   end Read_U16_BE;

   procedure Read_U16_BE_Checked
     (View   : Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Natural;
      Status : out Results.Status)
   is
   begin
      if View.Sliced then
         Read_U16_BE_From_Checked (View.Data (First (View) .. Last (View)), Offset, Value, Status);
      else
         Read_U16_BE_From_Checked (View.Data.all, Offset, Value, Status);
      end if;
   end Read_U16_BE_Checked;

   procedure Read_U16_BE_From_Checked
     (Data   : Shaping.Byte_Array;
      Offset : Shaping.Byte_Count;
      Value  : out Natural;
      Status : out Results.Status)
      with SPARK_Mode
   is
   begin
      if not Has_Bytes_In (Data, Offset, 2) then
         Value := 0;
         Status := Results.Failure (Errors.Malformed_Font);
         return;
      end if;

      Value :=
        Natural (Byte_In_At (Data, Offset)) * 16#100#
        + Natural (Byte_In_At (Data, Offset + 1));
      Status := Results.Success;
   end Read_U16_BE_From_Checked;

   function Read_U32_BE
     (View   : Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Interfaces.Unsigned_32) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Read_U32_BE_Checked (View, Offset, Value, Status);
      return Status;
   end Read_U32_BE;

   procedure Read_U32_BE_Checked
     (View   : Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Interfaces.Unsigned_32;
      Status : out Results.Status)
   is
   begin
      if View.Sliced then
         Read_U32_BE_From_Checked (View.Data (First (View) .. Last (View)), Offset, Value, Status);
      else
         Read_U32_BE_From_Checked (View.Data.all, Offset, Value, Status);
      end if;
   end Read_U32_BE_Checked;

   procedure Read_U32_BE_From_Checked
     (Data   : Shaping.Byte_Array;
      Offset : Shaping.Byte_Count;
      Value  : out Interfaces.Unsigned_32;
      Status : out Results.Status)
      with SPARK_Mode
   is
      use type Interfaces.Unsigned_32;
   begin
      if not Has_Bytes_In (Data, Offset, 4) then
         Value := 0;
         Status := Results.Failure (Errors.Malformed_Font);
         return;
      end if;

      Value :=
        Interfaces.Unsigned_32 (Byte_In_At (Data, Offset)) * 16#01_00_00_00#
        + Interfaces.Unsigned_32 (Byte_In_At (Data, Offset + 1)) * 16#00_01_00_00#
        + Interfaces.Unsigned_32 (Byte_In_At (Data, Offset + 2)) * 16#00_00_01_00#
        + Interfaces.Unsigned_32 (Byte_In_At (Data, Offset + 3));
      Status := Results.Success;
   end Read_U32_BE_From_Checked;

end Shaping.Internal.Byte_Views;
