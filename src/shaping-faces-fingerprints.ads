with Shaping.Results;

package Shaping.Faces.Fingerprints is
   type SHA256_Fingerprint is array (Positive range 1 .. 32) of Byte;

   --  Compute the SHA-256 fingerprint of validated source bytes.
   --  @param Item Face to inspect.
   --  @param Value Fingerprint bytes when successful.
   --  @return Success when Item is valid.
   function SHA256
     (Item  : Face;
      Value : out SHA256_Fingerprint) return Results.Status;
end Shaping.Faces.Fingerprints;
