with Shaping.Errors;
with Shaping.Internal.Definition_Formatter;

package body Shaping.Internal.Definition_Migration is

   function Invalid_Report return Migration_Report
      with SPARK_Mode;

   function Invalid_Report return Migration_Report
      with SPARK_Mode
   is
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
      with SPARK_Mode => Off
   is
      Status : Results.Status;
      Parsed : Definition_Parser.Parsed_Unit;
   begin
      Written := 0;
      Report := Invalid_Report;

      Status := Definition_Parser.Parse (Source, Parsed);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Migrate_Parsed_Checked
        (Source => Source.all,
         Parsed => Parsed,
         Source_Schema => Source_Schema,
         Output => Output,
         Written => Written,
         Report => Report,
         Status => Status);
      return Status;
   end Migrate_To_Current;

   procedure Migrate_Parsed_Checked
     (Source        : String;
      Parsed        : Definition_Parser.Parsed_Unit;
      Source_Schema : Positive;
      Output        : in out String;
      Written       : out Natural;
      Report        : out Migration_Report;
      Status        : out Results.Status)
      with SPARK_Mode
   is
   begin
      Written := 0;
      Report := Invalid_Report;

      if Source_Schema /= Current_Schema then
         Status := Results.Failure (Errors.Unsupported_Format);
         return;
      end if;

      Definition_Formatter.Format_Parsed_Checked
        (Source => Source,
         Parsed => Parsed,
         Output => Output,
         Written => Written,
         Status => Status);
      if not Results.Is_Success (Status) then
         Written := 0;
         Report := Invalid_Report;
         return;
      end if;

      Report :=
        (Stored_Source_Schema => Source_Schema,
         Stored_Target_Schema => Current_Schema,
         Stored_Schema_Changed => Source_Schema /= Current_Schema);
      Status := Results.Success;
   end Migrate_Parsed_Checked;

   function Source_Schema (Report : Migration_Report) return Positive
      with SPARK_Mode
   is
   begin
      return Report.Stored_Source_Schema;
   end Source_Schema;

   function Target_Schema (Report : Migration_Report) return Positive
      with SPARK_Mode
   is
   begin
      return Report.Stored_Target_Schema;
   end Target_Schema;

   function Schema_Changed (Report : Migration_Report) return Boolean
      with SPARK_Mode
   is
   begin
      return Report.Stored_Schema_Changed;
   end Schema_Changed;

end Shaping.Internal.Definition_Migration;
