package body Shaping.Diagnostics
  with SPARK_Mode
is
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
         Stored_Has_Tag => False,
         Stored_Tag => Tags.Make (' ', ' ', ' ', ' '),
         Stored_Has_Source => False,
         Stored_Source_First => 0,
         Stored_Source_Last => 0);
   end Create;

   function Create_With_Context
     (ID           : Diagnostic_ID;
      Level        : Errors.Severity;
      Area         : Subsystem;
      Code         : Errors.Error_Code;
      Table_Tag    : Tags.Tag_Value;
      Source_First : Source_Index;
      Source_Last  : Source_Index) return Diagnostic
   is
   begin
      return
        (Stored_ID => ID,
         Stored_Level => Level,
         Stored_Area => Area,
         Stored_Code => Code,
         Stored_Has_Tag => True,
         Stored_Tag => Table_Tag,
         Stored_Has_Source => True,
         Stored_Source_First => Source_First,
         Stored_Source_Last => Source_Last);
   end Create_With_Context;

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
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Append_Checked (Buffer, Item, Status);
      return Status;
   end Append;

   procedure Append_Checked
     (Buffer : in out Diagnostic_Buffer;
      Item   : Diagnostic;
      Status : out Results.Status)
   is
   begin
      if Buffer.Total = Max_Diagnostics then
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Buffer.Total := Buffer.Total + 1;
      Buffer.Items (Buffer.Total) := Item;
      Status := Results.Success;
   end Append_Checked;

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

   function Has_Table_Tag (Item : Diagnostic) return Boolean is
   begin
      return Item.Stored_Has_Tag;
   end Has_Table_Tag;

   function Table_Tag_Of (Item : Diagnostic) return Tags.Tag_Value is
   begin
      return Item.Stored_Tag;
   end Table_Tag_Of;

   function Has_Source_Range (Item : Diagnostic) return Boolean is
   begin
      return Item.Stored_Has_Source;
   end Has_Source_Range;

   function Source_First_Of (Item : Diagnostic) return Source_Index is
   begin
      return Item.Stored_Source_First;
   end Source_First_Of;

   function Source_Last_Of (Item : Diagnostic) return Source_Index is
   begin
      return Item.Stored_Source_Last;
   end Source_Last_Of;

   function Image (Area : Subsystem) return String is
   begin
      case Area is
         when Core =>
            return "core";
         when Unicode =>
            return "unicode";
         when Containers =>
            return "containers";
         when OpenType =>
            return "opentype";
         when Shaping_Run =>
            return "shaping-run";
         when Subsetting =>
            return "subsetting";
         when Definitions =>
            return "definitions";
         when Generation =>
            return "generation";
         when Release =>
            return "release";
      end case;
   end Image;

end Shaping.Diagnostics;
