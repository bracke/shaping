with Shaping.Errors;
with Shaping.Internal.OpenType_Checksums;

package body Shaping.Internal.SFNT is
   use type Interfaces.Unsigned_32;
   use type Interfaces.Unsigned_64;

   SFNT_Header_Size : constant Shaping.Byte_Count := 12;
   Table_Record_Size : constant Shaping.Byte_Count := 16;
   Collection_Header_Size : constant Shaping.Byte_Count := 12;
   WOFF_Header_Size : constant Shaping.Byte_Count := 44;
   WOFF_Record_Size : constant Shaping.Byte_Count := 20;
   WOFF2_Header_Size : constant Shaping.Byte_Count := 48;

   Signature_TrueType : constant Interfaces.Unsigned_32 := 16#0001_0000#;
   Signature_OTTO : constant Interfaces.Unsigned_32 := 16#4F54_544F#;
   Signature_True : constant Interfaces.Unsigned_32 := 16#7472_7565#;
   Signature_Typ1 : constant Interfaces.Unsigned_32 := 16#7479_7031#;
   Signature_TTCF : constant Interfaces.Unsigned_32 := 16#7474_6366#;
   Signature_WOFF : constant Interfaces.Unsigned_32 := 16#774F_4646#;
   Signature_WOFF2 : constant Interfaces.Unsigned_32 := 16#774F_4632#;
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

   function Validate_WOFF
     (View              : Byte_Views.Byte_View;
      Face_Count        : out Natural;
      First_Table_Count : out Natural) return Results.Status;

   function Validate_WOFF2
     (View              : Byte_Views.Byte_View;
      Face_Count        : out Natural;
      First_Table_Count : out Natural) return Results.Status;

   function WOFF_Record_Offset
     (Index : Natural;
      Value : out Shaping.Byte_Count) return Boolean;

   function WOFF_Table_Record
     (View  : Byte_Views.Byte_View;
      Index : Positive;
      Info  : out Table_Directory_Record) return Results.Status;

   function WOFF2_Directory_Start
     (View  : Byte_Views.Byte_View;
      Start : out Shaping.Byte_Count;
      Count : out Natural) return Results.Status;

   function WOFF2_Table_Record
     (View  : Byte_Views.Byte_View;
      Index : Positive;
      Info  : out Table_Directory_Record) return Results.Status;

   function WOFF2_Directory_End
     (View  : Byte_Views.Byte_View;
      Value : out Shaping.Byte_Count) return Results.Status;

   function Read_Base_128
     (View   : Byte_Views.Byte_View;
      Offset : in out Shaping.Byte_Count;
      Limit  : Shaping.Byte_Count;
      Value  : out Interfaces.Unsigned_32) return Results.Status;

   function WOFF2_Known_Tag
     (Index : Natural;
      Tag   : out Interfaces.Unsigned_32) return Boolean;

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

   function WOFF_Record_Offset
     (Index : Natural;
      Value : out Shaping.Byte_Count) return Boolean
   is
      Wide : constant Interfaces.Unsigned_64 :=
        Interfaces.Unsigned_64 (WOFF_Header_Size)
        + Interfaces.Unsigned_64 (Index) * Interfaces.Unsigned_64 (WOFF_Record_Size);
   begin
      if Wide > Interfaces.Unsigned_64 (Shaping.Byte_Count'Last) then
         Value := 0;
         return False;
      end if;

      Value := Shaping.Byte_Count (Wide);
      return True;
   end WOFF_Record_Offset;

   function WOFF_Table_Record
     (View  : Byte_Views.Byte_View;
      Index : Positive;
      Info  : out Table_Directory_Record) return Results.Status
   is
      Count : Natural;
      Record_Offset : Shaping.Byte_Count;
      Comp_Length : Interfaces.Unsigned_32;
      Orig_Length : Interfaces.Unsigned_32;
      Raw_Offset : Interfaces.Unsigned_32;
      Status : Results.Status;
   begin
      Info :=
        (Tag => 0,
         Checksum => 0,
         Offset => 0,
         Length => 0,
         Original_Length => 0,
         Transformed_Length => 0,
         Transform_Version => 0);
      Status := Read_U16 (View, 12, Count);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Index > Count or else not WOFF_Record_Offset (Index - 1, Record_Offset) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Status := Read_U32 (View, Record_Offset, Info.Tag);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, Record_Offset + 4, Raw_Offset);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, Record_Offset + 8, Comp_Length);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, Record_Offset + 12, Orig_Length);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, Record_Offset + 16, Info.Checksum);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Comp_Length > Orig_Length then
         return Failure;
      end if;

      Info.Offset := Shaping.Byte_Count (Raw_Offset);
      Info.Length := Shaping.Byte_Count (Comp_Length);
      Info.Original_Length := Shaping.Byte_Count (Orig_Length);
      Info.Transformed_Length := Info.Length;
      Info.Transform_Version := 0;
      if not Byte_Views.Has_Bytes (View, Info.Offset, Info.Length) then
         return Failure;
      end if;

      return Results.Success;
   end WOFF_Table_Record;

   function Validate_WOFF
     (View              : Byte_Views.Byte_View;
      Face_Count        : out Natural;
      First_Table_Count : out Natural) return Results.Status
   is
      Signature : Interfaces.Unsigned_32;
      Flavor : Interfaces.Unsigned_32;
      Declared_Length : Interfaces.Unsigned_32;
      Total_SFNT_Size : Interfaces.Unsigned_32;
      Table_Count_Value : Natural;
      Directory_End : Shaping.Byte_Count;
      Meta_Offset : Interfaces.Unsigned_32;
      Meta_Length : Interfaces.Unsigned_32;
      Meta_Orig_Length : Interfaces.Unsigned_32;
      Private_Offset : Interfaces.Unsigned_32;
      Private_Length : Interfaces.Unsigned_32;
      Status : Results.Status;
   begin
      Face_Count := 0;
      First_Table_Count := 0;
      if not Byte_Views.Has_Bytes (View, 0, WOFF_Header_Size) then
         return Failure;
      end if;

      Status := Read_U32 (View, 0, Signature);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, 4, Flavor);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, 8, Declared_Length);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U16 (View, 12, Table_Count_Value);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, 16, Total_SFNT_Size);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, 24, Meta_Offset);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, 28, Meta_Length);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, 32, Meta_Orig_Length);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, 36, Private_Offset);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, 40, Private_Length);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Signature /= Signature_WOFF
        or else Flavor not in Signature_TrueType | Signature_OTTO | Signature_True | Signature_Typ1
        or else Declared_Length /= Interfaces.Unsigned_32 (Byte_Views.Length (View))
        or else Table_Count_Value = 0
        or else Total_SFNT_Size < Interfaces.Unsigned_32 (SFNT_Header_Size)
        or else Meta_Length > Meta_Orig_Length
      then
         return Failure;
      end if;

      if not Add
        (WOFF_Header_Size,
         Shaping.Byte_Count (Table_Count_Value) * WOFF_Record_Size,
         Directory_End)
        or else not Byte_Views.Has_Bytes (View, 0, Directory_End)
      then
         return Failure;
      end if;

      if Meta_Length /= 0
        and then not Byte_Views.Has_Bytes
          (View, Shaping.Byte_Count (Meta_Offset), Shaping.Byte_Count (Meta_Length))
      then
         return Failure;
      end if;

      if Private_Length /= 0
        and then not Byte_Views.Has_Bytes
          (View, Shaping.Byte_Count (Private_Offset), Shaping.Byte_Count (Private_Length))
      then
         return Failure;
      end if;

      for Left in 1 .. Table_Count_Value loop
         declare
            Left_Info : Table_Directory_Record;
            Right_Info : Table_Directory_Record;
         begin
            Status := WOFF_Table_Record (View, Left, Left_Info);
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            for Right in Left + 1 .. Table_Count_Value loop
               Status := WOFF_Table_Record (View, Right, Right_Info);
               if not Results.Is_Success (Status) then
                  return Status;
               end if;

               if Left_Info.Tag = Right_Info.Tag
                 or else Ranges_Overlap
                   (Left_Info.Offset, Left_Info.Length, Right_Info.Offset, Right_Info.Length)
               then
                  return Failure;
               end if;
            end loop;
         end;
      end loop;

      Face_Count := 1;
      First_Table_Count := Table_Count_Value;
      return Results.Success;
   end Validate_WOFF;

   function WOFF2_Known_Tag
     (Index : Natural;
      Tag   : out Interfaces.Unsigned_32) return Boolean
   is
      Tags : constant array (Natural range 0 .. 62) of Interfaces.Unsigned_32 :=
        [16#636D_6170#, 16#6865_6164#, 16#6868_6561#, 16#686D_7478#,
         16#6D61_7870#, 16#6E61_6D65#, 16#4F53_2F32#, 16#706F_7374#,
         16#6376_7420#, 16#6670_676D#, 16#676C_7966#, 16#6C6F_6361#,
         16#7072_6570#, 16#4346_4620#, 16#564F_5247#, 16#4542_4454#,
         16#4542_4C43#, 16#6761_7370#, 16#6864_6D78#, 16#6B65_726E#,
         16#4C54_5348#, 16#5043_4C54#, 16#5644_4D58#, 16#7668_6561#,
         16#766D_7478#, 16#4241_5345#, 16#4744_4546#, 16#4750_4F53#,
         16#4753_5542#, 16#4542_5343#, 16#4A53_5446#, 16#4D41_5448#,
         16#4342_4454#, 16#4342_4C43#, 16#434F_4C52#, 16#4350_414C#,
         16#5356_4720#, 16#7362_6978#, 16#6163_6E74#, 16#6176_6172#,
         16#6264_6174#, 16#626C_6F63#, 16#6273_6C6E#, 16#6376_6172#,
         16#6664_7363#, 16#6665_6174#, 16#666D_7478#, 16#6676_6172#,
         16#676C_6F63#, 16#6776_6172#, 16#6861_6C74#, 16#6A75_7374#,
         16#6C63_6172#, 16#6D6F_7274#, 16#6D6F_7278#, 16#6F70_6264#,
         16#7072_6F70#, 16#7472_616B#, 16#5A61_7066#, 16#5369_6C66#,
         16#476C_6174#, 16#476C_6F63#, 16#4665_6174#];
   begin
      if Index not in Tags'Range then
         Tag := 0;
         return False;
      end if;

      Tag := Tags (Index);
      return True;
   end WOFF2_Known_Tag;

   function Read_Base_128
     (View   : Byte_Views.Byte_View;
      Offset : in out Shaping.Byte_Count;
      Limit  : Shaping.Byte_Count;
      Value  : out Interfaces.Unsigned_32) return Results.Status
   is
      Byte_Value : Shaping.Byte;
      Result : Interfaces.Unsigned_32 := 0;
      Status : Results.Status;
   begin
      Value := 0;
      for Index in 1 .. 5 loop
         if Offset >= Limit then
            return Failure;
         end if;

         Status := Byte_Views.Read_Byte (View, Offset, Byte_Value);
         if not Results.Is_Success (Status) then
            return Status;
         end if;
         Offset := Offset + 1;

         if Index = 1 and then Byte_Value = 16#80# then
            return Failure;
         end if;

         if Result > 16#01FF_FFFF# then
            return Failure;
         end if;

         Result := Result * 128 + Interfaces.Unsigned_32 (Byte_Value mod 16#80#);
         if Byte_Value < 16#80# then
            Value := Result;
            return Results.Success;
         end if;
      end loop;

      return Failure;
   end Read_Base_128;

   function WOFF2_Directory_Start
     (View  : Byte_Views.Byte_View;
      Start : out Shaping.Byte_Count;
      Count : out Natural) return Results.Status
   is
      Raw_Count : Natural;
      Status : Results.Status;
   begin
      Start := WOFF2_Header_Size;
      Count := 0;
      if not Byte_Views.Has_Bytes (View, 0, WOFF2_Header_Size) then
         return Failure;
      end if;

      Status := Read_U16 (View, 12, Raw_Count);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Count := Raw_Count;
      return Results.Success;
   end WOFF2_Directory_Start;

   function WOFF2_Table_Record
     (View  : Byte_Views.Byte_View;
      Index : Positive;
      Info  : out Table_Directory_Record) return Results.Status
   is
      Directory_Offset : Shaping.Byte_Count;
      Directory_Limit : Shaping.Byte_Count;
      Count : Natural;
      Flags : Shaping.Byte;
      Tag_Index : Natural;
      Transform_Version : Natural;
      Raw_Value : Interfaces.Unsigned_32;
      Prior_Transformed_Total : Shaping.Byte_Count := 0;
      Data_Start : Shaping.Byte_Count;
      Data_Offset : Shaping.Byte_Count;
      Status : Results.Status;
   begin
      Info :=
        (Tag => 0,
         Checksum => 0,
         Offset => 0,
         Length => 0,
         Original_Length => 0,
         Transformed_Length => 0,
         Transform_Version => 0);
      Status := WOFF2_Directory_Start (View, Directory_Offset, Count);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Index > Count then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Directory_Limit := Byte_Views.Length (View);
      for Current in 1 .. Index loop
         Status := Byte_Views.Read_Byte (View, Directory_Offset, Flags);
         if not Results.Is_Success (Status) then
            return Status;
         end if;
         Directory_Offset := Directory_Offset + 1;

         Tag_Index := Natural (Flags) mod 64;
         Transform_Version := Natural (Flags) / 64;
         if Tag_Index = 63 then
            Status := Read_U32 (View, Directory_Offset, Info.Tag);
            if not Results.Is_Success (Status) then
               return Status;
            end if;
            Directory_Offset := Directory_Offset + 4;
         elsif not WOFF2_Known_Tag (Tag_Index, Info.Tag) then
            return Failure;
         end if;

         Status := Read_Base_128 (View, Directory_Offset, Directory_Limit, Raw_Value);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         if Raw_Value = 0 then
            return Failure;
         end if;
         Info.Length := Shaping.Byte_Count (Raw_Value);

         if Transform_Version /= 0 then
            Status := Read_Base_128 (View, Directory_Offset, Directory_Limit, Raw_Value);
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            if Raw_Value = 0 then
               return Failure;
            end if;
            Info.Transformed_Length := Shaping.Byte_Count (Raw_Value);
         else
            Info.Transformed_Length := Info.Length;
         end if;

         if Current < Index then
            if not Add (Prior_Transformed_Total, Info.Transformed_Length, Prior_Transformed_Total) then
               return Failure;
            end if;
         end if;
      end loop;

      Status := WOFF2_Directory_End (View, Data_Start);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if not Add (Data_Start, Prior_Transformed_Total, Data_Offset)
        or else not Byte_Views.Has_Bytes (View, Data_Offset, Info.Transformed_Length)
      then
         return Failure;
      end if;

      Info.Offset := Data_Offset;
      Info.Checksum := 0;
      Info.Original_Length := Info.Length;
      Info.Transform_Version := Transform_Version;
      return Results.Success;
   end WOFF2_Table_Record;

   function WOFF2_Directory_End
     (View  : Byte_Views.Byte_View;
      Value : out Shaping.Byte_Count) return Results.Status
   is
      Directory_Offset : Shaping.Byte_Count;
      Directory_Limit : Shaping.Byte_Count;
      Count : Natural;
      Flags : Shaping.Byte;
      Tag_Index : Natural;
      Transform_Version : Natural;
      Raw_Value : Interfaces.Unsigned_32;
      Status : Results.Status;
   begin
      Value := 0;
      Status := WOFF2_Directory_Start (View, Directory_Offset, Count);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Directory_Limit := Byte_Views.Length (View);
      for Index in 1 .. Count loop
         Status := Byte_Views.Read_Byte (View, Directory_Offset, Flags);
         if not Results.Is_Success (Status) then
            return Status;
         end if;
         Directory_Offset := Directory_Offset + 1;

         Tag_Index := Natural (Flags) mod 64;
         Transform_Version := Natural (Flags) / 64;
         if Tag_Index = 63 then
            if not Byte_Views.Has_Bytes (View, Directory_Offset, 4) then
               return Failure;
            end if;
            Directory_Offset := Directory_Offset + 4;
         elsif Tag_Index > 62 then
            return Failure;
         end if;

         Status := Read_Base_128 (View, Directory_Offset, Directory_Limit, Raw_Value);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         if Raw_Value = 0 then
            return Failure;
         end if;

         if Transform_Version /= 0 then
            Status := Read_Base_128 (View, Directory_Offset, Directory_Limit, Raw_Value);
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            if Raw_Value = 0 then
               return Failure;
            end if;
         end if;
      end loop;

      Value := Directory_Offset;
      return Results.Success;
   end WOFF2_Directory_End;

   function Validate_WOFF2
     (View              : Byte_Views.Byte_View;
      Face_Count        : out Natural;
      First_Table_Count : out Natural) return Results.Status
   is
      Signature : Interfaces.Unsigned_32;
      Flavor : Interfaces.Unsigned_32;
      Declared_Length : Interfaces.Unsigned_32;
      Total_SFNT_Size : Interfaces.Unsigned_32;
      Total_Compressed_Size : Interfaces.Unsigned_32;
      Meta_Offset : Interfaces.Unsigned_32;
      Meta_Length : Interfaces.Unsigned_32;
      Meta_Orig_Length : Interfaces.Unsigned_32;
      Private_Offset : Interfaces.Unsigned_32;
      Private_Length : Interfaces.Unsigned_32;
      Count : Natural;
      Directory_Offset : Shaping.Byte_Count;
      Info : Table_Directory_Record;
      Other : Table_Directory_Record;
      Status : Results.Status;
   begin
      Face_Count := 0;
      First_Table_Count := 0;
      if not Byte_Views.Has_Bytes (View, 0, WOFF2_Header_Size) then
         return Failure;
      end if;

      Status := Read_U32 (View, 0, Signature);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, 4, Flavor);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, 8, Declared_Length);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, 16, Total_SFNT_Size);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, 20, Total_Compressed_Size);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, 28, Meta_Offset);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, 32, Meta_Length);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, 36, Meta_Orig_Length);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, 40, Private_Offset);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_U32 (View, 44, Private_Length);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Signature /= Signature_WOFF2
        or else Flavor not in Signature_TrueType | Signature_OTTO | Signature_True | Signature_Typ1
        or else Declared_Length /= Interfaces.Unsigned_32 (Byte_Views.Length (View))
        or else Total_SFNT_Size < Interfaces.Unsigned_32 (SFNT_Header_Size)
        or else Total_Compressed_Size = 0
        or else Meta_Length > Meta_Orig_Length
      then
         return Failure;
      end if;

      Status := WOFF2_Directory_Start (View, Directory_Offset, Count);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := WOFF2_Directory_End (View, Directory_Offset);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Count = 0 then
         return Failure;
      end if;

      for Left in 1 .. Count loop
         Status := WOFF2_Table_Record (View, Left, Info);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         for Right in Left + 1 .. Count loop
            Status := WOFF2_Table_Record (View, Right, Other);
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            if Info.Tag = Other.Tag then
               return Failure;
            end if;
         end loop;
      end loop;

      if not Byte_Views.Has_Bytes (View, Directory_Offset, Shaping.Byte_Count (Total_Compressed_Size)) then
         return Failure;
      end if;

      if Meta_Length /= 0
        and then not Byte_Views.Has_Bytes
          (View, Shaping.Byte_Count (Meta_Offset), Shaping.Byte_Count (Meta_Length))
      then
         return Failure;
      end if;

      if Private_Length /= 0
        and then not Byte_Views.Has_Bytes
          (View, Shaping.Byte_Count (Private_Offset), Shaping.Byte_Count (Private_Length))
      then
         return Failure;
      end if;

      Face_Count := 1;
      First_Table_Count := Count;
      return Results.Success;
   end Validate_WOFF2;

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
      elsif Signature = Signature_WOFF then
         Format := Containers.WOFF_Format;
         return Validate_WOFF (View, Face_Count, First_Table_Count);
      elsif Signature = Signature_WOFF2 then
         Format := Containers.WOFF2_Format;
         return Validate_WOFF2 (View, Face_Count, First_Table_Count);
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
      Signature : Interfaces.Unsigned_32;
      Status : Results.Status;
   begin
      Count := 0;
      Status := Read_U32 (View, 0, Signature);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Signature in Signature_WOFF | Signature_WOFF2 then
         if Face /= 0 then
            return Results.Failure (Errors.Invalid_Argument);
         end if;

         return Read_U16 (View, 12, Count);
      end if;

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
      Signature : Interfaces.Unsigned_32;
      Status : Results.Status;
   begin
      Info :=
        (Tag => 0,
         Checksum => 0,
         Offset => 0,
         Length => 0,
         Original_Length => 0,
         Transformed_Length => 0,
         Transform_Version => 0);

      Status := Read_U32 (View, 0, Signature);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Signature = Signature_WOFF then
         if Face /= 0 then
            return Results.Failure (Errors.Invalid_Argument);
         end if;

         return WOFF_Table_Record (View, Index, Info);
      elsif Signature = Signature_WOFF2 then
         if Face /= 0 then
            return Results.Failure (Errors.Invalid_Argument);
         end if;

         return WOFF2_Table_Record (View, Index, Info);
      end if;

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

      Status := Table_Data_Range (View, Record_Start, Info.Offset, Info.Length);
      if Results.Is_Success (Status) then
         Info.Original_Length := Info.Length;
         Info.Transformed_Length := Info.Length;
         Info.Transform_Version := 0;
      end if;

      return Status;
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
      Info :=
        (Tag => 0,
         Checksum => 0,
         Offset => 0,
         Length => 0,
         Original_Length => 0,
         Transformed_Length => 0,
         Transform_Version => 0);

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

      Info :=
        (Tag => 0,
         Checksum => 0,
         Offset => 0,
         Length => 0,
         Original_Length => 0,
         Transformed_Length => 0,
         Transform_Version => 0);
      return Results.Failure (Errors.Invalid_Argument);
   end Find_Table;

end Shaping.Internal.SFNT;
