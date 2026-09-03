with Shaping.Generated.Script_Registry;
with Shaping.Generated.Script_Pipelines;

package body Shaping.Scripts
  with SPARK_Mode
is

   function Support (Script : Script_ID) return Support_Level is
   begin
      return Shaping.Generated.Script_Registry.Support (Natural (Script));
   end Support;

   function Pipeline (Script : Script_ID) return Pipeline_Kind is
   begin
      return Shaping.Generated.Script_Pipelines.Pipeline (Natural (Script));
   end Pipeline;

   function Is_Complex (Script : Script_ID) return Boolean is
   begin
      return Pipeline (Script) not in No_Pipeline | Generic_OpenType;
   end Is_Complex;

   function Count return Natural is
   begin
      return Shaping.Generated.Script_Registry.Script_Count;
   end Count;

end Shaping.Scripts;
