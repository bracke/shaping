with Shaping.Glyphs;

package body Shaping.Internal.Lookup_Kernel is
   function Apply_Single_Substitution
     (Buffer      : in out Glyph_Buffers.Glyph_Buffer;
      Index       : Glyph_Buffers.Glyph_Index;
      Replacement : Glyph_ID;
      Budget      : in out Operation_Budgets.Operation_Budget;
      Workspace   : in out Shaping.Buffers.Shape_Workspace) return Results.Status
   is
      Status : Results.Status := Operation_Budgets.Consume (Budget);
      Glyph : Shaping.Glyphs.Positioned_Glyph;
   begin
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Glyph := Glyph_Buffers.Glyph_At (Buffer, Index);
      Glyph.ID := Replacement;
      Status :=
        Glyph_Buffers.Replace_One
          (Buffer => Buffer,
           Index => Index,
           Glyph => Glyph,
           Workspace => Workspace);
      return Status;
   end Apply_Single_Substitution;

   function Apply_Single_Adjustment
     (Buffer    : in out Glyph_Buffers.Glyph_Buffer;
      Index     : Glyph_Buffers.Glyph_Index;
      X_Advance : Position_Value;
      Y_Advance : Position_Value;
      X_Offset  : Position_Value;
      Y_Offset  : Position_Value;
      Budget    : in out Operation_Budgets.Operation_Budget;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
   is
      Status : constant Results.Status := Operation_Budgets.Consume (Budget);
   begin
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      return Glyph_Buffers.Adjust_Position
        (Buffer => Buffer,
         Index => Index,
         X_Advance => X_Advance,
         Y_Advance => Y_Advance,
         X_Offset => X_Offset,
         Y_Offset => Y_Offset,
         Workspace => Workspace);
   end Apply_Single_Adjustment;
end Shaping.Internal.Lookup_Kernel;
