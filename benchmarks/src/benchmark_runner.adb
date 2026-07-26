with Ada.Command_Line;
with Shaping;

procedure Benchmark_Runner is
   Direction : constant Shaping.Direction := Shaping.Left_To_Right;
   pragma Unreferenced (Direction);
begin
   Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Success);
end Benchmark_Runner;
