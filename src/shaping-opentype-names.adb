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
end Shaping.OpenType.Names;
