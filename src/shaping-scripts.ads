package Shaping.Scripts
  with Pure
is
   type Script_ID is new Natural;

   Unknown_Script : constant Script_ID := 0;

   --  Return the declared support level for a script.
   --  @param Script Script identifier.
   --  @return Support level.
   function Support (Script : Script_ID) return Support_Level;
end Shaping.Scripts;
