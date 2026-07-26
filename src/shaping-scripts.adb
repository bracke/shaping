with Shaping.Generated.Script_Registry;

package body Shaping.Scripts is

   function Support (Script : Script_ID) return Support_Level is
   begin
      return Shaping.Generated.Script_Registry.Support (Natural (Script));
   end Support;

   function Count return Natural is
   begin
      return Shaping.Generated.Script_Registry.Script_Count;
   end Count;

end Shaping.Scripts;
