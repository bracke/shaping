with Shaping.Errors;
with Shaping.Internal.Byte_Views;
with Shaping.Internal.SFNT;

package body Shaping.Containers.WOFF2
  with SPARK_Mode
is
   use type Interfaces.Unsigned_32;

   function Empty_Table_Info return Table_Info;

   function Packed_Tag (Tag : Shaping.Tags.Table_Tag) return Interfaces.Unsigned_32;

   function To_Table_Tag (Value : Interfaces.Unsigned_32) return Shaping.Tags.Table_Tag;

   function To_Table_Info
     (Info : Shaping.Internal.SFNT.Table_Directory_Record) return Table_Info;

   function Empty_Table_Info return Table_Info is
   begin
      return
        (Stored_Tag => [1 => 0, 2 => 0, 3 => 0, 4 => 0],
         Stored_Offset => 0,
         Stored_Length => 0,
         Stored_Checksum => 0);
   end Empty_Table_Info;

   function Packed_Tag (Tag : Shaping.Tags.Table_Tag) return Interfaces.Unsigned_32 is
   begin
      return
        Interfaces.Unsigned_32 (Tag (1)) * 16#01_00_00_00#
        + Interfaces.Unsigned_32 (Tag (2)) * 16#00_01_00_00#
        + Interfaces.Unsigned_32 (Tag (3)) * 16#00_00_01_00#
        + Interfaces.Unsigned_32 (Tag (4));
   end Packed_Tag;

   function To_Table_Tag (Value : Interfaces.Unsigned_32) return Shaping.Tags.Table_Tag is
   begin
      return
        [1 => Shaping.Byte ((Value / 16#01_00_00_00#) mod 16#100#),
         2 => Shaping.Byte ((Value / 16#00_01_00_00#) mod 16#100#),
         3 => Shaping.Byte ((Value / 16#00_00_01_00#) mod 16#100#),
         4 => Shaping.Byte (Value mod 16#100#)];
   end To_Table_Tag;

   function To_Table_Info
     (Info : Shaping.Internal.SFNT.Table_Directory_Record) return Table_Info
   is
   begin
      return
        (Stored_Tag => To_Table_Tag (Info.Tag),
         Stored_Offset => Shaping.Table_Offset (Info.Offset),
         Stored_Length => Shaping.Table_Length (Info.Length),
         Stored_Checksum => Info.Checksum);
   end To_Table_Info;

   function Is_Inspected (Status : WOFF2_Status) return Boolean is
   begin
      return Status /= Not_Inspected;
   end Is_Inspected;

   function Is_Valid (Status : WOFF2_Status) return Boolean is
   begin
      return Status = Structurally_Valid;
   end Is_Valid;

   function Is_Invalid (Status : WOFF2_Status) return Boolean is
   begin
      return Status = Structurally_Invalid;
   end Is_Invalid;

   function Validate_Bytes
     (Data   : not null Shaping.Byte_Array_Access;
      Status : out WOFF2_Status) return Shaping.Results.Status
      with SPARK_Mode => Off
   is
      Table_Count : Natural;
   begin
      return Validate_Bytes (Data, Status, Table_Count);
   end Validate_Bytes;

   function Validate_Bytes
     (Data        : not null Shaping.Byte_Array_Access;
      Status      : out WOFF2_Status;
      Table_Count : out Natural) return Shaping.Results.Status
      with SPARK_Mode => Off
   is
      View : constant Shaping.Internal.Byte_Views.Byte_View :=
        Shaping.Internal.Byte_Views.Borrow (Data);
      Format : Shaping.Containers.Container_Format;
      Face_Count : Natural;
      Result : Shaping.Results.Status;
   begin
      Status := Structurally_Invalid;
      Table_Count := 0;
      Result :=
        Shaping.Internal.SFNT.Validate_Container
          (View => View,
           Format => Format,
           Face_Count => Face_Count,
           First_Table_Count => Table_Count);

      if Shaping.Results.Is_Success (Result) and then Format = WOFF2_Format then
         Status := Structurally_Valid;
         return Result;
      end if;

      Table_Count := 0;
      if Shaping.Results.Is_Success (Result) then
         return Shaping.Results.Failure (Shaping.Errors.Malformed_Font);
      end if;

      return Result;
   end Validate_Bytes;

   function Table
     (Data  : not null Shaping.Byte_Array_Access;
      Index : Positive;
      Info  : out Table_Info) return Shaping.Results.Status
      with SPARK_Mode => Off
   is
      View : constant Shaping.Internal.Byte_Views.Byte_View :=
        Shaping.Internal.Byte_Views.Borrow (Data);
      Container_Status : WOFF2_Status;
      Table_Count : Natural;
      Raw_Info : Shaping.Internal.SFNT.Table_Directory_Record;
      Result : Shaping.Results.Status;
   begin
      Info := Empty_Table_Info;
      Result := Validate_Bytes (Data, Container_Status, Table_Count);
      if not Shaping.Results.Is_Success (Result) then
         return Result;
      end if;

      Result :=
        Shaping.Internal.SFNT.Table_Record
          (View => View,
           Face => 0,
           Index => Index,
           Info => Raw_Info);

      if Shaping.Results.Is_Success (Result) then
         Info := To_Table_Info (Raw_Info);
      else
         Info := Empty_Table_Info;
      end if;

      return Result;
   end Table;

   function Find_Table
     (Data : not null Shaping.Byte_Array_Access;
      Tag  : Shaping.Tags.Table_Tag;
      Info : out Table_Info) return Shaping.Results.Status
      with SPARK_Mode => Off
   is
      View : constant Shaping.Internal.Byte_Views.Byte_View :=
        Shaping.Internal.Byte_Views.Borrow (Data);
      Container_Status : WOFF2_Status;
      Table_Count : Natural;
      Raw_Info : Shaping.Internal.SFNT.Table_Directory_Record;
      Result : Shaping.Results.Status;
   begin
      Info := Empty_Table_Info;
      Result := Validate_Bytes (Data, Container_Status, Table_Count);
      if not Shaping.Results.Is_Success (Result) then
         return Result;
      end if;

      Result :=
        Shaping.Internal.SFNT.Find_Table
          (View => View,
           Face => 0,
           Tag => Packed_Tag (Tag),
           Info => Raw_Info);

      if Shaping.Results.Is_Success (Result) then
         Info := To_Table_Info (Raw_Info);
      else
         Info := Empty_Table_Info;
      end if;

      return Result;
   end Find_Table;

   function Contains_Table
     (Data : not null Shaping.Byte_Array_Access;
      Tag  : Shaping.Tags.Table_Tag) return Boolean
      with SPARK_Mode => Off
   is
      Info : Table_Info;
      Result : constant Shaping.Results.Status := Find_Table (Data, Tag, Info);
   begin
      return Shaping.Results.Is_Success (Result);
   end Contains_Table;

   function Tag (Info : Table_Info) return Shaping.Tags.Table_Tag is
   begin
      return Info.Stored_Tag;
   end Tag;

   function Offset (Info : Table_Info) return Table_Offset is
   begin
      return Info.Stored_Offset;
   end Offset;

   function Length (Info : Table_Info) return Table_Length is
   begin
      return Info.Stored_Length;
   end Length;

   function Checksum (Info : Table_Info) return Interfaces.Unsigned_32 is
   begin
      return Info.Stored_Checksum;
   end Checksum;
end Shaping.Containers.WOFF2;
