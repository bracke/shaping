with Shaping.Errors;

package body Shaping.Internal.Byte_Writers is
   use type Interfaces.Unsigned_32;

   function Has_Capacity
     (Writer : Byte_Writer;
      Count  : Shaping.Byte_Count) return Boolean;

   function Has_Bytes_At
     (Writer : Byte_Writer;
      Offset : Shaping.Byte_Count;
      Count  : Shaping.Byte_Count) return Boolean;

   function Has_Capacity
     (Writer : Byte_Writer;
      Count  : Shaping.Byte_Count) return Boolean
   is
      Capacity : constant Shaping.Byte_Count :=
        Shaping.Byte_Count (Writer.Data'Length);
   begin
      return Writer.Cursor <= Capacity
        and then Count <= Capacity - Writer.Cursor;
   end Has_Capacity;

   function Has_Bytes_At
     (Writer : Byte_Writer;
      Offset : Shaping.Byte_Count;
      Count  : Shaping.Byte_Count) return Boolean
   is
      Capacity : constant Shaping.Byte_Count :=
        Shaping.Byte_Count (Writer.Data'Length);
   begin
      return Offset <= Capacity
        and then Count <= Capacity - Offset;
   end Has_Bytes_At;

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
   is
   begin
      if not Has_Capacity (Writer, 1) then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      Writer.Data (Writer.Data'First + Natural (Writer.Cursor)) := Value;
      Writer.Cursor := Writer.Cursor + 1;
      return Results.Success;
   end Write_Byte;

   function Write_U16_BE
     (Writer : in out Byte_Writer;
      Value  : Natural) return Results.Status
   is
      Status : Results.Status;
   begin
      if Value > 16#FFFF# then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Status := Write_Byte (Writer, Shaping.Byte (Value / 16#100#));
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      return Write_Byte (Writer, Shaping.Byte (Value mod 16#100#));
   end Write_U16_BE;

   function Write_U32_BE
     (Writer : in out Byte_Writer;
      Value  : Interfaces.Unsigned_32) return Results.Status
   is
      Status : Results.Status;
   begin
      Status :=
        Write_Byte
          (Writer, Shaping.Byte ((Value / 16#01_00_00_00#) mod 16#100#));
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status :=
        Write_Byte
          (Writer, Shaping.Byte ((Value / 16#00_01_00_00#) mod 16#100#));
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status :=
        Write_Byte
          (Writer, Shaping.Byte ((Value / 16#00_00_01_00#) mod 16#100#));
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      return Write_Byte (Writer, Shaping.Byte (Value mod 16#100#));
   end Write_U32_BE;

   function Write_Byte_At
     (Writer : Byte_Writer;
      Offset : Shaping.Byte_Count;
      Value  : Shaping.Byte) return Results.Status
   is
   begin
      if not Has_Bytes_At (Writer, Offset, 1) then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      Writer.Data (Writer.Data'First + Natural (Offset)) := Value;
      return Results.Success;
   end Write_Byte_At;

   function Write_U16_BE_At
     (Writer : Byte_Writer;
      Offset : Shaping.Byte_Count;
      Value  : Natural) return Results.Status
   is
      Status : Results.Status;
   begin
      if Value > 16#FFFF# then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Status := Write_Byte_At (Writer, Offset, Shaping.Byte (Value / 16#100#));
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      return Write_Byte_At
        (Writer, Offset + 1, Shaping.Byte (Value mod 16#100#));
   end Write_U16_BE_At;

   function Write_U32_BE_At
     (Writer : Byte_Writer;
      Offset : Shaping.Byte_Count;
      Value  : Interfaces.Unsigned_32) return Results.Status
   is
      Status : Results.Status;
   begin
      Status := Write_Byte_At
        (Writer,
         Offset,
         Shaping.Byte ((Value / 16#01_00_00_00#) mod 16#100#));
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Write_Byte_At
        (Writer,
         Offset + 1,
         Shaping.Byte ((Value / 16#00_01_00_00#) mod 16#100#));
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Write_Byte_At
        (Writer,
         Offset + 2,
         Shaping.Byte ((Value / 16#00_00_01_00#) mod 16#100#));
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      return Write_Byte_At
        (Writer, Offset + 3, Shaping.Byte (Value mod 16#100#));
   end Write_U32_BE_At;

   function Write_Bytes
     (Writer : in out Byte_Writer;
      Data   : Shaping.Byte_Array) return Results.Status
   is
      Status : Results.Status;
   begin
      if not Has_Capacity (Writer, Shaping.Byte_Count (Data'Length)) then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      for Value of Data loop
         Status := Write_Byte (Writer, Value);
         pragma Assert (Results.Is_Success (Status));
      end loop;

      return Results.Success;
   end Write_Bytes;

   function Pad_To
     (Writer    : in out Byte_Writer;
      Alignment : Positive) return Results.Status
   is
      Status : Results.Status;
   begin
      while Natural (Writer.Cursor) mod Alignment /= 0 loop
         Status := Write_Byte (Writer, 0);
         if not Results.Is_Success (Status) then
            return Status;
         end if;
      end loop;

      return Results.Success;
   end Pad_To;

end Shaping.Internal.Byte_Writers;
