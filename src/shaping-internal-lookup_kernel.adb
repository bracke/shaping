with Shaping.Glyphs;

package body Shaping.Internal.Lookup_Kernel
  with SPARK_Mode
is
   function Apply_Single_Substitution
     (Buffer      : in out Glyph_Buffers.Glyph_Buffer;
      Index       : Glyph_Buffers.Glyph_Index;
      Replacement : Glyph_ID;
      Budget      : in out Operation_Budgets.Operation_Budget;
      Workspace   : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Apply_Single_Substitution_Checked
        (Buffer      => Buffer,
         Index       => Index,
         Replacement => Replacement,
         Budget      => Budget,
         Workspace   => Workspace,
         Status      => Status);
      return Status;
   end Apply_Single_Substitution;

   procedure Apply_Single_Substitution_Checked
     (Buffer      : in out Glyph_Buffers.Glyph_Buffer;
      Index       : Glyph_Buffers.Glyph_Index;
      Replacement : Glyph_ID;
      Budget      : in out Operation_Budgets.Operation_Budget;
      Workspace   : in out Shaping.Buffers.Shape_Workspace;
      Status      : out Results.Status)
   is
      Glyph : Shaping.Glyphs.Positioned_Glyph;
   begin
      Operation_Budgets.Consume_Checked (Budget, Status);
      if not Results.Is_Success (Status) then
         return;
      end if;

      Glyph := Glyph_Buffers.Glyph_At (Buffer, Index);
      Glyph.ID := Replacement;
      Glyph_Buffers.Replace_One_Checked
        (Buffer => Buffer,
         Index => Index,
         Glyph => Glyph,
         Workspace => Workspace,
         Status => Status);
   end Apply_Single_Substitution_Checked;

   function Apply_Single_Adjustment
     (Buffer    : in out Glyph_Buffers.Glyph_Buffer;
      Index     : Glyph_Buffers.Glyph_Index;
      X_Advance : Position_Value;
      Y_Advance : Position_Value;
      X_Offset  : Position_Value;
      Y_Offset  : Position_Value;
      Budget    : in out Operation_Budgets.Operation_Budget;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Apply_Single_Adjustment_Checked
        (Buffer    => Buffer,
         Index     => Index,
         X_Advance => X_Advance,
         Y_Advance => Y_Advance,
         X_Offset  => X_Offset,
         Y_Offset  => Y_Offset,
         Budget    => Budget,
         Workspace => Workspace,
         Status    => Status);
      return Status;
   end Apply_Single_Adjustment;

   procedure Apply_Single_Adjustment_Checked
     (Buffer    : in out Glyph_Buffers.Glyph_Buffer;
      Index     : Glyph_Buffers.Glyph_Index;
      X_Advance : Position_Value;
      Y_Advance : Position_Value;
      X_Offset  : Position_Value;
      Y_Offset  : Position_Value;
      Budget    : in out Operation_Budgets.Operation_Budget;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status)
   is
   begin
      Operation_Budgets.Consume_Checked (Budget, Status);
      if not Results.Is_Success (Status) then
         return;
      end if;

      Glyph_Buffers.Adjust_Position_Checked
        (Buffer => Buffer,
         Index => Index,
         X_Advance => X_Advance,
         Y_Advance => Y_Advance,
         X_Offset => X_Offset,
         Y_Offset => Y_Offset,
         Workspace => Workspace,
         Status => Status);
   end Apply_Single_Adjustment_Checked;
end Shaping.Internal.Lookup_Kernel;
