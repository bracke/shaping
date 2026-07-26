with Shaping.Errors;

package body Shaping.Internal.Byte_Views is

   function Borrow (Data : not null Shaping.Byte_Array_Access) return Byte_View is
   begin
      return (Data => Data);
   end Borrow;

   function Length (View : Byte_View) return Shaping.Byte_Count is
   begin
      return Shaping.Byte_Count (View.Data'Length);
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

   function Byte_At
     (View   : Byte_View;
      Offset : Shaping.Byte_Count) return Shaping.Byte;

   function Byte_At
     (View   : Byte_View;
      Offset : Shaping.Byte_Count) return Shaping.Byte
   is
   begin
      return View.Data (View.Data'First + Natural (Offset));
   end Byte_At;

   function Read_Byte
     (View   : Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Shaping.Byte) return Results.Status
   is
   begin
      if not Has_Bytes (View, Offset, 1) then
         Value := 0;
         return Results.Failure (Errors.Malformed_Font);
      end if;

      Value := Byte_At (View, Offset);
      return Results.Success;
   end Read_Byte;

   function Read_U16_BE
     (View   : Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Natural) return Results.Status
   is
   begin
      if not Has_Bytes (View, Offset, 2) then
         Value := 0;
         return Results.Failure (Errors.Malformed_Font);
      end if;

      Value :=
        Natural (Byte_At (View, Offset)) * 16#100#
        + Natural (Byte_At (View, Offset + 1));
      return Results.Success;
   end Read_U16_BE;

   function Read_U32_BE
     (View   : Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Interfaces.Unsigned_32) return Results.Status
   is
      use type Interfaces.Unsigned_32;
   begin
      if not Has_Bytes (View, Offset, 4) then
         Value := 0;
         return Results.Failure (Errors.Malformed_Font);
      end if;

      Value :=
        Interfaces.Unsigned_32 (Byte_At (View, Offset)) * 16#01_00_00_00#
        + Interfaces.Unsigned_32 (Byte_At (View, Offset + 1)) * 16#00_01_00_00#
        + Interfaces.Unsigned_32 (Byte_At (View, Offset + 2)) * 16#00_00_01_00#
        + Interfaces.Unsigned_32 (Byte_At (View, Offset + 3));
      return Results.Success;
   end Read_U32_BE;

end Shaping.Internal.Byte_Views;
