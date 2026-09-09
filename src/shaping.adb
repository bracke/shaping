package body Shaping is
   function Image (Value : Direction) return String is
   begin
      case Value is
         when Left_To_Right =>
            return "left-to-right";
         when Right_To_Left =>
            return "right-to-left";
         when Top_To_Bottom =>
            return "top-to-bottom";
         when Bottom_To_Top =>
            return "bottom-to-top";
      end case;
   end Image;

   function Image (Profile : Compatibility_Profile) return String is
   begin
      case Profile is
         when Portable =>
            return "portable";
         when Strict =>
            return "strict";
         when HarfBuzz =>
            return "harfbuzz";
      end case;
   end Image;
end Shaping;
