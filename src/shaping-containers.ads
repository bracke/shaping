package Shaping.Containers
  with Pure, SPARK_Mode
is
   type Container_Format is
     (SFNT_Format, TTC_Format, OTC_Format, WOFF_Format, WOFF2_Format);

   --  Return True when Format is a font collection container.
   --  @param Format Container format to classify.
   --  @return True for TTC and OTC formats.
   function Is_Collection (Format : Container_Format) return Boolean;

   --  Return True when Format is a web-font container.
   --  @param Format Container format to classify.
   --  @return True for WOFF and WOFF2 formats.
   function Is_Web_Font (Format : Container_Format) return Boolean;

   --  Return True when Format is a raw SFNT container.
   --  @param Format Container format to classify.
   --  @return True for non-collection, non-web SFNT data.
   function Is_Raw_SFNT (Format : Container_Format) return Boolean;

   --  Return the canonical locale-neutral image for a container format.
   --  @param Format Container format to image.
   --  @return Stable container format name.
   function Image (Format : Container_Format) return String;
end Shaping.Containers;
