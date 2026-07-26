package Shaping.Scripts
  with Pure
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
   Thai_Script : constant Script_ID := 8;
   Lao_Script : constant Script_ID := 9;
   Tibetan_Script : constant Script_ID := 10;
   Hangul_Script : constant Script_ID := 11;
   Khmer_Script : constant Script_ID := 12;
   Myanmar_Script : constant Script_ID := 13;
   Mongolian_Script : constant Script_ID := 14;

   --  Return the declared support level for a script.
   --  @param Script Script identifier.
   --  @return Support level.
   function Support (Script : Script_ID) return Support_Level;

   --  Return the number of generated script registry entries.
   --  @return Script registry entry count.
   function Count return Natural;
end Shaping.Scripts;
