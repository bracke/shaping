with Shaping.Results;
with Shaping.Shape_Results;

package Shaping.Serialization
  with Pure, SPARK_Mode
is
   type Redaction_Policy is
     (Include_Content, Include_Fingerprints_Only, Redact_Content);

   --  Return the canonical locale-neutral image for a redaction policy.
   --  @param Policy Redaction policy to image.
   --  @return Stable redaction-policy name.
   function Image (Policy : Redaction_Policy) return String;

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
      Written : out Natural) return Results.Status
     with SPARK_Mode => Off;

   --  Serialize a shape result as canonical JSON through a SPARK-compatible
   --  procedure profile.
   --  @param Result Shape result to serialize.
   --  @param Policy Content redaction policy.
   --  @param Output Caller-owned output text storage.
   --  @param Written Number of characters written on success.
   --  @param Status Success or structured capacity failure.
   procedure Serialize_Shape_Result_Checked
     (Result  : Shape_Results.Shape_Result;
      Policy  : Redaction_Policy;
      Output  : in out String;
      Written : out Natural;
      Status  : out Results.Status);

end Shaping.Serialization;
