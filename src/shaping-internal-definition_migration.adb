with Shaping.Errors;
with Shaping.Internal.Definition_Formatter;

package body Shaping.Internal.Definition_Migration is

   function Invalid_Report return Migration_Report;

   function Invalid_Report return Migration_Report is
   begin
      return
        (Stored_Source_Schema => Current_Schema,
         Stored_Target_Schema => Current_Schema,
         Stored_Schema_Changed => False);
   end Invalid_Report;

   function Migrate_To_Current
     (Source        : not null access constant String;
      Source_Schema : Positive;
      Output        : in out String;
      Written       : out Natural;
      Report        : out Migration_Report) return Results.Status
   is
      Status : Results.Status;
   begin
      Written := 0;
      Report := Invalid_Report;

      if Source_Schema /= Current_Schema then
         return Results.Failure (Errors.Unsupported_Format);
      end if;

      Status := Definition_Formatter.Format (Source, Output, Written);
      if not Results.Is_Success (Status) then
         Written := 0;
         Report := Invalid_Report;
         return Status;
      end if;

      Report :=
        (Stored_Source_Schema => Source_Schema,
         Stored_Target_Schema => Current_Schema,
         Stored_Schema_Changed => Source_Schema /= Current_Schema);
      return Results.Success;
   end Migrate_To_Current;

   function Source_Schema (Report : Migration_Report) return Positive is
   begin
      return Report.Stored_Source_Schema;
   end Source_Schema;

   function Target_Schema (Report : Migration_Report) return Positive is
   begin
      return Report.Stored_Target_Schema;
   end Target_Schema;

   function Schema_Changed (Report : Migration_Report) return Boolean is
   begin
      return Report.Stored_Schema_Changed;
   end Schema_Changed;

end Shaping.Internal.Definition_Migration;
