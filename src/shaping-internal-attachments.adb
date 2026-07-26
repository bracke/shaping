with Shaping.Errors;

package body Shaping.Internal.Attachments is
   function Attach
     (Buffer    : in out Glyph_Buffers.Glyph_Buffer;
      Child     : Glyph_Buffers.Glyph_Index;
      Parent    : Glyph_Buffers.Glyph_Index;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
   is
   begin
      return Glyph_Buffers.Set_Attachment_Parent
        (Buffer => Buffer,
         Index => Child,
         Parent => Natural (Parent),
         Workspace => Workspace);
   end Attach;

   function Validate_Chains
     (Buffer : Glyph_Buffers.Glyph_Buffer) return Results.Status
   is
      Parent : Natural;
      Depth : Natural;
   begin
      for Start in 1 .. Glyph_Buffers.Length (Buffer) loop
         Parent := Glyph_Buffers.Attachment_Parent (Buffer, Glyph_Buffers.Glyph_Index (Start));
         Depth := 0;

         while Parent /= Glyph_Buffers.No_Parent loop
            Depth := Depth + 1;
            if Depth > Max_Attachment_Depth then
               return Results.Failure (Errors.Resource_Limit_Exceeded);
            end if;

            if Parent = Start then
               return Results.Failure (Errors.Resource_Limit_Exceeded);
            end if;

            Parent :=
              Glyph_Buffers.Attachment_Parent (Buffer, Glyph_Buffers.Glyph_Index (Parent));
         end loop;
      end loop;

      return Results.Success;
   end Validate_Chains;
end Shaping.Internal.Attachments;
