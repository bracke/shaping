with Shaping.Buffers;
with Shaping.Glyphs;
with Shaping.Results;

package Shaping.Internal.Glyph_Buffers
  with Pure, SPARK_Mode
is
   Max_Glyphs : constant Positive := 256;
   No_Parent : constant Natural := 0;

   type Glyph_Index is range 1 .. Max_Glyphs;
   type Feature_Mask is mod 2 ** 32;

   type Glyph_Run is array (Positive range <>) of Shaping.Glyphs.Positioned_Glyph;

   type Glyph_Buffer is private;

   --  Remove every glyph and provenance record from a buffer.
   --  @param Buffer Buffer to clear.
   procedure Clear (Buffer : out Glyph_Buffer);

   --  Return the number of glyphs in a buffer.
   --  @param Buffer Buffer to inspect.
   --  @return Glyph count.
   function Length (Buffer : Glyph_Buffer) return Natural;

   --  Return a glyph at a validated index.
   --  @param Buffer Buffer to inspect.
   --  @param Index One-based glyph index.
   --  @return Glyph value.
   function Glyph_At
     (Buffer : Glyph_Buffer;
      Index  : Glyph_Index) return Shaping.Glyphs.Positioned_Glyph;

   --  Return the first source item contributing to a glyph.
   --  @param Buffer Buffer to inspect.
   --  @param Index One-based glyph index.
   --  @return Source item index.
   function Source_First
     (Buffer : Glyph_Buffer;
      Index  : Glyph_Index) return Source_Index;

   --  Return the last source item contributing to a glyph.
   --  @param Buffer Buffer to inspect.
   --  @param Index One-based glyph index.
   --  @return Source item index.
   function Source_Last
     (Buffer : Glyph_Buffer;
      Index  : Glyph_Index) return Source_Index;

   --  Return the feature mask assigned to a glyph.
   --  @param Buffer Buffer to inspect.
   --  @param Index One-based glyph index.
   --  @return Feature mask.
   function Mask_At
     (Buffer : Glyph_Buffer;
      Index  : Glyph_Index) return Feature_Mask;

   --  Return the attachment parent index for a glyph.
   --  @param Buffer Buffer to inspect.
   --  @param Index One-based glyph index.
   --  @return Parent index, or No_Parent.
   function Attachment_Parent
     (Buffer : Glyph_Buffer;
      Index  : Glyph_Index) return Natural;

   --  Append one glyph with source provenance.
   --  @param Buffer Buffer to mutate.
   --  @param Glyph Glyph to append.
   --  @param First_Source First contributing source item.
   --  @param Last_Source Last contributing source item.
   --  @param Workspace Workspace mutation counter.
   --  @return Success or capacity failure.
   function Append
     (Buffer       : in out Glyph_Buffer;
      Glyph        : Shaping.Glyphs.Positioned_Glyph;
      First_Source : Source_Index;
      Last_Source  : Source_Index;
      Workspace    : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off;

   procedure Append_Checked
     (Buffer       : in out Glyph_Buffer;
      Glyph        : Shaping.Glyphs.Positioned_Glyph;
      First_Source : Source_Index;
      Last_Source  : Source_Index;
      Workspace    : in out Shaping.Buffers.Shape_Workspace;
      Status       : out Results.Status);

   --  Replace one glyph atomically.
   --  @param Buffer Buffer to mutate.
   --  @param Index One-based glyph index.
   --  @param Glyph Replacement glyph.
   --  @param Workspace Workspace mutation counter.
   --  @return Success or invalid-argument failure.
   function Replace_One
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      Glyph     : Shaping.Glyphs.Positioned_Glyph;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off;

   procedure Replace_One_Checked
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      Glyph     : Shaping.Glyphs.Positioned_Glyph;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status);

   --  Replace one glyph with a bounded glyph run atomically.
   --  @param Buffer Buffer to mutate.
   --  @param Index One-based glyph index.
   --  @param Glyphs Replacement glyph run.
   --  @param Workspace Workspace mutation counter.
   --  @return Success or structured failure.
   function Replace_One_With_Many
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      Glyphs    : Glyph_Run;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off;

   procedure Replace_One_With_Many_Checked
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      Glyphs    : Glyph_Run;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status);

   --  Delete a glyph range atomically.
   --  @param Buffer Buffer to mutate.
   --  @param First First one-based glyph index.
   --  @param Count Number of glyphs to delete.
   --  @param Workspace Workspace mutation counter.
   --  @return Success or invalid-argument failure.
   function Delete_Range
     (Buffer    : in out Glyph_Buffer;
      First     : Glyph_Index;
      Count     : Natural;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off;

   procedure Delete_Range_Checked
     (Buffer    : in out Glyph_Buffer;
      First     : Glyph_Index;
      Count     : Natural;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status);

   --  Insert a synthetic glyph before a position.
   --  @param Buffer Buffer to mutate.
   --  @param Before One-based insertion position, or Length + 1.
   --  @param Glyph Synthetic glyph to insert.
   --  @param Source Associated source item.
   --  @param Workspace Workspace mutation counter.
   --  @return Success or structured failure.
   function Insert_Synthetic
     (Buffer    : in out Glyph_Buffer;
      Before    : Positive;
      Glyph     : Shaping.Glyphs.Positioned_Glyph;
      Source    : Source_Index;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off;

   procedure Insert_Synthetic_Checked
     (Buffer    : in out Glyph_Buffer;
      Before    : Positive;
      Glyph     : Shaping.Glyphs.Positioned_Glyph;
      Source    : Source_Index;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status);

   --  Move a stable glyph range before a destination position.
   --  @param Buffer Buffer to mutate.
   --  @param First First one-based glyph index.
   --  @param Count Number of glyphs to move.
   --  @param Before Destination position after removing the source range.
   --  @param Workspace Workspace mutation counter.
   --  @return Success or invalid-argument failure.
   function Move_Range
     (Buffer    : in out Glyph_Buffer;
      First     : Glyph_Index;
      Count     : Natural;
      Before    : Positive;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off;

   procedure Move_Range_Checked
     (Buffer    : in out Glyph_Buffer;
      First     : Glyph_Index;
      Count     : Natural;
      Before    : Positive;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status);

   --  Merge source provenance and clusters across a glyph range.
   --  @param Buffer Buffer to mutate.
   --  @param First First one-based glyph index.
   --  @param Count Number of glyphs to merge.
   --  @param Workspace Workspace mutation counter.
   --  @return Success or invalid-argument failure.
   function Merge_Clusters
     (Buffer    : in out Glyph_Buffer;
      First     : Glyph_Index;
      Count     : Natural;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off;

   procedure Merge_Clusters_Checked
     (Buffer    : in out Glyph_Buffer;
      First     : Glyph_Index;
      Count     : Natural;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status);

   --  Assign a feature mask to a glyph range.
   --  @param Buffer Buffer to mutate.
   --  @param First First one-based glyph index.
   --  @param Count Number of glyphs to update.
   --  @param Mask Feature mask to assign.
   --  @param Workspace Workspace mutation counter.
   --  @return Success or invalid-argument failure.
   function Assign_Feature_Mask
     (Buffer    : in out Glyph_Buffer;
      First     : Glyph_Index;
      Count     : Natural;
      Mask      : Feature_Mask;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off;

   procedure Assign_Feature_Mask_Checked
     (Buffer    : in out Glyph_Buffer;
      First     : Glyph_Index;
      Count     : Natural;
      Mask      : Feature_Mask;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status);

   --  Add positioning deltas to one glyph.
   --  @param Buffer Buffer to mutate.
   --  @param Index One-based glyph index.
   --  @param X_Advance Delta x advance.
   --  @param Y_Advance Delta y advance.
   --  @param X_Offset Delta x offset.
   --  @param Y_Offset Delta y offset.
   --  @param Workspace Workspace mutation counter.
   --  @return Success or invalid-argument failure.
   function Adjust_Position
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      X_Advance : Position_Value;
      Y_Advance : Position_Value;
      X_Offset  : Position_Value;
      Y_Offset  : Position_Value;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off;

   procedure Adjust_Position_Checked
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      X_Advance : Position_Value;
      Y_Advance : Position_Value;
      X_Offset  : Position_Value;
      Y_Offset  : Position_Value;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status);

   --  Set glyph flags for one glyph.
   --  @param Buffer Buffer to mutate.
   --  @param Index One-based glyph index.
   --  @param Flags Flags to store.
   --  @param Workspace Workspace mutation counter.
   --  @return Success or invalid-argument failure.
   function Set_Flags
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      Flags     : Shaping.Glyphs.Glyph_Flags;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off;

   procedure Set_Flags_Checked
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      Flags     : Shaping.Glyphs.Glyph_Flags;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status);

   --  Set an attachment parent for one glyph.
   --  @param Buffer Buffer to mutate.
   --  @param Index One-based child glyph index.
   --  @param Parent Parent glyph index, or No_Parent.
   --  @param Workspace Workspace mutation counter.
   --  @return Success or invalid-argument failure.
   function Set_Attachment_Parent
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      Parent    : Natural;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off;

   procedure Set_Attachment_Parent_Checked
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      Parent    : Natural;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status);

private
   type Glyph_Record is record
      Glyph : Shaping.Glyphs.Positioned_Glyph;
      First_Source : Source_Index := 0;
      Last_Source : Source_Index := 0;
      Mask : Feature_Mask := 0;
      Attachment_Parent : Natural := No_Parent;
   end record;

   type Glyph_Record_Array is array (Glyph_Index) of Glyph_Record;

   type Glyph_Buffer is record
      Total : Natural range 0 .. Max_Glyphs := 0;
      Items : Glyph_Record_Array;
   end record;
end Shaping.Internal.Glyph_Buffers;
