package body Shaping.Diagnostics is
   function Empty_Diagnostic return Diagnostic;

   function Empty_Diagnostic return Diagnostic is
   begin
      return Create (0, Errors.Information, Core, Errors.Ok);
   end Empty_Diagnostic;

   function Create
     (ID    : Diagnostic_ID;
      Level : Errors.Severity;
      Area  : Subsystem;
      Code  : Errors.Error_Code) return Diagnostic
   is
   begin
      return
        (Stored_ID => ID,
         Stored_Level => Level,
         Stored_Area => Area,
         Stored_Code => Code,
         Stored_Tag => Tags.Make (' ', ' ', ' ', ' '));
   end Create;

   function Empty_Buffer return Diagnostic_Buffer is
   begin
      return (Total => 0, Items => [others => Empty_Diagnostic]);
   end Empty_Buffer;

   procedure Reset (Buffer : out Diagnostic_Buffer) is
   begin
      Buffer := Empty_Buffer;
   end Reset;

   function Append
     (Buffer : in out Diagnostic_Buffer;
      Item   : Diagnostic) return Results.Status
   is
   begin
      if Buffer.Total = Max_Diagnostics then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      Buffer.Total := Buffer.Total + 1;
      Buffer.Items (Buffer.Total) := Item;
      return Results.Success;
   end Append;

   function Count (Buffer : Diagnostic_Buffer) return Natural is
   begin
      return Buffer.Total;
   end Count;

   function Diagnostic_At
     (Buffer : Diagnostic_Buffer;
      Index  : Positive) return Diagnostic
   is
   begin
      if Index > Buffer.Total then
         return Empty_Diagnostic;
      end if;

      return Buffer.Items (Index);
   end Diagnostic_At;

   function ID (Item : Diagnostic) return Diagnostic_ID is
   begin
      return Item.Stored_ID;
   end ID;

   function Level (Item : Diagnostic) return Errors.Severity is
   begin
      return Item.Stored_Level;
   end Level;

   function Area (Item : Diagnostic) return Subsystem is
   begin
      return Item.Stored_Area;
   end Area;

   function Code (Item : Diagnostic) return Errors.Error_Code is
   begin
      return Item.Stored_Code;
   end Code;

end Shaping.Diagnostics;
