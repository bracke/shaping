with Shaping.Results;

--  Unpacking of web fonts: a WOFF 1.0 or WOFF 2.0 font is turned back into
--  the SFNT (TrueType or OpenType) font it packs, so that code which reads
--  SFNT fonts can use it.
--
--  WOFF 1.0 tables are inflated with zlib. WOFF 2.0 table data is decoded
--  with Brotli, and its transformed glyf, loca and hmtx tables are rebuilt.
--  The tables of the result are sorted by tag and four-byte aligned, with
--  their checksums and head.checkSumAdjustment recomputed. Rebuilt glyphs
--  hold the same outlines and instructions as the original, though their
--  bytes can differ from the font that was packed. Font collections and
--  the extended metadata and private data blocks are not unpacked.
package Shaping.Web_Fonts
  with SPARK_Mode => Off
is
   Default_Limit : constant := 64 * 1_024 * 1_024;

   --  Whether Data begins with the signature of a WOFF or WOFF2 font.
   --  @param Data Font file bytes.
   --  @return True for the signatures wOFF and wOF2.
   function Is_Web_Font (Data : Byte_Array) return Boolean;

   --  Unpack a WOFF or WOFF2 font into an SFNT font.
   --  @param Data Font file bytes.
   --  @param Status Success; Unsupported_Format when Data is not a web font,
   --  or is a collection or uses a transform this unpacker does not know;
   --  Malformed_Font when Data is damaged; Resource_Limit_Exceeded when the
   --  font would exceed Limit bytes.
   --  @param Limit Largest SFNT font, in bytes, to produce.
   --  @return The SFNT font when Status is Success, otherwise an empty array.
   function To_SFNT
     (Data   : Byte_Array;
      Status : out Results.Status;
      Limit  : Natural := Default_Limit) return Byte_Array;

end Shaping.Web_Fonts;
