package Shaping.Serialization
  with Pure
is
   type Redaction_Policy is
     (Include_Content, Include_Fingerprints_Only, Redact_Content);
end Shaping.Serialization;
