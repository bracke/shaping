with Shaping.Diagnostics;
with Shaping.Results;

package Shaping.Internal.Definition_Diagnostics
  with Pure, SPARK_Mode
is
   Syntax_Error : constant Diagnostics.Diagnostic_ID := 2_001;
   Capacity_Exceeded : constant Diagnostics.Diagnostic_ID := 2_002;
   Duplicate_Declaration : constant Diagnostics.Diagnostic_ID := 2_003;
   Dependency_Graph_Error : constant Diagnostics.Diagnostic_ID := 2_004;
   Numeric_Overflow : constant Diagnostics.Diagnostic_ID := 2_005;
   Generation_Error : constant Diagnostics.Diagnostic_ID := 2_006;

   --  Create a locale-neutral DSL diagnostic from a stable ID and status.
   --  @param ID Stable definition diagnostic identifier.
   --  @param Status Result status to classify.
   --  @return Diagnostic in the Definitions subsystem.
   function From_Status
     (ID     : Diagnostics.Diagnostic_ID;
      Status : Results.Status) return Diagnostics.Diagnostic;

end Shaping.Internal.Definition_Diagnostics;
