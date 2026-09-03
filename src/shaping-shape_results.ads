with Shaping.Errors;
with Shaping.Diagnostics;
with Shaping.Features;
with Shaping.Glyphs;
with Shaping.Languages;
with Shaping.Results;
with Shaping.Scripts;
with Shaping.Tracing;

package Shaping.Shape_Results
  with Pure, SPARK_Mode
is
   Max_Result_Glyphs : constant Positive := 256;

   type Glyph_Array is array (Positive range <>) of Glyphs.Positioned_Glyph;

   type Fingerprint_Bytes is array (Positive range 1 .. 32) of Byte;

   type Resource_Usage is record
      Operations : Shaping.Operation_Count := 0;
      Glyphs : Natural := 0;
      Missing_Glyphs : Natural := 0;
      Trace_Events : Natural := 0;
   end record;

   type Missing_Glyph_Record is record
      Glyph_Index : Natural := 0;
      Cluster : Cluster_ID := 0;
      Glyph : Glyph_ID := 0;
   end record;

   type Segment_Properties is record
      Text_Direction : Direction := Left_To_Right;
      Script : Scripts.Script_ID := Scripts.Unknown_Script;
      Language : Languages.Language_ID := Languages.Default_Language;
      Bidi_Level : Natural := 0;
   end record;

   type Shape_Result is private;

   --  Construct an empty successful shape result.
   --  @param Properties Effective segment properties.
   --  @param Features Effective feature set.
   --  @return Empty successful result.
   function Empty
     (Properties : Segment_Properties;
      Features   : Shaping.Features.Feature_Set) return Shape_Result;

   --  Construct a failed shape result with no usable glyph sequence.
   --  @param Code Error code to store.
   --  @return Failed result.
   function Failed (Code : Errors.Error_Code) return Shape_Result;

   --  Return the result status.
   --  @param Result Result to inspect.
   --  @return Explicit status value.
   function Status (Result : Shape_Result) return Results.Status;

   --  Return whether a result succeeded.
   --  @param Result Result to inspect.
   --  @return True when successful.
   function Is_Success (Result : Shape_Result) return Boolean;

   --  Return the glyph count.
   --  @param Result Result to inspect.
   --  @return Glyph count, zero for failed results.
   function Glyph_Count (Result : Shape_Result) return Natural;

   --  Return one positioned glyph.
   --  @param Result Result to inspect.
   --  @param Index One-based glyph index.
   --  @return Glyph at Index, or the default glyph when out of range.
   function Glyph_At
     (Result : Shape_Result;
      Index  : Positive) return Glyphs.Positioned_Glyph;

   --  Return the number of glyphs produced from missing nominal mappings.
   --  @param Result Result to inspect.
   --  @return Missing glyph count, zero for failed results.
   function Missing_Glyph_Count (Result : Shape_Result) return Natural;

   --  Return one missing-glyph source cluster.
   --  @param Result Result to inspect.
   --  @param Index One-based missing-glyph index.
   --  @return Source cluster for Index, or zero when out of range.
   function Missing_Cluster_At
     (Result : Shape_Result;
      Index  : Positive) return Cluster_ID;

   --  Return one missing-glyph record.
   --  @param Result Result to inspect.
   --  @param Index One-based missing-glyph index.
   --  @return Missing glyph record, or a zero record when out of range.
   function Missing_Glyph_At
     (Result : Shape_Result;
      Index  : Positive) return Missing_Glyph_Record;

   --  Return the number of shaping operations recorded for the result.
   --  @param Result Result to inspect.
   --  @return Operation count, zero for failed results.
   function Operation_Count (Result : Shape_Result) return Shaping.Operation_Count;

   --  Return structured resource usage for the result.
   --  @param Result Result to inspect.
   --  @return Resource usage, or zero usage for failed results.
   function Usage (Result : Shape_Result) return Resource_Usage;

   --  Return the number of trace events stored in the result.
   --  @param Result Result to inspect.
   --  @return Trace event count, zero for failed results.
   function Trace_Count (Result : Shape_Result) return Natural;

   --  Return one trace event family stored in the result.
   --  @param Result Result to inspect.
   --  @param Index One-based trace event index.
   --  @return Trace event family, or Operation_Lifecycle when unavailable.
   function Trace_Family_At
     (Result : Shape_Result;
      Index  : Positive) return Tracing.Trace_Event_Family;

   --  Return one trace event stable identifier stored in the result.
   --  @param Result Result to inspect.
   --  @param Index One-based trace event index.
   --  @return Trace event ID, or zero when unavailable.
   function Trace_ID_At
     (Result : Shape_Result;
      Index  : Positive) return Tracing.Trace_Event_ID;

   --  Return the number of diagnostics stored in the result.
   --  @param Result Result to inspect.
   --  @return Diagnostic count, zero for failed results.
   function Diagnostic_Count (Result : Shape_Result) return Natural;

   --  Return one stored diagnostic.
   --  @param Result Result to inspect.
   --  @param Index One-based diagnostic index.
   --  @return Stored diagnostic, or an empty diagnostic when unavailable.
   function Diagnostic_At
     (Result : Shape_Result;
      Index  : Positive) return Diagnostics.Diagnostic;

   --  Return the selected generated pipeline kind.
   --  @param Result Result to inspect.
   --  @return Selected pipeline, or No_Pipeline for failed results.
   function Selected_Pipeline (Result : Shape_Result) return Scripts.Pipeline_Kind;

   --  Return the selected primary script.
   --  @param Result Result to inspect.
   --  @return Selected script, or Unknown_Script for failed results.
   function Selected_Script (Result : Shape_Result) return Scripts.Script_ID;

   --  Return the selected language context.
   --  @param Result Result to inspect.
   --  @return Selected language, or Default_Language for failed results.
   function Selected_Language (Result : Shape_Result) return Languages.Language_ID;

   --  Return the compatibility profile used to produce the result.
   --  @param Result Result to inspect.
   --  @return Compatibility profile, or Portable for failed results.
   function Compatibility_Profile (Result : Shape_Result) return Shaping.Compatibility_Profile;

   --  Return the font fingerprint recorded for the result.
   --  @param Result Result to inspect.
   --  @return SHA-256 fingerprint bytes, or all zero bytes for failed results.
   function Font_Fingerprint (Result : Shape_Result) return Fingerprint_Bytes;

   --  Return the shaping plan fingerprint recorded for the result.
   --  @param Result Result to inspect.
   --  @return SHA-256 fingerprint bytes, or all zero bytes for failed results.
   function Plan_Fingerprint (Result : Shape_Result) return Fingerprint_Bytes;

   --  Return the text fingerprint recorded for the result.
   --  @param Result Result to inspect.
   --  @return SHA-256 fingerprint bytes, or all zero bytes for failed results.
   function Text_Fingerprint (Result : Shape_Result) return Fingerprint_Bytes;

   --  Return effective segment properties.
   --  @param Result Result to inspect.
   --  @return Effective segment properties.
   function Properties (Result : Shape_Result) return Segment_Properties;

   --  Return effective feature set.
   --  @param Result Result to inspect.
   --  @return Effective feature set.
   function Feature_Set (Result : Shape_Result) return Shaping.Features.Feature_Set;

   --  Build a successful result from caller-provided glyph storage.
   --  @param Properties Effective segment properties.
   --  @param Features Effective feature set.
   --  @param Glyphs Glyph storage to copy.
   --  @param Count Number of valid glyphs in Glyphs.
   --  @param Result Output result.
   --  @return Success or capacity failure.
   function From_Glyphs
     (Properties : Segment_Properties;
      Features   : Shaping.Features.Feature_Set;
      Glyphs     : Glyph_Array;
      Count      : Natural;
      Operations : Shaping.Operation_Count := 0;
      Profile    : Standard.Shaping.Compatibility_Profile := Standard.Shaping.Portable;
      Font_Fingerprint : Fingerprint_Bytes := [others => 0];
      Plan_Fingerprint : Fingerprint_Bytes := [others => 0];
      Text_Fingerprint : Fingerprint_Bytes := [others => 0];
      Diagnostics : Shaping.Diagnostics.Diagnostic_Buffer := Shaping.Diagnostics.Empty_Buffer;
      Result     : out Shape_Result) return Results.Status
     with SPARK_Mode => Off;

   --  Build a successful result through a SPARK-compatible procedure profile.
   --  @param Properties Effective segment properties.
   --  @param Features Effective feature set.
   --  @param Glyphs Glyph storage to copy.
   --  @param Count Number of valid glyphs in Glyphs.
   --  @param Operations Operation count to record.
   --  @param Profile Compatibility profile to record.
   --  @param Font_Fingerprint Source font fingerprint to record.
   --  @param Plan_Fingerprint Shaping plan fingerprint to record.
   --  @param Text_Fingerprint Decoded text fingerprint to record.
   --  @param Diagnostics Diagnostics to copy.
   --  @param Result Output result.
   --  @param Status Success or capacity failure.
   procedure From_Glyphs_Checked
     (Properties : Segment_Properties;
      Features   : Shaping.Features.Feature_Set;
      Glyphs     : Glyph_Array;
      Count      : Natural;
      Operations : Shaping.Operation_Count;
      Profile    : Standard.Shaping.Compatibility_Profile;
      Font_Fingerprint : Fingerprint_Bytes;
      Plan_Fingerprint : Fingerprint_Bytes;
      Text_Fingerprint : Fingerprint_Bytes;
      Diagnostics : Shaping.Diagnostics.Diagnostic_Buffer;
      Result     : out Shape_Result;
      Status     : out Results.Status);

   --  Build a successful result from caller-provided glyph and trace storage.
   --  @param Properties Effective segment properties.
   --  @param Features Effective feature set.
   --  @param Glyphs Glyph storage to copy.
   --  @param Count Number of valid glyphs in Glyphs.
   --  @param Operations Operation count to record.
   --  @param Trace Trace storage to copy.
   --  @param Result Output result.
   --  @return Success or capacity failure.
   function From_Glyphs_And_Trace
     (Properties : Segment_Properties;
      Features   : Shaping.Features.Feature_Set;
      Glyphs     : Glyph_Array;
      Count      : Natural;
      Operations : Shaping.Operation_Count;
      Profile    : Standard.Shaping.Compatibility_Profile;
      Font_Fingerprint : Fingerprint_Bytes;
      Plan_Fingerprint : Fingerprint_Bytes;
      Text_Fingerprint : Fingerprint_Bytes;
      Trace      : Tracing.Trace_Buffer;
      Diagnostics : Shaping.Diagnostics.Diagnostic_Buffer := Shaping.Diagnostics.Empty_Buffer;
      Result     : out Shape_Result) return Results.Status
     with SPARK_Mode => Off;

   --  Build a successful result with trace storage through a SPARK-compatible procedure profile.
   --  @param Properties Effective segment properties.
   --  @param Features Effective feature set.
   --  @param Glyphs Glyph storage to copy.
   --  @param Count Number of valid glyphs in Glyphs.
   --  @param Operations Operation count to record.
   --  @param Profile Compatibility profile to record.
   --  @param Font_Fingerprint Source font fingerprint to record.
   --  @param Plan_Fingerprint Shaping plan fingerprint to record.
   --  @param Text_Fingerprint Decoded text fingerprint to record.
   --  @param Trace Trace storage to copy.
   --  @param Diagnostics Diagnostics to copy.
   --  @param Result Output result.
   --  @param Status Success or capacity failure.
   procedure From_Glyphs_And_Trace_Checked
     (Properties : Segment_Properties;
      Features   : Shaping.Features.Feature_Set;
      Glyphs     : Glyph_Array;
      Count      : Natural;
      Operations : Shaping.Operation_Count;
      Profile    : Standard.Shaping.Compatibility_Profile;
      Font_Fingerprint : Fingerprint_Bytes;
      Plan_Fingerprint : Fingerprint_Bytes;
      Text_Fingerprint : Fingerprint_Bytes;
      Trace      : Tracing.Trace_Buffer;
      Diagnostics : Shaping.Diagnostics.Diagnostic_Buffer;
      Result     : out Shape_Result;
      Status     : out Results.Status);

private
   type Stored_Glyph_Array is array (Positive range 1 .. Max_Result_Glyphs) of Glyphs.Positioned_Glyph;

   type Shape_Result is record
      Result_Status : Results.Status := Results.Success;
      Effective_Properties : Segment_Properties;
      Effective_Features : Shaping.Features.Feature_Set := Shaping.Features.Empty;
      Total : Natural range 0 .. Max_Result_Glyphs := 0;
      Operations : Shaping.Operation_Count := 0;
      Diagnostics : Shaping.Diagnostics.Diagnostic_Buffer := Shaping.Diagnostics.Empty_Buffer;
      Trace : Tracing.Trace_Buffer;
      Pipeline : Scripts.Pipeline_Kind := Scripts.No_Pipeline;
      Profile : Standard.Shaping.Compatibility_Profile := Standard.Shaping.Portable;
      Font_Fingerprint : Fingerprint_Bytes := [others => 0];
      Plan_Fingerprint : Fingerprint_Bytes := [others => 0];
      Text_Fingerprint : Fingerprint_Bytes := [others => 0];
      Stored_Glyphs : Stored_Glyph_Array := [others => <>];
   end record;
end Shaping.Shape_Results;
