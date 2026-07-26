with Shaping.Results;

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
      Written : out Natural) return Results.Status;

end Shaping.Internal.Definition_Formatter;
