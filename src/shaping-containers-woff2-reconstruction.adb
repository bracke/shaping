with Interfaces;
with Shaping.Errors;

package body Shaping.Containers.WOFF2.Reconstruction
is
   use type Shaping.Tags.Table_Tag;
   use type Interfaces.Unsigned_32;

   function Same_Table_Info (Left : WOFF2.Table_Info; Right : WOFF2.Table_Info) return Boolean;

   function Same_Table_Info (Left : WOFF2.Table_Info; Right : WOFF2.Table_Info) return Boolean is
   begin
      return WOFF2.Tag (Left) = WOFF2.Tag (Right)
        and then WOFF2.Offset (Left) = WOFF2.Offset (Right)
        and then WOFF2.Length (Left) = WOFF2.Length (Right)
        and then WOFF2.Original_Length (Left) = WOFF2.Original_Length (Right)
        and then WOFF2.Transformed_Length (Left) = WOFF2.Transformed_Length (Right)
        and then WOFF2.Transform_Version (Left) = WOFF2.Transform_Version (Right)
        and then WOFF2.Checksum (Left) = WOFF2.Checksum (Right);
   end Same_Table_Info;

   function Reconstruct_Table
     (Data    : not null Shaping.Byte_Array_Access;
      Info    : WOFF2.Table_Info;
      Output  : in out Shaping.Byte_Array;
      Written : out Natural) return Shaping.Results.Status
      with SPARK_Mode => Off
   is
      Container_Status : WOFF2.WOFF2_Status;
      Current_Info : WOFF2.Table_Info;
      Table_Count : Natural;
      Required : constant Natural := Natural (WOFF2.Original_Length (Info));
      Validation_Status : Shaping.Results.Status;
      Byte_Value : Shaping.Byte;
   begin
      Written := 0;
      if Required = 0 then
         return Shaping.Results.Success;
      elsif Output'Length < Required then
         return Shaping.Results.Failure (Shaping.Errors.Capacity_Exceeded);
      end if;

      Validation_Status := WOFF2.Validate_Bytes (Data, Container_Status, Table_Count);
      if not Shaping.Results.Is_Success (Validation_Status) then
         return Validation_Status;
      elsif WOFF2.Is_Transformed (Info) then
         return Shaping.Results.Failure (Shaping.Errors.Unsupported_Format);
      end if;

      Validation_Status := WOFF2.Find_Table (Data, WOFF2.Tag (Info), Current_Info);
      if not Shaping.Results.Is_Success (Validation_Status) then
         return Shaping.Results.Failure (Shaping.Errors.Invalid_Argument);
      elsif not Same_Table_Info (Info, Current_Info) then
         return Shaping.Results.Failure (Shaping.Errors.Invalid_Argument);
      end if;

      for Index in 0 .. Required - 1 loop
         Validation_Status :=
           WOFF2.Read_Table_Byte (Data, Info, Shaping.Table_Offset (Index), Byte_Value);
         if not Shaping.Results.Is_Success (Validation_Status) then
            Written := 0;
            return Validation_Status;
         end if;
         Output (Output'First + Index) := Byte_Value;
      end loop;

      Written := Required;
      return Shaping.Results.Success;
   end Reconstruct_Table;
end Shaping.Containers.WOFF2.Reconstruction;
