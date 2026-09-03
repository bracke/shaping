with Shaping.Results;

package Shaping.Internal.Release_Qualification
  with SPARK_Mode
is
   type Qualification_Status is
     (Not_Qualified, Foundation_Qualified, V1_Qualified);

   --  Validate the machine-readable release-gate manifest.
   --  @param Source Manifest source text.
   --  @return Success when all mandatory release-gate fields are present.
   function Validate_Release_Gate
     (Source : not null access constant String) return Results.Status;

   --  Validate capability closure metadata discipline.
   --  @param Source Capability matrix source text.
   --  @param Status Qualification status inferred from the matrix.
   --  @return Success unless malformed completion metadata is found.
   function Validate_Capability_Closure
     (Source : not null access constant String;
      Status : out Qualification_Status) return Results.Status
      with SPARK_Mode => Off;

   procedure Validate_Capability_Closure_Checked
     (Source : not null access constant String;
      Status : out Qualification_Status;
      Result : out Results.Status);

   --  Validate the qualification report.
   --  @param Source Qualification report source text.
   --  @return Success when the report is schema-pinned and internally consistent.
   function Validate_Qualification_Report
     (Source : not null access constant String) return Results.Status;
end Shaping.Internal.Release_Qualification;
