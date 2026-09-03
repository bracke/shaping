package body Shaping.OpenType.Layout
  with SPARK_Mode
is
   function Is_Substitution (Kind : Lookup_Kind) return Boolean is
   begin
      return Kind in Single_Substitution .. Extension_Substitution;
   end Is_Substitution;

   function Is_Positioning (Kind : Lookup_Kind) return Boolean is
   begin
      return Kind in Single_Adjustment .. Extension_Positioning;
   end Is_Positioning;

   function Is_Contextual (Kind : Lookup_Kind) return Boolean is
   begin
      return Kind in
        Contextual_Substitution
        | Chained_Contextual_Substitution
        | Reverse_Chaining_Substitution
        | Contextual_Positioning
        | Chained_Contextual_Positioning;
   end Is_Contextual;

   function Is_Extension (Kind : Lookup_Kind) return Boolean is
   begin
      return Kind in Extension_Substitution | Extension_Positioning;
   end Is_Extension;
end Shaping.OpenType.Layout;
