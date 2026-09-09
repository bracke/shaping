with Interfaces;
with Shaping.Unicode;

package body Shaping.Complex
  with SPARK_Mode
is
   function Arabic_Form (Value : Code_Point) return Arabic_Joining_Form is
   begin
      case Unicode.Joining_Type_Of (Value) is
         when Unicode.Right_Joining =>
            return Final_Form;
         when Unicode.Left_Joining =>
            return Initial_Form;
         when Unicode.Dual_Joining =>
            return Medial_Form;
         when Unicode.Join_Causing =>
            return Isolated_Form;
         when Unicode.Transparent_Joining =>
            return Transparent_Form;
         when Unicode.Non_Joining =>
            return No_Joining_Form;
      end case;
   end Arabic_Form;

   function Indic_Class (Value : Code_Point) return Indic_Category is
      use type Interfaces.Unsigned_32;
      use type Unicode.General_Category_Kind;

      Scalar : constant Interfaces.Unsigned_32 := Interfaces.Unsigned_32 (Value);
   begin
      if Scalar in 16#0966# .. 16#096F#
        or else Scalar in 16#09E6# .. 16#09EF#
      then
         return Indic_Number;
      elsif Scalar = 16#093C# then
         return Indic_Nukta;
      elsif Scalar = 16#094D# then
         return Indic_Virama;
      elsif Unicode.Category_Of (Value) = Unicode.Nonspacing_Mark then
         return Indic_Mark;
      elsif Scalar in 16#093E# .. 16#094C#
        or else Scalar in 16#09BE# .. 16#09CC#
      then
         return Indic_Matra;
      elsif Scalar in 16#0915# .. 16#0939#
        or else Scalar in 16#0995# .. 16#09B9#
      then
         return Indic_Consonant;
      else
         return Not_Indic;
      end if;
   end Indic_Class;

   function USE_Class (Value : Code_Point) return USE_Category is
      use type Unicode.General_Category_Kind;

      Scalar : constant Interfaces.Unsigned_32 := Interfaces.Unsigned_32 (Value);
   begin
      if Scalar in 16#200C# .. 16#200D# then
         return USE_Joiner;
      elsif Unicode.Category_Of (Value) = Unicode.Nonspacing_Mark then
         return USE_Mark;
      elsif Unicode.Category_Of (Value) = Unicode.Decimal_Number then
         return USE_Number;
      elsif Unicode.Category_Of (Value) in Unicode.Other_Letter | Unicode.Lowercase_Letter
        | Unicode.Uppercase_Letter
      then
         return USE_Base;
      else
         return Not_USE;
      end if;
   end USE_Class;

   function Hangul_Class (Value : Code_Point) return Hangul_Category is
      use type Interfaces.Unsigned_32;

      Scalar : constant Interfaces.Unsigned_32 := Interfaces.Unsigned_32 (Value);
      T_Index : Interfaces.Unsigned_32;
   begin
      if Scalar in 16#1100# .. 16#115F# or else Scalar in 16#A960# .. 16#A97C# then
         return Hangul_L;
      elsif Scalar in 16#1160# .. 16#11A7# or else Scalar in 16#D7B0# .. 16#D7C6# then
         return Hangul_V;
      elsif Scalar in 16#11A8# .. 16#11FF# or else Scalar in 16#D7CB# .. 16#D7FB# then
         return Hangul_T;
      elsif Scalar in 16#AC00# .. 16#D7A3# then
         T_Index := (Scalar - 16#AC00#) mod 28;
         if T_Index = 0 then
            return Hangul_LV;
         end if;
         return Hangul_LVT;
      else
         return Not_Hangul;
      end if;
   end Hangul_Class;

   function Image (Form : Arabic_Joining_Form) return String is
   begin
      case Form is
         when No_Joining_Form =>
            return "none";
         when Isolated_Form =>
            return "isolated";
         when Initial_Form =>
            return "initial";
         when Medial_Form =>
            return "medial";
         when Final_Form =>
            return "final";
         when Transparent_Form =>
            return "transparent";
      end case;
   end Image;

   function Image (Category : Indic_Category) return String is
   begin
      case Category is
         when Not_Indic =>
            return "not-indic";
         when Indic_Consonant =>
            return "consonant";
         when Indic_Matra =>
            return "matra";
         when Indic_Virama =>
            return "virama";
         when Indic_Nukta =>
            return "nukta";
         when Indic_Number =>
            return "number";
         when Indic_Mark =>
            return "mark";
      end case;
   end Image;

   function Image (Category : USE_Category) return String is
   begin
      case Category is
         when Not_USE =>
            return "not-use";
         when USE_Base =>
            return "base";
         when USE_Mark =>
            return "mark";
         when USE_Number =>
            return "number";
         when USE_Joiner =>
            return "joiner";
      end case;
   end Image;

   function Image (Category : Hangul_Category) return String is
   begin
      case Category is
         when Not_Hangul =>
            return "not-hangul";
         when Hangul_L =>
            return "l";
         when Hangul_V =>
            return "v";
         when Hangul_T =>
            return "t";
         when Hangul_LV =>
            return "lv";
         when Hangul_LVT =>
            return "lvt";
      end case;
   end Image;
end Shaping.Complex;
