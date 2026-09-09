package body Shaping.OpenType.Names
  with SPARK_Mode
is
   function Is_Predefined (ID : Name_ID) return Boolean is
   begin
      return ID in
        Copyright_Notice
        | Font_Family
        | Font_Subfamily
        | Unique_Font_Identifier
        | Full_Font_Name
        | Version_String
        | PostScript_Name
        | Trademark
        | Manufacturer
        | Designer
        | Description
        | Vendor_URL
        | Designer_URL
        | License_Description
        | License_URL
        | Typographic_Family
        | Typographic_Subfamily
        | Compatible_Full_Name
        | Sample_Text
        | PostScript_CID_Findfont_Name
        | WWS_Family
        | WWS_Subfamily
        | Variations_PostScript_Name_Prefix;
   end Is_Predefined;

   function Is_Font_Specific (ID : Name_ID) return Boolean is
   begin
      return ID >= 256;
   end Is_Font_Specific;

   function Classify (ID : Name_ID) return Name_Class is
   begin
      if Is_Predefined (ID) then
         return Predefined_Name;
      elsif Is_Font_Specific (ID) then
         return Font_Specific_Name;
      end if;

      return Reserved_Name;
   end Classify;

   function Image (Kind : Name_Class) return String is
   begin
      case Kind is
         when Predefined_Name =>
            return "predefined";
         when Reserved_Name =>
            return "reserved";
         when Font_Specific_Name =>
            return "font-specific";
      end case;
   end Image;
end Shaping.OpenType.Names;
