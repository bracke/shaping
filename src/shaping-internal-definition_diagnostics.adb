with Shaping.Errors;

package body Shaping.Internal.Definition_Diagnostics
  with SPARK_Mode
is

   function From_Status
     (ID     : Diagnostics.Diagnostic_ID;
      Status : Results.Status) return Diagnostics.Diagnostic
   is
      Code : constant Errors.Error_Code := Results.Code (Status);
      Level : constant Errors.Severity :=
        (if Errors.Is_Success (Code) then Errors.Information else Errors.Error);
   begin
      return Diagnostics.Create
        (ID => ID,
         Level => Level,
         Area => Diagnostics.Definitions,
         Code => Code);
   end From_Status;

end Shaping.Internal.Definition_Diagnostics;
