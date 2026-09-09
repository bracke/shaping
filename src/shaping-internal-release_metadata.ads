with Shaping.Results;

package Shaping.Internal.Release_Metadata
  with SPARK_Mode
is
   --  Validate the dependency policy manifest used by release checks.
   --  @param Source Dependency manifest source text.
   --  @return Success when required dependency policy fields are present.
   function Validate_Dependency_Manifest
     (Source : not null access constant String) return Results.Status;

   --  Validate the source and generated-output provenance manifest.
   --  @param Source Provenance manifest source text.
   --  @return Success when required provenance policy fields are present.
   function Validate_Provenance_Manifest
     (Source : not null access constant String) return Results.Status;

   --  Validate the prohibited-pattern policy manifest.
   --  @param Source Prohibited-pattern manifest source text.
   --  @return Success when required prohibited implementation shortcuts are present.
   function Validate_Prohibited_Patterns
     (Source : not null access constant String) return Results.Status;

   --  Validate the repository license text.
   --  @param Source License source text.
   --  @return Success when the MIT license grant and warranty disclaimer are present.
   function Validate_License_Text
     (Source : not null access constant String) return Results.Status;
end Shaping.Internal.Release_Metadata;
