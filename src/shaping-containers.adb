package body Shaping.Containers
  with SPARK_Mode
is
   function Is_Collection (Format : Container_Format) return Boolean is
   begin
      return Format in TTC_Format | OTC_Format;
   end Is_Collection;

   function Is_Web_Font (Format : Container_Format) return Boolean is
   begin
      return Format in WOFF_Format | WOFF2_Format;
   end Is_Web_Font;

   function Is_Raw_SFNT (Format : Container_Format) return Boolean is
   begin
      return Format = SFNT_Format;
   end Is_Raw_SFNT;

   function Image (Format : Container_Format) return String is
   begin
      case Format is
         when SFNT_Format =>
            return "SFNT";
         when TTC_Format =>
            return "TTC";
         when OTC_Format =>
            return "OTC";
         when WOFF_Format =>
            return "WOFF";
         when WOFF2_Format =>
            return "WOFF2";
      end case;
   end Image;
end Shaping.Containers;
