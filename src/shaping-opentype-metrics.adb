package body Shaping.OpenType.Metrics
  with SPARK_Mode
is
   function Zero return Metric_Record is
   begin
      return
        (X_Advance => 0,
         Y_Advance => 0,
         X_Origin => 0,
         Y_Origin => 0,
         X_Bearing => 0,
         Y_Bearing => 0,
         Width => 0,
         Height => 0);
   end Zero;

   function Is_Vertical (Kind : Metric_Kind) return Boolean is
   begin
      return Kind in Vertical_Advance | Vertical_Origin;
   end Is_Vertical;

   function Is_Advance (Kind : Metric_Kind) return Boolean is
   begin
      return Kind in Horizontal_Advance | Vertical_Advance;
   end Is_Advance;

   function Requires_Extents (Kind : Metric_Kind) return Boolean is
   begin
      return Kind = Glyph_Extents;
   end Requires_Extents;
end Shaping.OpenType.Metrics;
