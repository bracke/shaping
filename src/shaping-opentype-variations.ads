with Shaping.Results;
with Shaping.Tags;

package Shaping.OpenType.Variations
  with Pure, SPARK_Mode
is
   type Normalized_Coordinate is new Integer range -16#4000# .. 16#4000#;

   type Design_Coordinate is new Integer;

   Max_Variation_Regions : constant Positive := 16;

   type Axis_Record is record
      Tag : Tags.Axis_Tag := [others => 0];
      Minimum : Design_Coordinate := 0;
      Default : Design_Coordinate := 0;
      Maximum : Design_Coordinate := 0;
   end record;

   type Variation_Region is record
      Axis_Tag : Tags.Axis_Tag := [others => 0];
      Start_Coordinate : Normalized_Coordinate := 0;
      Peak_Coordinate : Normalized_Coordinate := 0;
      End_Coordinate : Normalized_Coordinate := 0;
      Adjustment_Delta : Design_Units := 0;
   end record;

   type Variation_Store is private;

   --  Validate axis bounds.
   --  @param Axis Axis record to validate.
   --  @return Success when minimum <= default <= maximum.
   function Validate_Axis (Axis : Axis_Record) return Results.Status;

   --  Clamp a design coordinate to an axis range.
   --  @param Axis Axis record.
   --  @param Coordinate Design coordinate.
   --  @return Coordinate clamped to axis bounds.
   function Clamp
     (Axis       : Axis_Record;
      Coordinate : Design_Coordinate) return Design_Coordinate;

   --  Normalize one design coordinate to OpenType normalized 2.14 units.
   --  @param Axis Axis record.
   --  @param Coordinate Design coordinate.
   --  @param Normalized Normalized coordinate.
   --  @return Success when the axis is valid.
   function Normalize
     (Axis       : Axis_Record;
      Coordinate : Design_Coordinate;
      Normalized : out Normalized_Coordinate) return Results.Status
      with SPARK_Mode => Off;

   --  Checked procedure form of Normalize for SPARK flow analysis.
   --  @param Axis Axis record.
   --  @param Coordinate Design coordinate.
   --  @param Normalized Normalized coordinate.
   --  @param Status Success when the axis is valid.
   procedure Normalize_Checked
     (Axis       : Axis_Record;
      Coordinate : Design_Coordinate;
      Normalized : out Normalized_Coordinate;
      Status     : out Results.Status);

   --  Validate one variation region.
   --  @param Region Region to validate.
   --  @return Success when region coordinates form a valid peak interval.
   function Validate_Region (Region : Variation_Region) return Results.Status;

   --  Return an empty bounded variation store.
   --  @return Empty variation store.
   function Empty_Store return Variation_Store;

   --  Return the number of regions in a variation store.
   --  @param Store Store to inspect.
   --  @return Stored region count.
   function Region_Count (Store : Variation_Store) return Natural;

   --  Return one region from a variation store.
   --  @param Store Store to inspect.
   --  @param Index One-based region index.
   --  @return Stored region, or a zero region when out of range.
   function Region_At
     (Store : Variation_Store;
      Index : Positive) return Variation_Region;

   --  Add one region to a bounded variation store.
   --  @param Store Store to update.
   --  @param Region Region to add.
   --  @param Result Updated store.
   --  @return Success or structured validation/capacity failure.
   function Include_Region
     (Store  : Variation_Store;
      Region : Variation_Region;
      Result : out Variation_Store) return Results.Status
      with SPARK_Mode => Off;

   --  Checked procedure form of Include_Region for SPARK flow analysis.
   --  @param Store Store to update.
   --  @param Region Region to add.
   --  @param Result Updated store.
   --  @param Status Success or structured validation/capacity failure.
   procedure Include_Region_Checked
     (Store  : Variation_Store;
      Region : Variation_Region;
      Result : out Variation_Store;
      Status : out Results.Status);

   --  Evaluate one-axis variation deltas for a normalized coordinate.
   --  @param Store Store to inspect.
   --  @param Axis_Tag Axis tag to match.
   --  @param Coordinate Normalized coordinate.
   --  @param Adjustment Accumulated design-unit adjustment.
   --  @return Success unless deterministic arithmetic would overflow.
   function Evaluate_Adjustment
     (Store      : Variation_Store;
      Axis_Tag   : Tags.Axis_Tag;
      Coordinate : Normalized_Coordinate;
      Adjustment : out Design_Units) return Results.Status
      with SPARK_Mode => Off;

   --  Checked procedure form of Evaluate_Adjustment for SPARK flow analysis.
   --  @param Store Store to inspect.
   --  @param Axis_Tag Axis tag to match.
   --  @param Coordinate Normalized coordinate.
   --  @param Adjustment Accumulated design-unit adjustment.
   --  @param Status Success unless deterministic arithmetic would overflow.
   procedure Evaluate_Adjustment_Checked
     (Store      : Variation_Store;
      Axis_Tag   : Tags.Axis_Tag;
      Coordinate : Normalized_Coordinate;
      Adjustment : out Design_Units;
      Status     : out Results.Status);

private
   type Variation_Region_Array is array (Positive range 1 .. Max_Variation_Regions)
     of Variation_Region;

   type Variation_Store is record
      Regions : Variation_Region_Array := [others => <>];
      Total : Natural range 0 .. Max_Variation_Regions := 0;
   end record;
end Shaping.OpenType.Variations;
