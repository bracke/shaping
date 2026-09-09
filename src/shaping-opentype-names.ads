package Shaping.OpenType.Names
  with Pure, SPARK_Mode
is
   type Name_ID is new Natural;
   type Name_Class is
     (Predefined_Name, Reserved_Name, Font_Specific_Name);

   Copyright_Notice : constant Name_ID := 0;
   Font_Family : constant Name_ID := 1;
   Font_Subfamily : constant Name_ID := 2;
   Unique_Font_Identifier : constant Name_ID := 3;
   Full_Font_Name : constant Name_ID := 4;
   Version_String : constant Name_ID := 5;
   PostScript_Name : constant Name_ID := 6;
   Trademark : constant Name_ID := 7;
   Manufacturer : constant Name_ID := 8;
   Designer : constant Name_ID := 9;
   Description : constant Name_ID := 10;
   Vendor_URL : constant Name_ID := 11;
   Designer_URL : constant Name_ID := 12;
   License_Description : constant Name_ID := 13;
   License_URL : constant Name_ID := 14;
   Typographic_Family : constant Name_ID := 16;
   Typographic_Subfamily : constant Name_ID := 17;
   Compatible_Full_Name : constant Name_ID := 18;
   Sample_Text : constant Name_ID := 19;
   PostScript_CID_Findfont_Name : constant Name_ID := 20;
   WWS_Family : constant Name_ID := 21;
   WWS_Subfamily : constant Name_ID := 22;
   Variations_PostScript_Name_Prefix : constant Name_ID := 25;

   --  Return True when ID is one of the predefined OpenType name IDs.
   --  @param ID Name identifier to classify.
   --  @return True for predefined name identifiers.
   function Is_Predefined (ID : Name_ID) return Boolean;

   --  Return True when ID is in the font-specific name range.
   --  @param ID Name identifier to classify.
   --  @return True when ID is 256 or greater.
   function Is_Font_Specific (ID : Name_ID) return Boolean;

   --  Return the semantic class for an OpenType name identifier.
   --  @param ID Name identifier to classify.
   --  @return Predefined, reserved, or font-specific name class.
   function Classify (ID : Name_ID) return Name_Class;

   --  Return the canonical locale-neutral image for a name class.
   --  @param Kind Name class to image.
   --  @return Stable name class text.
   function Image (Kind : Name_Class) return String;
end Shaping.OpenType.Names;
