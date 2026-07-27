with Shaping.Errors;
with Shaping.Results;
with Shaping.Tags;

package Shaping.Diagnostics
  with Pure
is
   type Diagnostic_ID is new Natural;

   Max_Diagnostics : constant Positive := 64;

   type Subsystem is
     (Core,
      Unicode,
      Containers,
      OpenType,
      Shaping_Run,
      Subsetting,
      Definitions,
      Generation,
      Release);

   type Diagnostic is private;

   type Diagnostic_Buffer is private;

   --  Construct a locale-neutral diagnostic record.
   --  @param ID Stable diagnostic identifier.
   --  @param Level Severity of the diagnostic.
   --  @param Area Subsystem that emitted the diagnostic.
   --  @param Code Structured error code.
   --  @return Diagnostic record.
   function Create
     (ID    : Diagnostic_ID;
      Level : Errors.Severity;
      Area  : Subsystem;
      Code  : Errors.Error_Code) return Diagnostic;

   --  Return an empty diagnostic buffer.
   --  @return Empty diagnostic buffer.
   function Empty_Buffer return Diagnostic_Buffer;

   --  Reset a diagnostic buffer for reuse.
   --  @param Buffer Buffer to clear.
   procedure Reset (Buffer : out Diagnostic_Buffer);

   --  Append one diagnostic when capacity remains.
   --  @param Buffer Buffer to update.
   --  @param Item Diagnostic to append.
   --  @return Success or capacity failure.
   function Append
     (Buffer : in out Diagnostic_Buffer;
      Item   : Diagnostic) return Results.Status;

   --  Return the number of stored diagnostics.
   --  @param Buffer Buffer to inspect.
   --  @return Stored diagnostic count.
   function Count (Buffer : Diagnostic_Buffer) return Natural;

   --  Return one stored diagnostic.
   --  @param Buffer Buffer to inspect.
   --  @param Index One-based diagnostic index.
   --  @return Stored diagnostic, or an empty informational diagnostic when out of range.
   function Diagnostic_At
     (Buffer : Diagnostic_Buffer;
      Index  : Positive) return Diagnostic;

   --  Return the stable diagnostic identifier.
   --  @param Item Diagnostic to inspect.
   --  @return Stable identifier.
   function ID (Item : Diagnostic) return Diagnostic_ID;

   --  Return the diagnostic severity.
   --  @param Item Diagnostic to inspect.
   --  @return Severity.
   function Level (Item : Diagnostic) return Errors.Severity;

   --  Return the diagnostic subsystem.
   --  @param Item Diagnostic to inspect.
   --  @return Subsystem.
   function Area (Item : Diagnostic) return Subsystem;

   --  Return the diagnostic error code.
   --  @param Item Diagnostic to inspect.
   --  @return Error code.
   function Code (Item : Diagnostic) return Errors.Error_Code;

private
   type Diagnostic is record
      Stored_ID : Diagnostic_ID := 0;
      Stored_Level : Errors.Severity := Errors.Information;
      Stored_Area : Subsystem := Core;
      Stored_Code : Errors.Error_Code := Errors.Ok;
      Stored_Tag : Tags.Tag_Value := Tags.Make (' ', ' ', ' ', ' ');
   end record;

   type Diagnostic_Array is array (Positive range 1 .. Max_Diagnostics) of Diagnostic;

   type Diagnostic_Buffer is record
      Total : Natural range 0 .. Max_Diagnostics := 0;
      Items : Diagnostic_Array := [others => <>];
   end record;
end Shaping.Diagnostics;
