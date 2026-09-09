with Shaping.Errors;

package body Shaping.Tracing
  with SPARK_Mode
is
   procedure Reset (Buffer : out Trace_Buffer) is
   begin
      Buffer := (Total => 0, Events => [others => <>]);
   end Reset;

   function Append
     (Buffer : in out Trace_Buffer;
      Family : Trace_Event_Family;
      ID     : Trace_Event_ID := 0) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Append_Checked (Buffer, Family, ID, Status);
      return Status;
   end Append;

   procedure Append_Checked
     (Buffer : in out Trace_Buffer;
      Family : Trace_Event_Family;
      ID     : Trace_Event_ID;
      Status : out Results.Status)
   is
   begin
      if Buffer.Total = Max_Trace_Events then
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Buffer.Total := Buffer.Total + 1;
      Buffer.Events (Buffer.Total) := (ID => ID, Family => Family);
      Status := Results.Success;
   end Append_Checked;

   function Count (Buffer : Trace_Buffer) return Natural is
   begin
      return Buffer.Total;
   end Count;

   function Family_At
     (Buffer : Trace_Buffer;
      Index  : Positive) return Trace_Event_Family
   is
   begin
      if Index > Buffer.Total then
         return Operation_Lifecycle;
      end if;

      return Buffer.Events (Index).Family;
   end Family_At;

   function ID_At
     (Buffer : Trace_Buffer;
      Index  : Positive) return Trace_Event_ID
   is
   begin
      if Index > Buffer.Total then
         return 0;
      end if;

      return Buffer.Events (Index).ID;
   end ID_At;

   function Image (Level : Trace_Level) return String is
   begin
      case Level is
         when None =>
            return "none";
         when Operations =>
            return "operations";
         when Stages =>
            return "stages";
         when Lookups =>
            return "lookups";
         when Mutations =>
            return "mutations";
         when Full =>
            return "full";
      end case;
   end Image;

   function Image (Family : Trace_Event_Family) return String is
   begin
      case Family is
         when Operation_Lifecycle =>
            return "operation-lifecycle";
         when Plan_Selection =>
            return "plan-selection";
         when Normalization =>
            return "normalization";
         when Category_Assignment =>
            return "category-assignment";
         when Syllable_Recognition =>
            return "syllable-recognition";
         when Pipeline_Stage =>
            return "pipeline-stage";
         when Feature_Scheduling =>
            return "feature-scheduling";
         when Lookup_Matching =>
            return "lookup-matching";
         when Buffer_Mutation =>
            return "buffer-mutation";
         when Positioning =>
            return "positioning";
         when Attachment_Resolution =>
            return "attachment-resolution";
         when Compatibility_Rule =>
            return "compatibility-rule";
         when Resource_Accounting =>
            return "resource-accounting";
         when Subsetting_Closure =>
            return "subsetting-closure";
         when WOFF_Reconstruction =>
            return "woff-reconstruction";
         when Color_Traversal =>
            return "color-traversal";
      end case;
   end Image;
end Shaping.Tracing;
