with Shaping.Errors;
with Shaping.Internal.Byte_Views;
with Shaping.Internal.SFNT;

package body Shaping.Containers.WOFF2
  with SPARK_Mode
is
   use type Interfaces.Unsigned_32;
   use type Interfaces.Unsigned_64;
   use type Shaping.Tags.Table_Tag;

   Signature_TrueType : constant Flavor_Value := 16#0001_0000#;
   Signature_OTTO : constant Flavor_Value := 16#4F54_544F#;
   Signature_True : constant Flavor_Value := 16#7472_7565#;

   function Empty_Header_Info return Header_Info;

   function Empty_Table_Info return Table_Info;

   function Empty_Block_Info return Block_Info;

   function Packed_Tag (Tag : Shaping.Tags.Table_Tag) return Interfaces.Unsigned_32;

   function To_Table_Tag (Value : Interfaces.Unsigned_32) return Shaping.Tags.Table_Tag;

   function To_Table_Info
     (Info : Shaping.Internal.SFNT.Table_Directory_Record) return Table_Info;

   function Same_Block_Info (Left : Block_Info; Right : Block_Info) return Boolean;

   function Same_Table_Info (Left : Table_Info; Right : Table_Info) return Boolean;

   function Read_Block
     (Data            : not null Shaping.Byte_Array_Access;
      Offset_Field    : Shaping.Byte_Count;
      Length_Field    : Shaping.Byte_Count;
      Original_Field  : Shaping.Byte_Count;
      Info            : out Block_Info) return Shaping.Results.Status
      with SPARK_Mode => Off;

   function Absolute_Block_Offset
     (Info   : Block_Info;
      Offset : Table_Offset;
      Value  : out Byte_Count) return Shaping.Results.Status
      with SPARK_Mode => Off;

   function Absolute_Table_Offset
     (Info   : Table_Info;
      Offset : Table_Offset;
      Value  : out Byte_Count) return Shaping.Results.Status
      with SPARK_Mode => Off;

   function Empty_Header_Info return Header_Info is
   begin
      return
        (Stored_Flavor => 0,
         Stored_Declared_Length => 0,
         Stored_Table_Count => 0,
         Stored_Total_SFNT_Size => 0,
         Stored_Total_Compressed_Size => 0);
   end Empty_Header_Info;

   function Empty_Table_Info return Table_Info is
   begin
      return
        (Stored_Tag => [1 => 0, 2 => 0, 3 => 0, 4 => 0],
         Stored_Offset => 0,
         Stored_Length => 0,
         Stored_Original_Length => 0,
         Stored_Transformed_Length => 0,
         Stored_Transform_Version => 0,
         Stored_Checksum => 0);
   end Empty_Table_Info;

   function Empty_Block_Info return Block_Info is
   begin
      return
        (Stored_Offset => 0,
         Stored_Length => 0,
         Stored_Original_Length => 0);
   end Empty_Block_Info;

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
         Stored_Original_Length => Shaping.Table_Length (Info.Original_Length),
         Stored_Transformed_Length => Shaping.Table_Length (Info.Transformed_Length),
         Stored_Transform_Version => Info.Transform_Version,
         Stored_Checksum => Info.Checksum);
   end To_Table_Info;

   function Same_Block_Info (Left : Block_Info; Right : Block_Info) return Boolean is
   begin
      return Left.Stored_Offset = Right.Stored_Offset
        and then Left.Stored_Length = Right.Stored_Length
        and then Left.Stored_Original_Length = Right.Stored_Original_Length;
   end Same_Block_Info;

   function Same_Table_Info (Left : Table_Info; Right : Table_Info) return Boolean is
   begin
      return Left.Stored_Tag = Right.Stored_Tag
        and then Left.Stored_Offset = Right.Stored_Offset
        and then Left.Stored_Length = Right.Stored_Length
        and then Left.Stored_Original_Length = Right.Stored_Original_Length
        and then Left.Stored_Transformed_Length = Right.Stored_Transformed_Length
        and then Left.Stored_Transform_Version = Right.Stored_Transform_Version
        and then Left.Stored_Checksum = Right.Stored_Checksum;
   end Same_Table_Info;

   function Read_Block
     (Data            : not null Shaping.Byte_Array_Access;
      Offset_Field    : Shaping.Byte_Count;
      Length_Field    : Shaping.Byte_Count;
      Original_Field  : Shaping.Byte_Count;
      Info            : out Block_Info) return Shaping.Results.Status
      with SPARK_Mode => Off
   is
      View : constant Shaping.Internal.Byte_Views.Byte_View :=
        Shaping.Internal.Byte_Views.Borrow (Data);
      Container_Status : WOFF2_Status;
      Table_Count : Natural;
      Raw_Offset : Interfaces.Unsigned_32;
      Raw_Length : Interfaces.Unsigned_32;
      Raw_Original_Length : Interfaces.Unsigned_32;
      Result : Shaping.Results.Status;
   begin
      Info := Empty_Block_Info;
      Result := Validate_Bytes (Data, Container_Status, Table_Count);
      if not Shaping.Results.Is_Success (Result) then
         return Result;
      end if;

      Result := Shaping.Internal.Byte_Views.Read_U32_BE (View, Offset_Field, Raw_Offset);
      if not Shaping.Results.Is_Success (Result) then
         return Result;
      end if;

      Result := Shaping.Internal.Byte_Views.Read_U32_BE (View, Length_Field, Raw_Length);
      if not Shaping.Results.Is_Success (Result) then
         return Result;
      end if;

      if Raw_Length = 0 then
         return Shaping.Results.Success;
      end if;

      Result :=
        Shaping.Internal.Byte_Views.Read_U32_BE
          (View, Original_Field, Raw_Original_Length);
      if not Shaping.Results.Is_Success (Result) then
         return Result;
      end if;

      Info :=
        (Stored_Offset => Shaping.Table_Offset (Raw_Offset),
         Stored_Length => Shaping.Table_Length (Raw_Length),
         Stored_Original_Length => Shaping.Table_Length (Raw_Original_Length));
      return Shaping.Results.Success;
   end Read_Block;

   function Absolute_Block_Offset
     (Info   : Block_Info;
      Offset : Table_Offset;
      Value  : out Byte_Count) return Shaping.Results.Status
      with SPARK_Mode => Off
   is
      End_Offset : constant Interfaces.Unsigned_64 :=
        Interfaces.Unsigned_64 (Offset) + Interfaces.Unsigned_64'(1);
      Absolute : constant Interfaces.Unsigned_64 :=
        Interfaces.Unsigned_64 (Info.Stored_Offset)
        + Interfaces.Unsigned_64 (Offset);
   begin
      Value := 0;
      if End_Offset > Interfaces.Unsigned_64 (Info.Stored_Length) then
         return Shaping.Results.Failure (Shaping.Errors.Invalid_Argument);
      end if;

      if Absolute > Interfaces.Unsigned_64 (Byte_Count'Last) then
         return Shaping.Results.Failure (Shaping.Errors.Arithmetic_Overflow);
      end if;

      Value := Byte_Count (Absolute);
      return Shaping.Results.Success;
   end Absolute_Block_Offset;

   function Absolute_Table_Offset
     (Info   : Table_Info;
      Offset : Table_Offset;
      Value  : out Byte_Count) return Shaping.Results.Status
      with SPARK_Mode => Off
   is
      Absolute : Interfaces.Unsigned_64;
   begin
      Value := 0;
      if Info.Stored_Length = 0
        or else Interfaces.Unsigned_32 (Offset) >= Interfaces.Unsigned_32 (Info.Stored_Length)
      then
         return Shaping.Results.Failure (Shaping.Errors.Invalid_Argument);
      end if;

      Absolute := Interfaces.Unsigned_64 (Info.Stored_Offset) + Interfaces.Unsigned_64 (Offset);
      if Absolute > Interfaces.Unsigned_64 (Byte_Count'Last) then
         return Shaping.Results.Failure (Shaping.Errors.Arithmetic_Overflow);
      end if;

      Value := Byte_Count (Absolute);
      return Shaping.Results.Success;
   end Absolute_Table_Offset;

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

   function Image (Status : WOFF2_Status) return String is
   begin
      case Status is
         when Not_Inspected =>
            return "not-inspected";
         when Structurally_Valid =>
            return "structurally-valid";
         when Structurally_Invalid =>
            return "structurally-invalid";
      end case;
   end Image;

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

   function Header
     (Data : not null Shaping.Byte_Array_Access;
      Info : out Header_Info) return Shaping.Results.Status
      with SPARK_Mode => Off
   is
      View : constant Shaping.Internal.Byte_Views.Byte_View :=
        Shaping.Internal.Byte_Views.Borrow (Data);
      Container_Status : WOFF2_Status;
      Raw_Count : Natural;
      Raw_Flavor : Interfaces.Unsigned_32;
      Raw_Length : Interfaces.Unsigned_32;
      Raw_Total_SFNT_Size : Interfaces.Unsigned_32;
      Raw_Total_Compressed_Size : Interfaces.Unsigned_32;
      Result : Shaping.Results.Status;
   begin
      Info := Empty_Header_Info;
      Result := Validate_Bytes (Data, Container_Status, Raw_Count);
      if not Shaping.Results.Is_Success (Result) then
         return Result;
      end if;

      Result := Shaping.Internal.Byte_Views.Read_U32_BE (View, 4, Raw_Flavor);
      if not Shaping.Results.Is_Success (Result) then
         return Result;
      end if;

      Result := Shaping.Internal.Byte_Views.Read_U32_BE (View, 8, Raw_Length);
      if not Shaping.Results.Is_Success (Result) then
         return Result;
      end if;

      Result := Shaping.Internal.Byte_Views.Read_U32_BE (View, 16, Raw_Total_SFNT_Size);
      if not Shaping.Results.Is_Success (Result) then
         return Result;
      end if;

      Result :=
        Shaping.Internal.Byte_Views.Read_U32_BE
          (View, 20, Raw_Total_Compressed_Size);
      if not Shaping.Results.Is_Success (Result) then
         return Result;
      end if;

      Info :=
        (Stored_Flavor => Flavor_Value (Raw_Flavor),
         Stored_Declared_Length => Shaping.Byte_Count (Raw_Length),
         Stored_Table_Count => Raw_Count,
         Stored_Total_SFNT_Size => Shaping.Byte_Count (Raw_Total_SFNT_Size),
         Stored_Total_Compressed_Size => Shaping.Byte_Count (Raw_Total_Compressed_Size));
      return Shaping.Results.Success;
   end Header;

   function Flavor (Info : Header_Info) return Flavor_Value is
   begin
      return Info.Stored_Flavor;
   end Flavor;

   function Classify_Flavor (Value : Flavor_Value) return Flavor_Kind is
   begin
      if Value = Signature_TrueType or else Value = Signature_True then
         return TrueType_Flavor;
      elsif Value = Signature_OTTO then
         return CFF_Flavor;
      end if;

      return Unknown_Flavor;
   end Classify_Flavor;

   function Flavor_Category (Info : Header_Info) return Flavor_Kind is
   begin
      return Classify_Flavor (Info.Stored_Flavor);
   end Flavor_Category;

   function Is_TrueType (Value : Flavor_Value) return Boolean is
   begin
      return Classify_Flavor (Value) = TrueType_Flavor;
   end Is_TrueType;

   function Is_CFF (Value : Flavor_Value) return Boolean is
   begin
      return Classify_Flavor (Value) = CFF_Flavor;
   end Is_CFF;

   function Is_CFF2 (Value : Flavor_Value) return Boolean is
   begin
      return Classify_Flavor (Value) = CFF2_Flavor;
   end Is_CFF2;

   function Image (Kind : Flavor_Kind) return String is
   begin
      case Kind is
         when TrueType_Flavor =>
            return "truetype";
         when CFF_Flavor =>
            return "cff";
         when CFF2_Flavor =>
            return "cff2";
         when Unknown_Flavor =>
            return "unknown";
      end case;
   end Image;

   function Declared_Length (Info : Header_Info) return Byte_Count is
   begin
      return Info.Stored_Declared_Length;
   end Declared_Length;

   function Table_Count (Info : Header_Info) return Natural is
   begin
      return Info.Stored_Table_Count;
   end Table_Count;

   function Total_SFNT_Size (Info : Header_Info) return Byte_Count is
   begin
      return Info.Stored_Total_SFNT_Size;
   end Total_SFNT_Size;

   function Total_Compressed_Size (Info : Header_Info) return Byte_Count is
   begin
      return Info.Stored_Total_Compressed_Size;
   end Total_Compressed_Size;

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

   function Metadata_Block
     (Data : not null Shaping.Byte_Array_Access;
      Info : out Block_Info) return Shaping.Results.Status
      with SPARK_Mode => Off
   is
   begin
      return Read_Block (Data, 28, 32, 36, Info);
   end Metadata_Block;

   function Private_Block
     (Data : not null Shaping.Byte_Array_Access;
      Info : out Block_Info) return Shaping.Results.Status
      with SPARK_Mode => Off
   is
   begin
      return Read_Block (Data, 40, 44, 44, Info);
   end Private_Block;

   function Is_Present (Info : Block_Info) return Boolean is
   begin
      return Info.Stored_Length /= 0;
   end Is_Present;

   function Offset (Info : Block_Info) return Table_Offset is
   begin
      return Info.Stored_Offset;
   end Offset;

   function Length (Info : Block_Info) return Table_Length is
   begin
      return Info.Stored_Length;
   end Length;

   function Original_Length (Info : Block_Info) return Table_Length is
   begin
      return Info.Stored_Original_Length;
   end Original_Length;

   function Is_Compressed (Info : Block_Info) return Boolean is
   begin
      return Info.Stored_Length < Info.Stored_Original_Length;
   end Is_Compressed;

   function Read_Block_Byte
     (Data   : not null Shaping.Byte_Array_Access;
      Info   : Block_Info;
      Offset : Table_Offset;
      Value  : out Byte) return Shaping.Results.Status
      with SPARK_Mode => Off
   is
      View : constant Shaping.Internal.Byte_Views.Byte_View :=
        Shaping.Internal.Byte_Views.Borrow (Data);
      Container_Status : WOFF2_Status;
      Metadata_Info : Block_Info;
      Private_Info : Block_Info;
      Table_Count : Natural;
      Absolute : Byte_Count;
      Result : Shaping.Results.Status;
   begin
      Value := 0;
      Result := Validate_Bytes (Data, Container_Status, Table_Count);
      if not Shaping.Results.Is_Success (Result) then
         return Result;
      elsif Is_Compressed (Info) then
         return Shaping.Results.Failure (Shaping.Errors.Unsupported_Format);
      end if;

      Result := Metadata_Block (Data, Metadata_Info);
      if not Shaping.Results.Is_Success (Result) then
         return Result;
      end if;

      Result := Private_Block (Data, Private_Info);
      if not Shaping.Results.Is_Success (Result) then
         return Result;
      elsif not Same_Block_Info (Info, Metadata_Info)
        and then not Same_Block_Info (Info, Private_Info)
      then
         return Shaping.Results.Failure (Shaping.Errors.Invalid_Argument);
      end if;

      Result := Absolute_Block_Offset (Info, Offset, Absolute);
      if not Shaping.Results.Is_Success (Result) then
         return Result;
      end if;

      return Shaping.Internal.Byte_Views.Read_Byte (View, Absolute, Value);
   end Read_Block_Byte;

   function Read_Table_Byte
     (Data   : not null Shaping.Byte_Array_Access;
      Info   : Table_Info;
      Offset : Table_Offset;
      Value  : out Byte) return Shaping.Results.Status
      with SPARK_Mode => Off
   is
      View : constant Shaping.Internal.Byte_Views.Byte_View :=
        Shaping.Internal.Byte_Views.Borrow (Data);
      Container_Status : WOFF2_Status;
      Current_Info : Table_Info;
      Table_Count : Natural;
      Absolute : Byte_Count;
      Result : Shaping.Results.Status;
   begin
      Value := 0;
      Result := Validate_Bytes (Data, Container_Status, Table_Count);
      if not Shaping.Results.Is_Success (Result) then
         return Result;
      elsif Is_Transformed (Info) then
         return Shaping.Results.Failure (Shaping.Errors.Unsupported_Format);
      end if;

      Result := Find_Table (Data, Info.Stored_Tag, Current_Info);
      if not Shaping.Results.Is_Success (Result) then
         return Shaping.Results.Failure (Shaping.Errors.Invalid_Argument);
      elsif not Same_Table_Info (Info, Current_Info) then
         return Shaping.Results.Failure (Shaping.Errors.Invalid_Argument);
      end if;

      Result := Absolute_Table_Offset (Info, Offset, Absolute);
      if not Shaping.Results.Is_Success (Result) then
         return Result;
      end if;

      return Shaping.Internal.Byte_Views.Read_Byte (View, Absolute, Value);
   end Read_Table_Byte;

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

   function Original_Length (Info : Table_Info) return Table_Length is
   begin
      return Info.Stored_Original_Length;
   end Original_Length;

   function Transformed_Length (Info : Table_Info) return Table_Length is
   begin
      return Info.Stored_Transformed_Length;
   end Transformed_Length;

   function Transform_Version (Info : Table_Info) return Natural is
   begin
      return Info.Stored_Transform_Version;
   end Transform_Version;

   function Is_Transformed (Info : Table_Info) return Boolean is
   begin
      return Info.Stored_Transform_Version /= 0;
   end Is_Transformed;

   function Has_Readable_Table_Data (Info : Table_Info) return Boolean is
   begin
      return Info.Stored_Length > 0 and then not Is_Transformed (Info);
   end Has_Readable_Table_Data;

   function Checksum (Info : Table_Info) return Interfaces.Unsigned_32 is
   begin
      return Info.Stored_Checksum;
   end Checksum;
end Shaping.Containers.WOFF2;
