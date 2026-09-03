with Shaping.Internal.Unicode_Property_Generation;
with Shaping.Internal.Unicode_Data_Generation;
with Shaping.Internal.Unicode_Composition_Generation;
with Shaping.Results;

package Shaping.Internal.Unicode_Ada_Generator
  with SPARK_Mode
is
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
      Written      : out Natural) return Results.Status
      with SPARK_Mode => Off;

   procedure Emit_Script_Body_Checked
     (Model        : Unicode_Property_Generation.Script_Range_Model;
      Package_Name : String;
      Output       : in out String;
      Written      : out Natural;
      Status       : out Results.Status);

   --  Emit a generated Ada package body for UnicodeData scalar records.
   --  @param Model Typed UnicodeData generation model to emit.
   --  @param Package_Name Fully qualified generated package name.
   --  @param Output Caller-owned output string storage.
   --  @param Written Number of output characters written on success.
   --  @return Success unless Package_Name is empty or Output capacity is insufficient.
   function Emit_Record_Body
     (Model        : Unicode_Data_Generation.Unicode_Record_Model;
      Package_Name : String;
      Output       : in out String;
      Written      : out Natural) return Results.Status
      with SPARK_Mode => Off;

   procedure Emit_Record_Body_Checked
     (Model        : Unicode_Data_Generation.Unicode_Record_Model;
      Package_Name : String;
      Output       : in out String;
      Written      : out Natural;
      Status       : out Results.Status);

   --  Emit a generated Ada package body for canonical decomposition mappings.
   --  @param Model Typed UnicodeData generation model to emit.
   --  @param Package_Name Fully qualified generated package name.
   --  @param Output Caller-owned output string storage.
   --  @param Written Number of output characters written on success.
   --  @return Success unless Package_Name is empty or Output capacity is insufficient.
   function Emit_Decomposition_Body
     (Model        : Unicode_Data_Generation.Unicode_Record_Model;
      Package_Name : String;
      Output       : in out String;
      Written      : out Natural) return Results.Status
      with SPARK_Mode => Off;

   procedure Emit_Decomposition_Body_Checked
     (Model        : Unicode_Data_Generation.Unicode_Record_Model;
      Package_Name : String;
      Output       : in out String;
      Written      : out Natural;
      Status       : out Results.Status);

   --  Emit a generated Ada package body for canonical composition pairs.
   --  @param Model Typed Unicode composition generation model to emit.
   --  @param Package_Name Fully qualified generated package name.
   --  @param Output Caller-owned output string storage.
   --  @param Written Number of output characters written on success.
   --  @return Success unless Package_Name is empty or Output capacity is insufficient.
   function Emit_Composition_Body
     (Model        : Unicode_Composition_Generation.Composition_Model;
      Package_Name : String;
      Output       : in out String;
      Written      : out Natural) return Results.Status
      with SPARK_Mode => Off;

   procedure Emit_Composition_Body_Checked
     (Model        : Unicode_Composition_Generation.Composition_Model;
      Package_Name : String;
      Output       : in out String;
      Written      : out Natural;
      Status       : out Results.Status);
end Shaping.Internal.Unicode_Ada_Generator;
