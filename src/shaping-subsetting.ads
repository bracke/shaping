with Interfaces;
with Shaping.Faces;
with Shaping.Faces.Fingerprints;
with Shaping.Features;
with Shaping.Fonts;
with Shaping.Containers;
with Shaping.Diagnostics;
with Shaping.Languages;
with Shaping.OpenType.Names;
with Shaping.Results;
with Shaping.Scripts;
with Shaping.Tags;

package Shaping.Subsetting is
   Max_Subset_Tables : constant Positive := 64;
   Max_Subset_Glyphs : constant Positive := 256;
   Max_Subset_Axes : constant Positive := 32;
   Max_Subset_Named_Instances : constant Positive := 32;
   Max_Subset_Axis_Pins : constant Positive := 32;
   Max_Subset_Palettes : constant Positive := 64;
   Max_Subset_Features : constant Positive := Features.Max_Features;
   Max_Subset_Scripts : constant Positive := 128;
   Max_Subset_Languages : constant Positive := 128;
   Max_Subset_Code_Point_Ranges : constant Positive := 256;
   Max_Subset_Glyph_Ranges : constant Positive := 256;
   Max_Subset_Names : constant Positive := 128;
   Max_Subset_Dependencies : constant Positive := 256;
   Max_Subset_Closure_Nodes : constant Positive := 512;
   Max_Subset_Closure_Edges : constant Positive := 1_024;
   Default_Max_Subset_Output_Length : constant Byte_Count := 64 * 1_024 * 1_024;

   type Output_Buffer_Access is access all Byte_Array
     with Storage_Size => 0;

   type Output_Sink is limited interface;

   --  Write one contiguous subset output byte slice to a caller-owned sink.
   --  @param Sink Caller-owned sink to receive bytes.
   --  @param Data Contiguous subset output bytes.
   --  @return Success unless the sink rejects the bytes.
   function Write
     (Sink : in out Output_Sink;
      Data : Byte_Array) return Results.Status is abstract;

   type Glyph_ID_Policy is
     (Retain_Original_Glyph_IDs, Dense_Renumbering);

   type Table_Retention_Policy is
     (Retain_All_Tables, Retain_Requested_Tables);

   type Unknown_Table_Policy is
     (Drop_Unknown_Tables,
      Preserve_Unknown_Tables_When_Glyph_IDs_Stable,
      Preserve_Unknown_Tables_Unconditionally);

   type Table_Checksum_Value is new Interfaces.Unsigned_32;

   type Retention_Reason is
     (Directly_Requested,
      Transitively_Required,
      Policy_Retained,
      Compatibility_Retained);

   type Axis_Pin is record
      Tag : Tags.Axis_Tag := [others => 0];
      Coordinate : Variation_Coordinate := 0;
   end record;

   type Code_Point_Range is record
      First : Code_Point := 0;
      Last : Code_Point := 0;
   end record;

   type Glyph_Range is record
      First : Glyph_ID := 0;
      Last : Glyph_ID := 0;
   end record;

   type Dependency_Kind is
     (Unicode_Dependency,
      Glyph_Dependency,
      Layout_Dependency,
      Color_Dependency,
      Variation_Dependency,
      Metadata_Dependency,
      Table_Dependency);

   type Dependency_ID is new Natural;

   type Explicit_Dependency is record
      Kind : Dependency_Kind := Glyph_Dependency;
      Identifier : Dependency_ID := 0;
   end record;

   --  Return the canonical locale-neutral image for a glyph-ID policy.
   --  @param Policy Glyph-ID policy to image.
   --  @return Stable glyph-ID policy name.
   function Image (Policy : Glyph_ID_Policy) return String;

   --  Return the canonical locale-neutral image for a table-retention policy.
   --  @param Policy Table-retention policy to image.
   --  @return Stable table-retention policy name.
   function Image (Policy : Table_Retention_Policy) return String;

   --  Return the canonical locale-neutral image for an unknown-table policy.
   --  @param Policy Unknown-table policy to image.
   --  @return Stable unknown-table policy name.
   function Image (Policy : Unknown_Table_Policy) return String;

   --  Return the canonical locale-neutral image for a retention reason.
   --  @param Reason Retention reason to image.
   --  @return Stable retention reason name.
   function Image (Reason : Retention_Reason) return String;

   --  Return the canonical locale-neutral image for a subset dependency kind.
   --  @param Kind Dependency kind to image.
   --  @return Stable dependency kind name.
   function Image (Kind : Dependency_Kind) return String;

   type Closure_Edge is record
      From : Explicit_Dependency := (Kind => Glyph_Dependency, Identifier => 0);
      To : Explicit_Dependency := (Kind => Glyph_Dependency, Identifier => 0);
   end record;

   type Subset_Request is private;
   type Subset_Workspace is private;
   type Subset_Result is private;

   --  Return a default subset request.
   --  @return Request retaining original glyph IDs and all validated tables.
   function Defaults return Subset_Request
     with SPARK_Mode;

   --  Return a request with a different glyph-ID policy.
   --  @param Request Existing request.
   --  @param Policy Glyph-ID policy to apply.
   --  @return Updated request.
   function With_Glyph_ID_Policy
     (Request : Subset_Request;
      Policy  : Glyph_ID_Policy) return Subset_Request
     with SPARK_Mode;

   --  Return a request with a different table-retention policy.
   --  @param Request Existing request.
   --  @param Policy Table-retention policy to apply.
   --  @return Updated request.
   function With_Table_Retention
     (Request : Subset_Request;
      Policy  : Table_Retention_Policy) return Subset_Request
     with SPARK_Mode;

   --  Return a request with a different unknown-table policy.
   --  @param Request Existing request.
   --  @param Policy Unknown-table policy to apply during automatic table retention.
   --  @return Updated request.
   function With_Unknown_Table_Policy
     (Request : Subset_Request;
      Policy  : Unknown_Table_Policy) return Subset_Request
     with SPARK_Mode;

   --  Set the zero-based source face index on a subset request.
   --  @param Request Existing request.
   --  @param Index Source face index inside the validated input container.
   --  @return Updated request.
   function With_Source_Face_Index
     (Request : Subset_Request;
      Index   : Face_Index) return Subset_Request
     with SPARK_Mode;

   --  Set the deterministic subset output format on a request.
   --  @param Request Existing request.
   --  @param Format Output container format to produce.
   --  @param Result Updated request when successful.
   --  @return Success unless Format is a collection format.
   function Set_Output_Format
     (Request : Subset_Request;
      Format  : Containers.Container_Format;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off;

   --  Set the deterministic subset output format through a SPARK-compatible profile.
   --  @param Request Existing request.
   --  @param Format Output container format to produce.
   --  @param Result Updated request when successful.
   --  @param Status Success unless Format is a collection format.
   procedure Set_Output_Format_Checked
     (Request : Subset_Request;
      Format  : Containers.Container_Format;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode;

   --  Return the deterministic subset output format requested by a request.
   --  @param Request Request to inspect.
   --  @return Requested output container format.
   function Requested_Output_Format
     (Request : Subset_Request) return Containers.Container_Format
     with SPARK_Mode;

   --  Return the unknown-table policy requested by a request.
   --  @param Request Request to inspect.
   --  @return Requested unknown-table policy.
   function Requested_Unknown_Table_Policy
     (Request : Subset_Request) return Unknown_Table_Policy
     with SPARK_Mode;

   --  Set the maximum allowed subset output length on a request.
   --  @param Request Existing request.
   --  @param Limit Maximum permitted output length in bytes.
   --  @param Result Updated request when successful.
   --  @return Success unless Limit is zero.
   function Set_Output_Length_Limit
     (Request : Subset_Request;
      Limit   : Byte_Count;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off;

   --  Set the maximum allowed subset output length through a SPARK-compatible profile.
   --  @param Request Existing request.
   --  @param Limit Maximum permitted output length in bytes.
   --  @param Result Updated request when successful.
   --  @param Status Success unless Limit is zero.
   procedure Set_Output_Length_Limit_Checked
     (Request : Subset_Request;
      Limit   : Byte_Count;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode;

   --  Return the requested maximum subset output length.
   --  @param Request Request to inspect.
   --  @return Maximum permitted output length in bytes.
   function Requested_Output_Length_Limit (Request : Subset_Request) return Byte_Count
     with SPARK_Mode;

   --  Return the requested source face index.
   --  @param Request Request to inspect.
   --  @return Zero-based source face index.
   function Requested_Source_Face_Index (Request : Subset_Request) return Face_Index
     with SPARK_Mode;

   --  Add one glyph to a subset request.
   --  @param Request Existing request.
   --  @param Glyph Glyph ID to retain.
   --  @param Result Updated request when successful.
   --  @return Success unless request capacity is exhausted.
   function Include_Glyph
     (Request : Subset_Request;
      Glyph   : Glyph_ID;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off;

   --  Add one glyph to a subset request through a SPARK-compatible procedure profile.
   --  @param Request Existing request.
   --  @param Glyph Glyph ID to retain.
   --  @param Result Updated request when successful.
   --  @param Status Success unless request capacity is exhausted.
   procedure Include_Glyph_Checked
     (Request : Subset_Request;
      Glyph   : Glyph_ID;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode;

   --  Add one glyph range to a subset request.
   --  @param Request Existing request.
   --  @param First First glyph ID to retain.
   --  @param Last Last glyph ID to retain.
   --  @param Result Updated request when successful.
   --  @return Success unless range validation or request capacity fails.
   function Include_Glyph_Range
     (Request : Subset_Request;
      First   : Glyph_ID;
      Last    : Glyph_ID;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off;

   --  Add one glyph range through a SPARK-compatible procedure profile.
   --  @param Request Existing request.
   --  @param First First glyph ID to retain.
   --  @param Last Last glyph ID to retain.
   --  @param Result Updated request when successful.
   --  @param Status Success unless range validation or request capacity fails.
   procedure Include_Glyph_Range_Checked
     (Request : Subset_Request;
      First   : Glyph_ID;
      Last    : Glyph_ID;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode;

   --  Add one table tag to a subset request.
   --  @param Request Existing request.
   --  @param Tag Table tag to retain.
   --  @param Result Updated request when successful.
   --  @return Success unless request capacity is exhausted.
   function Include_Table
     (Request : Subset_Request;
      Tag     : Tags.Table_Tag;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off;

   --  Add one table tag to a subset request through a SPARK-compatible procedure profile.
   --  @param Request Existing request.
   --  @param Tag Table tag to retain.
   --  @param Result Updated request when successful.
   --  @param Status Success unless request capacity is exhausted.
   procedure Include_Table_Checked
     (Request : Subset_Request;
      Tag     : Tags.Table_Tag;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode;

   --  Add one variation axis tag to a subset request.
   --  @param Request Existing request.
   --  @param Tag Axis tag to retain.
   --  @param Result Updated request when successful.
   --  @return Success unless request capacity is exhausted.
   function Include_Axis
     (Request : Subset_Request;
      Tag     : Tags.Axis_Tag;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off;

   --  Add one variation axis tag through a SPARK-compatible procedure profile.
   --  @param Request Existing request.
   --  @param Tag Axis tag to retain.
   --  @param Result Updated request when successful.
   --  @param Status Success unless request capacity is exhausted.
   procedure Include_Axis_Checked
     (Request : Subset_Request;
      Tag     : Tags.Axis_Tag;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode;

   --  Add one named instance to a subset request.
   --  @param Request Existing request.
   --  @param Instance Named instance identifier to retain.
   --  @param Result Updated request when successful.
   --  @return Success unless Instance is empty or request capacity is exhausted.
   function Include_Named_Instance
     (Request  : Subset_Request;
      Instance : Fonts.Named_Instance_ID;
      Result   : out Subset_Request) return Results.Status
     with SPARK_Mode => Off;

   --  Add one named instance through a SPARK-compatible procedure profile.
   --  @param Request Existing request.
   --  @param Instance Named instance identifier to retain.
   --  @param Result Updated request when successful.
   --  @param Status Success unless Instance is empty or request capacity is exhausted.
   procedure Include_Named_Instance_Checked
     (Request  : Subset_Request;
      Instance : Fonts.Named_Instance_ID;
      Result   : out Subset_Request;
      Status   : out Results.Status)
     with SPARK_Mode;

   --  Add or replace one pinned variation axis coordinate in a subset request.
   --  @param Request Existing request.
   --  @param Pin Axis pin to retain.
   --  @param Result Updated request when successful.
   --  @return Success unless Pin has an empty tag or request capacity is exhausted.
   function Include_Axis_Pin
     (Request : Subset_Request;
      Pin     : Axis_Pin;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off;

   --  Add or replace one axis pin through a SPARK-compatible procedure profile.
   --  @param Request Existing request.
   --  @param Pin Axis pin to retain.
   --  @param Result Updated request when successful.
   --  @param Status Success unless Pin has an empty tag or request capacity is exhausted.
   procedure Include_Axis_Pin_Checked
     (Request : Subset_Request;
      Pin     : Axis_Pin;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode;

   --  Add one color palette to a subset request.
   --  @param Request Existing request.
   --  @param Palette Palette index to retain.
   --  @param Result Updated request when successful.
   --  @return Success unless request capacity is exhausted.
   function Include_Palette
     (Request : Subset_Request;
      Palette : Palette_Index;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off;

   --  Add one color palette through a SPARK-compatible procedure profile.
   --  @param Request Existing request.
   --  @param Palette Palette index to retain.
   --  @param Result Updated request when successful.
   --  @param Status Success unless request capacity is exhausted.
   procedure Include_Palette_Checked
     (Request : Subset_Request;
      Palette : Palette_Index;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode;

   --  Add one color glyph dependency to a subset request.
   --  @param Request Existing request.
   --  @param Glyph Color glyph ID to retain in color-font closure.
   --  @param Result Updated request when successful.
   --  @return Success unless the explicit dependency capacity is exhausted.
   function Include_Color_Glyph
     (Request : Subset_Request;
      Glyph   : Glyph_ID;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off;

   --  Add one color glyph dependency through a SPARK-compatible procedure profile.
   --  @param Request Existing request.
   --  @param Glyph Color glyph ID to retain in color-font closure.
   --  @param Result Updated request when successful.
   --  @param Status Success unless the explicit dependency capacity is exhausted.
   procedure Include_Color_Glyph_Checked
     (Request : Subset_Request;
      Glyph   : Glyph_ID;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode;

   --  Add or replace one whole-run feature to retain during subsetting.
   --  @param Request Existing request.
   --  @param Tag Feature tag to retain.
   --  @param Value Feature value to retain.
   --  @param Result Updated request when successful.
   --  @return Success unless request capacity is exhausted.
   function Include_Feature
     (Request : Subset_Request;
      Tag     : Tags.Feature_Tag;
      Value   : Features.Feature_Value;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off;

   --  Add or replace one whole-run feature through a SPARK-compatible procedure profile.
   --  @param Request Existing request.
   --  @param Tag Feature tag to retain.
   --  @param Value Feature value to retain.
   --  @param Result Updated request when successful.
   --  @param Status Success unless request capacity is exhausted.
   procedure Include_Feature_Checked
     (Request : Subset_Request;
      Tag     : Tags.Feature_Tag;
      Value   : Features.Feature_Value;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode;

   --  Add or replace one ranged feature to retain during subsetting.
   --  @param Request Existing request.
   --  @param Tag Feature tag to retain.
   --  @param Value Feature value to retain.
   --  @param First_Cluster First cluster covered by the feature.
   --  @param Last_Cluster Last cluster covered by the feature.
   --  @param Result Updated request when successful.
   --  @return Success unless range validation or request capacity fails.
   function Include_Feature_Range
     (Request       : Subset_Request;
      Tag           : Tags.Feature_Tag;
      Value         : Features.Feature_Value;
      First_Cluster : Cluster_ID;
      Last_Cluster  : Cluster_ID;
      Result        : out Subset_Request) return Results.Status
     with SPARK_Mode => Off;

   --  Add or replace one ranged feature through a SPARK-compatible procedure profile.
   --  @param Request Existing request.
   --  @param Tag Feature tag to retain.
   --  @param Value Feature value to retain.
   --  @param First_Cluster First cluster covered by the feature.
   --  @param Last_Cluster Last cluster covered by the feature.
   --  @param Result Updated request when successful.
   --  @param Status Success unless range validation or request capacity fails.
   procedure Include_Feature_Range_Checked
     (Request       : Subset_Request;
      Tag           : Tags.Feature_Tag;
      Value         : Features.Feature_Value;
      First_Cluster : Cluster_ID;
      Last_Cluster  : Cluster_ID;
      Result        : out Subset_Request;
      Status        : out Results.Status)
     with SPARK_Mode;

   --  Add one script to a subset request.
   --  @param Request Existing request.
   --  @param Script Script identifier to retain.
   --  @param Result Updated request when successful.
   --  @return Success unless Script is unknown or request capacity is exhausted.
   function Include_Script
     (Request : Subset_Request;
      Script  : Scripts.Script_ID;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off;

   --  Add one script through a SPARK-compatible procedure profile.
   --  @param Request Existing request.
   --  @param Script Script identifier to retain.
   --  @param Result Updated request when successful.
   --  @param Status Success unless Script is unknown or request capacity is exhausted.
   procedure Include_Script_Checked
     (Request : Subset_Request;
      Script  : Scripts.Script_ID;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode;

   --  Add one language system to a subset request.
   --  @param Request Existing request.
   --  @param Language Language-system identifier to retain.
   --  @param Result Updated request when successful.
   --  @return Success unless request capacity is exhausted.
   function Include_Language
     (Request  : Subset_Request;
      Language : Languages.Language_ID;
      Result   : out Subset_Request) return Results.Status
     with SPARK_Mode => Off;

   --  Add one language system through a SPARK-compatible procedure profile.
   --  @param Request Existing request.
   --  @param Language Language-system identifier to retain.
   --  @param Result Updated request when successful.
   --  @param Status Success unless request capacity is exhausted.
   procedure Include_Language_Checked
     (Request  : Subset_Request;
      Language : Languages.Language_ID;
      Result   : out Subset_Request;
      Status   : out Results.Status)
     with SPARK_Mode;

   --  Add one Unicode scalar value to a subset request.
   --  @param Request Existing request.
   --  @param Scalar Unicode scalar value to retain.
   --  @param Result Updated request when successful.
   --  @return Success unless request capacity is exhausted.
   function Include_Code_Point
     (Request : Subset_Request;
      Scalar  : Code_Point;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off;

   --  Add one Unicode scalar value through a SPARK-compatible procedure profile.
   --  @param Request Existing request.
   --  @param Scalar Unicode scalar value to retain.
   --  @param Result Updated request when successful.
   --  @param Status Success unless request capacity is exhausted.
   procedure Include_Code_Point_Checked
     (Request : Subset_Request;
      Scalar  : Code_Point;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode;

   --  Add one Unicode scalar range to a subset request.
   --  @param Request Existing request.
   --  @param First First Unicode scalar value to retain.
   --  @param Last Last Unicode scalar value to retain.
   --  @param Result Updated request when successful.
   --  @return Success unless range validation or request capacity fails.
   function Include_Code_Point_Range
     (Request : Subset_Request;
      First   : Code_Point;
      Last    : Code_Point;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off;

   --  Add one Unicode scalar range through a SPARK-compatible procedure profile.
   --  @param Request Existing request.
   --  @param First First Unicode scalar value to retain.
   --  @param Last Last Unicode scalar value to retain.
   --  @param Result Updated request when successful.
   --  @param Status Success unless range validation or request capacity fails.
   procedure Include_Code_Point_Range_Checked
     (Request : Subset_Request;
      First   : Code_Point;
      Last    : Code_Point;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode;

   --  Add one OpenType name identifier to a subset request.
   --  @param Request Existing request.
   --  @param Name Name identifier to retain.
   --  @param Result Updated request when successful.
   --  @return Success unless request capacity is exhausted.
   function Include_Name
     (Request : Subset_Request;
      Name    : OpenType.Names.Name_ID;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off;

   --  Add one OpenType name identifier through a SPARK-compatible procedure profile.
   --  @param Request Existing request.
   --  @param Name Name identifier to retain.
   --  @param Result Updated request when successful.
   --  @param Status Success unless request capacity is exhausted.
   procedure Include_Name_Checked
     (Request : Subset_Request;
      Name    : OpenType.Names.Name_ID;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode;

   --  Add one explicit dependency root to a subset request.
   --  @param Request Existing request.
   --  @param Dependency Dependency root to retain.
   --  @param Result Updated request when successful.
   --  @return Success unless request capacity is exhausted.
   function Include_Dependency
     (Request    : Subset_Request;
      Dependency : Explicit_Dependency;
      Result     : out Subset_Request) return Results.Status
     with SPARK_Mode => Off;

   --  Add one explicit dependency root through a SPARK-compatible procedure profile.
   --  @param Request Existing request.
   --  @param Dependency Dependency root to retain.
   --  @param Result Updated request when successful.
   --  @param Status Success unless request capacity is exhausted.
   procedure Include_Dependency_Checked
     (Request    : Subset_Request;
      Dependency : Explicit_Dependency;
      Result     : out Subset_Request;
      Status     : out Results.Status)
     with SPARK_Mode;

   --  Reset reusable subset workspace storage.
   --  @param Workspace Workspace to reset.
   procedure Reset (Workspace : out Subset_Workspace)
     with SPARK_Mode;

   --  Estimate the deterministic SFNT subset output length.
   --  @param Source Validated source face.
   --  @param Request Normalized subset request.
   --  @param Required Required output byte count when successful.
   --  @return Success unless validation or request selection fails.
   function Estimate_SFNT_Output_Length
     (Source   : Faces.Face;
      Request  : Subset_Request;
      Required : out Byte_Count) return Results.Status
     with SPARK_Mode => Off;

   --  Estimate the deterministic WOFF subset output length.
   --  @param Source Validated source face.
   --  @param Request Normalized subset request.
   --  @param Required Required output byte count when successful.
   --  @return Success unless validation or request selection fails.
   function Estimate_WOFF_Output_Length
     (Source   : Faces.Face;
      Request  : Subset_Request;
      Required : out Byte_Count) return Results.Status
     with SPARK_Mode => Off;

   --  Estimate the deterministic untransformed WOFF2 subset output length.
   --  @param Source Validated source face.
   --  @param Request Normalized subset request.
   --  @param Required Required output byte count when successful.
   --  @return Success unless validation or request selection fails.
   function Estimate_WOFF2_Output_Length
     (Source   : Faces.Face;
      Request  : Subset_Request;
      Required : out Byte_Count) return Results.Status
     with SPARK_Mode => Off;

   --  Estimate the deterministic subset output length for the request format.
   --  @param Source Validated source face.
   --  @param Request Normalized subset request.
   --  @param Required Required output byte count when successful.
   --  @return Success unless validation or request selection fails.
   function Estimate_Output_Length
     (Source   : Faces.Face;
      Request  : Subset_Request;
      Required : out Byte_Count) return Results.Status
     with SPARK_Mode => Off;

   --  Create a deterministic SFNT subset in caller-provided storage.
   --  @param Source Validated source face.
   --  @param Request Normalized subset request.
   --  @param Workspace Reusable workspace for closure and accounting.
   --  @param Output Caller-provided output bytes.
   --  @param Result Immutable subset result when successful.
   --  @return Success unless validation, capacity, or reopening fails.
   function Subset_To_SFNT
     (Source    : Faces.Face;
      Request   : Subset_Request;
      Workspace : in out Subset_Workspace;
      Output    : not null Output_Buffer_Access;
      Result    : out Subset_Result) return Results.Status
     with SPARK_Mode => Off;

   --  Create a deterministic uncompressed WOFF subset in caller-provided storage.
   --  @param Source Validated source face.
   --  @param Request Normalized subset request.
   --  @param Workspace Reusable workspace for closure and accounting.
   --  @param Output Caller-provided output bytes.
   --  @param Result Immutable subset result when successful.
   --  @return Success unless validation, capacity, or reopening fails.
   function Subset_To_WOFF
     (Source    : Faces.Face;
      Request   : Subset_Request;
      Workspace : in out Subset_Workspace;
      Output    : not null Output_Buffer_Access;
      Result    : out Subset_Result) return Results.Status
     with SPARK_Mode => Off;

   --  Create a deterministic untransformed WOFF2 subset in caller-provided storage.
   --  @param Source Validated source face.
   --  @param Request Normalized subset request.
   --  @param Workspace Reusable workspace for closure and accounting.
   --  @param Output Caller-provided output bytes.
   --  @param Result Immutable subset result when successful.
   --  @return Success unless validation, capacity, or reopening fails.
   function Subset_To_WOFF2
     (Source    : Faces.Face;
      Request   : Subset_Request;
      Workspace : in out Subset_Workspace;
      Output    : not null Output_Buffer_Access;
      Result    : out Subset_Result) return Results.Status
     with SPARK_Mode => Off;

   --  Create a deterministic subset using the request output format.
   --  @param Source Validated source face.
   --  @param Request Normalized subset request.
   --  @param Workspace Reusable workspace for closure and accounting.
   --  @param Output Caller-provided output bytes.
   --  @param Result Immutable subset result when successful.
   --  @return Success unless validation, capacity, or reopening fails.
   function Subset_To_Output
     (Source    : Faces.Face;
      Request   : Subset_Request;
      Workspace : in out Subset_Workspace;
      Output    : not null Output_Buffer_Access;
      Result    : out Subset_Result) return Results.Status
     with SPARK_Mode => Off;

   --  Write successful subset output bytes to a caller-owned sink.
   --  @param Result Successful subset result describing Output.
   --  @param Output Caller-provided output bytes used to create Result.
   --  @param Sink Caller-owned sink to receive the successful output bytes.
   --  @return Success unless Result is unsuccessful or the sink rejects the bytes.
   function Write_Output
     (Result : Subset_Result;
      Output : not null Output_Buffer_Access;
      Sink   : in out Output_Sink'Class) return Results.Status
     with SPARK_Mode => Off;

   --  Atomically publish successful subset output bytes to a destination file.
   --  @param Result Successful subset result describing Output.
   --  @param Output Caller-provided output bytes used to create Result.
   --  @param Path Final destination path.
   --  @param Temporary_Path Temporary path on the same filesystem as Path.
   --  @return Success unless Result is unsuccessful or file publication fails.
   function Write_Output_File
     (Result         : Subset_Result;
      Output         : not null Output_Buffer_Access;
      Path           : String;
      Temporary_Path : String) return Results.Status
     with SPARK_Mode => Off;

   --  Return whether a subset result is successful.
   --  @param Result Subset result to inspect.
   --  @return True when Result contains validated output.
   function Is_Success (Result : Subset_Result) return Boolean
     with SPARK_Mode;

   --  Return the subset output length.
   --  @param Result Subset result to inspect.
   --  @return Number of output bytes written.
   function Output_Length (Result : Subset_Result) return Byte_Count
     with SPARK_Mode;

   --  Return the output container format.
   --  @param Result Subset result to inspect.
   --  @return Output format when successful, otherwise SFNT_Format.
   function Output_Format (Result : Subset_Result) return Containers.Container_Format
     with SPARK_Mode;

   --  Return the effective glyph-ID policy used by the subset result.
   --  @param Result Subset result to inspect.
   --  @return Glyph-ID policy copied from the request.
   function Output_Glyph_ID_Policy (Result : Subset_Result) return Glyph_ID_Policy
     with SPARK_Mode;

   --  Return the effective table-retention policy used by the subset result.
   --  @param Result Subset result to inspect.
   --  @return Table-retention policy copied from the request.
   function Output_Table_Retention_Policy
     (Result : Subset_Result) return Table_Retention_Policy
     with SPARK_Mode;

   --  Return the effective unknown-table policy used by the subset result.
   --  @param Result Subset result to inspect.
   --  @return Unknown-table policy copied from the request.
   function Output_Unknown_Table_Policy
     (Result : Subset_Result) return Unknown_Table_Policy
     with SPARK_Mode;

   --  Return the output length limit used by the subset result.
   --  @param Result Subset result to inspect.
   --  @return Output length limit copied from the request.
   function Output_Length_Limit (Result : Subset_Result) return Byte_Count
     with SPARK_Mode;

   --  Return the source face index used by the subset result.
   --  @param Result Subset result to inspect.
   --  @return Source face index copied from the request when successful.
   function Output_Source_Face_Index (Result : Subset_Result) return Face_Index
     with SPARK_Mode;

   --  Return the SHA-256 fingerprint of the reopened subset output.
   --  @param Result Subset result to inspect.
   --  @return Output fingerprint when successful, otherwise all zero bytes.
   function Output_Fingerprint
     (Result : Subset_Result) return Faces.Fingerprints.SHA256_Fingerprint
     with SPARK_Mode;

   --  Return the SHA-256 fingerprint of the validated subset source.
   --  @param Result Subset result to inspect.
   --  @return Source fingerprint when successful, otherwise all zero bytes.
   function Source_Fingerprint
     (Result : Subset_Result) return Faces.Fingerprints.SHA256_Fingerprint
     with SPARK_Mode;

   --  Return the number of diagnostics stored in a subset result.
   --  @param Result Subset result to inspect.
   --  @return Stored diagnostic count.
   function Diagnostic_Count (Result : Subset_Result) return Natural
     with SPARK_Mode;

   --  Return one diagnostic from a subset result.
   --  @param Result Subset result to inspect.
   --  @param Index One-based diagnostic index.
   --  @return Stored diagnostic, or an empty diagnostic when out of range.
   function Diagnostic_At
     (Result : Subset_Result;
      Index  : Positive) return Diagnostics.Diagnostic
     with SPARK_Mode;

   --  Return the number of nodes in the subset dependency closure graph.
   --  @param Result Subset result to inspect.
   --  @return Closure graph node count when successful.
   function Closure_Node_Count (Result : Subset_Result) return Natural
     with SPARK_Mode;

   --  Return one node from the subset dependency closure graph.
   --  @param Result Subset result to inspect.
   --  @param Index One-based closure node index.
   --  @return Closure node, or glyph dependency zero when out of range.
   function Closure_Node
     (Result : Subset_Result;
      Index  : Positive) return Explicit_Dependency
     with SPARK_Mode;

   --  Return the number of edges in the subset dependency closure graph.
   --  @param Result Subset result to inspect.
   --  @return Closure graph edge count when successful.
   function Closure_Edge_Count (Result : Subset_Result) return Natural
     with SPARK_Mode;

   --  Return one edge from the subset dependency closure graph.
   --  @param Result Subset result to inspect.
   --  @param Index One-based closure edge index.
   --  @return Closure edge, or glyph zero to glyph zero when out of range.
   function Closure_Graph_Edge
     (Result : Subset_Result;
      Index  : Positive) return Closure_Edge
     with SPARK_Mode;

   --  Return the number of fixed-point rounds used for subset closure.
   --  @param Result Subset result to inspect.
   --  @return Closure round count when successful.
   function Closure_Round_Count (Result : Subset_Result) return Natural
     with SPARK_Mode;

   --  Return the number of retained table records.
   --  @param Result Subset result to inspect.
   --  @return Retained table count.
   function Retained_Table_Count (Result : Subset_Result) return Natural
     with SPARK_Mode;

   --  Return one retained table tag.
   --  @param Result Subset result to inspect.
   --  @param Index One-based table index.
   --  @return Table tag, or GDEF when out of range.
   function Retained_Table
     (Result : Subset_Result;
      Index  : Positive) return Tags.Table_Tag
     with SPARK_Mode;

   --  Return the reason one table was retained.
   --  @param Result Subset result to inspect.
   --  @param Index One-based table index.
   --  @return Retention reason, or Policy_Retained when out of range.
   function Retained_Table_Reason
     (Result : Subset_Result;
      Index  : Positive) return Retention_Reason
     with SPARK_Mode;

   --  Return the original payload length for one retained table.
   --  @param Result Subset result to inspect.
   --  @param Index One-based table index.
   --  @return Table payload length, or zero when out of range.
   function Retained_Table_Length
     (Result : Subset_Result;
      Index  : Positive) return Table_Length
     with SPARK_Mode;

   --  Return the OpenType checksum for one retained table.
   --  @param Result Subset result to inspect.
   --  @param Index One-based table index.
   --  @return Table checksum, or zero when out of range.
   function Retained_Table_Checksum
     (Result : Subset_Result;
      Index  : Positive) return Table_Checksum_Value
     with SPARK_Mode;

   --  Return the number of retained explicit glyph IDs.
   --  @param Result Subset result to inspect.
   --  @return Retained glyph count.
   function Retained_Glyph_Count (Result : Subset_Result) return Natural
     with SPARK_Mode;

   --  Return one retained explicit glyph ID.
   --  @param Result Subset result to inspect.
   --  @param Index One-based glyph index.
   --  @return Glyph ID, or zero when out of range.
   function Retained_Glyph
     (Result : Subset_Result;
      Index  : Positive) return Glyph_ID
     with SPARK_Mode;

   --  Return the reason one explicit glyph ID was retained.
   --  @param Result Subset result to inspect.
   --  @param Index One-based glyph index.
   --  @return Retention reason, or Policy_Retained when out of range.
   function Retained_Glyph_Reason
     (Result : Subset_Result;
      Index  : Positive) return Retention_Reason
     with SPARK_Mode;

   --  Return the number of retained glyph ranges.
   --  @param Result Subset result to inspect.
   --  @return Retained glyph range count.
   function Retained_Glyph_Range_Count (Result : Subset_Result) return Natural
     with SPARK_Mode;

   --  Return one retained glyph range.
   --  @param Result Subset result to inspect.
   --  @param Index One-based glyph range index.
   --  @return Glyph range, or glyph 0..0 when out of range.
   function Retained_Glyph_Range
     (Result : Subset_Result;
      Index  : Positive) return Glyph_Range
     with SPARK_Mode;

   --  Return the reason one glyph range was retained.
   --  @param Result Subset result to inspect.
   --  @param Index One-based glyph-range index.
   --  @return Retention reason, or Policy_Retained when out of range.
   function Retained_Glyph_Range_Reason
     (Result : Subset_Result;
      Index  : Positive) return Retention_Reason
     with SPARK_Mode;

   --  Return the number of retained variation axes.
   --  @param Result Subset result to inspect.
   --  @return Retained axis count.
   function Retained_Axis_Count (Result : Subset_Result) return Natural
     with SPARK_Mode;

   --  Return one retained variation axis tag.
   --  @param Result Subset result to inspect.
   --  @param Index One-based axis index.
   --  @return Axis tag, or a zero tag when out of range.
   function Retained_Axis
     (Result : Subset_Result;
      Index  : Positive) return Tags.Axis_Tag
     with SPARK_Mode;

   --  Return the number of retained named instances.
   --  @param Result Subset result to inspect.
   --  @return Retained named-instance count.
   function Retained_Named_Instance_Count (Result : Subset_Result) return Natural
     with SPARK_Mode;

   --  Return one retained named instance.
   --  @param Result Subset result to inspect.
   --  @param Index One-based named-instance index.
   --  @return Named instance identifier, or No_Named_Instance when out of range.
   function Retained_Named_Instance
     (Result : Subset_Result;
      Index  : Positive) return Fonts.Named_Instance_ID
     with SPARK_Mode;

   --  Return the number of retained pinned axis coordinates.
   --  @param Result Subset result to inspect.
   --  @return Retained axis pin count.
   function Retained_Axis_Pin_Count (Result : Subset_Result) return Natural
     with SPARK_Mode;

   --  Return one retained axis pin.
   --  @param Result Subset result to inspect.
   --  @param Index One-based axis pin index.
   --  @return Axis pin, or a zero pin when out of range.
   function Retained_Axis_Pin
     (Result : Subset_Result;
      Index  : Positive) return Axis_Pin
     with SPARK_Mode;

   --  Return the number of retained color palettes.
   --  @param Result Subset result to inspect.
   --  @return Retained palette count.
   function Retained_Palette_Count (Result : Subset_Result) return Natural
     with SPARK_Mode;

   --  Return one retained color palette index.
   --  @param Result Subset result to inspect.
   --  @param Index One-based palette index.
   --  @return Palette index, or Palette_Index'Last when out of range.
   function Retained_Palette
     (Result : Subset_Result;
      Index  : Positive) return Palette_Index
     with SPARK_Mode;

   --  Return the number of retained feature entries.
   --  @param Result Subset result to inspect.
   --  @return Retained feature entry count.
   function Retained_Feature_Count (Result : Subset_Result) return Natural
     with SPARK_Mode;

   --  Return one retained feature tag.
   --  @param Result Subset result to inspect.
   --  @param Index One-based feature index.
   --  @return Feature tag, or liga when out of range.
   function Retained_Feature_Tag
     (Result : Subset_Result;
      Index  : Positive) return Tags.Feature_Tag
     with SPARK_Mode;

   --  Return one retained feature value.
   --  @param Result Subset result to inspect.
   --  @param Index One-based feature index.
   --  @return Feature value, or zero when out of range.
   function Retained_Feature_Value
     (Result : Subset_Result;
      Index  : Positive) return Features.Feature_Value
     with SPARK_Mode;

   --  Return the first cluster for one retained feature.
   --  @param Result Subset result to inspect.
   --  @param Index One-based feature index.
   --  @return First cluster, or zero when out of range.
   function Retained_Feature_First_Cluster
     (Result : Subset_Result;
      Index  : Positive) return Cluster_ID
     with SPARK_Mode;

   --  Return the last cluster for one retained feature.
   --  @param Result Subset result to inspect.
   --  @param Index One-based feature index.
   --  @return Last cluster, or zero when out of range.
   function Retained_Feature_Last_Cluster
     (Result : Subset_Result;
      Index  : Positive) return Cluster_ID
     with SPARK_Mode;

   --  Return the number of retained scripts.
   --  @param Result Subset result to inspect.
   --  @return Retained script count.
   function Retained_Script_Count (Result : Subset_Result) return Natural
     with SPARK_Mode;

   --  Return one retained script.
   --  @param Result Subset result to inspect.
   --  @param Index One-based script index.
   --  @return Script identifier, or Unknown_Script when out of range.
   function Retained_Script
     (Result : Subset_Result;
      Index  : Positive) return Scripts.Script_ID
     with SPARK_Mode;

   --  Return the number of retained language systems.
   --  @param Result Subset result to inspect.
   --  @return Retained language-system count.
   function Retained_Language_Count (Result : Subset_Result) return Natural
     with SPARK_Mode;

   --  Return one retained language system.
   --  @param Result Subset result to inspect.
   --  @param Index One-based language-system index.
   --  @return Language-system identifier, or Default_Language when out of range.
   function Retained_Language
     (Result : Subset_Result;
      Index  : Positive) return Languages.Language_ID
     with SPARK_Mode;

   --  Return the number of retained Unicode scalar ranges.
   --  @param Result Subset result to inspect.
   --  @return Retained Unicode scalar range count.
   function Retained_Code_Point_Range_Count (Result : Subset_Result) return Natural
     with SPARK_Mode;

   --  Return one retained Unicode scalar range.
   --  @param Result Subset result to inspect.
   --  @param Index One-based range index.
   --  @return Unicode scalar range, or U+0000..U+0000 when out of range.
   function Retained_Code_Point_Range
     (Result : Subset_Result;
      Index  : Positive) return Code_Point_Range
     with SPARK_Mode;

   --  Return the number of retained OpenType name identifiers.
   --  @param Result Subset result to inspect.
   --  @return Retained name identifier count.
   function Retained_Name_Count (Result : Subset_Result) return Natural
     with SPARK_Mode;

   --  Return one retained OpenType name identifier.
   --  @param Result Subset result to inspect.
   --  @param Index One-based name index.
   --  @return Name identifier, or Copyright_Notice when out of range.
   function Retained_Name
     (Result : Subset_Result;
      Index  : Positive) return OpenType.Names.Name_ID
     with SPARK_Mode;

   --  Return the number of retained explicit dependency roots.
   --  @param Result Subset result to inspect.
   --  @return Retained explicit dependency count.
   function Retained_Dependency_Count (Result : Subset_Result) return Natural
     with SPARK_Mode;

   --  Return one retained explicit dependency root.
   --  @param Result Subset result to inspect.
   --  @param Index One-based dependency index.
   --  @return Dependency root, or glyph dependency zero when out of range.
   function Retained_Dependency
     (Result : Subset_Result;
      Index  : Positive) return Explicit_Dependency
     with SPARK_Mode;

   --  Serialize a subset result as canonical JSON into caller-owned storage.
   --  @param Result Subset result to serialize.
   --  @param Output Caller-owned output text storage.
   --  @param Written Number of characters written on success.
   --  @return Success or structured capacity failure.
   function Serialize_Result
     (Result  : Subset_Result;
      Output  : in out String;
      Written : out Natural) return Results.Status
     with SPARK_Mode => Off;

   --  Serialize a subset result as canonical JSON through a SPARK-compatible procedure profile.
   --  @param Result Subset result to serialize.
   --  @param Output Caller-owned output text storage.
   --  @param Written Number of characters written on success.
   --  @param Status Success or structured capacity failure.
   procedure Serialize_Result_Checked
     (Result  : Subset_Result;
      Output  : in out String;
      Written : out Natural;
      Status  : out Results.Status)
     with SPARK_Mode;

   --  Return the reopened subset face.
   --  @param Result Subset result to inspect.
   --  @return Valid reopened face on success, otherwise an invalid face.
   function Reopened_Face (Result : Subset_Result) return Faces.Face
     with SPARK_Mode => Off;

   --  Map an original glyph ID to its subset glyph ID.
   --  @param Result Subset result to inspect.
   --  @param Old_Glyph Original glyph ID.
   --  @param New_Glyph Subset glyph ID when retained.
   --  @return Success when Old_Glyph is retained.
   function Old_To_New_Glyph
     (Result    : Subset_Result;
      Old_Glyph : Glyph_ID;
      New_Glyph : out Glyph_ID) return Results.Status
     with SPARK_Mode => Off;

   --  Map an original glyph ID to its subset glyph ID through a SPARK-compatible procedure profile.
   --  @param Result Subset result to inspect.
   --  @param Old_Glyph Original glyph ID.
   --  @param New_Glyph Subset glyph ID when retained.
   --  @param Status Success when Old_Glyph is retained.
   procedure Old_To_New_Glyph_Checked
     (Result    : Subset_Result;
      Old_Glyph : Glyph_ID;
      New_Glyph : out Glyph_ID;
      Status    : out Results.Status)
     with SPARK_Mode;

   --  Map a subset glyph ID back to its original glyph ID.
   --  @param Result Subset result to inspect.
   --  @param New_Glyph Subset glyph ID.
   --  @param Old_Glyph Original glyph ID when retained.
   --  @return Success when New_Glyph denotes a retained glyph.
   function New_To_Old_Glyph
     (Result    : Subset_Result;
      New_Glyph : Glyph_ID;
      Old_Glyph : out Glyph_ID) return Results.Status
     with SPARK_Mode => Off;

   --  Map a subset glyph ID back to its original glyph ID through a SPARK-compatible procedure profile.
   --  @param Result Subset result to inspect.
   --  @param New_Glyph Subset glyph ID.
   --  @param Old_Glyph Original glyph ID when retained.
   --  @param Status Success when New_Glyph denotes a retained glyph.
   procedure New_To_Old_Glyph_Checked
     (Result    : Subset_Result;
      New_Glyph : Glyph_ID;
      Old_Glyph : out Glyph_ID;
      Status    : out Results.Status)
     with SPARK_Mode;

private
   type Glyph_Array is array (Positive range 1 .. Max_Subset_Glyphs) of Glyph_ID;
   type Tag_Array is array (Positive range 1 .. Max_Subset_Tables) of Tags.Table_Tag;
   type Table_Reason_Array is array (Positive range 1 .. Max_Subset_Tables) of Retention_Reason;
   type Table_Length_Array is array (Positive range 1 .. Max_Subset_Tables) of Table_Length;
   type Table_Checksum_Array is array
     (Positive range 1 .. Max_Subset_Tables) of Table_Checksum_Value;
   type Glyph_Reason_Array is array (Positive range 1 .. Max_Subset_Glyphs) of Retention_Reason;
   type Glyph_Range_Reason_Array is array
     (Positive range 1 .. Max_Subset_Glyph_Ranges) of Retention_Reason;
   type Axis_Array is array (Positive range 1 .. Max_Subset_Axes) of Tags.Axis_Tag;
   type Named_Instance_Array is array
     (Positive range 1 .. Max_Subset_Named_Instances) of Fonts.Named_Instance_ID;
   type Axis_Pin_Array is array (Positive range 1 .. Max_Subset_Axis_Pins) of Axis_Pin;
   type Palette_Array is array (Positive range 1 .. Max_Subset_Palettes) of Palette_Index;
   type Script_Array is array (Positive range 1 .. Max_Subset_Scripts) of Scripts.Script_ID;
   type Language_Array is array
     (Positive range 1 .. Max_Subset_Languages) of Languages.Language_ID;
   type Code_Point_Range_Array is array
     (Positive range 1 .. Max_Subset_Code_Point_Ranges) of Code_Point_Range;
   type Glyph_Range_Array is array
     (Positive range 1 .. Max_Subset_Glyph_Ranges) of Glyph_Range;
   type Name_Array is array (Positive range 1 .. Max_Subset_Names) of OpenType.Names.Name_ID;
   type Dependency_Array is array
     (Positive range 1 .. Max_Subset_Dependencies) of Explicit_Dependency;
   type Closure_Node_Array is array
     (Positive range 1 .. Max_Subset_Closure_Nodes) of Explicit_Dependency;
   type Closure_Edge_Array is array
     (Positive range 1 .. Max_Subset_Closure_Edges) of Closure_Edge;

   type Subset_Request is record
      Glyph_Policy : Glyph_ID_Policy := Retain_Original_Glyph_IDs;
      Table_Policy : Table_Retention_Policy := Retain_All_Tables;
      Target_Format : Containers.Container_Format := Containers.SFNT_Format;
      Unknown_Policy : Unknown_Table_Policy := Preserve_Unknown_Tables_When_Glyph_IDs_Stable;
      Output_Limit : Byte_Count := Default_Max_Subset_Output_Length;
      Source_Face : Face_Index := 0;
      Glyphs : Glyph_Array := [others => 0];
      Glyph_Count : Natural range 0 .. Max_Subset_Glyphs := 0;
      Glyph_Ranges : Glyph_Range_Array := [others => <>];
      Glyph_Range_Count : Natural range 0 .. Max_Subset_Glyph_Ranges := 0;
      Tables : Tag_Array := [others => Tags.Table_GDEF];
      Table_Count : Natural range 0 .. Max_Subset_Tables := 0;
      Axes : Axis_Array := [others => [others => 0]];
      Axis_Count : Natural range 0 .. Max_Subset_Axes := 0;
      Named_Instances : Named_Instance_Array := [others => Fonts.No_Named_Instance];
      Named_Instance_Count : Natural range 0 .. Max_Subset_Named_Instances := 0;
      Axis_Pins : Axis_Pin_Array := [others => <>];
      Axis_Pin_Count : Natural range 0 .. Max_Subset_Axis_Pins := 0;
      Palettes : Palette_Array := [others => Palette_Index'Last];
      Palette_Count : Natural range 0 .. Max_Subset_Palettes := 0;
      Feature_Selections : Features.Feature_Set := Features.Empty;
      Script_Selections : Script_Array := [others => Scripts.Unknown_Script];
      Script_Count : Natural range 0 .. Max_Subset_Scripts := 0;
      Language_Selections : Language_Array := [others => Languages.Default_Language];
      Language_Count : Natural range 0 .. Max_Subset_Languages := 0;
      Code_Point_Ranges : Code_Point_Range_Array := [others => <>];
      Code_Point_Range_Count : Natural range 0 .. Max_Subset_Code_Point_Ranges := 0;
      Names : Name_Array := [others => OpenType.Names.Copyright_Notice];
      Name_Count : Natural range 0 .. Max_Subset_Names := 0;
      Dependencies : Dependency_Array := [others => <>];
      Dependency_Count : Natural range 0 .. Max_Subset_Dependencies := 0;
   end record;

   type Subset_Workspace is record
      Retained_Tables : Natural range 0 .. Max_Subset_Tables := 0;
      Closure_Nodes : Natural range 0 .. Max_Subset_Closure_Nodes := 0;
      Closure_Edges : Natural range 0 .. Max_Subset_Closure_Edges := 0;
      Closure_Rounds : Natural := 0;
   end record;

   type Subset_Result is record
      Successful : Boolean := False;
      Written : Byte_Count := 0;
      Tables : Natural range 0 .. Max_Subset_Tables := 0;
      Table_Tags : Tag_Array := [others => Tags.Table_GDEF];
      Table_Reasons : Table_Reason_Array := [others => Policy_Retained];
      Table_Lengths : Table_Length_Array := [others => 0];
      Table_Checksums : Table_Checksum_Array := [others => 0];
      Glyphs : Glyph_Array := [others => 0];
      Glyph_Reasons : Glyph_Reason_Array := [others => Directly_Requested];
      Glyph_Count : Natural range 0 .. Max_Subset_Glyphs := 0;
      Glyph_Ranges : Glyph_Range_Array := [others => <>];
      Glyph_Range_Reasons : Glyph_Range_Reason_Array := [others => Directly_Requested];
      Glyph_Range_Count : Natural range 0 .. Max_Subset_Glyph_Ranges := 0;
      Axes : Axis_Array := [others => [others => 0]];
      Axis_Count : Natural range 0 .. Max_Subset_Axes := 0;
      Named_Instances : Named_Instance_Array := [others => Fonts.No_Named_Instance];
      Named_Instance_Count : Natural range 0 .. Max_Subset_Named_Instances := 0;
      Axis_Pins : Axis_Pin_Array := [others => <>];
      Axis_Pin_Count : Natural range 0 .. Max_Subset_Axis_Pins := 0;
      Palettes : Palette_Array := [others => Palette_Index'Last];
      Palette_Count : Natural range 0 .. Max_Subset_Palettes := 0;
      Feature_Selections : Features.Feature_Set := Features.Empty;
      Script_Selections : Script_Array := [others => Scripts.Unknown_Script];
      Script_Count : Natural range 0 .. Max_Subset_Scripts := 0;
      Language_Selections : Language_Array := [others => Languages.Default_Language];
      Language_Count : Natural range 0 .. Max_Subset_Languages := 0;
      Code_Point_Ranges : Code_Point_Range_Array := [others => <>];
      Code_Point_Range_Count : Natural range 0 .. Max_Subset_Code_Point_Ranges := 0;
      Names : Name_Array := [others => OpenType.Names.Copyright_Notice];
      Name_Count : Natural range 0 .. Max_Subset_Names := 0;
      Dependencies : Dependency_Array := [others => <>];
      Dependency_Count : Natural range 0 .. Max_Subset_Dependencies := 0;
      Policy : Glyph_ID_Policy := Retain_Original_Glyph_IDs;
      Table_Policy : Table_Retention_Policy := Retain_All_Tables;
      Format : Containers.Container_Format := Containers.SFNT_Format;
      Unknown_Policy : Unknown_Table_Policy := Preserve_Unknown_Tables_When_Glyph_IDs_Stable;
      Output_Limit : Byte_Count := Default_Max_Subset_Output_Length;
      Source_Face : Face_Index := 0;
      Source_Fingerprint_Value : Faces.Fingerprints.SHA256_Fingerprint := [others => 0];
      Fingerprint : Faces.Fingerprints.SHA256_Fingerprint := [others => 0];
      Diagnostic_Items : Diagnostics.Diagnostic_Buffer := Diagnostics.Empty_Buffer;
      Closure_Nodes : Natural range 0 .. Max_Subset_Closure_Nodes := 0;
      Closure_Node_Items : Closure_Node_Array := [others => <>];
      Closure_Edges : Natural range 0 .. Max_Subset_Closure_Edges := 0;
      Closure_Edge_Items : Closure_Edge_Array := [others => <>];
      Closure_Rounds : Natural := 0;
      Face : Faces.Face := Faces.Empty;
   end record;
end Shaping.Subsetting;
