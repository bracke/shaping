with Interfaces;
with Shaping.Internal.Byte_Writers;
with Shaping.Results;

package Shaping.Internal.SFNT_Serialization
  with Pure
is
   type Table_Source is record
      Tag : Interfaces.Unsigned_32 := 0;
      Payload : Shaping.Byte_Array_Access := null;
   end record;

   type Table_Source_Array is array (Positive range <>) of Table_Source;

   --  Serialize one SFNT face deterministically from validated table payloads.
   --  @param Output Destination buffer.
   --  @param Tables Table payloads to serialize.
   --  @param Written Number of bytes written on success.
   --  @return Success unless inputs are invalid or Output capacity is insufficient.
   function Serialize_Face
     (Output  : not null Byte_Writers.Writable_Byte_Array_Access;
      Tables  : Table_Source_Array;
      Written : out Shaping.Byte_Count) return Results.Status;

end Shaping.Internal.SFNT_Serialization;
