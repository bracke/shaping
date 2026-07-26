with Shaping.Errors;
with Shaping.Internal.OpenType_Checksums;

package body Shaping.Internal.SFNT is
   use type Interfaces.Unsigned_32;
   use type Interfaces.Unsigned_64;

   SFNT_Header_Size : constant Shaping.Byte_Count := 12;
   Table_Record_Size : constant Shaping.Byte_Count := 16;
   Collection_Header_Size : constant Shaping.Byte_Count := 12;

   Signature_TrueType : constant Interfaces.Unsigned_32 := 16#0001_0000#;
   Signature_OTTO : constant Interfaces.Unsigned_32 := 16#4F54_544F#;
   Signature_True : constant Interfaces.Unsigned_32 := 16#7472_7565#;
   Signature_Typ1 : constant Interfaces.Unsigned_32 := 16#7479_7031#;
   Signature_TTCF : constant Interfaces.Unsigned_32 := 16#7474_6366#;
   Tag_Head : constant Interfaces.Unsigned_32 := 16#6865_6164#;

   function Failure return Results.Status;

   function Read_U16
     (View   : Byte_Views.Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Natural) return Results.Status;

   function Read_U32
     (View   : Byte_Views.Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Interfaces.Unsigned_32) return Results.Status;

   function Add
     (Left, Right : Shaping.Byte_Count;
      Value       : out Shaping.Byte_Count) return Boolean;

   function Directory_Size
     (Table_Count : Natural;
      Value       : out Shaping.Byte_Count) return Boolean;

   function Table_Record_Offset
     (Face_Offset : Shaping.Byte_Count;
      Index       : Natural;
      Value       : out Shaping.Byte_Count) return Boolean;

   function Table_Tag
     (View   : Byte_Views.Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Interfaces.Unsigned_32) return Results.Status;

   function Table_Data_Range
     (View          : Byte_Views.Byte_View;
      Record_Offset : Shaping.Byte_Count;
      Data_Offset   : out Shaping.Byte_Count;
      Data_Length   : out Shaping.Byte_Count) return Results.Status;

   function Table_Checksum
     (View          : Byte_Views.Byte_View;
      Record_Offset : Shaping.Byte_Count;
      Value         : out Interfaces.Unsigned_32) return Results.Status;

   function Face_Offset
     (View   : Byte_Views.Byte_View;
      Face   : Shaping.Face_Index;
      Offset : out Shaping.Byte_Count) return Results.Status;

   function Ranges_Overlap
     (Left_Offset, Left_Length   : Shaping.Byte_Count;
      Right_Offset, Right_Length : Shaping.Byte_Count) return Boolean;

   function Validate_Face
     (View              : Byte_Views.Byte_View;
      Face_Offset       : Shaping.Byte_Count;
      First_Table_Count : out Natural) return Results.Status;

   function Validate_Collection
     (View              : Byte_Views.Byte_View;
      Format            : out Containers.Container_Format;
      Face_Count        : out Natural;
      First_Table_Count : out Natural) return Results.Status;

   function Failure return Results.Status is
   begin
      return Results.Failure (Errors.Malformed_Font);
   end Failure;

   function Read_U16
     (View   : Byte_Views.Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Natural) return Results.Status
   is
   begin
      return Byte_Views.Read_U16_BE (View, Offset, Value);
   end Read_U16;

   function Read_U32
     (View   : Byte_Views.Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Interfaces.Unsigned_32) return Results.Status
   is
   begin
      return Byte_Views.Read_U32_BE (View, Offset, Value);
   end Read_U32;

   function Add
     (Left, Right : Shaping.Byte_Count;
      Value       : out Shaping.Byte_Count) return Boolean
   is
      Wide : constant Interfaces.Unsigned_64 :=
        Interfaces.Unsigned_64 (Left) + Interfaces.Unsigned_64 (Right);
   begin
      if Wide > Interfaces.Unsigned_64 (Shaping.Byte_Count'Last) then
         Value := 0;
         return False;
      end if;

      Value := Shaping.Byte_Count (Wide);
      return True;
   end Add;

   function Directory_Size
     (Table_Count : Natural;
      Value       : out Shaping.Byte_Count) return Boolean
   is
      Wide : constant Interfaces.Unsigned_64 :=
        Interfaces.Unsigned_64 (SFNT_Header_Size)
        + Interfaces.Unsigned_64 (Table_Count)
        * Interfaces.Unsigned_64 (Table_Record_Size);
   begin
      if Wide > Interfaces.Unsigned_64 (Shaping.Byte_Count'Last) then
         Value := 0;
         return False;
      end if;

      Value := Shaping.Byte_Count (Wide);
      return True;
   end Directory_Size;

   function Table_Record_Offset
     (Face_Offset : Shaping.Byte_Count;
      Index       : Natural;
      Value       : out Shaping.Byte_Count) return Boolean
   is
      Relative : constant Interfaces.Unsigned_64 :=
        Interfaces.Unsigned_64 (SFNT_Header_Size)
        + Interfaces.Unsigned_64 (Index)
        * Interfaces.Unsigned_64 (Table_Record_Size);
      Wide : constant Interfaces.Unsigned_64 :=
        Interfaces.Unsigned_64 (Face_Offset) + Relative;
   begin
      if Wide > Interfaces.Unsigned_64 (Shaping.Byte_Count'Last) then
         Value := 0;
         return False;
      end if;

      Value := Shaping.Byte_Count (Wide);
      return True;
   end Table_Record_Offset;

   function Table_Tag
     (View   : Byte_Views.Byte_View;
      Offset : Shaping.Byte_Count;
      Value  : out Interfaces.Unsigned_32) return Results.Status
   is
   begin
      return Read_U32 (View, Offset, Value);
   end Table_Tag;

   function Table_Data_Range
     (View         : Byte_Views.Byte_View;
      Record_Offset : Shaping.Byte_Count;
      Data_Offset   : out Shaping.Byte_Count;
      Data_Length   : out Shaping.Byte_Count) return Results.Status
   is
      Raw_Offset : Interfaces.Unsigned_32;
      Raw_Length : Interfaces.Unsigned_32;
      End_Offset : Shaping.Byte_Count;
      Status : Results.Status;
   begin
      Status := Read_U32 (View, Record_Offset + 8, Raw_Offset);
      if not Results.Is_Success (Status) then
         Data_Offset := 0;
         Data_Length := 0;
         return Status;
      end if;

      Status := Read_U32 (View, Record_Offset + 12, Raw_Length);
      if not Results.Is_Success (Status) then
         Data_Offset := 0;
         Data_Length := 0;
         return Status;
      end if;

      Data_Offset := Shaping.Byte_Count (Raw_Offset);
      Data_Length := Shaping.Byte_Count (Raw_Length);

      if not Add (Data_Offset, Data_Length, End_Offset) then
         return Failure;
      end if;

      if not Byte_Views.Has_Bytes (View, Data_Offset, Data_Length) then
         return Failure;
      end if;

      return Results.Success;
   end Table_Data_Range;

   function Table_Checksum
     (View          : Byte_Views.Byte_View;
      Record_Offset : Shaping.Byte_Count;
      Value         : out Interfaces.Unsigned_32) return Results.Status
   is
   begin
      return Read_U32 (View, Record_Offset + 4, Value);
   end Table_Checksum;

   function Face_Offset
     (View   : Byte_Views.Byte_View;
      Face   : Shaping.Face_Index;
      Offset : out Shaping.Byte_Count) return Results.Status
   is
      Signature : Interfaces.Unsigned_32;
      Raw_Count : Interfaces.Unsigned_32;
      Raw_Offset : Interfaces.Unsigned_32;
      Status : Results.Status;
   begin
      Offset := 0;

      Status := Read_U32 (View, 0, Signature);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Signature /= Signature_TTCF then
         if Face = 0 then
            Offset := 0;
            return Results.Success;
         end if;

         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Status := Read_U32 (View, 8, Raw_Count);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Interfaces.Unsigned_32 (Face) >= Raw_Count then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Status :=
        Read_U32
          (View,
           Collection_Header_Size + Shaping.Byte_Count (Face) * 4,
           Raw_Offset);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Offset := Shaping.Byte_Count (Raw_Offset);
      return Results.Success;
   end Face_Offset;

   function Ranges_Overlap
     (Left_Offset, Left_Length   : Shaping.Byte_Count;
      Right_Offset, Right_Length : Shaping.Byte_Count) return Boolean
   is
      Left_End : Shaping.Byte_Count;
      Right_End : Shaping.Byte_Count;
      Left_OK : constant Boolean := Add (Left_Offset, Left_Length, Left_End);
      Right_OK : constant Boolean := Add (Right_Offset, Right_Length, Right_End);
   begin
      if not Left_OK or else not Right_OK then
         return True;
      end if;

      return Left_Length /= 0
        and then Right_Length /= 0
        and then Left_Offset < Right_End
        and then Right_Offset < Left_End;
   end Ranges_Overlap;

   function Validate_Face
     (View              : Byte_Views.Byte_View;
      Face_Offset       : Shaping.Byte_Count;
      First_Table_Count : out Natural) return Results.Status
   is
      Signature : Interfaces.Unsigned_32;
      Table_Count : Natural;
      Header_End : Shaping.Byte_Count;
      Status : Results.Status;
   begin
      First_Table_Count := 0;

      if not Byte_Views.Has_Bytes (View, Face_Offset, SFNT_Header_Size) then
         return Failure;
      end if;

      Status := Read_U32 (View, Face_Offset, Signature);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Signature not in Signature_TrueType | Signature_OTTO | Signature_True | Signature_Typ1 then
         return Failure;
      end if;

      Status := Read_U16 (View, Face_Offset + 4, Table_Count);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Table_Count = 0 then
         return Failure;
      end if;

      if not Directory_Size (Table_Count, Header_End) then
         return Failure;
      end if;

      if not Byte_Views.Has_Bytes (View, Face_Offset, Header_End) then
         return Failure;
      end if;

      for Left in 0 .. Table_Count - 1 loop
         declare
            Left_Record : Shaping.Byte_Count;
            Left_Tag : Interfaces.Unsigned_32;
            Left_Offset : Shaping.Byte_Count;
            Left_Length : Shaping.Byte_Count;
            Stored_Checksum : Interfaces.Unsigned_32;
            Computed_Checksum : Interfaces.Unsigned_32;
         begin
            if not Table_Record_Offset (Face_Offset, Left, Left_Record) then
               return Failure;
            end if;

            Status := Table_Tag (View, Left_Record, Left_Tag);
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Status := Table_Data_Range (View, Left_Record, Left_Offset, Left_Length);
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Status := Table_Checksum (View, Left_Record, Stored_Checksum);
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Status :=
              OpenType_Checksums.Table_Checksum
                (View => View,
                 Offset => Left_Offset,
                 Length => Left_Length,
                 Value => Computed_Checksum);
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            if Left_Tag /= Tag_Head and then Stored_Checksum /= Computed_Checksum then
               return Failure;
            end if;

            for Right in Left + 1 .. Table_Count - 1 loop
               declare
                  Right_Record : Shaping.Byte_Count;
                  Right_Tag : Interfaces.Unsigned_32;
                  Right_Offset : Shaping.Byte_Count;
                  Right_Length : Shaping.Byte_Count;
               begin
                  if not Table_Record_Offset (Face_Offset, Right, Right_Record) then
                     return Failure;
                  end if;

                  Status := Table_Tag (View, Right_Record, Right_Tag);
                  if not Results.Is_Success (Status) then
                     return Status;
                  end if;

                  if Right_Tag = Left_Tag then
                     return Failure;
                  end if;

                  Status := Table_Data_Range (View, Right_Record, Right_Offset, Right_Length);
                  if not Results.Is_Success (Status) then
                     return Status;
                  end if;

                  if Ranges_Overlap (Left_Offset, Left_Length, Right_Offset, Right_Length) then
                     return Failure;
                  end if;
               end;
            end loop;
         end;
      end loop;

      First_Table_Count := Table_Count;
      return Results.Success;
   end Validate_Face;

   function Validate_Collection
     (View              : Byte_Views.Byte_View;
      Format            : out Containers.Container_Format;
      Face_Count        : out Natural;
      First_Table_Count : out Natural) return Results.Status
   is
      Version : Interfaces.Unsigned_32;
      Raw_Count : Interfaces.Unsigned_32;
      Face_Offset : Interfaces.Unsigned_32;
      Status : Results.Status;
      Count : Natural;
   begin
      Format := Containers.TTC_Format;
      Face_Count := 0;
      First_Table_Count := 0;

      if not Byte_Views.Has_Bytes (View, 0, Collection_Header_Size) then
         return Failure;
      end if;

      Status := Read_U32 (View, 4, Version);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Version not in 16#0001_0000# | 16#0002_0000# then
         return Failure;
      end if;

      Status := Read_U32 (View, 8, Raw_Count);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Raw_Count = 0 or else Raw_Count > Interfaces.Unsigned_32 (Natural'Last) then
         return Failure;
      end if;

      Count := Natural (Raw_Count);
      if not Byte_Views.Has_Bytes
        (View, Collection_Header_Size, Shaping.Byte_Count (Count) * 4)
      then
         return Failure;
      end if;

      for Index in 0 .. Count - 1 loop
         Status := Read_U32
           (View,
            Collection_Header_Size + Shaping.Byte_Count (Index) * 4,
            Face_Offset);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         for Previous in 0 .. Index - 1 loop
            declare
               Previous_Offset : Interfaces.Unsigned_32;
            begin
               Status := Read_U32
                 (View,
                  Collection_Header_Size + Shaping.Byte_Count (Previous) * 4,
                  Previous_Offset);
               if not Results.Is_Success (Status) then
                  return Status;
               end if;

               if Previous_Offset = Face_Offset then
                  return Failure;
               end if;
            end;
         end loop;

         Status := Validate_Face
           (View,
            Shaping.Byte_Count (Face_Offset),
            First_Table_Count);
         if not Results.Is_Success (Status) then
            return Status;
         end if;
      end loop;

      Face_Count := Count;
      return Results.Success;
   end Validate_Collection;

   function Validate_Container
     (View              : Byte_Views.Byte_View;
      Format            : out Containers.Container_Format;
      Face_Count        : out Natural;
      First_Table_Count : out Natural) return Results.Status
   is
      Signature : Interfaces.Unsigned_32;
      Status : Results.Status;
   begin
      Format := Containers.SFNT_Format;
      Face_Count := 0;
      First_Table_Count := 0;

      Status := Read_U32 (View, 0, Signature);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Signature = Signature_TTCF then
         return Validate_Collection (View, Format, Face_Count, First_Table_Count);
      end if;

      Status := Validate_Face (View, 0, First_Table_Count);
      if Results.Is_Success (Status) then
         Face_Count := 1;
         Format := Containers.SFNT_Format;
      end if;

      return Status;
   end Validate_Container;

   function Table_Count
     (View  : Byte_Views.Byte_View;
      Face  : Shaping.Face_Index;
      Count : out Natural) return Results.Status
   is
      Offset : Shaping.Byte_Count;
      Status : Results.Status;
   begin
      Count := 0;
      Status := Face_Offset (View, Face, Offset);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      return Read_U16 (View, Offset + 4, Count);
   end Table_Count;

   function Table_Record
     (View   : Byte_Views.Byte_View;
      Face   : Shaping.Face_Index;
      Index  : Positive;
      Info   : out Table_Directory_Record) return Results.Status
   is
      Count : Natural;
      Face_Start : Shaping.Byte_Count;
      Record_Start : Shaping.Byte_Count;
      Status : Results.Status;
   begin
      Info := (Tag => 0, Checksum => 0, Offset => 0, Length => 0);

      Status := Face_Offset (View, Face, Face_Start);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Table_Count (View, Face, Count);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Index > Count then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      if not Table_Record_Offset (Face_Start, Index - 1, Record_Start) then
         return Failure;
      end if;

      Status := Table_Tag (View, Record_Start, Info.Tag);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Table_Checksum (View, Record_Start, Info.Checksum);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      return Table_Data_Range (View, Record_Start, Info.Offset, Info.Length);
   end Table_Record;

   function Find_Table
     (View   : Byte_Views.Byte_View;
      Face   : Shaping.Face_Index;
      Tag    : Interfaces.Unsigned_32;
      Info   : out Table_Directory_Record) return Results.Status
   is
      Count : Natural;
      Status : Results.Status;
   begin
      Info := (Tag => 0, Checksum => 0, Offset => 0, Length => 0);

      Status := Table_Count (View, Face, Count);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      for Index in 1 .. Count loop
         Status := Table_Record (View, Face, Index, Info);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         if Info.Tag = Tag then
            return Results.Success;
         end if;
      end loop;

      Info := (Tag => 0, Checksum => 0, Offset => 0, Length => 0);
      return Results.Failure (Errors.Invalid_Argument);
   end Find_Table;

end Shaping.Internal.SFNT;
