with Shaping.Results;
with Shaping.Shape_Results;

package Shaping.Serialization
  with Pure
is
   type Redaction_Policy is
     (Include_Content, Include_Fingerprints_Only, Redact_Content);

   --  Serialize a shape result as canonical JSON into caller-owned storage.
   --  @param Result Shape result to serialize.
   --  @param Policy Content redaction policy.
   --  @param Output Caller-owned output text storage.
   --  @param Written Number of characters written on success.
   --  @return Success or structured capacity failure.
   function Serialize_Shape_Result
     (Result  : Shape_Results.Shape_Result;
      Policy  : Redaction_Policy;
      Output  : in out String;
      Written : out Natural) return Results.Status;
end Shaping.Serialization;
