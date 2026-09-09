with Shaping.Results;
with Shaping.Tags;

package Shaping.OpenType.Variations
  with Pure, SPARK_Mode
is
   type Normalized_Coordinate is new Integer range -16#4000# .. 16#4000#;

   type Design_Coordinate is new Integer;

   Max_Variation_Regions : constant Positive := 16;
   Max_Axis_Map_Points : constant Positive := 16;
   Max_Delta_Set_Index_Map_Entries : constant Positive := 64;
   Max_Feature_Variation_Conditions : constant Positive := 16;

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

   type Axis_Map_Point is record
      From_Coordinate : Normalized_Coordinate := 0;
      To_Coordinate : Normalized_Coordinate := 0;
   end record;

   type Axis_Map is private;

   type Delta_Set_Index is record
      Outer_Index : Natural := 0;
      Inner_Index : Natural := 0;
   end record;

   type Delta_Set_Index_Map is private;

   type MVAR_Value_Record is record
      Value_Tag : Tags.Variation_Value_Tag := [others => 0];
      Delta_Set_Outer_Index : Natural := 0;
      Delta_Set_Inner_Index : Natural := 0;
   end record;

   type HVAR_Directory is record
      Item_Variation_Store_Offset : Table_Offset := 0;
      Advance_Width_Mapping_Offset : Table_Offset := 0;
      Left_Side_Bearing_Mapping_Offset : Table_Offset := 0;
      Right_Side_Bearing_Mapping_Offset : Table_Offset := 0;
   end record;

   type VVAR_Directory is record
      Item_Variation_Store_Offset : Table_Offset := 0;
      Advance_Height_Mapping_Offset : Table_Offset := 0;
      Top_Side_Bearing_Mapping_Offset : Table_Offset := 0;
      Bottom_Side_Bearing_Mapping_Offset : Table_Offset := 0;
      Vertical_Origin_Mapping_Offset : Table_Offset := 0;
   end record;

   type GVAR_Directory is record
      Axis_Count : Natural := 0;
      Shared_Tuple_Count : Natural := 0;
      Glyph_Count : Natural := 0;
      Shared_Tuple_Offset : Table_Offset := 0;
      Glyph_Variation_Data_Offset : Table_Offset := 0;
      Flags : Natural := 0;
   end record;

   type Feature_Variation_Condition is record
      Axis_Tag : Tags.Axis_Tag := [others => 0];
      Minimum : Normalized_Coordinate := Normalized_Coordinate'First;
      Maximum : Normalized_Coordinate := Normalized_Coordinate'Last;
   end record;

   type Feature_Variation_Condition_Set is private;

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

   --  Return an empty axis normalization map.
   --  @return Empty axis map.
   function Empty_Axis_Map return Axis_Map;

   --  Return the number of points in an axis map.
   --  @param Map Axis map to inspect.
   --  @return Stored point count.
   function Axis_Map_Point_Count (Map : Axis_Map) return Natural;

   --  Return one point from an axis map.
   --  @param Map Axis map to inspect.
   --  @param Index One-based point index.
   --  @return Stored map point, or a zero point when out of range.
   function Axis_Map_Point_At
     (Map   : Axis_Map;
      Index : Positive) return Axis_Map_Point;

   --  Add one point to an axis map.
   --  @param Map Axis map to update.
   --  @param Point Point to append.
   --  @param Result Updated map.
   --  @return Success or structured capacity failure.
   function Include_Axis_Map_Point
     (Map    : Axis_Map;
      Point  : Axis_Map_Point;
      Result : out Axis_Map) return Results.Status
      with SPARK_Mode => Off;

   --  Checked procedure form of Include_Axis_Map_Point for SPARK flow analysis.
   --  @param Map Axis map to update.
   --  @param Point Point to append.
   --  @param Result Updated map.
   --  @param Status Success or structured capacity failure.
   procedure Include_Axis_Map_Point_Checked
     (Map    : Axis_Map;
      Point  : Axis_Map_Point;
      Result : out Axis_Map;
      Status : out Results.Status);

   --  Validate an axis map for monotone normalized-coordinate mapping.
   --  @param Map Axis map to validate.
   --  @return Success when every from/to coordinate is monotone.
   function Validate_Axis_Map (Map : Axis_Map) return Results.Status;

   --  Map a normalized coordinate through an axis map.
   --  @param Map Axis map to evaluate.
   --  @param Coordinate Input normalized coordinate.
   --  @param Mapped Output normalized coordinate.
   --  @return Success when the map is valid.
   function Map_Coordinate
     (Map        : Axis_Map;
      Coordinate : Normalized_Coordinate;
      Mapped     : out Normalized_Coordinate) return Results.Status
      with SPARK_Mode => Off;

   --  Checked procedure form of Map_Coordinate for SPARK flow analysis.
   --  @param Map Axis map to evaluate.
   --  @param Coordinate Input normalized coordinate.
   --  @param Mapped Output normalized coordinate.
   --  @param Status Success when the map is valid.
   procedure Map_Coordinate_Checked
     (Map        : Axis_Map;
      Coordinate : Normalized_Coordinate;
      Mapped     : out Normalized_Coordinate;
      Status     : out Results.Status);

   --  Return an empty delta-set index map.
   --  @return Empty delta-set index map.
   function Empty_Delta_Set_Index_Map return Delta_Set_Index_Map;

   --  Return the number of delta-set index map entries.
   --  @param Map Delta-set index map to inspect.
   --  @return Stored entry count.
   function Delta_Set_Index_Count (Map : Delta_Set_Index_Map) return Natural;

   --  Return one delta-set index map entry.
   --  @param Map Delta-set index map to inspect.
   --  @param Index One-based map entry index.
   --  @return Stored delta-set index, or a zero index when out of range.
   function Delta_Set_Index_At
     (Map   : Delta_Set_Index_Map;
      Index : Positive) return Delta_Set_Index;

   --  Add one entry to a bounded delta-set index map.
   --  @param Map Delta-set index map to update.
   --  @param Value Delta-set index to append.
   --  @param Result Updated map.
   --  @return Success or structured capacity failure.
   function Include_Delta_Set_Index
     (Map    : Delta_Set_Index_Map;
      Value  : Delta_Set_Index;
      Result : out Delta_Set_Index_Map) return Results.Status
      with SPARK_Mode => Off;

   --  Checked procedure form of Include_Delta_Set_Index for SPARK flow analysis.
   --  @param Map Delta-set index map to update.
   --  @param Value Delta-set index to append.
   --  @param Result Updated map.
   --  @param Status Success or structured capacity failure.
   procedure Include_Delta_Set_Index_Checked
     (Map    : Delta_Set_Index_Map;
      Value  : Delta_Set_Index;
      Result : out Delta_Set_Index_Map;
      Status : out Results.Status);

   --  Validate one feature variation condition.
   --  @param Condition Condition to validate.
   --  @return Success when minimum is not greater than maximum.
   function Validate_Feature_Variation_Condition
     (Condition : Feature_Variation_Condition) return Results.Status;

   --  Return an empty feature variation condition set.
   --  @return Empty condition set.
   function Empty_Feature_Variation_Condition_Set return Feature_Variation_Condition_Set;

   --  Return the number of feature variation conditions.
   --  @param Conditions Condition set to inspect.
   --  @return Stored condition count.
   function Feature_Variation_Condition_Count
     (Conditions : Feature_Variation_Condition_Set) return Natural;

   --  Return one feature variation condition.
   --  @param Conditions Condition set to inspect.
   --  @param Index One-based condition index.
   --  @return Stored condition, or a full-range zero-axis condition when out of range.
   function Feature_Variation_Condition_At
     (Conditions : Feature_Variation_Condition_Set;
      Index      : Positive) return Feature_Variation_Condition;

   --  Add one condition to a bounded feature variation condition set.
   --  @param Conditions Condition set to update.
   --  @param Condition Condition to append.
   --  @param Result Updated condition set.
   --  @return Success or structured validation/capacity failure.
   function Include_Feature_Variation_Condition
     (Conditions : Feature_Variation_Condition_Set;
      Condition  : Feature_Variation_Condition;
      Result     : out Feature_Variation_Condition_Set) return Results.Status
      with SPARK_Mode => Off;

   --  Checked procedure form of Include_Feature_Variation_Condition.
   --  @param Conditions Condition set to update.
   --  @param Condition Condition to append.
   --  @param Result Updated condition set.
   --  @param Status Success or structured validation/capacity failure.
   procedure Include_Feature_Variation_Condition_Checked
     (Conditions : Feature_Variation_Condition_Set;
      Condition  : Feature_Variation_Condition;
      Result     : out Feature_Variation_Condition_Set;
      Status     : out Results.Status);

   --  Return whether one coordinate satisfies a feature variation condition.
   --  @param Condition Condition to test.
   --  @param Axis_Tag Coordinate axis tag.
   --  @param Coordinate Normalized coordinate.
   --  @return True when the axis matches and coordinate is within the condition range.
   function Matches_Feature_Variation_Condition
     (Condition  : Feature_Variation_Condition;
      Axis_Tag   : Tags.Axis_Tag;
      Coordinate : Normalized_Coordinate) return Boolean;

