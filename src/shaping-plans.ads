with Shaping.Features;
with Shaping.Fonts;
with Shaping.Languages;
with Shaping.Scripts;

package Shaping.Plans
  with SPARK_Mode
is
   type Shaping_Plan is private;

   --  Create a deterministic immutable shaping plan identity.
   --  @param Font Font configuration.
   --  @param Script Primary script.
   --  @param Language Language context.
   --  @param Text_Direction Explicit run direction.
   --  @param Active_Features Normalized feature set.
   --  @return Immutable shaping plan identity.
   function Create
     (Font            : Fonts.Font;
      Script          : Scripts.Script_ID;
      Language        : Languages.Language_ID;
      Text_Direction : Direction;
      Active_Features : Features.Feature_Set) return Shaping_Plan;

   --  Return the stored text direction.
   --  @param Plan Plan to inspect.
   --  @return Explicit text direction.
   function Text_Direction (Plan : Shaping_Plan) return Direction;

   --  Return the stored primary script.
   --  @param Plan Plan to inspect.
   --  @return Primary script identifier.
   function Script (Plan : Shaping_Plan) return Scripts.Script_ID;

   --  Return the stored language context.
   --  @param Plan Plan to inspect.
   --  @return Language identifier.
   function Language (Plan : Shaping_Plan) return Languages.Language_ID;

private
   type Shaping_Plan is record
      Text_Direction : Direction := Left_To_Right;
      Script : Scripts.Script_ID := Scripts.Unknown_Script;
      Language : Languages.Language_ID := Languages.Default_Language;
   end record;
end Shaping.Plans;
