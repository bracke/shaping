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
end Shaping.Tracing;
