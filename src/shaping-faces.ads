with Ada.Finalization;
with Interfaces;
with Shaping.Containers;
with Shaping.Internal.Byte_Views;
with Shaping.OpenType.Color;
with Shaping.OpenType.Names;
with Shaping.OpenType.Variations;
with Shaping.Results;
with Shaping.Tags;

package Shaping.Faces is
   type Face is private;
   type Table_Info is private;
   type Table_View is private;
   type Table_Iterator is private;

   --  Return an empty invalid face value.
   --  @return Empty face value.
   function Empty return Face;

   --  Return whether a face has validated font data.
   --  @param Item Face to inspect.
   --  @return True when Item contains validated font data.
   function Is_Valid (Item : Face) return Boolean;

   --  Return the number of faces in the validated source container.
   --  @param Item Face to inspect.
   --  @return Face count, or zero for an invalid face.
   function Face_Count (Item : Face) return Natural;

   --  Return the source byte length for a validated face container.
   --  @param Item Face to inspect.
   --  @return Source byte length, or zero for an invalid face.
   function Source_Length (Item : Face) return Byte_Count;

   --  Read one source byte from a validated face container.
   --  @param Item Face to inspect.
   --  @param Offset Zero-based source byte offset.
   --  @param Value Byte value when successful.
   --  @return Success unless Item is invalid or Offset is out of bounds.
   function Read_Source_Byte
     (Item   : Face;
      Offset : Byte_Count;
      Value  : out Byte) return Results.Status;

   --  Return the number of table records in the first validated face.
   --  @param Item Face to inspect.
   --  @return Table count, or zero for an invalid face.
   function First_Table_Count (Item : Face) return Natural;

   --  Return the number of table records in a specific face.
   --  @param Item Face to inspect.
   --  @param Index Zero-based face index.
   --  @param Count Table count when successful.
   --  @return Success when Item is valid and Index exists.
   function Table_Count
     (Item  : Face;
      Index : Face_Index;
      Count : out Natural) return Results.Status;

   --  Return the detected source container format.
   --  @param Item Face to inspect.
   --  @return Container format. Invalid faces report SFNT_Format.
   function Container (Item : Face) return Containers.Container_Format;

   --  Return the canonical image of the detected source container format.
   --  @param Item Face to inspect.
   --  @return Stable container format name. Invalid faces report "SFNT".
   function Container_Image (Item : Face) return String;

   --  Return whether the validated source is a font collection.
   --  @param Item Face to inspect.
   --  @return True for TTC and OTC containers.
   function Is_Collection (Item : Face) return Boolean;

   --  Return table metadata by one-based table index.
   --  @param Item Face to inspect.
   --  @param Face Zero-based face index.
   --  @param Table One-based table index.
   --  @param Info Table metadata when successful.
   --  @return Success when the face and table indexes exist.
   function Table
     (Item  : Face;
      Face_Number : Face_Index;
      Table : Positive;
      Info  : out Table_Info) return Results.Status;

   --  Return table metadata by tag.
   --  @param Item Face to inspect.
   --  @param Face Zero-based face index.
   --  @param Tag Table tag to find.
   --  @param Info Table metadata when successful.
   --  @return Success when the table exists.
   function Find_Table
     (Item        : Face;
      Face_Number : Face_Index;
      Tag         : Tags.Table_Tag;
      Info        : out Table_Info) return Results.Status;

   --  Return whether a table tag exists in a validated face.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Tag Table tag to find.
   --  @return True when the table exists.
   function Contains_Table
     (Item        : Face;
      Face_Number : Face_Index;
      Tag         : Tags.Table_Tag) return Boolean;

   --  Create a table iterator for one validated face.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @return Iterator positioned at the first table or at end.
   function Iterate_Tables
     (Item        : Face;
      Face_Number : Face_Index) return Table_Iterator;

   --  Return whether an iterator is positioned at a table.
   --  @param Cursor Iterator to inspect.
   --  @return True when Element can return table metadata.
   function Has_Element (Cursor : Table_Iterator) return Boolean;

   --  Return the current table metadata from an iterator.
   --  @param Cursor Iterator to inspect.
   --  @param Info Table metadata when successful.
   --  @return Success when Cursor has an element.
   function Element
     (Cursor : Table_Iterator;
      Info   : out Table_Info) return Results.Status;

   --  Advance an iterator to the next table.
   --  @param Cursor Iterator to advance.
   --  @return Success when the iterator was advanced or is already at end.
   function Next (Cursor : in out Table_Iterator) return Results.Status;

   --  Return the table tag.
   --  @param Info Table metadata to inspect.
   --  @return Table tag.
   function Tag (Info : Table_Info) return Tags.Table_Tag;

   --  Return the table offset in the original source.
   --  @param Info Table metadata to inspect.
   --  @return Table offset.
   function Offset (Info : Table_Info) return Table_Offset;

   --  Return the table length.
   --  @param Info Table metadata to inspect.
   --  @return Table length.
   function Length (Info : Table_Info) return Table_Length;

   --  Return the reconstructed table length.
   --  @param Info Table metadata to inspect.
   --  @return Original table length when the container stores one.
   function Original_Length (Info : Table_Info) return Table_Length;

   --  Return the transformed table stream length.
   --  @param Info Table metadata to inspect.
   --  @return Transformed table length, or table length when no transform is used.
   function Transformed_Length (Info : Table_Info) return Table_Length;

   --  Return the container transform version for table data.
   --  @param Info Table metadata to inspect.
   --  @return Transform version, or zero when no transform is used.
   function Transform_Version (Info : Table_Info) return Natural;

   --  Return whether stored table bytes are compressed below their original length.
   --  @param Info Table metadata to inspect.
   --  @return True when stored length is shorter than original length.
   function Is_Compressed (Info : Table_Info) return Boolean;

   --  Return whether table bytes require a container transform before use.
   --  @param Info Table metadata to inspect.
   --  @return True when the container records a nonzero transform version.
   function Is_Transformed (Info : Table_Info) return Boolean;

   --  Return the stored OpenType table checksum.
   --  @param Info Table metadata to inspect.
   --  @return Table checksum from the directory.
   function Checksum (Info : Table_Info) return Interfaces.Unsigned_32;

   --  Create an immutable validated view over a table payload.
   --  @param Item Face containing the table bytes.
   --  @param Info Validated table metadata.
   --  @param View Table payload view when successful.
   --  @return Success when Info identifies bytes inside Item.
   function Table_Data
     (Item : Face;
      Info : Table_Info;
      View : out Table_View) return Results.Status;

   --  A view of a table's bytes read in place, where the face stores them
   --  as they are (a plain sfnt face, not WOFF or WOFF2): no copy is made.
   --  @param Item Face containing the table bytes.
   --  @param Info Validated table metadata.
   --  @param View The table's bytes when True.
   --  @return False where the table must be reconstructed instead.
   function Direct_Table
     (Item : Face;
      Info : Table_Info;
      View : out Internal.Byte_Views.Byte_View) return Boolean;

   --  Reconstruct a table payload into caller-provided storage.
   --  @param Item Face containing the table bytes.
   --  @param Info Validated table metadata.
   --  @param Output Caller-owned reconstructed table buffer.
   --  @param Written Number of reconstructed bytes written on success.
   --  @return Success when Info identifies a complete reconstructable table inside Item.
   function Reconstruct_Table_Data
     (Item    : Face;
      Info    : Table_Info;
      Output  : in out Byte_Array;
      Written : out Natural) return Results.Status;

   --  Return the number of bytes in a table view.
   --  @param View Table view to inspect.
   --  @return Table byte length.
   function Byte_Length (View : Table_View) return Table_Length;

   --  Read one byte at a relative table offset.
   --  @param View Table view to read.
   --  @param Offset Relative table offset.
   --  @param Value Byte value when successful.
   --  @return Success unless Offset is out of bounds.
   function Read_Byte
     (View   : Table_View;
      Offset : Table_Offset;
      Value  : out Byte) return Results.Status;

   --  Read a big-endian unsigned 16-bit value at a relative table offset.
   --  @param View Table view to read.
   --  @param Offset Relative table offset.
   --  @param Value Value when successful.
   --  @return Success unless the read would exceed table bounds.
   function Read_U16_BE
     (View   : Table_View;
      Offset : Table_Offset;
      Value  : out Natural) return Results.Status;

   --  Read a big-endian unsigned 32-bit value at a relative table offset.
   --  @param View Table view to read.
   --  @param Offset Relative table offset.
   --  @param Value Value when successful.
   --  @return Success unless the read would exceed table bounds.
   function Read_U32_BE
     (View   : Table_View;
      Offset : Table_Offset;
      Value  : out Interfaces.Unsigned_32) return Results.Status;

   --  Return the number of palettes in the face CPAL table.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Count Palette count when successful.
   --  @return Success when the CPAL table exists and validates.
   function CPAL_Palette_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status;

   --  Return the number of color entries per palette in the face CPAL table.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Count Entry count when successful.
   --  @return Success when the CPAL table exists and validates.
   function CPAL_Entry_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status;

   --  Return one renderer-neutral CPAL color entry.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Palette One-based palette index.
   --  @param Color_Entry One-based color entry index inside the palette.
   --  @param Color Palette color when successful.
   --  @return Success when the CPAL table and requested indexes validate.
   function CPAL_Color
     (Item        : Face;
      Face_Number : Face_Index;
      Palette     : Positive;
      Color_Entry : Positive;
      Color       : out OpenType.Color.Palette_Color) return Results.Status;

   --  Return CPAL v1 metadata for one palette.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Palette One-based palette index.
   --  @param Metadata Palette metadata when successful.
   --  @return Success when the CPAL table and palette index validate.
   function CPAL_Palette_Metadata
     (Item        : Face;
      Face_Number : Face_Index;
      Palette     : Positive;
      Metadata    : out OpenType.Color.Palette_Metadata) return Results.Status;

   --  Return a CPAL v1 palette-entry label name ID.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Color_Entry One-based color entry index.
   --  @param Label Palette-entry label name ID when successful.
   --  @return Success when the CPAL table and color-entry index validate.
   function CPAL_Palette_Entry_Label
     (Item        : Face;
      Face_Number : Face_Index;
      Color_Entry : Positive;
      Label       : out OpenType.Names.Name_ID) return Results.Status;

   --  Return the number of layers for a COLR v0 base glyph.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Base_Glyph Base glyph to inspect.
   --  @param Count Layer count when the base glyph is present.
   --  @return Success when the COLR v0 table validates and Base_Glyph is present.
   function COLR_V0_Layer_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Base_Glyph  : Glyph_ID;
      Count       : out Natural) return Results.Status;

   --  Return one COLR v0 layer for a base glyph.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Base_Glyph Base glyph to inspect.
   --  @param Layer_Index One-based layer index for Base_Glyph.
   --  @param Layer Layer record when successful.
   --  @return Success when the COLR v0 table, base glyph, and layer index validate.
   function COLR_V0_Layer
     (Item        : Face;
      Face_Number : Face_Index;
      Base_Glyph  : Glyph_ID;
      Layer_Index : Positive;
      Layer       : out OpenType.Color.COLR_V0_Layer) return Results.Status;

   --  Return the number of validated COLR v1 paint nodes.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Count Paint node count when successful.
   --  @return Success when the COLR v1 table exists and validates.
   function COLR_V1_Paint_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status;

   --  Return the top COLR v1 paint node index for a base glyph.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Base_Glyph Base glyph to inspect.
   --  @param Paint Paint node index when the base glyph is present.
   --  @return Success when the COLR v1 table validates and Base_Glyph is present.
   function COLR_V1_Base_Paint
     (Item        : Face;
      Face_Number : Face_Index;
      Base_Glyph  : Glyph_ID;
      Paint       : out Paint_Node_Index) return Results.Status;

   --  Return one COLR v1 layer paint node index.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Layer_Index One-based layer-list index.
   --  @param Paint Paint node index when successful.
   --  @return Success when the COLR v1 table and layer index validate.
   function COLR_V1_Layer_Paint
     (Item        : Face;
      Face_Number : Face_Index;
      Layer_Index : Positive;
      Paint       : out Paint_Node_Index) return Results.Status;

   --  Return one validated COLR v1 paint node.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Paint_Index One-based paint node index.
   --  @param Paint Paint node when successful.
   --  @return Success when the COLR v1 table and paint index validate.
   function COLR_V1_Paint
     (Item        : Face;
      Face_Number : Face_Index;
      Paint_Index : Positive;
      Paint       : out OpenType.Color.Paint_Node) return Results.Status;

   --  Visit each validated COLR v1 paint node in deterministic index order.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Visitor Ada visitor receiving immutable paint-node values.
   --  @param Visited Number of paint nodes visited before completion or stop.
   --  @return Success when the COLR v1 table validates and traversal completes or is stopped.
   function COLR_V1_Visit_Paints
     (Item        : Face;
      Face_Number : Face_Index;
      Visitor     : in out OpenType.Color.Paint_Visitor'Class;
      Visited     : out Natural) return Results.Status;

   --  Return the number of validated COLR v1 color stops.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Count Color stop count when successful.
   --  @return Success when the COLR v1 table exists and validates.
   function COLR_V1_Color_Stop_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status;

   --  Return one validated COLR v1 color stop.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Stop_Index One-based color stop index.
   --  @param Stop Color stop when successful.
   --  @return Success when the COLR v1 table and color stop index validate.
   function COLR_V1_Color_Stop
     (Item        : Face;
      Face_Number : Face_Index;
      Stop_Index  : Positive;
      Stop        : out OpenType.Color.Color_Stop) return Results.Status;

   --  Return the validated COLR v1 variation directory.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Directory Variation directory offsets when successful.
   --  @return Success when the COLR v1 table exists and validates.
   function COLR_V1_Variation_Directory
     (Item        : Face;
      Face_Number : Face_Index;
      Directory   : out OpenType.Color.COLR_V1_Variation_Directory) return Results.Status;

   --  Return the number of validated COLR v1 delta-set index map entries.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Count Delta-set index map entry count when successful.
   --  @return Success when the COLR v1 table exists and validates.
   function COLR_V1_Delta_Set_Index_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status;

   --  Return one validated COLR v1 delta-set index map entry.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Map_Index One-based delta-set map index.
   --  @param Delta_Set Delta-set index when successful.
   --  @return Success when the COLR v1 table and map index validate.
   function COLR_V1_Delta_Set_Index
     (Item        : Face;
      Face_Number : Face_Index;
      Map_Index   : Positive;
      Delta_Set   : out OpenType.Variations.Delta_Set_Index) return Results.Status;

   --  Return validated COLR v1 ItemVariationStore structural counts.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Axis_Count VariationRegionList axis count when successful.
   --  @param Region_Count VariationRegionList region count when successful.
   --  @param Data_Count ItemVariationData subtable count when successful.
   --  @return Success when the COLR v1 table exists and validates.
   function COLR_V1_Item_Variation_Store_Counts
     (Item         : Face;
      Face_Number  : Face_Index;
      Axis_Count   : out Natural;
      Region_Count : out Natural;
      Data_Count   : out Natural) return Results.Status;

   --  Return the number of validated COLR v1 clip boxes.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Count Clip box count when successful.
   --  @return Success when the COLR v1 table exists and validates.
   function COLR_V1_Clip_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status;

   --  Return one validated COLR v1 clip box.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Clip_Index One-based clip box index.
   --  @param Clip Clip box when successful.
   --  @return Success when the COLR v1 table and clip index validate.
   function COLR_V1_Clip_Box
     (Item        : Face;
      Face_Number : Face_Index;
      Clip_Index  : Positive;
      Clip        : out OpenType.Color.Clip_Box) return Results.Status;

   --  Return the number of validated OpenType SVG document records.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Count Document record count when successful.
   --  @return Success when the SVG table exists and validates.
   function SVG_Document_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status;

   --  Return one validated OpenType SVG document range.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Document_Index One-based document record index.
   --  @param Document_Range SVG payload byte range when successful.
   --  @return Success when the SVG table and requested index validate.
   function SVG_Document
     (Item           : Face;
      Face_Number    : Face_Index;
      Document_Index : Positive;
      Document_Range : out OpenType.Color.SVG_Document_Range) return Results.Status;

   --  Return an immutable validated view over one OpenType SVG document payload.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Document_Index One-based document record index.
   --  @param View Payload-only byte view when successful.
   --  @return Success for directly viewable validated SVG document payload bytes.
   function SVG_Document_Data
     (Item           : Face;
      Face_Number    : Face_Index;
      Document_Index : Positive;
      View           : out Table_View) return Results.Status;

   --  Return the number of validated CBLC bitmap strikes.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Count Strike count when successful.
   --  @return Success when the CBLC table exists and validates.
   function CBLC_Strike_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status;

   --  Return one validated CBLC bitmap strike record.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Strike_Index One-based strike index.
   --  @param Strike Bitmap strike metadata when successful.
   --  @return Success when the CBLC table and requested index validate.
   function CBLC_Strike
     (Item         : Face;
      Face_Number  : Face_Index;
      Strike_Index : Positive;
      Strike       : out OpenType.Color.Bitmap_Strike) return Results.Status;

   --  Return the validated opaque CBDT bitmap payload range.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Payload Opaque payload byte range when successful.
   --  @return Success when the CBDT table exists and validates.
   function CBDT_Payload
     (Item        : Face;
      Face_Number : Face_Index;
      Payload     : out OpenType.Color.Bitmap_Payload_Range) return Results.Status;

   --  Return an immutable validated view over the opaque CBDT bitmap payload bytes.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param View Payload-only byte view when successful.
   --  @return Success for directly viewable validated CBDT payload bytes.
   function CBDT_Payload_Data
     (Item        : Face;
      Face_Number : Face_Index;
      View        : out Table_View) return Results.Status;

   --  Return the number of validated sbix bitmap strikes.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Count Strike count when successful.
   --  @return Success when the sbix table exists and validates.
   function Sbix_Strike_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status;

   --  Return one validated sbix bitmap strike record.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Strike_Index One-based strike index.
   --  @param Strike Bitmap strike metadata when successful.
   --  @return Success when the sbix table and requested index validate.
   function Sbix_Strike
     (Item         : Face;
      Face_Number  : Face_Index;
      Strike_Index : Positive;
      Strike       : out OpenType.Color.Bitmap_Strike) return Results.Status;

   --  Return one validated sbix bitmap glyph record.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Record_Index One-based glyph image record index.
   --  @param Glyph_Record Bitmap glyph record when successful.
   --  @return Success when the sbix table and requested glyph record validate.
   function Sbix_Glyph_Record
     (Item         : Face;
      Face_Number  : Face_Index;
      Record_Index : Positive;
      Glyph_Record : out OpenType.Color.Bitmap_Glyph_Record) return Results.Status;

   --  Return an immutable validated view over one sbix bitmap glyph payload.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Record_Index One-based glyph image record index.
   --  @param View Payload-only byte view when successful.
   --  @return Success for directly viewable validated sbix glyph payload bytes.
   function Sbix_Glyph_Data
     (Item         : Face;
      Face_Number  : Face_Index;
      Record_Index : Positive;
      View         : out Table_View) return Results.Status;

   --  Return the number of validated fvar axis records.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Count Axis count when successful.
   --  @return Success when the fvar table exists and validates.
   function Fvar_Axis_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status;

   --  Return one validated fvar axis record.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Axis_Index One-based axis index.
   --  @param Axis Axis record when successful.
   --  @return Success when the fvar table and requested index validate.
   function Fvar_Axis
     (Item        : Face;
      Face_Number : Face_Index;
      Axis_Index  : Positive;
      Axis        : out OpenType.Variations.Axis_Record) return Results.Status;

   --  Return the number of validated avar axis maps.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Count Axis-map count when successful.
   --  @return Success when the avar table exists and validates.
   function Avar_Axis_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status;

   --  Return one validated avar axis normalization map.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Axis_Index One-based axis-map index.
   --  @param Map Axis map when successful.
   --  @return Success when the avar table and requested index validate.
   function Avar_Axis_Map
     (Item        : Face;
      Face_Number : Face_Index;
      Axis_Index  : Positive;
      Map         : out OpenType.Variations.Axis_Map) return Results.Status;

   --  Return the number of validated MVAR value records.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Count Value-record count when successful.
   --  @return Success when the MVAR table exists and validates.
   function MVAR_Value_Record_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status;

   --  Return the validated MVAR item variation store offset.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Offset Offset when the MVAR table validates.
   --  @return Success when the MVAR table exists and validates.
   function MVAR_Item_Variation_Store_Offset
     (Item        : Face;
      Face_Number : Face_Index;
      Offset      : out Table_Offset) return Results.Status;

   --  Return one validated MVAR value record.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Record_Index One-based value-record index.
   --  @param Value_Record Value record when successful.
   --  @return Success when the MVAR table and requested index validate.
   function MVAR_Value_Record
     (Item         : Face;
      Face_Number  : Face_Index;
      Record_Index : Positive;
      Value_Record : out OpenType.Variations.MVAR_Value_Record) return Results.Status;

   --  Return the validated HVAR table directory.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Directory HVAR directory offsets when successful.
   --  @return Success when the HVAR table exists and validates.
   function HVAR_Directory
     (Item        : Face;
      Face_Number : Face_Index;
      Directory   : out OpenType.Variations.HVAR_Directory) return Results.Status;

   --  Return the validated VVAR table directory.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Directory VVAR directory offsets when successful.
   --  @return Success when the VVAR table exists and validates.
   function VVAR_Directory
     (Item        : Face;
      Face_Number : Face_Index;
      Directory   : out OpenType.Variations.VVAR_Directory) return Results.Status;

   --  Return the validated gvar table directory.
   --  @param Item Face to inspect.
   --  @param Face_Number Zero-based face index.
   --  @param Directory GVAR directory values when successful.
   --  @return Success when the gvar table exists and validates.
   function GVAR_Directory
     (Item        : Face;
      Face_Number : Face_Index;
      Directory   : out OpenType.Variations.GVAR_Directory) return Results.Status;

   --  Validate and copy face bytes into an immutable owned face.
   --  @param Data Font bytes to copy.
   --  @param Item Face result when validation succeeds.
   --  @return Success when Data is a supported validated face container.
   function From_Owned_Bytes
     (Data : not null Byte_Array_Access;
      Item : out Face) return Results.Status;

   --  Validate borrowed face bytes without taking ownership.
   --  @param Data Borrowed font bytes. The caller must keep Data alive.
   --  @param Item Face result when validation succeeds.
   --  @return Success when Data is a supported validated face container.
   function From_Borrowed_Bytes
     (Data : not null Byte_Array_Access;
      Item : out Face) return Results.Status;

