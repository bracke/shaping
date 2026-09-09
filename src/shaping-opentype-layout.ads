package Shaping.OpenType.Layout
  with Pure, SPARK_Mode
is
   type Lookup_Kind is
     (Single_Substitution,
      Multiple_Substitution,
      Alternate_Substitution,
      Ligature_Substitution,
      Contextual_Substitution,
      Chained_Contextual_Substitution,
      Reverse_Chaining_Substitution,
      Extension_Substitution,
      Single_Adjustment,
      Pair_Adjustment,
      Cursive_Attachment,
      Mark_To_Base,
      Mark_To_Ligature,
      Mark_To_Mark,
      Contextual_Positioning,
      Chained_Contextual_Positioning,
      Extension_Positioning);

   --  Return True when Kind is a GSUB lookup kind.
   --  @param Kind Lookup kind to classify.
   --  @return True for substitution lookup kinds.
   function Is_Substitution (Kind : Lookup_Kind) return Boolean;

   --  Return True when Kind is a GPOS lookup kind.
   --  @param Kind Lookup kind to classify.
   --  @return True for positioning lookup kinds.
   function Is_Positioning (Kind : Lookup_Kind) return Boolean;

   --  Return True when Kind is a contextual lookup kind.
   --  @param Kind Lookup kind to classify.
   --  @return True for contextual lookup kinds.
   function Is_Contextual (Kind : Lookup_Kind) return Boolean;

   --  Return True when Kind is an extension lookup kind.
   --  @param Kind Lookup kind to classify.
   --  @return True for extension lookup kinds.
   function Is_Extension (Kind : Lookup_Kind) return Boolean;

   --  Return the canonical locale-neutral image for a layout lookup kind.
   --  @param Kind Lookup kind to image.
   --  @return Stable lookup kind name.
   function Image (Kind : Lookup_Kind) return String;
end Shaping.OpenType.Layout;
