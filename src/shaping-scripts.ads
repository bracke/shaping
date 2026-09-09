package Shaping.Scripts
  with Pure, SPARK_Mode
is
   type Script_ID is new Natural;

   Unknown_Script : constant Script_ID := 0;
   Latin_Script : constant Script_ID := 1;
   Greek_Script : constant Script_ID := 2;
   Cyrillic_Script : constant Script_ID := 3;
   Arabic_Script : constant Script_ID := 4;
   Hebrew_Script : constant Script_ID := 5;
   Devanagari_Script : constant Script_ID := 6;
   Bengali_Script : constant Script_ID := 7;
   Gurmukhi_Script : constant Script_ID := 8;
   Gujarati_Script : constant Script_ID := 9;
   Oriya_Script : constant Script_ID := 10;
   Tamil_Script : constant Script_ID := 11;
   Telugu_Script : constant Script_ID := 12;
   Kannada_Script : constant Script_ID := 13;
   Malayalam_Script : constant Script_ID := 14;
   Sinhala_Script : constant Script_ID := 15;
   Thai_Script : constant Script_ID := 16;
   Lao_Script : constant Script_ID := 17;
   Tibetan_Script : constant Script_ID := 18;
   Hangul_Script : constant Script_ID := 19;
   Khmer_Script : constant Script_ID := 20;
   Myanmar_Script : constant Script_ID := 21;
   Mongolian_Script : constant Script_ID := 22;
   Syriac_Script : constant Script_ID := 23;

   type Pipeline_Kind is
     (No_Pipeline,
      Generic_OpenType,
      Arabic_Family,
      Indic,
      Universal_Shaping_Engine,
      Hangul);

   --  Return the declared support level for a script.
   --  @param Script Script identifier.
   --  @return Support level.
   function Support (Script : Script_ID) return Support_Level;

   --  Return the generated shaping pipeline kind for a script.
   --  @param Script Script identifier.
   --  @return Pipeline kind selected for the script.
   function Pipeline (Script : Script_ID) return Pipeline_Kind;

   --  Return whether a script uses a complex-script pipeline.
   --  @param Script Script identifier.
   --  @return True when the script uses a non-generic pipeline.
   function Is_Complex (Script : Script_ID) return Boolean;

   --  Return the canonical locale-neutral image for a script support level.
   --  @param Level Support level to image.
   --  @return Stable support-level name.
   function Image (Level : Support_Level) return String;

   --  Return the canonical locale-neutral image for a script pipeline kind.
   --  @param Kind Pipeline kind to image.
   --  @return Stable pipeline-kind name.
   function Image (Kind : Pipeline_Kind) return String;

   --  Return the number of generated script registry entries.
   --  @return Script registry entry count.
   function Count return Natural;
end Shaping.Scripts;
