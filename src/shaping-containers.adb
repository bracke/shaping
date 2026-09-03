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
end Shaping.Containers;
