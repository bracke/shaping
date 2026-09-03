with Shaping.Internal.Definition_Semantics;
with Shaping.Internal.OpenType_Schemas;
with Shaping.Results;

package Shaping.Internal.Definition_Table_Schemas
  with Pure
is
   --  Compile one validated Shaping-DSL table schema into the OpenType schema model.
   --  @param Unit Semantic unit containing validated table schemas.
   --  @param Table_Index One-based table index in Unit.
   --  @param Schema Compiled OpenType schema returned on success.
   --  @return Success unless Table_Index is invalid or schema validation fails.
   function Compile
     (Unit        : Definition_Semantics.Semantic_Unit;
      Table_Index : Positive;
      Schema      : out OpenType_Schemas.Compiled_Table_Schema) return Results.Status
      with SPARK_Mode => Off;

   procedure Compile_Checked
     (Unit        : Definition_Semantics.Semantic_Unit;
      Table_Index : Positive;
      Schema      : out OpenType_Schemas.Compiled_Table_Schema;
      Status      : out Results.Status)
      with SPARK_Mode;
end Shaping.Internal.Definition_Table_Schemas;
