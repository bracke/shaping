package Shaping.Features
  with Pure
is
   type Feature_Value is new Integer;

   type Feature_Set is private;

   --  Return an empty feature set.
   --  @return Empty feature set.
   function Empty return Feature_Set;

private
   type Feature_Set is null record;
end Shaping.Features;
