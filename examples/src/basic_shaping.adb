with Ada.Command_Line;
with Shaping.Features;
with Shaping.Text;

procedure Basic_Shaping is
   Data : aliased constant Shaping.Byte_Array :=
     [1 => Character'Pos ('A')];
   Text : constant Shaping.Text.Text_View :=
     Shaping.Text.From_UTF_8 (Data'Unchecked_Access);
   Features : constant Shaping.Features.Feature_Set := Shaping.Features.Empty;

   pragma Unreferenced (Text, Features);
begin
   Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Success);
end Basic_Shaping;