private
   type Variation_Region_Array is array (Positive range 1 .. Max_Variation_Regions)
     of Variation_Region;

   type Variation_Store is record
      Regions : Variation_Region_Array := [others => <>];
      Total : Natural range 0 .. Max_Variation_Regions := 0;
   end record;

   type Axis_Map_Point_Array is array (Positive range 1 .. Max_Axis_Map_Points)
     of Axis_Map_Point;

   type Axis_Map is record
      Points : Axis_Map_Point_Array := [others => <>];
      Total : Natural range 0 .. Max_Axis_Map_Points := 0;
   end record;

   type Delta_Set_Index_Array is array
     (Positive range 1 .. Max_Delta_Set_Index_Map_Entries) of Delta_Set_Index;

   type Delta_Set_Index_Map is record
      Entries : Delta_Set_Index_Array := [others => <>];
      Total : Natural range 0 .. Max_Delta_Set_Index_Map_Entries := 0;
   end record;

   type Feature_Variation_Condition_Array is array
     (Positive range 1 .. Max_Feature_Variation_Conditions) of Feature_Variation_Condition;

   type Feature_Variation_Condition_Set is record
      Conditions : Feature_Variation_Condition_Array := [others => <>];
      Total : Natural range 0 .. Max_Feature_Variation_Conditions := 0;
   end record;
end Shaping.OpenType.Variations;