private
   type Owned_Byte_Array_Access is access Byte_Array;

   type Face is new Ada.Finalization.Controlled with record
      Valid : Boolean := False;
      Owned_Data : Owned_Byte_Array_Access := null;
      Data : Byte_Array_Access := null;
      Format : Containers.Container_Format := Containers.SFNT_Format;
      Faces : Natural := 0;
      First_Tables : Natural := 0;
   end record;

   --  Deep-copy owned data when a face value is copied.
   --  @param Item Face to adjust.
   overriding procedure Adjust (Item : in out Face);

   --  Release owned face bytes when a face value is finalized.
   --  @param Item Face to finalize.
   overriding procedure Finalize (Item : in out Face);

   type Table_Info is record
      Stored_Tag : Tags.Table_Tag;
      Stored_Offset : Table_Offset;
      Stored_Length : Table_Length;
      Stored_Original_Length : Table_Length;
      Stored_Transformed_Length : Table_Length;
      Stored_Transform_Version : Natural;
      Stored_Checksum : Interfaces.Unsigned_32;
   end record;

   type Table_View is record
      Valid : Boolean := False;
      Source : Face := (Ada.Finalization.Controlled with
                        Valid => False,
                        Owned_Data => null,
                        Data => null,
                        Format => Containers.SFNT_Format,
                        Faces => 0,
                        First_Tables => 0);
      Stored_Offset : Table_Offset := 0;
      Stored_Length : Table_Length := 0;
   end record;

   type Table_Iterator is record
      Source : Face := (Ada.Finalization.Controlled with
                        Valid => False,
                        Owned_Data => null,
                        Data => null,
                        Format => Containers.SFNT_Format,
                        Faces => 0,
                        First_Tables => 0);
      Face_Number : Face_Index := 0;
      Current : Natural := 1;
      Count : Natural := 0;
      Valid : Boolean := False;
   end record;
end Shaping.Faces;
