with Shaping.Results;
with Shaping.Tags;

package Shaping.OpenType.Variations
  with Pure, SPARK_Mode
is
   type Normalized_Coordinate is new Integer range -16#4000# .. 16#4000#;

   type Design_Coordinate is new Integer;

   type Axis_Record is record
      Tag : Tags.Axis_Tag := [others => 0];
      Minimum : Design_Coordinate := 0;
      Default : Design_Coordinate := 0;
      Maximum : Design_Coordinate := 0;
   end record;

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
end Shaping.OpenType.Variations;
