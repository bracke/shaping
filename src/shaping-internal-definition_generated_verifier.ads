with Shaping.Results;

package Shaping.Internal.Definition_Generated_Verifier
  with Pure, SPARK_Mode
is
   --  Verify a generated Ada package specification skeleton.
   --  @param Text Generated Ada source text to verify.
   --  @return Success when Text matches the current generated skeleton contract.
   function Verify_Package_Spec (Text : String) return Results.Status;

end Shaping.Internal.Definition_Generated_Verifier;
