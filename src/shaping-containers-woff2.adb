with Shaping.Errors;
with Shaping.Internal.Byte_Views;
with Shaping.Internal.SFNT;

package body Shaping.Containers.WOFF2
  with SPARK_Mode
is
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
end Shaping.Containers.WOFF2;
