with Shaping.Errors;
with Shaping.Tags;

package Shaping.Diagnostics
  with Pure
is
   type Diagnostic_ID is new Natural;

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
end Shaping.Diagnostics;
