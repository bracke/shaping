with Shaping.Containers;
with Shaping.Internal.Byte_Views;
with Shaping.Results;
with Interfaces;

package Shaping.Internal.SFNT
  with Pure
is
   type Table_Directory_Record is record
      Tag : Interfaces.Unsigned_32 := 0;
      Checksum : Interfaces.Unsigned_32 := 0;
      Offset : Shaping.Byte_Count := 0;
      Length : Shaping.Byte_Count := 0;
      Original_Length : Shaping.Byte_Count := 0;
      Transformed_Length : Shaping.Byte_Count := 0;
      Transform_Version : Natural := 0;
   end record;

   --  Inspect an SFNT, TTC, OTC, WOFF, or WOFF2 container enough to validate directories.
   --  @param View Font bytes.
   --  @param Format Detected container format when successful.
   --  @param Face_Count Number of faces in the container when successful.
   --  @param First_Table_Count Number of tables in the first face when successful.
   --  @return Success when the container directory structure is valid.
   function Validate_Container
     (View              : Byte_Views.Byte_View;
      Format            : out Containers.Container_Format;
      Face_Count        : out Natural;
      First_Table_Count : out Natural) return Results.Status;

   --  Return the table count for one validated face in a validated container.
   --  @param View Font bytes.
   --  @param Face Zero-based face index.
   --  @param Count Number of table records when successful.
   --  @return Success unless the face index or container is malformed.
   function Table_Count
     (View  : Byte_Views.Byte_View;
      Face  : Shaping.Face_Index;
      Count : out Natural) return Results.Status;

   --  Return one validated table-directory record.
   --  @param View Font bytes.
   --  @param Face Zero-based face index.
   --  @param Index One-based table index.
   --  @param Info Table metadata when successful.
   --  @return Success unless the face or table index is invalid.
   function Table_Record
     (View   : Byte_Views.Byte_View;
      Face   : Shaping.Face_Index;
      Index  : Positive;
      Info   : out Table_Directory_Record) return Results.Status;

   --  Find a table-directory record by tag.
   --  @param View Font bytes.
   --  @param Face Zero-based face index.
   --  @param Tag Four-byte table tag encoded as an unsigned 32-bit value.
   --  @param Info Table metadata when successful.
   --  @return Success when the tag is present.
   function Find_Table
     (View   : Byte_Views.Byte_View;
      Face   : Shaping.Face_Index;
      Tag    : Interfaces.Unsigned_32;
      Info   : out Table_Directory_Record) return Results.Status;

end Shaping.Internal.SFNT;
