with Interfaces;
with Shaping.Errors;

package body Shaping.Internal.Glyph_Buffers is
   function In_Range
     (Buffer : Glyph_Buffer;
      First  : Positive;
      Count  : Natural) return Boolean;

   procedure Note (Workspace : in out Shaping.Buffers.Shape_Workspace);

   function Add_Position
     (Left   : Position_Value;
      Right  : Position_Value;
      Result : out Position_Value) return Boolean;

   function In_Range
     (Buffer : Glyph_Buffer;
      First  : Positive;
      Count  : Natural) return Boolean
   is
   begin
      if Count = 0 then
         return First <= Buffer.Total + 1;
      end if;

      return First <= Buffer.Total
        and then Count <= Buffer.Total
        and then First <= Buffer.Total - Count + 1;
   end In_Range;

   procedure Note (Workspace : in out Shaping.Buffers.Shape_Workspace) is
   begin
      Shaping.Buffers.Record_Mutation (Workspace);
   end Note;

   function Add_Position
     (Left   : Position_Value;
      Right  : Position_Value;
      Result : out Position_Value) return Boolean
   is
      use type Interfaces.Integer_64;

      Sum : constant Interfaces.Integer_64 :=
        Interfaces.Integer_64 (Left) + Interfaces.Integer_64 (Right);
   begin
      if Sum < Interfaces.Integer_64 (Position_Value'First)
        or else Sum > Interfaces.Integer_64 (Position_Value'Last)
      then
         Result := 0;
         return False;
      end if;

      Result := Position_Value (Sum);
      return True;
   end Add_Position;

   procedure Clear (Buffer : out Glyph_Buffer) is
   begin
      Buffer :=
        (Total => 0,
         Items => [others => (Glyph => <>,
                              First_Source => 0,
                              Last_Source => 0,
                              Mask => 0,
                              Attachment_Parent => No_Parent)]);
   end Clear;

   function Length (Buffer : Glyph_Buffer) return Natural is
   begin
      return Buffer.Total;
   end Length;

   function Glyph_At
     (Buffer : Glyph_Buffer;
      Index  : Glyph_Index) return Shaping.Glyphs.Positioned_Glyph
   is
   begin
      if Natural (Index) > Buffer.Total then
         return (others => <>);
      end if;

      return Buffer.Items (Index).Glyph;
   end Glyph_At;

   function Source_First
     (Buffer : Glyph_Buffer;
      Index  : Glyph_Index) return Source_Index
   is
   begin
      if Natural (Index) > Buffer.Total then
         return 0;
      end if;

      return Buffer.Items (Index).First_Source;
   end Source_First;

   function Source_Last
     (Buffer : Glyph_Buffer;
      Index  : Glyph_Index) return Source_Index
   is
   begin
      if Natural (Index) > Buffer.Total then
         return 0;
      end if;

      return Buffer.Items (Index).Last_Source;
   end Source_Last;

   function Mask_At
     (Buffer : Glyph_Buffer;
      Index  : Glyph_Index) return Feature_Mask
   is
   begin
      if Natural (Index) > Buffer.Total then
         return 0;
      end if;

      return Buffer.Items (Index).Mask;
   end Mask_At;

   function Attachment_Parent
     (Buffer : Glyph_Buffer;
      Index  : Glyph_Index) return Natural
   is
   begin
      if Natural (Index) > Buffer.Total then
         return No_Parent;
      end if;

      return Buffer.Items (Index).Attachment_Parent;
   end Attachment_Parent;

   function Append
     (Buffer       : in out Glyph_Buffer;
      Glyph        : Shaping.Glyphs.Positioned_Glyph;
      First_Source : Source_Index;
      Last_Source  : Source_Index;
      Workspace    : in out Shaping.Buffers.Shape_Workspace) return Results.Status
   is
      Next : Natural;
   begin
      if Buffer.Total = Max_Glyphs then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      Next := Buffer.Total + 1;
      Buffer.Items (Glyph_Index (Next)) :=
        (Glyph => Glyph,
         First_Source => First_Source,
         Last_Source => Last_Source,
         Mask => 0,
         Attachment_Parent => No_Parent);
      Buffer.Total := Next;
      Note (Workspace);
      return Results.Success;
   end Append;

   function Replace_One
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      Glyph     : Shaping.Glyphs.Positioned_Glyph;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
   is
   begin
      if Natural (Index) > Buffer.Total then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Buffer.Items (Index).Glyph := Glyph;
      Note (Workspace);
      return Results.Success;
   end Replace_One;

   function Replace_One_With_Many
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      Glyphs    : Glyph_Run;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
   is
      Local : Glyph_Buffer := Buffer;
      Extra : constant Natural := Glyphs'Length - 1;
      Source : constant Glyph_Record := Buffer.Items (Index);
      New_Index : Natural;
   begin
      if Natural (Index) > Buffer.Total then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      if Buffer.Total + Extra > Max_Glyphs then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      for Cursor in reverse Natural (Index) + 1 .. Buffer.Total loop
         Local.Items (Glyph_Index (Cursor + Extra)) := Local.Items (Glyph_Index (Cursor));
      end loop;

      New_Index := Natural (Index);
      for Glyph of Glyphs loop
         Local.Items (Glyph_Index (New_Index)) :=
           (Glyph => Glyph,
            First_Source => Source.First_Source,
            Last_Source => Source.Last_Source,
            Mask => Source.Mask,
            Attachment_Parent => No_Parent);
         New_Index := New_Index + 1;
      end loop;

      Local.Total := Buffer.Total + Extra;
      Buffer := Local;
      Note (Workspace);
      return Results.Success;
   end Replace_One_With_Many;

   function Delete_Range
     (Buffer    : in out Glyph_Buffer;
      First     : Glyph_Index;
      Count     : Natural;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
   is
      Local : Glyph_Buffer := Buffer;
      First_Value : constant Natural := Natural (First);
   begin
      if not In_Range (Buffer, First_Value, Count) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      if Count = 0 then
         return Results.Success;
      end if;

      for Cursor in First_Value + Count .. Buffer.Total loop
         Local.Items (Glyph_Index (Cursor - Count)) := Local.Items (Glyph_Index (Cursor));
      end loop;

      Local.Total := Buffer.Total - Count;
      Buffer := Local;
      Note (Workspace);
      return Results.Success;
   end Delete_Range;

   function Insert_Synthetic
     (Buffer    : in out Glyph_Buffer;
      Before    : Positive;
      Glyph     : Shaping.Glyphs.Positioned_Glyph;
      Source    : Source_Index;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
   is
      Local : Glyph_Buffer := Buffer;
      Inserted : Shaping.Glyphs.Positioned_Glyph := Glyph;
   begin
      if Buffer.Total = Max_Glyphs then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      if Before > Buffer.Total + 1 then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      for Cursor in reverse Before .. Buffer.Total loop
         Local.Items (Glyph_Index (Cursor + 1)) := Local.Items (Glyph_Index (Cursor));
      end loop;

      Inserted.Flags.Synthetic := True;
      Local.Items (Glyph_Index (Before)) :=
        (Glyph => Inserted,
         First_Source => Source,
         Last_Source => Source,
         Mask => 0,
         Attachment_Parent => No_Parent);
      Local.Total := Buffer.Total + 1;
      Buffer := Local;
      Note (Workspace);
      return Results.Success;
   end Insert_Synthetic;

   function Move_Range
     (Buffer    : in out Glyph_Buffer;
      First     : Glyph_Index;
      Count     : Natural;
      Before    : Positive;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
   is
      Local : Glyph_Buffer;
      Kept : Natural := 0;
      Written : Natural := 0;
      First_Value : constant Natural := Natural (First);
      Last_Value : constant Natural := First_Value + Count - 1;
   begin
      if Count = 0 then
         return Results.Success;
      end if;

      if not In_Range (Buffer, First_Value, Count)
        or else Before > Buffer.Total - Count + 1
      then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Clear (Local);
      for Cursor in 1 .. Buffer.Total loop
         if Cursor < First_Value or else Cursor > Last_Value then
            Kept := Kept + 1;
            if Kept = Before then
               for Move_Cursor in First_Value .. Last_Value loop
                  Written := Written + 1;
                  Local.Items (Glyph_Index (Written)) := Buffer.Items (Glyph_Index (Move_Cursor));
               end loop;
            end if;

            Written := Written + 1;
            Local.Items (Glyph_Index (Written)) := Buffer.Items (Glyph_Index (Cursor));
         end if;
      end loop;

      if Before = Buffer.Total - Count + 1 then
         for Move_Cursor in First_Value .. Last_Value loop
            Written := Written + 1;
            Local.Items (Glyph_Index (Written)) := Buffer.Items (Glyph_Index (Move_Cursor));
         end loop;
      end if;

      Local.Total := Buffer.Total;
      Buffer := Local;
      Note (Workspace);
      return Results.Success;
   end Move_Range;

   function Merge_Clusters
     (Buffer    : in out Glyph_Buffer;
      First     : Glyph_Index;
      Count     : Natural;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
   is
      First_Value : constant Natural := Natural (First);
      Last_Value : constant Natural := First_Value + Count - 1;
      Cluster : Cluster_ID;
      Source_Start : Source_Index;
      Source_End : Source_Index;
   begin
      if Count = 0 then
         return Results.Success;
      end if;

      if not In_Range (Buffer, First_Value, Count) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Cluster := Buffer.Items (First).Glyph.Cluster;
      Source_Start := Buffer.Items (First).First_Source;
      Source_End := Buffer.Items (First).Last_Source;

      for Cursor in First_Value + 1 .. Last_Value loop
         if Buffer.Items (Glyph_Index (Cursor)).Glyph.Cluster < Cluster then
            Cluster := Buffer.Items (Glyph_Index (Cursor)).Glyph.Cluster;
         end if;
         if Buffer.Items (Glyph_Index (Cursor)).First_Source < Source_Start then
            Source_Start := Buffer.Items (Glyph_Index (Cursor)).First_Source;
         end if;
         if Buffer.Items (Glyph_Index (Cursor)).Last_Source > Source_End then
            Source_End := Buffer.Items (Glyph_Index (Cursor)).Last_Source;
         end if;
      end loop;

      for Cursor in First_Value .. Last_Value loop
         Buffer.Items (Glyph_Index (Cursor)).Glyph.Cluster := Cluster;
         Buffer.Items (Glyph_Index (Cursor)).First_Source := Source_Start;
         Buffer.Items (Glyph_Index (Cursor)).Last_Source := Source_End;
      end loop;

      Note (Workspace);
      return Results.Success;
   end Merge_Clusters;

   function Assign_Feature_Mask
     (Buffer    : in out Glyph_Buffer;
      First     : Glyph_Index;
      Count     : Natural;
      Mask      : Feature_Mask;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
   is
      First_Value : constant Natural := Natural (First);
   begin
      if Count = 0 then
         return Results.Success;
      end if;

      if not In_Range (Buffer, First_Value, Count) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      for Cursor in First_Value .. First_Value + Count - 1 loop
         Buffer.Items (Glyph_Index (Cursor)).Mask := Mask;
      end loop;

      Note (Workspace);
      return Results.Success;
   end Assign_Feature_Mask;

   function Adjust_Position
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      X_Advance : Position_Value;
      Y_Advance : Position_Value;
      X_Offset  : Position_Value;
      Y_Offset  : Position_Value;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
   is
      Local : Shaping.Glyphs.Positioned_Glyph;
   begin
      if Natural (Index) > Buffer.Total then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Local := Buffer.Items (Index).Glyph;
      if not Add_Position (Local.X_Advance, X_Advance, Local.X_Advance)
        or else not Add_Position (Local.Y_Advance, Y_Advance, Local.Y_Advance)
        or else not Add_Position (Local.X_Offset, X_Offset, Local.X_Offset)
        or else not Add_Position (Local.Y_Offset, Y_Offset, Local.Y_Offset)
      then
         return Results.Failure (Errors.Arithmetic_Overflow);
      end if;

      Buffer.Items (Index).Glyph := Local;
      Note (Workspace);
      return Results.Success;
   end Adjust_Position;

   function Set_Flags
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      Flags     : Shaping.Glyphs.Glyph_Flags;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
   is
   begin
      if Natural (Index) > Buffer.Total then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Buffer.Items (Index).Glyph.Flags := Flags;
      Note (Workspace);
      return Results.Success;
   end Set_Flags;

   function Set_Attachment_Parent
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      Parent    : Natural;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
   is
   begin
      if Natural (Index) > Buffer.Total
        or else Parent > Buffer.Total
        or else Parent = Natural (Index)
      then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Buffer.Items (Index).Attachment_Parent := Parent;
      Note (Workspace);
      return Results.Success;
   end Set_Attachment_Parent;
end Shaping.Internal.Glyph_Buffers;
