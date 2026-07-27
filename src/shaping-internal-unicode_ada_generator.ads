with Shaping.Internal.Unicode_Property_Generation;
with Shaping.Results;

package Shaping.Internal.Unicode_Ada_Generator is
   --  Emit a generated Ada package body for a script lookup model.
   --  @param Model Typed Unicode script range model to emit.
   --  @param Package_Name Fully qualified generated package name.
   --  @param Output Caller-owned output string storage.
   --  @param Written Number of output characters written on success.
   --  @return Success unless Package_Name is empty or Output capacity is insufficient.
   function Emit_Script_Body
     (Model        : Unicode_Property_Generation.Script_Range_Model;
      Package_Name : String;
      Output       : in out String;
      Written      : out Natural) return Results.Status;
end Shaping.Internal.Unicode_Ada_Generator;
