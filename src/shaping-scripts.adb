package body Shaping.Scripts is

   function Support (Script : Script_ID) return Support_Level is
      pragma Unreferenced (Script);
   begin
      return Unsupported;
   end Support;

end Shaping.Scripts;
