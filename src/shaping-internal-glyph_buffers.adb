with Interfaces;
with Shaping.Errors;

package body Shaping.Internal.Glyph_Buffers
  with SPARK_Mode
is
   function In_Range
     (Buffer : Glyph_Buffer;
      First  : Positive;
      Count  : Natural) return Boolean;

   procedure Note (Workspace : in out Shaping.Buffers.Shape_Workspace);

   procedure Add_Position_Checked
     (Left   : Position_Value;
      Right  : Position_Value;
      Result : out Position_Value;
      Success : out Boolean);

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

   procedure Add_Position_Checked
     (Left   : Position_Value;
      Right  : Position_Value;
      Result : out Position_Value;
      Success : out Boolean)
   is
      use type Interfaces.Integer_64;

      Sum : constant Interfaces.Integer_64 :=
        Interfaces.Integer_64 (Left) + Interfaces.Integer_64 (Right);
   begin
      if Sum < Interfaces.Integer_64 (Position_Value'First)
        or else Sum > Interfaces.Integer_64 (Position_Value'Last)
      then
         Result := 0;
         Success := False;
         return;
      end if;

      Result := Position_Value (Sum);
      Success := True;
   end Add_Position_Checked;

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
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Append_Checked
        (Buffer       => Buffer,
         Glyph        => Glyph,
         First_Source => First_Source,
         Last_Source  => Last_Source,
         Workspace    => Workspace,
         Status       => Status);
      return Status;
   end Append;

   procedure Append_Checked
     (Buffer       : in out Glyph_Buffer;
      Glyph        : Shaping.Glyphs.Positioned_Glyph;
      First_Source : Source_Index;
      Last_Source  : Source_Index;
      Workspace    : in out Shaping.Buffers.Shape_Workspace;
      Status       : out Results.Status)
   is
      Next : Natural;
   begin
      if Buffer.Total = Max_Glyphs then
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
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
      Status := Results.Success;
   end Append_Checked;

   function Replace_One
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      Glyph     : Shaping.Glyphs.Positioned_Glyph;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Replace_One_Checked
        (Buffer    => Buffer,
         Index     => Index,
         Glyph     => Glyph,
         Workspace => Workspace,
         Status    => Status);
      return Status;
   end Replace_One;

   procedure Replace_One_Checked
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      Glyph     : Shaping.Glyphs.Positioned_Glyph;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status)
   is
   begin
      if Natural (Index) > Buffer.Total then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      Buffer.Items (Index).Glyph := Glyph;
      Note (Workspace);
      Status := Results.Success;
   end Replace_One_Checked;

   function Replace_One_With_Many
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      Glyphs    : Glyph_Run;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Replace_One_With_Many_Checked
        (Buffer    => Buffer,
         Index     => Index,
         Glyphs    => Glyphs,
         Workspace => Workspace,
         Status    => Status);
      return Status;
   end Replace_One_With_Many;

   procedure Replace_One_With_Many_Checked
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      Glyphs    : Glyph_Run;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status)
   is
      Local : Glyph_Buffer := Buffer;
      Extra : constant Natural := Glyphs'Length - 1;
      Source : constant Glyph_Record := Buffer.Items (Index);
      New_Index : Natural;
   begin
      if Natural (Index) > Buffer.Total then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      if Buffer.Total + Extra > Max_Glyphs then
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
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
      Status := Results.Success;
   end Replace_One_With_Many_Checked;

   function Delete_Range
     (Buffer    : in out Glyph_Buffer;
      First     : Glyph_Index;
      Count     : Natural;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Delete_Range_Checked
        (Buffer    => Buffer,
         First     => First,
         Count     => Count,
         Workspace => Workspace,
         Status    => Status);
      return Status;
   end Delete_Range;

   procedure Delete_Range_Checked
     (Buffer    : in out Glyph_Buffer;
      First     : Glyph_Index;
      Count     : Natural;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status)
   is
      Local : Glyph_Buffer := Buffer;
      First_Value : constant Natural := Natural (First);
   begin
      if not In_Range (Buffer, First_Value, Count) then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      if Count = 0 then
         Status := Results.Success;
         return;
      end if;

      for Cursor in First_Value + Count .. Buffer.Total loop
         Local.Items (Glyph_Index (Cursor - Count)) := Local.Items (Glyph_Index (Cursor));
      end loop;

      Local.Total := Buffer.Total - Count;
      Buffer := Local;
      Note (Workspace);
      Status := Results.Success;
   end Delete_Range_Checked;

   function Insert_Synthetic
     (Buffer    : in out Glyph_Buffer;
      Before    : Positive;
      Glyph     : Shaping.Glyphs.Positioned_Glyph;
      Source    : Source_Index;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Insert_Synthetic_Checked
        (Buffer    => Buffer,
         Before    => Before,
         Glyph     => Glyph,
         Source    => Source,
         Workspace => Workspace,
         Status    => Status);
      return Status;
   end Insert_Synthetic;

   procedure Insert_Synthetic_Checked
     (Buffer    : in out Glyph_Buffer;
      Before    : Positive;
      Glyph     : Shaping.Glyphs.Positioned_Glyph;
      Source    : Source_Index;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status)
   is
      Local : Glyph_Buffer := Buffer;
      Inserted : Shaping.Glyphs.Positioned_Glyph := Glyph;
   begin
      if Buffer.Total = Max_Glyphs then
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      if Before > Buffer.Total + 1 then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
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
      Status := Results.Success;
   end Insert_Synthetic_Checked;

   function Move_Range
     (Buffer    : in out Glyph_Buffer;
      First     : Glyph_Index;
      Count     : Natural;
      Before    : Positive;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Move_Range_Checked
        (Buffer    => Buffer,
         First     => First,
         Count     => Count,
         Before    => Before,
         Workspace => Workspace,
         Status    => Status);
      return Status;
   end Move_Range;

   procedure Move_Range_Checked
     (Buffer    : in out Glyph_Buffer;
      First     : Glyph_Index;
      Count     : Natural;
      Before    : Positive;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status)
   is
      Local : Glyph_Buffer;
      Kept : Natural := 0;
      Written : Natural := 0;
      First_Value : constant Natural := Natural (First);
      Last_Value : constant Natural := First_Value + Count - 1;
   begin
      if Count = 0 then
         Status := Results.Success;
         return;
      end if;

      if not In_Range (Buffer, First_Value, Count)
        or else Before > Buffer.Total - Count + 1
      then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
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
      Status := Results.Success;
   end Move_Range_Checked;

   function Merge_Clusters
     (Buffer    : in out Glyph_Buffer;
      First     : Glyph_Index;
      Count     : Natural;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Merge_Clusters_Checked
        (Buffer    => Buffer,
         First     => First,
         Count     => Count,
         Workspace => Workspace,
         Status    => Status);
      return Status;
   end Merge_Clusters;

   procedure Merge_Clusters_Checked
     (Buffer    : in out Glyph_Buffer;
      First     : Glyph_Index;
      Count     : Natural;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status)
   is
      First_Value : constant Natural := Natural (First);
      Last_Value : constant Natural := First_Value + Count - 1;
      Cluster : Cluster_ID;
      Source_Start : Source_Index;
      Source_End : Source_Index;
   begin
      if Count = 0 then
         Status := Results.Success;
         return;
      end if;

      if not In_Range (Buffer, First_Value, Count) then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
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
      Status := Results.Success;
   end Merge_Clusters_Checked;

   function Assign_Feature_Mask
     (Buffer    : in out Glyph_Buffer;
      First     : Glyph_Index;
      Count     : Natural;
      Mask      : Feature_Mask;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Assign_Feature_Mask_Checked
        (Buffer    => Buffer,
         First     => First,
         Count     => Count,
         Mask      => Mask,
         Workspace => Workspace,
         Status    => Status);
      return Status;
   end Assign_Feature_Mask;

   procedure Assign_Feature_Mask_Checked
     (Buffer    : in out Glyph_Buffer;
      First     : Glyph_Index;
      Count     : Natural;
      Mask      : Feature_Mask;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status)
   is
      First_Value : constant Natural := Natural (First);
   begin
      if Count = 0 then
         Status := Results.Success;
         return;
      end if;

      if not In_Range (Buffer, First_Value, Count) then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      for Cursor in First_Value .. First_Value + Count - 1 loop
         Buffer.Items (Glyph_Index (Cursor)).Mask := Mask;
      end loop;

      Note (Workspace);
      Status := Results.Success;
   end Assign_Feature_Mask_Checked;

   function Adjust_Position
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      X_Advance : Position_Value;
      Y_Advance : Position_Value;
      X_Offset  : Position_Value;
      Y_Offset  : Position_Value;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Adjust_Position_Checked
        (Buffer    => Buffer,
         Index     => Index,
         X_Advance => X_Advance,
         Y_Advance => Y_Advance,
         X_Offset  => X_Offset,
         Y_Offset  => Y_Offset,
         Workspace => Workspace,
         Status    => Status);
      return Status;
   end Adjust_Position;

   procedure Adjust_Position_Checked
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      X_Advance : Position_Value;
      Y_Advance : Position_Value;
      X_Offset  : Position_Value;
      Y_Offset  : Position_Value;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status)
   is
      Local : Shaping.Glyphs.Positioned_Glyph;
      Addition_OK : Boolean;
   begin
      if Natural (Index) > Buffer.Total then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      Local := Buffer.Items (Index).Glyph;

      Add_Position_Checked (Local.X_Advance, X_Advance, Local.X_Advance, Addition_OK);
      if not Addition_OK then
         Status := Results.Failure (Errors.Arithmetic_Overflow);
         return;
      end if;

      Add_Position_Checked (Local.Y_Advance, Y_Advance, Local.Y_Advance, Addition_OK);
      if not Addition_OK then
         Status := Results.Failure (Errors.Arithmetic_Overflow);
         return;
      end if;

      Add_Position_Checked (Local.X_Offset, X_Offset, Local.X_Offset, Addition_OK);
      if not Addition_OK then
         Status := Results.Failure (Errors.Arithmetic_Overflow);
         return;
      end if;

      Add_Position_Checked (Local.Y_Offset, Y_Offset, Local.Y_Offset, Addition_OK);
      if not Addition_OK then
         Status := Results.Failure (Errors.Arithmetic_Overflow);
         return;
      end if;

      Buffer.Items (Index).Glyph := Local;
      Note (Workspace);
      Status := Results.Success;
   end Adjust_Position_Checked;

   function Set_Flags
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      Flags     : Shaping.Glyphs.Glyph_Flags;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Set_Flags_Checked
        (Buffer    => Buffer,
         Index     => Index,
         Flags     => Flags,
         Workspace => Workspace,
         Status    => Status);
      return Status;
   end Set_Flags;

   procedure Set_Flags_Checked
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      Flags     : Shaping.Glyphs.Glyph_Flags;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status)
   is
   begin
      if Natural (Index) > Buffer.Total then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      Buffer.Items (Index).Glyph.Flags := Flags;
      Note (Workspace);
      Status := Results.Success;
   end Set_Flags_Checked;

   function Set_Attachment_Parent
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      Parent    : Natural;
      Workspace : in out Shaping.Buffers.Shape_Workspace) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Set_Attachment_Parent_Checked
        (Buffer    => Buffer,
         Index     => Index,
         Parent    => Parent,
         Workspace => Workspace,
         Status    => Status);
      return Status;
   end Set_Attachment_Parent;

   procedure Set_Attachment_Parent_Checked
     (Buffer    : in out Glyph_Buffer;
      Index     : Glyph_Index;
      Parent    : Natural;
      Workspace : in out Shaping.Buffers.Shape_Workspace;
      Status    : out Results.Status)
   is
   begin
      if Natural (Index) > Buffer.Total
        or else Parent > Buffer.Total
        or else Parent = Natural (Index)
      then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      Buffer.Items (Index).Attachment_Parent := Parent;
      Note (Workspace);
      Status := Results.Success;
   end Set_Attachment_Parent_Checked;
end Shaping.Internal.Glyph_Buffers;
