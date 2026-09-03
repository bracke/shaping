with Shaping.Results;
with Shaping.Internal.Definition_Parser;

package Shaping.Internal.Definition_Formatter
  with Pure
is
   --  Format a Shaping-DSL source unit into canonical bounded output.
   --  @param Source Source text to parse and format.
   --  @param Output Caller-owned output string storage.
   --  @param Written Number of output characters written on success.
   --  @return Success unless parsing fails or Output capacity is insufficient.
   function Format
     (Source  : not null access constant String;
      Output  : in out String;
      Written : out Natural) return Results.Status
      with SPARK_Mode => Off;

   --  Format an already parsed Shaping-DSL source unit into canonical bounded output.
   --  @param Source Source text backing Parsed spans.
   --  @param Parsed Parsed source model.
   --  @param Output Caller-owned output string storage.
   --  @param Written Number of output characters written on success.
   --  @param Status Success unless Output capacity is insufficient.
   procedure Format_Parsed_Checked
     (Source  : String;
      Parsed  : Definition_Parser.Parsed_Unit;
      Output  : in out String;
      Written : out Natural;
      Status  : out Results.Status)
      with SPARK_Mode;

end Shaping.Internal.Definition_Formatter;
