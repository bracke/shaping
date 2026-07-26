with Shaping.Features;
with Shaping.Fonts;
with Shaping.Languages;
with Shaping.Scripts;

package Shaping.Plans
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

private
   type Shaping_Plan is record
      Text_Direction : Direction := Left_To_Right;
      Script : Scripts.Script_ID := Scripts.Unknown_Script;
      Language : Languages.Language_ID := Languages.Default_Language;
   end record;
end Shaping.Plans;
