package Shaping.OpenType.Layout
  with Pure
is
   type Lookup_Kind is
     (Single_Substitution,
      Multiple_Substitution,
      Alternate_Substitution,
      Ligature_Substitution,
      Contextual_Substitution,
      Chained_Contextual_Substitution,
      Reverse_Chaining_Substitution,
      Single_Adjustment,
      Pair_Adjustment,
      Cursive_Attachment,
      Mark_To_Base,
      Mark_To_Ligature,
      Mark_To_Mark,
      Contextual_Positioning,
      Chained_Contextual_Positioning);
end Shaping.OpenType.Layout;
