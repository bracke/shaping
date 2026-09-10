with Shaping.Faces;
with Shaping.OpenType.Metrics;
with Shaping.Results;
with Shaping.Tags;

package Shaping.Fonts
is
   Max_Variation_Coordinates : constant Positive := 16;

   type Named_Instance_ID is new Natural;

   No_Named_Instance : constant Named_Instance_ID := 0;

   type Mapping_Status is
     (Mapped,
      Missing_Glyph,
      Font_Invalid,
      Unsupported_Mapping);

   type Font_Service is limited interface;

   type Font_Service_Access is access all Font_Service'Class
     with Storage_Size => 0;

   --  Return the canonical locale-neutral image for a mapping status.
   --  @param Status Mapping status to image.
   --  @return Stable mapping-status name.
   function Image (Status : Mapping_Status) return String;

   --  Map one Unicode scalar through a custom font service.
   --  @param Service Font service implementation.
   --  @param Value Unicode scalar value.
   --  @param Glyph Nominal glyph ID when mapped.
   --  @return Structured mapping status.
   function Nominal_Glyph
     (Service : Font_Service;
      Value   : Code_Point;
      Glyph   : out Glyph_ID) return Mapping_Status is abstract;

   type Variation_Set is private;

   type Font is private;

   --  Build a default immutable font from a validated face.
   --  @param Source Face used by the font.
   --  @return Font value.
   function Create (Source : Faces.Face) return Font;

   --  Build a default immutable font from one face in a validated container.
   --  @param Source Face container used by the font.
   --  @param Index Zero-based face index inside Source.
   --  @return Font value.
   function Create
     (Source : Faces.Face;
      Index  : Face_Index) return Font;

   --  Return whether a font has a valid face and effective configuration.
   --  @param Item Font to inspect.
   --  @return True when the font is valid.
   function Is_Valid (Item : Font) return Boolean;

   --  Return the validated face used by a font.
   --  @param Item Font to inspect.
   --  @return Source face.
   function Source_Face (Item : Font) return Faces.Face;

   --  Return the selected source face index used by a font.
   --  @param Item Font to inspect.
   --  @return Zero-based face index inside the source container.
   function Face_Number (Item : Font) return Face_Index;

   --  Return a font with updated x and y scale values.
   --  @param Item Font to copy.
   --  @param X_Scale New x scale.
   --  @param Y_Scale New y scale.
   --  @return Updated immutable font value.
   function With_Scale
     (Item    : Font;
      X_Scale : Design_Units;
      Y_Scale : Design_Units) return Font;

   --  Return the x scale.
   --  @param Item Font to inspect.
   --  @return X scale.
   function X_Scale (Item : Font) return Design_Units;

   --  Return the y scale.
   --  @param Item Font to inspect.
   --  @return Y scale.
   function Y_Scale (Item : Font) return Design_Units;

   --  Return an empty variation-coordinate set.
   --  @return Empty variation set.
   function Empty_Variations return Variation_Set
      with SPARK_Mode;

   --  Add or replace one variation coordinate.
   --  @param Item Variation set to update.
   --  @param Tag Axis tag.
   --  @param Coordinate Normalized fixed-point coordinate.
   --  @param Result Updated variation set.
   --  @return Success unless capacity is exceeded.
   function Include
     (Item       : Variation_Set;
      Tag        : Tags.Axis_Tag;
      Coordinate : Variation_Coordinate;
      Result     : out Variation_Set) return Results.Status
      with SPARK_Mode => Off;

   --  Add or replace one variation coordinate using a SPARK-compatible profile.
   --  @param Item Variation set to update.
   --  @param Tag Axis tag.
   --  @param Coordinate Normalized fixed-point coordinate.
   --  @param Result Updated variation set.
   --  @param Status Success unless capacity is exceeded.
   procedure Include_Checked
     (Item       : Variation_Set;
      Tag        : Tags.Axis_Tag;
      Coordinate : Variation_Coordinate;
      Result     : out Variation_Set;
      Status     : out Results.Status)
      with SPARK_Mode;

   --  Return the number of variation coordinates.
   --  @param Item Variation set to inspect.
   --  @return Coordinate count.
   function Variation_Count (Item : Variation_Set) return Natural
      with SPARK_Mode;

   --  Return the axis tag at a one-based variation-set index.
   --  @param Item Variation set to inspect.
   --  @param Index One-based variation coordinate index.
   --  @return Axis tag, or a zero tag when out of range.
   function Variation_Tag
     (Item  : Variation_Set;
      Index : Positive) return Tags.Axis_Tag
      with SPARK_Mode;

   --  Return the coordinate at a one-based variation-set index.
   --  @param Item Variation set to inspect.
   --  @param Index One-based variation coordinate index.
   --  @return Coordinate, or zero when out of range.
   function Variation_Coordinate_At
     (Item  : Variation_Set;
      Index : Positive) return Variation_Coordinate
      with SPARK_Mode;

   --  Return a font with updated variation coordinates.
   --  @param Item Font to copy.
   --  @param Variations New variation coordinate set.
   --  @return Updated immutable font value.
   function With_Variations
     (Item       : Font;
      Variations : Variation_Set) return Font;

   --  Return a font with a caller-owned custom font service.
   --  @param Item Font to copy.
   --  @param Service Caller-owned service that must outlive the returned font.
   --  @return Updated immutable font value.
   function With_Service
     (Item    : Font;
      Service : Font_Service_Access) return Font;

   --  Return whether a font has a custom service.
   --  @param Item Font to inspect.
   --  @return True when a custom service is attached.
   function Has_Custom_Service (Item : Font) return Boolean;

   --  Return the number of stored variation coordinates.
   --  @param Item Font to inspect.
   --  @return Coordinate count.
   function Variation_Count (Item : Font) return Natural;

   --  Return the font variation axis tag at a one-based index.
   --  @param Item Font to inspect.
   --  @param Index One-based variation coordinate index.
   --  @return Axis tag, or a zero tag when out of range.
   function Variation_Tag
     (Item  : Font;
      Index : Positive) return Tags.Axis_Tag;

   --  Return the font variation coordinate at a one-based index.
   --  @param Item Font to inspect.
   --  @param Index One-based variation coordinate index.
   --  @return Coordinate, or zero when out of range.
   function Variation_Coordinate_At
     (Item  : Font;
      Index : Positive) return Variation_Coordinate;

   --  Return a font with an updated named-instance selector.
   --  @param Item Font to copy.
   --  @param Instance Named instance identifier, or No_Named_Instance.
   --  @return Updated immutable font value.
   function With_Named_Instance
     (Item     : Font;
      Instance : Named_Instance_ID) return Font;

   --  Return the selected named-instance identifier.
   --  @param Item Font to inspect.
   --  @return Named instance identifier, or No_Named_Instance.
   function Named_Instance (Item : Font) return Named_Instance_ID;

   --  Return whether a font selects a named instance.
   --  @param Item Font to inspect.
   --  @return True when the font selects a named instance.
   function Has_Named_Instance (Item : Font) return Boolean;

   --  Read unitsPerEm from the validated head table.
   --  @param Item Font to inspect.
   --  @param Units Units per em when successful.
   --  @return Success when the head table exists and validates.
   function Units_Per_Em
     (Item  : Font;
      Units : out Natural) return Results.Status;

   --  Read the glyph count from the validated maxp table.
   --  @param Item Font to inspect.
   --  @param Count Glyph count when successful.
   --  @return Success when the maxp table exists and bounds numGlyphs.
   function Glyph_Count
     (Item  : Font;
      Count : out Natural) return Results.Status;

   --  Read a glyph's horizontal advance from validated hhea and hmtx tables.
   --  @param Item Font to inspect.
   --  @param Glyph Glyph identifier to inspect.
   --  @param Advance Horizontal advance in design units when successful.
   --  @return Success when horizontal metrics exist and bound the glyph.
   function Horizontal_Advance
     (Item    : Font;
      Glyph   : Glyph_ID;
      Advance : out Design_Units) return Results.Status;

   --  Read a glyph's vertical advance from validated vhea and vmtx tables.
   --  @param Item Font to inspect.
   --  @param Glyph Glyph identifier to inspect.
   --  @param Advance Vertical advance in design units when successful.
   --  @return Success when vertical metrics exist and bound the glyph.
   function Vertical_Advance
     (Item    : Font;
      Glyph   : Glyph_ID;
      Advance : out Design_Units) return Results.Status;

   --  Return the horizontal baseline origin for a glyph.
   --  @param Item Font to inspect.
   --  @param Glyph Glyph identifier to inspect.
   --  @param Origin Horizontal origin x value in design units when successful.
   --  @return Success when Item is valid and Glyph passes available bounds.
   function Horizontal_Origin
     (Item   : Font;
      Glyph  : Glyph_ID;
      Origin : out Design_Units) return Results.Status;

   --  Read a glyph's vertical origin from a validated VORG table.
   --  @param Item Font to inspect.
   --  @param Glyph Glyph identifier to inspect.
   --  @param Origin Vertical origin y value in design units when successful.
   --  @return Success when VORG exists and bounds its metric records.
   function Vertical_Origin
     (Item   : Font;
      Glyph  : Glyph_ID;
      Origin : out Design_Units) return Results.Status;

   --  Read a glyph's outline extents from validated loca and glyf tables.
   --  @param Item Font to inspect.
   --  @param Glyph Glyph identifier to inspect.
   --  @param Metrics Glyph extents when successful.
   --  @return Success when outline tables exist and bound the glyph.
   function Glyph_Extents
     (Item    : Font;
      Glyph   : Glyph_ID;
      Metrics : out OpenType.Metrics.Metric_Record) return Results.Status;

   --  Read available glyph metrics into one renderer-neutral record.
   --  @param Item Font to inspect.
   --  @param Glyph Glyph identifier to inspect.
   --  @param Metrics Available metrics when successful.
   --  @return Success unless present metric tables are malformed.
   function Glyph_Metrics
     (Item    : Font;
      Glyph   : Glyph_ID;
      Metrics : out OpenType.Metrics.Metric_Record) return Results.Status;

   --  Read a glyph name from a validated post table into caller-owned storage.
   --  @param Item Font to inspect.
   --  @param Glyph Glyph identifier to inspect.
   --  @param Output Caller-owned output buffer.
   --  @param Written Number of characters written on success.
   --  @return Success unless the post table is absent, malformed, or Output is too small.
   function Glyph_Name
     (Item    : Font;
      Glyph   : Glyph_ID;
      Output  : in out String;
      Written : out Natural) return Results.Status;

   --  Map one Unicode scalar to a nominal glyph ID.
   --  @param Item Font to inspect.
   --  @param Value Unicode scalar value.
   --  @param Glyph Nominal glyph ID when mapped.
   --  @return Structured mapping status.
   function Map_Nominal_Glyph
     (Item  : Font;
      Value : Code_Point;
      Glyph : out Glyph_ID) return Mapping_Status;

   --  Map a Unicode scalar plus variation selector to a glyph ID.
   --  @param Item Font to inspect.
   --  @param Base Unicode base scalar value.
   --  @param Selector Unicode variation selector scalar value.
   --  @param Glyph Variation glyph ID when mapped.
   --  @return Structured mapping status.
   function Map_Variation_Glyph
     (Item     : Font;
      Base     : Code_Point;
      Selector : Code_Point;
      Glyph    : out Glyph_ID) return Mapping_Status;

private
   type Variation_Entry is record
      Tag : Tags.Axis_Tag := [others => 0];
      Coordinate : Variation_Coordinate := 0;
   end record;

   type Variation_Entry_Array is array (Positive range 1 .. Max_Variation_Coordinates)
     of Variation_Entry;

   type Variation_Set is record
      Entries : Variation_Entry_Array := [others => <>];
      Total : Natural := 0;
   end record;

   type Font is record
      Source_Face : Faces.Face;
      Source_Index : Face_Index := 0;
      X_Scale : Design_Units := 0;
      Y_Scale : Design_Units := 0;
      Variations : Variation_Set;
      Instance : Named_Instance_ID := No_Named_Instance;
      Service : Font_Service_Access := null;
   end record;
end Shaping.Fonts;
