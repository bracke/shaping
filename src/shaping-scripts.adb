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

   function Image (Level : Support_Level) return String is
   begin
      case Level is
         when Dedicated =>
            return "dedicated";
         when Universal =>
            return "universal";
         when Generic_Support =>
            return "generic";
         when Provisional =>
            return "provisional";
         when Unsupported =>
            return "unsupported";
      end case;
   end Image;

   function Image (Kind : Pipeline_Kind) return String is
   begin
      case Kind is
         when No_Pipeline =>
            return "none";
         when Generic_OpenType =>
            return "generic-opentype";
         when Arabic_Family =>
            return "arabic-family";
         when Indic =>
            return "indic";
         when Universal_Shaping_Engine =>
            return "universal-shaping-engine";
         when Hangul =>
            return "hangul";
      end case;
   end Image;

   function Count return Natural is
   begin
      return Shaping.Generated.Script_Registry.Script_Count;
   end Count;

end Shaping.Scripts;
