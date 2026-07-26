with Shaping.Internal.Definition_Generation;
with Shaping.Results;

package Shaping.Internal.Definition_Ada_Generator
  with Pure
is
   --  Emit one generated Ada package specification for a generation-model unit.
   --  @param Source Source text backing Model spans.
   --  @param Model Generation model to emit from.
   --  @param Unit_Index One-based generation-model unit index.
   --  @param Output Caller-owned output string storage.
   --  @param Written Number of output characters written on success.
   --  @return Success unless Unit_Index is invalid or Output capacity is insufficient.
   function Emit_Package_Spec
     (Source     : not null access constant String;
      Model      : Definition_Generation.Generation_Model;
      Unit_Index : Positive;
      Output     : in out String;
      Written    : out Natural) return Results.Status;

end Shaping.Internal.Definition_Ada_Generator;
