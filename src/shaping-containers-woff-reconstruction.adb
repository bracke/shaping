with Interfaces;
with Zlib;

with Shaping.Errors;

package body Shaping.Containers.WOFF.Reconstruction
is
   use type Interfaces.Unsigned_32;
   use type Shaping.Tags.Table_Tag;
   use type Zlib.Status_Code;

   function Same_Table_Info (Left : WOFF.Table_Info; Right : WOFF.Table_Info) return Boolean;

   function Same_Block_Info (Left : WOFF.Block_Info; Right : WOFF.Block_Info) return Boolean;

   function Block_Is_Current
     (Data : not null Shaping.Byte_Array_Access;
      Info : WOFF.Block_Info) return Boolean;

   function Map_Zlib_Status (Status : Zlib.Status_Code) return Shaping.Results.Status;

   function Same_Table_Info (Left : WOFF.Table_Info; Right : WOFF.Table_Info) return Boolean is
   begin
      return WOFF.Tag (Left) = WOFF.Tag (Right)
        and then WOFF.Offset (Left) = WOFF.Offset (Right)
        and then WOFF.Length (Left) = WOFF.Length (Right)
        and then WOFF.Original_Length (Left) = WOFF.Original_Length (Right)
        and then WOFF.Checksum (Left) = WOFF.Checksum (Right);
   end Same_Table_Info;

   function Same_Block_Info (Left : WOFF.Block_Info; Right : WOFF.Block_Info) return Boolean is
   begin
      return WOFF.Offset (Left) = WOFF.Offset (Right)
        and then WOFF.Length (Left) = WOFF.Length (Right)
        and then WOFF.Original_Length (Left) = WOFF.Original_Length (Right);
   end Same_Block_Info;

   function Block_Is_Current
     (Data : not null Shaping.Byte_Array_Access;
      Info : WOFF.Block_Info) return Boolean
   is
      Metadata_Info : WOFF.Block_Info;
      Private_Info : WOFF.Block_Info;
      Metadata_Status : constant Shaping.Results.Status :=
        WOFF.Metadata_Block (Data, Metadata_Info);
      Private_Status : constant Shaping.Results.Status :=
        WOFF.Private_Block (Data, Private_Info);
   begin
      return (Shaping.Results.Is_Success (Metadata_Status) and then Same_Block_Info (Info, Metadata_Info))
        or else (Shaping.Results.Is_Success (Private_Status) and then Same_Block_Info (Info, Private_Info));
   end Block_Is_Current;

   function Map_Zlib_Status (Status : Zlib.Status_Code) return Shaping.Results.Status is
   begin
      case Status is
         when Zlib.Ok =>
            return Shaping.Results.Success;
         when Zlib.Unsupported_Method | Zlib.Unsupported_Preset_Dictionary =>
            return Shaping.Results.Failure (Shaping.Errors.Unsupported_Format);
         when Zlib.Insufficient_Memory =>
            return Shaping.Results.Failure (Shaping.Errors.Capacity_Exceeded);
         when others =>
            return Shaping.Results.Failure (Shaping.Errors.Malformed_Font);
      end case;
   end Map_Zlib_Status;

   function Reconstruct_Table
     (Data    : not null Shaping.Byte_Array_Access;
      Info    : WOFF.Table_Info;
      Output  : in out Shaping.Byte_Array;
      Written : out Natural) return Shaping.Results.Status
      with SPARK_Mode => Off
   is
      Container_Status : WOFF.WOFF_Status;
      Current_Info : WOFF.Table_Info;
      Table_Count : Natural;
      Required : constant Natural := Natural (WOFF.Original_Length (Info));
      Stored_Length : constant Natural := Natural (WOFF.Length (Info));
      Stored_Offset : constant Natural := Natural (WOFF.Offset (Info));
      Validation_Status : Shaping.Results.Status;
      Byte_Value : Shaping.Byte;
   begin
      Written := 0;
      if Required = 0 then
         return Shaping.Results.Success;
      end if;

      if Output'Length < Required then
         return Shaping.Results.Failure (Shaping.Errors.Capacity_Exceeded);
      end if;

      Validation_Status := WOFF.Validate_Bytes (Data, Container_Status, Table_Count);
      if not Shaping.Results.Is_Success (Validation_Status) then
         return Validation_Status;
      end if;

      Validation_Status := WOFF.Find_Table (Data, WOFF.Tag (Info), Current_Info);
      if not Shaping.Results.Is_Success (Validation_Status) then
         return Shaping.Results.Failure (Shaping.Errors.Invalid_Argument);
      elsif not Same_Table_Info (Info, Current_Info) then
         return Shaping.Results.Failure (Shaping.Errors.Invalid_Argument);
      end if;

      if not WOFF.Is_Compressed (Info) then
         for Index in 0 .. Required - 1 loop
            Validation_Status :=
              WOFF.Read_Table_Byte (Data, Info, Shaping.Table_Offset (Index), Byte_Value);
            if not Shaping.Results.Is_Success (Validation_Status) then
               Written := 0;
               return Validation_Status;
            end if;
            Output (Output'First + Index) := Byte_Value;
         end loop;
         Written := Required;
         return Shaping.Results.Success;
      elsif Stored_Length = 0 then
         return Shaping.Results.Failure (Shaping.Errors.Malformed_Font);
      end if;

      declare
         Compressed : Zlib.Byte_Array (0 .. Stored_Length - 1);
         Zlib_Status : Zlib.Status_Code;
      begin
         for Index in Compressed'Range loop
            Compressed (Index) :=
              Zlib.Byte (Data.all (Data.all'First + Stored_Offset + Index));
         end loop;

         declare
            Decoded : constant Zlib.Byte_Array :=
              Zlib.Inflate_With_Header
                (Input => Compressed,
                 Header => Zlib.Zlib_Header,
                 Status => Zlib_Status);
            Inflate_Status : constant Shaping.Results.Status := Map_Zlib_Status (Zlib_Status);
         begin
            if not Shaping.Results.Is_Success (Inflate_Status) then
               return Inflate_Status;
            elsif Decoded'Length /= Required then
               return Shaping.Results.Failure (Shaping.Errors.Malformed_Font);
            end if;

            for Index in Decoded'Range loop
               Output (Output'First + Index - Decoded'First) := Shaping.Byte (Decoded (Index));
            end loop;
            Written := Required;
            return Shaping.Results.Success;
         end;
      end;
   end Reconstruct_Table;

   function Reconstruct_Block
     (Data    : not null Shaping.Byte_Array_Access;
      Info    : WOFF.Block_Info;
      Output  : in out Shaping.Byte_Array;
      Written : out Natural) return Shaping.Results.Status
      with SPARK_Mode => Off
   is
      Container_Status : WOFF.WOFF_Status;
      Table_Count : Natural;
      Required : constant Natural := Natural (WOFF.Original_Length (Info));
      Stored_Length : constant Natural := Natural (WOFF.Length (Info));
      Stored_Offset : constant Natural := Natural (WOFF.Offset (Info));
      Validation_Status : Shaping.Results.Status;
      Byte_Value : Shaping.Byte;
   begin
      Written := 0;
      if Required = 0 then
         return Shaping.Results.Success;
      elsif Output'Length < Required then
         return Shaping.Results.Failure (Shaping.Errors.Capacity_Exceeded);
      end if;

      Validation_Status := WOFF.Validate_Bytes (Data, Container_Status, Table_Count);
      if not Shaping.Results.Is_Success (Validation_Status) then
         return Validation_Status;
      elsif not Block_Is_Current (Data, Info) then
         return Shaping.Results.Failure (Shaping.Errors.Invalid_Argument);
      end if;

      if not WOFF.Is_Compressed (Info) then
         for Index in 0 .. Required - 1 loop
            Validation_Status :=
              WOFF.Read_Block_Byte (Data, Info, Shaping.Table_Offset (Index), Byte_Value);
            if not Shaping.Results.Is_Success (Validation_Status) then
               Written := 0;
               return Validation_Status;
            end if;
            Output (Output'First + Index) := Byte_Value;
         end loop;
         Written := Required;
         return Shaping.Results.Success;
      elsif Stored_Length = 0 then
         return Shaping.Results.Failure (Shaping.Errors.Malformed_Font);
      end if;

      declare
         Compressed : Zlib.Byte_Array (0 .. Stored_Length - 1);
         Zlib_Status : Zlib.Status_Code;
      begin
         for Index in Compressed'Range loop
            Compressed (Index) :=
              Zlib.Byte (Data.all (Data.all'First + Stored_Offset + Index));
         end loop;

         declare
            Decoded : constant Zlib.Byte_Array :=
              Zlib.Inflate_With_Header
                (Input => Compressed,
                 Header => Zlib.Zlib_Header,
                 Status => Zlib_Status);
            Inflate_Status : constant Shaping.Results.Status := Map_Zlib_Status (Zlib_Status);
         begin
            if not Shaping.Results.Is_Success (Inflate_Status) then
               return Inflate_Status;
            elsif Decoded'Length /= Required then
               return Shaping.Results.Failure (Shaping.Errors.Malformed_Font);
            end if;

            for Index in Decoded'Range loop
               Output (Output'First + Index - Decoded'First) := Shaping.Byte (Decoded (Index));
            end loop;
            Written := Required;
            return Shaping.Results.Success;
         end;
      end;
   end Reconstruct_Block;
end Shaping.Containers.WOFF.Reconstruction;
