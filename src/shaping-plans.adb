package body Shaping.Plans is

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

end Shaping.Plans;
