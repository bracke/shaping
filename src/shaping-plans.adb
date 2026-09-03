package body Shaping.Plans
  with SPARK_Mode
is

   function Create
     (Font            : Fonts.Font;
      Script          : Scripts.Script_ID;
      Language        : Languages.Language_ID;
      Text_Direction : Direction;
      Active_Features : Features.Feature_Set) return Shaping_Plan
   is
      pragma Unreferenced (Font, Active_Features);
   begin
      return
        (Text_Direction => Text_Direction,
         Script => Script,
         Language => Language);
   end Create;

   function Text_Direction (Plan : Shaping_Plan) return Direction is
   begin
      return Plan.Text_Direction;
   end Text_Direction;

   function Script (Plan : Shaping_Plan) return Scripts.Script_ID is
   begin
      return Plan.Script;
   end Script;

   function Language (Plan : Shaping_Plan) return Languages.Language_ID is
   begin
      return Plan.Language;
   end Language;

end Shaping.Plans;
