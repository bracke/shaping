with Shaping.Buffers;
with Shaping.Internal.Glyph_Buffers;
with Shaping.Results;

package Shaping.Internal.Attachments
  with Pure
is
   Max_Attachment_Depth : constant Natural := 16;

   --  Establish one child-to-parent attachment relationship.
   --  @param Buffer Buffer to mutate.
   --  @param Child Child glyph index.
   --  @param Parent Parent glyph index.
   --  @param Workspace Workspace mutation counter.
   --  @return Success or invalid-argument failure.
   function Attach
     (Buffer    : in out Glyph_Buffers.Glyph_Buffer;
      Child     : Glyph_Buffers.Glyph_Index;
      Parent    : Glyph_Buffers.Glyph_Index;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status;

   --  Validate attachment chains for cycles and depth limits.
   --  @param Buffer Buffer to inspect.
   --  @return Success or structured resource-limit failure.
   function Validate_Chains
     (Buffer : Glyph_Buffers.Glyph_Buffer) return Results.Status;
end Shaping.Internal.Attachments;
