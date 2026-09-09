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

   function Image (Kind : Lookup_Kind) return String is
   begin
      case Kind is
         when Single_Substitution =>
            return "single-substitution";
         when Multiple_Substitution =>
            return "multiple-substitution";
         when Alternate_Substitution =>
            return "alternate-substitution";
         when Ligature_Substitution =>
            return "ligature-substitution";
         when Contextual_Substitution =>
            return "contextual-substitution";
         when Chained_Contextual_Substitution =>
            return "chained-contextual-substitution";
         when Reverse_Chaining_Substitution =>
            return "reverse-chaining-substitution";
         when Extension_Substitution =>
            return "extension-substitution";
         when Single_Adjustment =>
            return "single-adjustment";
         when Pair_Adjustment =>
            return "pair-adjustment";
         when Cursive_Attachment =>
            return "cursive-attachment";
         when Mark_To_Base =>
            return "mark-to-base";
         when Mark_To_Ligature =>
            return "mark-to-ligature";
         when Mark_To_Mark =>
            return "mark-to-mark";
         when Contextual_Positioning =>
            return "contextual-positioning";
         when Chained_Contextual_Positioning =>
            return "chained-contextual-positioning";
         when Extension_Positioning =>
            return "extension-positioning";
      end case;
   end Image;
end Shaping.OpenType.Layout;
