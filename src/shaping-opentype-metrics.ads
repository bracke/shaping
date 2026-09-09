package Shaping.OpenType.Metrics
  with Pure, SPARK_Mode
is
   type Metric_Kind is
     (Horizontal_Advance,
      Vertical_Advance,
      Horizontal_Origin,
      Vertical_Origin,
      Glyph_Extents);

   type Metric_Record is record
      X_Advance : Design_Units := 0;
      Y_Advance : Design_Units := 0;
      X_Origin : Design_Units := 0;
      Y_Origin : Design_Units := 0;
      X_Bearing : Design_Units := 0;
      Y_Bearing : Design_Units := 0;
      Width : Design_Units := 0;
      Height : Design_Units := 0;
   end record;

   --  Return an all-zero metric record.
   --  @return Zero metric record.
   function Zero return Metric_Record;

   --  Return True when Kind describes vertical metrics.
   --  @param Kind Metric kind to classify.
   --  @return True for vertical advance or origin metrics.
   function Is_Vertical (Kind : Metric_Kind) return Boolean;

   --  Return True when Kind describes an advance.
   --  @param Kind Metric kind to classify.
   --  @return True for horizontal or vertical advances.
   function Is_Advance (Kind : Metric_Kind) return Boolean;

   --  Return True when Kind requires glyph extents.
   --  @param Kind Metric kind to classify.
   --  @return True for glyph extents.
   function Requires_Extents (Kind : Metric_Kind) return Boolean;

   --  Return the canonical locale-neutral image for a metric kind.
   --  @param Kind Metric kind to image.
   --  @return Stable metric kind name.
   function Image (Kind : Metric_Kind) return String;
end Shaping.OpenType.Metrics;
