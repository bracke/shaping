package body Shaping.Diagnostics is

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
