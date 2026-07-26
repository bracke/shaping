with Shaping.Errors;

package body Shaping.Internal.OpenType_Checksums is
   use type Interfaces.Unsigned_32;
   use type Interfaces.Unsigned_64;

   function Word_Count
     (Length : Shaping.Byte_Count;
      Count  : out Interfaces.Unsigned_64) return Boolean;

   function Word_Count
     (Length : Shaping.Byte_Count;
      Count  : out Interfaces.Unsigned_64) return Boolean
   is
      Wide : constant Interfaces.Unsigned_64 := Interfaces.Unsigned_64 (Length);
   begin
      Count := (Wide + 3) / 4;
      return Count <= Interfaces.Unsigned_64 (Natural'Last);
   end Word_Count;

   function Byte_Or_Zero
     (View   : Byte_Views.Byte_View;
      Offset : Shaping.Byte_Count;
      Limit  : Shaping.Byte_Count) return Interfaces.Unsigned_32;

   function Byte_Or_Zero
     (View   : Byte_Views.Byte_View;
      Offset : Shaping.Byte_Count;
      Limit  : Shaping.Byte_Count) return Interfaces.Unsigned_32
   is
      Value : Shaping.Byte;
      Status : Results.Status;
   begin
      if Offset >= Limit then
         return 0;
      end if;

      Status := Byte_Views.Read_Byte (View, Offset, Value);
      pragma Assert (Results.Is_Success (Status));
      return Interfaces.Unsigned_32 (Value);
   end Byte_Or_Zero;

   function Table_Checksum
     (View   : Byte_Views.Byte_View;
      Offset : Shaping.Byte_Count;
      Length : Shaping.Byte_Count;
      Value  : out Interfaces.Unsigned_32) return Results.Status
   is
      Count : Interfaces.Unsigned_64;
      Limit : Shaping.Byte_Count;
      Word_Offset : Shaping.Byte_Count;
   begin
      Value := 0;

      if not Byte_Views.Has_Bytes (View, Offset, Length) then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      if not Word_Count (Length, Count) then
         return Results.Failure (Errors.Resource_Limit_Exceeded);
      end if;

      if Count = 0 then
         return Results.Success;
      end if;

      Limit := Offset + Length;

      for Index in 0 .. Natural (Count) - 1 loop
         Word_Offset := Offset + Shaping.Byte_Count (Index * 4);
         Value :=
           Value
           + Byte_Or_Zero (View, Word_Offset, Limit) * 16#01_00_00_00#
           + Byte_Or_Zero (View, Word_Offset + 1, Limit) * 16#00_01_00_00#
           + Byte_Or_Zero (View, Word_Offset + 2, Limit) * 16#00_00_01_00#
           + Byte_Or_Zero (View, Word_Offset + 3, Limit);
      end loop;

      return Results.Success;
   end Table_Checksum;

end Shaping.Internal.OpenType_Checksums;
