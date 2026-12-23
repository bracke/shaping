--  Unicode joining types, from DerivedJoiningType.txt of the Unicode
--  Character Database 15.1, for every script; and the Syriac joining groups
--  that select Alaph's forms.
private package Shaping.Joining is

   type Joining_Type is (Non_Joining, Right, Left, Dual, Causing, Transparent);

   type Joining_Group is (Other, Alaph, Dalath_Rish);

   --  The joining type of a scalar: Non_Joining for the scalars the file leaves out.
   function Type_Of (Value : Code_Point) return Joining_Type;

   function Group_Of (Value : Code_Point) return Joining_Group is
     (case Value is
         when 16#0710# => Alaph,
         when 16#0715# | 16#0716# | 16#072A# | 16#072F# => Dalath_Rish,
         when others => Other);

end Shaping.Joining;
