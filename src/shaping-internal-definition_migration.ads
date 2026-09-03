with Shaping.Internal.Definition_Schemas;
with Shaping.Internal.Definition_Parser;
with Shaping.Results;

package Shaping.Internal.Definition_Migration
  with Pure
is
   Current_Schema : constant Positive := Definition_Schemas.Current_Schema;

   type Migration_Report is private;

   --  Migrate Shaping-DSL source text to the current schema.
   --  @param Source Source text to migrate.
   --  @param Source_Schema Explicit source schema version.
   --  @param Output Caller-owned output storage for canonical migrated text.
   --  @param Written Number of output characters written on success.
   --  @param Report Migration report returned on success.
   --  @return Success unless the schema is unsupported or migration fails.
   function Migrate_To_Current
     (Source        : not null access constant String;
      Source_Schema : Positive;
      Output        : in out String;
      Written       : out Natural;
      Report        : out Migration_Report) return Results.Status
      with SPARK_Mode => Off;

   --  Migrate an already parsed Shaping-DSL source unit to the current schema.
   --  @param Source Source text backing Parsed spans.
   --  @param Parsed Parsed source model.
   --  @param Source_Schema Explicit source schema version.
   --  @param Output Caller-owned output storage for canonical migrated text.
   --  @param Written Number of output characters written on success.
   --  @param Report Migration report returned on success.
   --  @param Status Success unless the schema is unsupported or output is too small.
   procedure Migrate_Parsed_Checked
     (Source        : String;
      Parsed        : Definition_Parser.Parsed_Unit;
      Source_Schema : Positive;
      Output        : in out String;
      Written       : out Natural;
      Report        : out Migration_Report;
      Status        : out Results.Status)
      with SPARK_Mode;

   --  Return the source schema version for a migration report.
   --  @param Report Migration report to inspect.
   --  @return Source schema version.
   function Source_Schema (Report : Migration_Report) return Positive
      with SPARK_Mode;

   --  Return the target schema version for a migration report.
   --  @param Report Migration report to inspect.
   --  @return Target schema version.
   function Target_Schema (Report : Migration_Report) return Positive
      with SPARK_Mode;

   --  Return True when migration changed the schema version.
   --  @param Report Migration report to inspect.
   --  @return True when a schema-version migration occurred.
   function Schema_Changed (Report : Migration_Report) return Boolean
      with SPARK_Mode;

private
   type Migration_Report is record
      Stored_Source_Schema : Positive := Current_Schema;
      Stored_Target_Schema : Positive := Current_Schema;
      Stored_Schema_Changed : Boolean := False;
   end record;
end Shaping.Internal.Definition_Migration;
