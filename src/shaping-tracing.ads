with Shaping.Results;

package Shaping.Tracing
  with Pure, SPARK_Mode
is
   type Trace_Level is
     (None, Operations, Stages, Lookups, Mutations, Full);

   type Trace_Event_Family is
     (Operation_Lifecycle,
      Plan_Selection,
      Normalization,
      Category_Assignment,
      Syllable_Recognition,
      Pipeline_Stage,
      Feature_Scheduling,
      Lookup_Matching,
      Buffer_Mutation,
      Positioning,
      Attachment_Resolution,
      Compatibility_Rule,
      Resource_Accounting,
      Subsetting_Closure,
      WOFF_Reconstruction,
      Color_Traversal);

   type Trace_Event_ID is new Natural;

   Max_Trace_Events : constant Positive := 256;

   type Trace_Buffer is private;

   --  Reset trace storage for reuse.
   --  @param Buffer Buffer to clear.
   procedure Reset (Buffer : out Trace_Buffer);

   --  Append one trace event family when capacity remains.
   --  @param Buffer Buffer to update.
   --  @param Family Trace event family to append.
   --  @return Success or capacity failure.
   function Append
     (Buffer : in out Trace_Buffer;
      Family : Trace_Event_Family;
      ID     : Trace_Event_ID := 0) return Results.Status
      with SPARK_Mode => Off;

   --  Append one trace event through a SPARK-compatible procedure profile.
   --  @param Buffer Buffer to update.
   --  @param Family Trace event family to append.
   --  @param ID Stable trace event identifier.
   --  @param Status Success or capacity failure.
   procedure Append_Checked
     (Buffer : in out Trace_Buffer;
      Family : Trace_Event_Family;
      ID     : Trace_Event_ID;
      Status : out Results.Status);

   --  Return the number of stored trace events.
   --  @param Buffer Buffer to inspect.
   --  @return Stored trace event count.
   function Count (Buffer : Trace_Buffer) return Natural;

   --  Return a trace event family by one-based index.
   --  @param Buffer Buffer to inspect.
   --  @param Index One-based trace event index.
   --  @return Stored family, or Operation_Lifecycle when out of range.
   function Family_At
     (Buffer : Trace_Buffer;
      Index  : Positive) return Trace_Event_Family;

   --  Return a trace event stable identifier by one-based index.
   --  @param Buffer Buffer to inspect.
   --  @param Index One-based trace event index.
   --  @return Stored event ID, or zero when out of range.
   function ID_At
     (Buffer : Trace_Buffer;
      Index  : Positive) return Trace_Event_ID;

   --  Return the canonical locale-neutral image for a trace level.
   --  @param Level Trace level to image.
   --  @return Stable trace-level name.
   function Image (Level : Trace_Level) return String;

   --  Return the canonical locale-neutral image for a trace event family.
   --  @param Family Trace event family to image.
   --  @return Stable trace event-family name.
   function Image (Family : Trace_Event_Family) return String;

private
   type Trace_Event is record
      ID : Trace_Event_ID := 0;
      Family : Trace_Event_Family := Operation_Lifecycle;
   end record;

   type Trace_Event_Array is array (Positive range 1 .. Max_Trace_Events) of Trace_Event;

   type Trace_Buffer is record
      Total : Natural range 0 .. Max_Trace_Events := 0;
      Events : Trace_Event_Array := [others => <>];
   end record;
end Shaping.Tracing;
