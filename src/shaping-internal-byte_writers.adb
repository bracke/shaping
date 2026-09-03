with Shaping.Errors;

package body Shaping.Internal.Byte_Writers is
   use type Interfaces.Unsigned_32;

   procedure Set_Byte_At
     (Data   : in out Shaping.Byte_Array;
      Offset : Shaping.Byte_Count;
      Value  : Shaping.Byte)
      with SPARK_Mode;

   function Has_Capacity_In
     (Data   : Shaping.Byte_Array;
      Cursor : Shaping.Byte_Count;
      Count  : Shaping.Byte_Count) return Boolean
      with SPARK_Mode
   is
      Capacity : constant Shaping.Byte_Count := Shaping.Byte_Count (Data'Length);
   begin
      return Cursor <= Capacity
        and then Count <= Capacity - Cursor;
   end Has_Capacity_In;

   function Has_Bytes_At_In
     (Data   : Shaping.Byte_Array;
      Offset : Shaping.Byte_Count;
      Count  : Shaping.Byte_Count) return Boolean
      with SPARK_Mode
   is
      Capacity : constant Shaping.Byte_Count := Shaping.Byte_Count (Data'Length);
   begin
      return Offset <= Capacity
        and then Count <= Capacity - Offset;
   end Has_Bytes_At_In;

   procedure Set_Byte_At
     (Data   : in out Shaping.Byte_Array;
      Offset : Shaping.Byte_Count;
      Value  : Shaping.Byte)
      with SPARK_Mode
   is
   begin
      Data (Data'First + Natural (Offset)) := Value;
   end Set_Byte_At;

   function Create (Data : not null Writable_Byte_Array_Access) return Byte_Writer is
   begin
      return (Data => Data, Cursor => 0);
   end Create;

   function Length (Writer : Byte_Writer) return Shaping.Byte_Count is
   begin
      return Writer.Cursor;
   end Length;

   function Write_Byte
     (Writer : in out Byte_Writer;
      Value  : Shaping.Byte) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Write_Byte_Checked (Writer, Value, Status);
      return Status;
   end Write_Byte;

   procedure Write_Byte_Checked
     (Writer : in out Byte_Writer;
      Value  : Shaping.Byte;
      Status : out Results.Status)
   is
   begin
      Write_Byte_Into_Checked (Writer.Data.all, Writer.Cursor, Value, Status);
   end Write_Byte_Checked;

   procedure Write_Byte_Into_Checked
     (Data   : in out Shaping.Byte_Array;
      Cursor : in out Shaping.Byte_Count;
      Value  : Shaping.Byte;
      Status : out Results.Status)
      with SPARK_Mode
   is
   begin
      if not Has_Capacity_In (Data, Cursor, 1) then
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Set_Byte_At (Data, Cursor, Value);
      Cursor := Cursor + 1;
      Status := Results.Success;
   end Write_Byte_Into_Checked;

   function Write_U16_BE
     (Writer : in out Byte_Writer;
      Value  : Natural) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Write_U16_BE_Checked (Writer, Value, Status);
      return Status;
   end Write_U16_BE;

   procedure Write_U16_BE_Checked
     (Writer : in out Byte_Writer;
      Value  : Natural;
      Status : out Results.Status)
   is
   begin
      Write_U16_BE_Into_Checked (Writer.Data.all, Writer.Cursor, Value, Status);
   end Write_U16_BE_Checked;

   procedure Write_U16_BE_Into_Checked
     (Data   : in out Shaping.Byte_Array;
      Cursor : in out Shaping.Byte_Count;
      Value  : Natural;
      Status : out Results.Status)
      with SPARK_Mode
   is
   begin
      if Value > 16#FFFF# then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;
      if not Has_Capacity_In (Data, Cursor, 2) then
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Write_Byte_Into_Checked (Data, Cursor, Shaping.Byte (Value / 16#100#), Status);
      if not Results.Is_Success (Status) then
         return;
      end if;

      Write_Byte_Into_Checked (Data, Cursor, Shaping.Byte (Value mod 16#100#), Status);
   end Write_U16_BE_Into_Checked;

   function Write_U32_BE
     (Writer : in out Byte_Writer;
      Value  : Interfaces.Unsigned_32) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Write_U32_BE_Checked (Writer, Value, Status);
      return Status;
   end Write_U32_BE;

   procedure Write_U32_BE_Checked
     (Writer : in out Byte_Writer;
      Value  : Interfaces.Unsigned_32;
      Status : out Results.Status)
   is
   begin
      Write_U32_BE_Into_Checked (Writer.Data.all, Writer.Cursor, Value, Status);
   end Write_U32_BE_Checked;

   procedure Write_U32_BE_Into_Checked
     (Data   : in out Shaping.Byte_Array;
      Cursor : in out Shaping.Byte_Count;
      Value  : Interfaces.Unsigned_32;
      Status : out Results.Status)
      with SPARK_Mode
   is
   begin
      if not Has_Capacity_In (Data, Cursor, 4) then
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Write_Byte_Into_Checked
          (Data, Cursor, Shaping.Byte ((Value / 16#01_00_00_00#) mod 16#100#), Status);
      if not Results.Is_Success (Status) then
         return;
      end if;

      Write_Byte_Into_Checked
          (Data, Cursor, Shaping.Byte ((Value / 16#00_01_00_00#) mod 16#100#), Status);
      if not Results.Is_Success (Status) then
         return;
      end if;

      Write_Byte_Into_Checked
          (Data, Cursor, Shaping.Byte ((Value / 16#00_00_01_00#) mod 16#100#), Status);
      if not Results.Is_Success (Status) then
         return;
      end if;

      Write_Byte_Into_Checked (Data, Cursor, Shaping.Byte (Value mod 16#100#), Status);
   end Write_U32_BE_Into_Checked;

   function Write_Byte_At
     (Writer : Byte_Writer;
      Offset : Shaping.Byte_Count;
      Value  : Shaping.Byte) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Write_Byte_At_Checked (Writer, Offset, Value, Status);
      return Status;
   end Write_Byte_At;

   procedure Write_Byte_At_Checked
     (Writer : Byte_Writer;
      Offset : Shaping.Byte_Count;
      Value  : Shaping.Byte;
      Status : out Results.Status)
   is
   begin
      Write_Byte_At_Into_Checked (Writer.Data.all, Offset, Value, Status);
   end Write_Byte_At_Checked;

   procedure Write_Byte_At_Into_Checked
     (Data   : in out Shaping.Byte_Array;
      Offset : Shaping.Byte_Count;
      Value  : Shaping.Byte;
      Status : out Results.Status)
      with SPARK_Mode
   is
   begin
      if not Has_Bytes_At_In (Data, Offset, 1) then
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Set_Byte_At (Data, Offset, Value);
      Status := Results.Success;
   end Write_Byte_At_Into_Checked;

   function Write_U16_BE_At
     (Writer : Byte_Writer;
      Offset : Shaping.Byte_Count;
      Value  : Natural) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Write_U16_BE_At_Checked (Writer, Offset, Value, Status);
      return Status;
   end Write_U16_BE_At;

   procedure Write_U16_BE_At_Checked
     (Writer : Byte_Writer;
      Offset : Shaping.Byte_Count;
      Value  : Natural;
      Status : out Results.Status)
   is
   begin
      Write_U16_BE_At_Into_Checked (Writer.Data.all, Offset, Value, Status);
   end Write_U16_BE_At_Checked;

   procedure Write_U16_BE_At_Into_Checked
     (Data   : in out Shaping.Byte_Array;
      Offset : Shaping.Byte_Count;
      Value  : Natural;
      Status : out Results.Status)
      with SPARK_Mode
   is
   begin
      if Value > 16#FFFF# then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;
      if not Has_Bytes_At_In (Data, Offset, 2) then
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Write_Byte_At_Into_Checked
        (Data, Offset, Shaping.Byte (Value / 16#100#), Status);
      if not Results.Is_Success (Status) then
         return;
      end if;

      Write_Byte_At_Into_Checked
        (Data, Offset + 1, Shaping.Byte (Value mod 16#100#), Status);
   end Write_U16_BE_At_Into_Checked;

   function Write_U32_BE_At
     (Writer : Byte_Writer;
      Offset : Shaping.Byte_Count;
      Value  : Interfaces.Unsigned_32) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Write_U32_BE_At_Checked (Writer, Offset, Value, Status);
      return Status;
   end Write_U32_BE_At;

   procedure Write_U32_BE_At_Checked
     (Writer : Byte_Writer;
      Offset : Shaping.Byte_Count;
      Value  : Interfaces.Unsigned_32;
      Status : out Results.Status)
   is
   begin
      Write_U32_BE_At_Into_Checked (Writer.Data.all, Offset, Value, Status);
   end Write_U32_BE_At_Checked;

   procedure Write_U32_BE_At_Into_Checked
     (Data   : in out Shaping.Byte_Array;
      Offset : Shaping.Byte_Count;
      Value  : Interfaces.Unsigned_32;
      Status : out Results.Status)
      with SPARK_Mode
   is
   begin
      if not Has_Bytes_At_In (Data, Offset, 4) then
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Write_Byte_At_Into_Checked
        (Data,
         Offset,
         Shaping.Byte ((Value / 16#01_00_00_00#) mod 16#100#),
         Status);
      if not Results.Is_Success (Status) then
         return;
      end if;

      Write_Byte_At_Into_Checked
        (Data,
         Offset + 1,
         Shaping.Byte ((Value / 16#00_01_00_00#) mod 16#100#),
         Status);
      if not Results.Is_Success (Status) then
         return;
      end if;

      Write_Byte_At_Into_Checked
        (Data,
         Offset + 2,
         Shaping.Byte ((Value / 16#00_00_01_00#) mod 16#100#),
         Status);
      if not Results.Is_Success (Status) then
         return;
      end if;

      Write_Byte_At_Into_Checked
        (Data, Offset + 3, Shaping.Byte (Value mod 16#100#), Status);
   end Write_U32_BE_At_Into_Checked;

   function Write_Bytes
     (Writer : in out Byte_Writer;
      Data   : Shaping.Byte_Array) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Write_Bytes_Checked (Writer, Data, Status);
      return Status;
   end Write_Bytes;

   procedure Write_Bytes_Checked
     (Writer : in out Byte_Writer;
      Data   : Shaping.Byte_Array;
      Status : out Results.Status)
   is
   begin
      Write_Bytes_Into_Checked (Writer.Data.all, Writer.Cursor, Data, Status);
   end Write_Bytes_Checked;

   procedure Write_Bytes_Into_Checked
     (Output : in out Shaping.Byte_Array;
      Cursor : in out Shaping.Byte_Count;
      Data   : Shaping.Byte_Array;
      Status : out Results.Status)
      with SPARK_Mode
   is
   begin
      if not Has_Capacity_In (Output, Cursor, Shaping.Byte_Count (Data'Length)) then
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      for Value of Data loop
         Write_Byte_Into_Checked (Output, Cursor, Value, Status);
         pragma Assert (Results.Is_Success (Status));
      end loop;

      Status := Results.Success;
   end Write_Bytes_Into_Checked;

   function Pad_To
     (Writer    : in out Byte_Writer;
      Alignment : Positive) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Pad_To_Checked (Writer, Alignment, Status);
      return Status;
   end Pad_To;

   procedure Pad_To_Checked
     (Writer    : in out Byte_Writer;
      Alignment : Positive;
      Status    : out Results.Status)
   is
   begin
      Pad_To_Into_Checked (Writer.Data.all, Writer.Cursor, Alignment, Status);
   end Pad_To_Checked;

   procedure Pad_To_Into_Checked
     (Data      : in out Shaping.Byte_Array;
      Cursor    : in out Shaping.Byte_Count;
      Alignment : Positive;
      Status    : out Results.Status)
      with SPARK_Mode
   is
   begin
      while Natural (Cursor) mod Alignment /= 0 loop
         Write_Byte_Into_Checked (Data, Cursor, 0, Status);
         if not Results.Is_Success (Status) then
            return;
         end if;
      end loop;

      Status := Results.Success;
   end Pad_To_Into_Checked;

end Shaping.Internal.Byte_Writers;
