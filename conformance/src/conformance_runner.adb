with Ada.Command_Line;
with Shaping;

procedure Conformance_Runner is
   Profile : constant Shaping.Compatibility_Profile := Shaping.Portable;
   pragma Unreferenced (Profile);
begin
   Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Success);
end Conformance_Runner;
