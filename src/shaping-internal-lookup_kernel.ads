with Shaping.Buffers;
with Shaping.Internal.Glyph_Buffers;
with Shaping.Internal.Operation_Budgets;
with Shaping.Results;

package Shaping.Internal.Lookup_Kernel
  with Pure, SPARK_Mode
is
   type Lookup_Kind is
     (GSUB_Single_Substitution,
      GPOS_Single_Adjustment);

   --  Apply a central single-substitution lookup primitive.
   --  @param Buffer Buffer to mutate.
   --  @param Index One-based glyph index.
   --  @param Replacement Replacement glyph ID.
   --  @param Budget Operation budget.
   --  @param Workspace Workspace mutation counter.
   --  @return Success or structured failure.
   function Apply_Single_Substitution
     (Buffer      : in out Glyph_Buffers.Glyph_Buffer;
      Index       : Glyph_Buffers.Glyph_Index;
      Replacement : Glyph_ID;
      Budget      : in out Operation_Budgets.Operation_Budget;
      Workspace   : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off;

   procedure Apply_Single_Substitution_Checked
     (Buffer      : in out Glyph_Buffers.Glyph_Buffer;
      Index       : Glyph_Buffers.Glyph_Index;
      Replacement : Glyph_ID;
      Budget      : in out Operation_Budgets.Operation_Budget;
      Workspace   : in out Shaping.Buffers.Shape_Workspace;
      Status      : out Results.Status);

   --  Apply a central single-positioning lookup primitive.
   --  @param Buffer Buffer to mutate.
   --  @param Index One-based glyph index.
   --  @param X_Advance Delta x advance.
   --  @param Y_Advance Delta y advance.
   --  @param X_Offset Delta x offset.
   --  @param Y_Offset Delta y offset.
   --  @param Budget Operation budget.
   --  @param Workspace Workspace mutation counter.
   --  @return Success or structured failure.
   function Apply_Single_Adjustment
     (Buffer    : in out Glyph_Buffers.Glyph_Buffer;
      Index     : Glyph_Buffers.Glyph_Index;
      X_Advance : Position_Value;
      Y_Advance : Position_Value;
      X_Offset  : Position_Value;
      Y_Offset  : Position_Value;
      Budget    : in out Operation_Budgets.Operation_Budget;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off;

   procedure Apply_Single_Adjustment_Checked
     (Buffer    : in out Glyph_Buffers.Glyph_Buffer;
      Index     : Glyph_Buffers.Glyph_Index;
      X_Advance : Position_Value;
      Y_Advance : Position_Value;
      X_Offset  : Position_Value;
      Y_Offset  : Position_Value;
      Budget    : in out Operation_Budgets.Operation_Budget;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status);
end Shaping.Internal.Lookup_Kernel;
