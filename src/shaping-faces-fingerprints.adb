with Ada.Streams;
with CryptoLib.Hashes;
with Shaping.Errors;

package body Shaping.Faces.Fingerprints is

   procedure Reset (Value : out SHA256_Fingerprint);

   procedure Reset (Value : out SHA256_Fingerprint) is
   begin
      Value := [others => 0];
   end Reset;

   function SHA256
     (Item  : Face;
      Value : out SHA256_Fingerprint) return Results.Status
   is
      Context : CryptoLib.Hashes.SHA256_Context;
      Digest : CryptoLib.Hashes.SHA256_Digest;
      Chunk : Ada.Streams.Stream_Element_Array (1 .. 256);
      Chunk_Length : Natural;
      Byte_Value : Byte;
      Status : Results.Status;
      Offset : Byte_Count := 0;
      Remaining : Byte_Count;
   begin
      Reset (Value);
      if not Is_Valid (Item) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      CryptoLib.Hashes.Initialize_SHA256 (Context);
      Remaining := Source_Length (Item);

      while Remaining > 0 loop
         Chunk_Length := Natural'Min (Chunk'Length, Natural (Remaining));

         for Index in 1 .. Chunk_Length loop
            Status := Read_Source_Byte (Item, Offset, Byte_Value);
            if not Results.Is_Success (Status) then
               Reset (Value);
               return Status;
            end if;

            Chunk (Ada.Streams.Stream_Element_Offset (Index)) :=
              Ada.Streams.Stream_Element (Byte_Value);
            Offset := Offset + 1;
         end loop;

         CryptoLib.Hashes.Update
           (Context,
            Chunk (1 .. Ada.Streams.Stream_Element_Offset (Chunk_Length)));
         Remaining := Remaining - Byte_Count (Chunk_Length);
      end loop;

      Digest := CryptoLib.Hashes.Finalize (Context);
      for Index in Value'Range loop
         Value (Index) := Byte (Digest (Index));
      end loop;

      return Results.Success;
   end SHA256;

end Shaping.Faces.Fingerprints;
