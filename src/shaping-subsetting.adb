with Ada.Directories;
with Ada.Streams.Stream_IO;

with Shaping.Errors;
with Shaping.Internal.Byte_Views;
with Shaping.Internal.Byte_Writers;
with Shaping.Internal.OpenType_Checksums;
with Shaping.Internal.Subset_Graphs;

package body Shaping.Subsetting is
   use type Interfaces.Unsigned_32;
   use type Interfaces.Unsigned_64;
   use type Errors.Error_Code;
   use type Languages.Language_ID;
   use type OpenType.Names.Name_ID;
   use type Scripts.Script_ID;
   use type Fonts.Mapping_Status;
   use type Tags.Table_Tag;

   Header_Size : constant Byte_Count := 12;
   Record_Size : constant Byte_Count := 16;
   WOFF_Header_Size : constant Byte_Count := 44;
   WOFF_Record_Size : constant Byte_Count := 20;
   WOFF2_Header_Size : constant Byte_Count := 48;
   Signature_TrueType : constant Interfaces.Unsigned_32 := 16#0001_0000#;
   Signature_WOFF : constant Interfaces.Unsigned_32 := 16#774F_4646#;
   Signature_WOFF2 : constant Interfaces.Unsigned_32 := 16#774F_4632#;
   Tag_Head : constant Tags.Table_Tag := Tags.Table_Tag (Tags.Make ('h', 'e', 'a', 'd'));
   Tag_CBDT : constant Tags.Table_Tag := Tags.Table_Tag (Tags.Make ('C', 'B', 'D', 'T'));
   Tag_CBLC : constant Tags.Table_Tag := Tags.Table_Tag (Tags.Make ('C', 'B', 'L', 'C'));
   Tag_CFF : constant Tags.Table_Tag := Tags.Table_Tag (Tags.Make ('C', 'F', 'F', ' '));
   Tag_CFF2 : constant Tags.Table_Tag := Tags.Table_Tag (Tags.Make ('C', 'F', 'F', '2'));
   Tag_COLR : constant Tags.Table_Tag := Tags.Table_Tag (Tags.Make ('C', 'O', 'L', 'R'));
   Tag_CPAL : constant Tags.Table_Tag := Tags.Table_Tag (Tags.Make ('C', 'P', 'A', 'L'));
   Tag_Cmap : constant Tags.Table_Tag := Tags.Table_Tag (Tags.Make ('c', 'm', 'a', 'p'));
   Tag_Glyf : constant Tags.Table_Tag := Tags.Table_Tag (Tags.Make ('g', 'l', 'y', 'f'));
   Tag_Hhea : constant Tags.Table_Tag := Tags.Table_Tag (Tags.Make ('h', 'h', 'e', 'a'));
   Tag_Hmtx : constant Tags.Table_Tag := Tags.Table_Tag (Tags.Make ('h', 'm', 't', 'x'));
   Tag_Loca : constant Tags.Table_Tag := Tags.Table_Tag (Tags.Make ('l', 'o', 'c', 'a'));
   Tag_Maxp : constant Tags.Table_Tag := Tags.Table_Tag (Tags.Make ('m', 'a', 'x', 'p'));
   Tag_Sbix : constant Tags.Table_Tag := Tags.Table_Tag (Tags.Make ('s', 'b', 'i', 'x'));
   Tag_SVG : constant Tags.Table_Tag := Tags.Table_Tag (Tags.Make ('S', 'V', 'G', ' '));
   Tag_Vhea : constant Tags.Table_Tag := Tags.Table_Tag (Tags.Make ('v', 'h', 'e', 'a'));
   Tag_Vmtx : constant Tags.Table_Tag := Tags.Table_Tag (Tags.Make ('v', 'm', 't', 'x'));
   Checksum_Adjustment_Target : constant Interfaces.Unsigned_32 := 16#B1B0_AFBA#;
   Output_Capacity_Diagnostic : constant Diagnostics.Diagnostic_ID := 12_001;
   Output_Limit_Diagnostic : constant Diagnostics.Diagnostic_ID := 12_002;

   type Table_Selection is record
      Info : Faces.Table_Info;
      Retained : Boolean := False;
      Reason : Retention_Reason := Policy_Retained;
   end record;

   type Table_Selection_Array is array (Positive range 1 .. Max_Subset_Tables) of Table_Selection;

   function Packed_Tag (Tag : Tags.Table_Tag) return Interfaces.Unsigned_32;

   function Contains_Glyph
     (Request : Subset_Request;
      Glyph   : Glyph_ID) return Boolean
     with SPARK_Mode;

   function Contains_Glyph_Range
     (Request : Subset_Request;
      First   : Glyph_ID;
      Last    : Glyph_ID) return Boolean
     with SPARK_Mode;

   function Contains_Table
     (Request : Subset_Request;
      Tag     : Tags.Table_Tag) return Boolean
     with SPARK_Mode;

   function Contains_Axis
     (Request : Subset_Request;
      Tag     : Tags.Axis_Tag) return Boolean
     with SPARK_Mode;

   function Contains_Named_Instance
     (Request  : Subset_Request;
      Instance : Fonts.Named_Instance_ID) return Boolean
     with SPARK_Mode;

   function Contains_Palette
     (Request : Subset_Request;
      Palette : Palette_Index) return Boolean
     with SPARK_Mode;

   function Contains_Script
     (Request : Subset_Request;
      Script  : Scripts.Script_ID) return Boolean
     with SPARK_Mode;

   function Contains_Language
     (Request  : Subset_Request;
      Language : Languages.Language_ID) return Boolean
     with SPARK_Mode;

   function Contains_Code_Point_Range
     (Request : Subset_Request;
      First   : Code_Point;
      Last    : Code_Point) return Boolean
     with SPARK_Mode;

   function Contains_Name
     (Request : Subset_Request;
      Name    : OpenType.Names.Name_ID) return Boolean
     with SPARK_Mode;

   function Contains_Dependency
     (Request    : Subset_Request;
      Dependency : Explicit_Dependency) return Boolean
     with SPARK_Mode;

   function Aligned_Length (Length : Byte_Count) return Byte_Count;

   function Base_128_Length (Value : Byte_Count) return Byte_Count;

   function WOFF2_Known_Tag_Index
     (Tag   : Tags.Table_Tag;
      Index : out Natural) return Boolean;

   function Is_Known_Subset_Table (Tag : Tags.Table_Tag) return Boolean;

   function Preserve_Automatic_Unknown_Table
     (Request : Subset_Request) return Boolean;

   function Check_Output_Limit
     (Request  : Subset_Request;
      Required : Byte_Count) return Results.Status;

   function Rank_Index
     (Tables : Table_Selection_Array;
      Count  : Natural;
      Rank   : Positive) return Positive;

   procedure Select_Tables
     (Source         : Faces.Face;
      Request        : Subset_Request;
      Tables         : out Table_Selection_Array;
      Retained_Count : out Natural;
      Status         : out Results.Status)
     with SPARK_Mode => Off;

   function Table_Checksum
     (Source : Faces.Face;
      Info   : Faces.Table_Info;
      Value  : out Interfaces.Unsigned_32) return Results.Status
     with SPARK_Mode => Off;

   function Whole_Checksum
     (Output : not null Output_Buffer_Access;
      Length : Byte_Count;
      Value  : out Interfaces.Unsigned_32) return Results.Status
     with SPARK_Mode => Off;

   function Write_Table
     (Source : Faces.Face;
      Info   : Faces.Table_Info;
      Writer : in out Internal.Byte_Writers.Byte_Writer) return Results.Status
     with SPARK_Mode => Off;

   function Write_Base_128
     (Writer : in out Internal.Byte_Writers.Byte_Writer;
      Value  : Byte_Count) return Results.Status
     with SPARK_Mode => Off;

   procedure Clear_Result
     (Request : Subset_Request;
      Result  : out Subset_Result);

   procedure Append_Output_Capacity_Diagnostic (Result : in out Subset_Result);

   procedure Append_Output_Limit_Diagnostic (Result : in out Subset_Result);

   procedure Publish_Request_Metadata
     (Source  : Faces.Face;
      Request : Subset_Request;
      Result  : in out Subset_Result;
      Status  : out Results.Status)
     with SPARK_Mode => Off;

   procedure Publish_Table_Metadata
     (Source         : Faces.Face;
      Tables         : Table_Selection_Array;
      Retained_Count : Natural;
      Result         : in out Subset_Result;
      Status         : out Results.Status)
     with SPARK_Mode => Off;

   procedure Publish_Closure_Metadata
     (Request        : Subset_Request;
      Tables         : Table_Selection_Array;
      Retained_Count : Natural;
      Workspace      : in out Subset_Workspace;
      Result         : in out Subset_Result;
      Status         : out Results.Status);

   function Packed_Tag (Tag : Tags.Table_Tag) return Interfaces.Unsigned_32 is
   begin
      return
        Interfaces.Unsigned_32 (Tag (1)) * 16#01_00_00_00#
        + Interfaces.Unsigned_32 (Tag (2)) * 16#00_01_00_00#
        + Interfaces.Unsigned_32 (Tag (3)) * 16#00_00_01_00#
        + Interfaces.Unsigned_32 (Tag (4));
   end Packed_Tag;

   function Contains_Glyph
     (Request : Subset_Request;
      Glyph   : Glyph_ID) return Boolean
     with SPARK_Mode
   is
   begin
      for Index in 1 .. Request.Glyph_Count loop
         if Request.Glyphs (Index) = Glyph then
            return True;
         end if;
      end loop;

      return False;
   end Contains_Glyph;

   function Contains_Glyph_Range
     (Request : Subset_Request;
      First   : Glyph_ID;
      Last    : Glyph_ID) return Boolean
     with SPARK_Mode
   is
   begin
      for Index in 1 .. Request.Glyph_Range_Count loop
         if Request.Glyph_Ranges (Index).First = First
           and then Request.Glyph_Ranges (Index).Last = Last
         then
            return True;
         end if;
      end loop;

      return False;
   end Contains_Glyph_Range;

   function Contains_Table
     (Request : Subset_Request;
      Tag     : Tags.Table_Tag) return Boolean
     with SPARK_Mode
   is
   begin
      for Index in 1 .. Request.Table_Count loop
         if Request.Tables (Index) = Tag then
            return True;
         end if;
      end loop;

      return False;
   end Contains_Table;

   function Contains_Axis
     (Request : Subset_Request;
      Tag     : Tags.Axis_Tag) return Boolean
     with SPARK_Mode
   is
      use type Tags.Axis_Tag;
   begin
      for Index in 1 .. Request.Axis_Count loop
         if Request.Axes (Index) = Tag then
            return True;
         end if;
      end loop;

      return False;
   end Contains_Axis;

   function Contains_Named_Instance
     (Request  : Subset_Request;
      Instance : Fonts.Named_Instance_ID) return Boolean
     with SPARK_Mode
   is
      use type Fonts.Named_Instance_ID;
   begin
      for Index in 1 .. Request.Named_Instance_Count loop
         if Request.Named_Instances (Index) = Instance then
            return True;
         end if;
      end loop;

      return False;
   end Contains_Named_Instance;

   function Contains_Palette
     (Request : Subset_Request;
      Palette : Palette_Index) return Boolean
     with SPARK_Mode
   is
   begin
      for Index in 1 .. Request.Palette_Count loop
         if Request.Palettes (Index) = Palette then
            return True;
         end if;
      end loop;

      return False;
   end Contains_Palette;

   function Contains_Script
     (Request : Subset_Request;
      Script  : Scripts.Script_ID) return Boolean
     with SPARK_Mode
   is
   begin
      for Index in 1 .. Request.Script_Count loop
         if Request.Script_Selections (Index) = Script then
            return True;
         end if;
      end loop;

      return False;
   end Contains_Script;

   function Contains_Language
     (Request  : Subset_Request;
      Language : Languages.Language_ID) return Boolean
     with SPARK_Mode
   is
   begin
      for Index in 1 .. Request.Language_Count loop
         if Request.Language_Selections (Index) = Language then
            return True;
         end if;
      end loop;

      return False;
   end Contains_Language;

   function Contains_Code_Point_Range
     (Request : Subset_Request;
      First   : Code_Point;
      Last    : Code_Point) return Boolean
     with SPARK_Mode
   is
   begin
      for Index in 1 .. Request.Code_Point_Range_Count loop
         if Request.Code_Point_Ranges (Index).First = First
           and then Request.Code_Point_Ranges (Index).Last = Last
         then
            return True;
         end if;
      end loop;

      return False;
   end Contains_Code_Point_Range;

   function Contains_Name
     (Request : Subset_Request;
      Name    : OpenType.Names.Name_ID) return Boolean
     with SPARK_Mode
   is
   begin
      for Index in 1 .. Request.Name_Count loop
         if Request.Names (Index) = Name then
            return True;
         end if;
      end loop;

      return False;
   end Contains_Name;

   function Contains_Dependency
     (Request    : Subset_Request;
      Dependency : Explicit_Dependency) return Boolean
     with SPARK_Mode
   is
   begin
      for Index in 1 .. Request.Dependency_Count loop
         if Request.Dependencies (Index) = Dependency then
            return True;
         end if;
      end loop;

      return False;
   end Contains_Dependency;

   function Aligned_Length (Length : Byte_Count) return Byte_Count is
      Remainder : constant Byte_Count := Length mod 4;
   begin
      if Remainder = 0 then
         return Length;
      end if;

      return Length + (4 - Remainder);
   end Aligned_Length;

   function Base_128_Length (Value : Byte_Count) return Byte_Count is
   begin
      if Value <= 16#7F# then
         return 1;
      elsif Value <= 16#3F_FF# then
         return 2;
      elsif Value <= 16#1F_FF_FF# then
         return 3;
      elsif Value <= 16#0F_FF_FF_FF# then
         return 4;
      end if;

      return 5;
   end Base_128_Length;

   function WOFF2_Known_Tag_Index
     (Tag   : Tags.Table_Tag;
      Index : out Natural) return Boolean
   is
      Known_Tags : constant array (Natural range 0 .. 62) of Interfaces.Unsigned_32 :=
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
      Packed : constant Interfaces.Unsigned_32 := Packed_Tag (Tag);
   begin
      for Candidate in Known_Tags'Range loop
         if Known_Tags (Candidate) = Packed then
            Index := Candidate;
            return True;
         end if;
      end loop;

      Index := 0;
      return False;
   end WOFF2_Known_Tag_Index;

   function Is_Known_Subset_Table (Tag : Tags.Table_Tag) return Boolean is
   begin
      return
        Tag = Tag_Head
        or else Tag = Tag_CBDT
        or else Tag = Tag_CBLC
        or else Tag = Tag_CFF
        or else Tag = Tag_CFF2
        or else Tag = Tag_COLR
        or else Tag = Tag_CPAL
        or else Tag = Tag_Cmap
        or else Tag = Tags.Table_GDEF
        or else Tag = Tags.Table_GPOS
        or else Tag = Tags.Table_GSUB
        or else Tag = Tag_Glyf
        or else Tag = Tag_Hhea
        or else Tag = Tag_Hmtx
        or else Tag = Tag_Loca
        or else Tag = Tag_Maxp
        or else Tag = Tag_Sbix
        or else Tag = Tag_Vhea
        or else Tag = Tag_Vmtx;
   end Is_Known_Subset_Table;

   function Preserve_Automatic_Unknown_Table
     (Request : Subset_Request) return Boolean
   is
   begin
      case Request.Unknown_Policy is
         when Drop_Unknown_Tables =>
            return False;

         when Preserve_Unknown_Tables_When_Glyph_IDs_Stable =>
            return Request.Glyph_Policy = Retain_Original_Glyph_IDs;

         when Preserve_Unknown_Tables_Unconditionally =>
            return True;
      end case;
   end Preserve_Automatic_Unknown_Table;

   function Check_Output_Limit
     (Request  : Subset_Request;
      Required : Byte_Count) return Results.Status
   is
   begin
      if Required > Request.Output_Limit then
         return Results.Failure (Errors.Resource_Limit_Exceeded);
      end if;

      return Results.Success;
   end Check_Output_Limit;

   function Rank_Index
     (Tables : Table_Selection_Array;
      Count  : Natural;
      Rank   : Positive) return Positive
   is
      Candidate : Positive := 1;
      Candidate_Tag : Tags.Table_Tag;
      Smaller : Natural;
   begin
      for Index in 1 .. Count loop
         Candidate_Tag := Faces.Tag (Tables (Index).Info);
         Smaller := 0;

         for Other in 1 .. Count loop
            if Packed_Tag (Faces.Tag (Tables (Other).Info)) < Packed_Tag (Candidate_Tag)
            then
               Smaller := Smaller + 1;
            end if;
         end loop;

         if Smaller = Rank - 1 then
            Candidate := Index;
            exit;
         end if;
      end loop;

      return Candidate;
   end Rank_Index;

   procedure Select_Tables
     (Source         : Faces.Face;
      Request        : Subset_Request;
      Tables         : out Table_Selection_Array;
      Retained_Count : out Natural;
      Status         : out Results.Status)
     with SPARK_Mode => Off
   is
      Source_Table_Count : Natural;
      Source_Face_Count : Natural;
      Changed : Boolean;

      function Selected_Index (Tag : Tags.Table_Tag) return Natural;

      function Source_Info
        (Tag  : Tags.Table_Tag;
         Info : out Faces.Table_Info) return Boolean;

      procedure Add_Table
        (Info   : Faces.Table_Info;
         Reason : Retention_Reason);

      procedure Add_Dependency
        (From : Tags.Table_Tag;
         To   : Tags.Table_Tag);

      function Selected_Index (Tag : Tags.Table_Tag) return Natural is
      begin
         for Index in 1 .. Retained_Count loop
            if Faces.Tag (Tables (Index).Info) = Tag then
               return Index;
            end if;
         end loop;

         return 0;
      end Selected_Index;

      function Source_Info
        (Tag  : Tags.Table_Tag;
         Info : out Faces.Table_Info) return Boolean
      is
         Candidate : Faces.Table_Info;
         Local_Status : Results.Status;
      begin
         for Index in 1 .. Source_Table_Count loop
            Local_Status := Faces.Table (Source, Request.Source_Face, Index, Candidate);
            if not Results.Is_Success (Local_Status) then
               Status := Local_Status;
               Info := Candidate;
               return False;
            end if;

            if Faces.Tag (Candidate) = Tag then
               Info := Candidate;
               return True;
            end if;
         end loop;

         Info := Candidate;
         return False;
      end Source_Info;

      procedure Add_Table
        (Info   : Faces.Table_Info;
         Reason : Retention_Reason)
      is
      begin
         if Selected_Index (Faces.Tag (Info)) /= 0 then
            return;
         end if;

         Retained_Count := Retained_Count + 1;
         Tables (Retained_Count) :=
           (Info => Info, Retained => True, Reason => Reason);
         Changed := True;
      end Add_Table;

      procedure Add_Dependency
        (From : Tags.Table_Tag;
         To   : Tags.Table_Tag)
      is
         Info : Faces.Table_Info;
      begin
         if Selected_Index (From) /= 0
           and then Selected_Index (To) = 0
           and then Source_Info (To, Info)
         then
            Add_Table (Info, Transitively_Required);
         end if;
      end Add_Dependency;
   begin
      Retained_Count := 0;
      Status := Results.Success;

      if not Faces.Is_Valid (Source) or else Faces.Face_Count (Source) = 0 then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;
      Source_Face_Count := Faces.Face_Count (Source);
      if Interfaces.Unsigned_32 (Request.Source_Face)
        >= Interfaces.Unsigned_32 (Source_Face_Count)
      then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      Status := Faces.Table_Count (Source, Request.Source_Face, Source_Table_Count);
      if not Results.Is_Success (Status) then
         return;
      end if;

      if Source_Table_Count = 0 or else Source_Table_Count > Max_Subset_Tables then
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      for Index in 1 .. Source_Table_Count loop
         declare
            Info : Faces.Table_Info;
         begin
            Status := Faces.Table (Source, Request.Source_Face, Index, Info);
            if not Results.Is_Success (Status) then
               return;
            end if;

            if Request.Table_Policy = Retain_All_Tables
              and then
                (Is_Known_Subset_Table (Faces.Tag (Info))
                 or else Preserve_Automatic_Unknown_Table (Request))
            then
               Add_Table (Info, Policy_Retained);
            elsif Contains_Table (Request, Faces.Tag (Info)) then
               Add_Table (Info, Directly_Requested);
            end if;
         end;
      end loop;

      if Retained_Count = 0 then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      loop
         Changed := False;

         Add_Dependency (Tag_Glyf, Tag_Loca);
         Add_Dependency (Tag_Glyf, Tag_Maxp);
         Add_Dependency (Tag_Loca, Tag_Head);
         Add_Dependency (Tag_Loca, Tag_Maxp);
         Add_Dependency (Tag_Hmtx, Tag_Hhea);
         Add_Dependency (Tag_Hmtx, Tag_Maxp);
         Add_Dependency (Tag_Vmtx, Tag_Vhea);
         Add_Dependency (Tag_Vmtx, Tag_Maxp);
         Add_Dependency (Tag_Cmap, Tag_Maxp);
         Add_Dependency (Tags.Table_GSUB, Tags.Table_GDEF);
         Add_Dependency (Tags.Table_GPOS, Tags.Table_GDEF);
         Add_Dependency (Tag_COLR, Tag_CPAL);
         Add_Dependency (Tag_CBDT, Tag_CBLC);
         Add_Dependency (Tag_CBLC, Tag_Maxp);
         Add_Dependency (Tag_Sbix, Tag_Maxp);
         Add_Dependency (Tag_SVG, Tag_Maxp);
         Add_Dependency (Tag_CFF, Tag_Maxp);
         Add_Dependency (Tag_CFF2, Tag_Maxp);

         exit when not Changed or else not Results.Is_Success (Status);
      end loop;
   end Select_Tables;

   function Table_Checksum
     (Source : Faces.Face;
      Info   : Faces.Table_Info;
      Value  : out Interfaces.Unsigned_32) return Results.Status
     with SPARK_Mode => Off
   is
      Length_Value : constant Table_Length := Faces.Original_Length (Info);
      Buffer : Byte_Array (1 .. Natural (Length_Value));
      Status : Results.Status;
      Written : Natural;
   begin
      Value := 0;
      Status := Faces.Reconstruct_Table_Data (Source, Info, Buffer, Written);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Written /= Buffer'Length then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      if Faces.Tag (Info) = Tag_Head and then Buffer'Length >= 12 then
         Buffer (Buffer'First + 8) := 0;
         Buffer (Buffer'First + 9) := 0;
         Buffer (Buffer'First + 10) := 0;
         Buffer (Buffer'First + 11) := 0;
      end if;

      return Internal.OpenType_Checksums.Table_Checksum
        (View => Internal.Byte_Views.Borrow (Buffer'Unrestricted_Access),
         Offset => 0,
         Length => Byte_Count (Buffer'Length),
         Value => Value);
   end Table_Checksum;

   function Whole_Checksum
     (Output : not null Output_Buffer_Access;
      Length : Byte_Count;
      Value  : out Interfaces.Unsigned_32) return Results.Status
     with SPARK_Mode => Off
   is
   begin
      return Internal.OpenType_Checksums.Table_Checksum
        (View => Internal.Byte_Views.Borrow (Output.all'Unrestricted_Access),
         Offset => 0,
         Length => Length,
         Value => Value);
   end Whole_Checksum;

   function Write_Table
     (Source : Faces.Face;
      Info   : Faces.Table_Info;
      Writer : in out Internal.Byte_Writers.Byte_Writer) return Results.Status
     with SPARK_Mode => Off
   is
      Length_Value : constant Table_Length := Faces.Original_Length (Info);
      Buffer : Byte_Array (1 .. Natural (Length_Value));
      Status : Results.Status;
      Written : Natural;
   begin
      Status := Faces.Reconstruct_Table_Data (Source, Info, Buffer, Written);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Written /= Buffer'Length then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      return Internal.Byte_Writers.Write_Bytes (Writer, Buffer);
   end Write_Table;

   function Write_Base_128
     (Writer : in out Internal.Byte_Writers.Byte_Writer;
      Value  : Byte_Count) return Results.Status
     with SPARK_Mode => Off
   is
      Length : constant Byte_Count := Base_128_Length (Value);
      Shift : Natural;
      Part : Byte;
      Status : Results.Status;
   begin
      if Value = 0 then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      for Index in 1 .. Natural (Length) loop
         Shift := Natural (Length) - Index;
         Part := Byte ((Value / (128 ** Shift)) mod 128);
         if Index < Natural (Length) then
            Part := Part + 16#80#;
         end if;

         Status := Internal.Byte_Writers.Write_Byte (Writer, Part);
         if not Results.Is_Success (Status) then
            return Status;
         end if;
      end loop;

      return Results.Success;
   end Write_Base_128;

   procedure Clear_Result
     (Request : Subset_Request;
      Result  : out Subset_Result)
   is
   begin
      Result := (Successful => False,
                 Written => 0,
                 Tables => 0,
                 Table_Tags => [others => Tags.Table_GDEF],
                 Table_Reasons => [others => Policy_Retained],
                 Table_Lengths => [others => 0],
                 Table_Checksums => [others => 0],
                 Glyphs => [others => 0],
                 Glyph_Reasons => [others => Directly_Requested],
                 Glyph_Count => 0,
                 Glyph_Ranges => [others => <>],
                 Glyph_Range_Reasons => [others => Directly_Requested],
                 Glyph_Range_Count => 0,
                 Axes => [others => [others => 0]],
                 Axis_Count => 0,
                 Named_Instances => [others => Fonts.No_Named_Instance],
                 Named_Instance_Count => 0,
                 Axis_Pins => [others => <>],
                 Axis_Pin_Count => 0,
                 Palettes => [others => Palette_Index'Last],
                 Palette_Count => 0,
                 Feature_Selections => Features.Empty,
                 Script_Selections => [others => Scripts.Unknown_Script],
                 Script_Count => 0,
                 Language_Selections => [others => Languages.Default_Language],
                 Language_Count => 0,
                 Code_Point_Ranges => [others => <>],
                 Code_Point_Range_Count => 0,
                 Names => [others => OpenType.Names.Copyright_Notice],
                 Name_Count => 0,
                 Dependencies => [others => <>],
                 Dependency_Count => 0,
                 Policy => Request.Glyph_Policy,
                 Table_Policy => Request.Table_Policy,
                 Format => Containers.SFNT_Format,
                 Unknown_Policy => Request.Unknown_Policy,
                 Output_Limit => Request.Output_Limit,
                 Source_Face => Request.Source_Face,
                 Source_Fingerprint_Value => [others => 0],
                 Fingerprint => [others => 0],
                 Diagnostic_Items => Diagnostics.Empty_Buffer,
                 Closure_Nodes => 0,
                 Closure_Node_Items => [others => <>],
                 Closure_Edges => 0,
                 Closure_Edge_Items => [others => <>],
                 Closure_Rounds => 0,
                 Face => Faces.Empty);
   end Clear_Result;

   procedure Append_Output_Capacity_Diagnostic (Result : in out Subset_Result) is
      Status : Results.Status;
   begin
      Status :=
        Diagnostics.Append
          (Buffer => Result.Diagnostic_Items,
           Item =>
             Diagnostics.Create
               (ID => Output_Capacity_Diagnostic,
                Level => Errors.Error,
                Area => Diagnostics.Subsetting,
                Code => Errors.Capacity_Exceeded));
      pragma Unreferenced (Status);
   end Append_Output_Capacity_Diagnostic;

   procedure Append_Output_Limit_Diagnostic (Result : in out Subset_Result) is
      Status : Results.Status;
   begin
      Status :=
        Diagnostics.Append
          (Buffer => Result.Diagnostic_Items,
           Item =>
             Diagnostics.Create
               (ID => Output_Limit_Diagnostic,
                Level => Errors.Error,
                Area => Diagnostics.Subsetting,
                Code => Errors.Resource_Limit_Exceeded));
      pragma Unreferenced (Status);
   end Append_Output_Limit_Diagnostic;

   procedure Publish_Request_Metadata
     (Source  : Faces.Face;
      Request : Subset_Request;
      Result  : in out Subset_Result;
      Status  : out Results.Status)
     with SPARK_Mode => Off
   is
      Font : constant Fonts.Font := Fonts.Create (Source, Request.Source_Face);

      procedure Add_Glyph
        (Glyph  : Glyph_ID;
         Reason : Retention_Reason);

      function Covered_By_Glyph_Range (Glyph : Glyph_ID) return Boolean;

      function Is_Surrogate (Value : Interfaces.Unsigned_32) return Boolean;

      procedure Add_Glyph
        (Glyph  : Glyph_ID;
         Reason : Retention_Reason)
      is
      begin
         if Glyph = 0 or else Covered_By_Glyph_Range (Glyph) then
            return;
         end if;

         for Index in 1 .. Result.Glyph_Count loop
            if Result.Glyphs (Index) = Glyph then
               return;
            end if;
         end loop;

         if Result.Glyph_Count = Max_Subset_Glyphs then
            Status := Results.Failure (Errors.Capacity_Exceeded);
            return;
         end if;

         Result.Glyph_Count := Result.Glyph_Count + 1;
         Result.Glyphs (Result.Glyph_Count) := Glyph;
         Result.Glyph_Reasons (Result.Glyph_Count) := Reason;
      end Add_Glyph;

      function Covered_By_Glyph_Range (Glyph : Glyph_ID) return Boolean is
      begin
         for Index in 1 .. Result.Glyph_Range_Count loop
            if Glyph >= Result.Glyph_Ranges (Index).First
              and then Glyph <= Result.Glyph_Ranges (Index).Last
            then
               return True;
            end if;
         end loop;

         return False;
      end Covered_By_Glyph_Range;

      function Is_Surrogate (Value : Interfaces.Unsigned_32) return Boolean is
      begin
         return Value in 16#D800# .. 16#DFFF#;
      end Is_Surrogate;
   begin
      Status := Results.Success;
      Result.Policy := Request.Glyph_Policy;
      Result.Table_Policy := Request.Table_Policy;
      Result.Unknown_Policy := Request.Unknown_Policy;
      Result.Output_Limit := Request.Output_Limit;
      Result.Source_Face := Request.Source_Face;
      Result.Glyph_Count := Request.Glyph_Count;
      for Index in 1 .. Request.Glyph_Count loop
         Result.Glyphs (Index) := Request.Glyphs (Index);
         Result.Glyph_Reasons (Index) := Directly_Requested;
      end loop;

      Result.Glyph_Range_Count := Request.Glyph_Range_Count;
      for Index in 1 .. Request.Glyph_Range_Count loop
         Result.Glyph_Ranges (Index) := Request.Glyph_Ranges (Index);
         Result.Glyph_Range_Reasons (Index) := Directly_Requested;
      end loop;

      for Range_Index in 1 .. Request.Code_Point_Range_Count loop
         declare
            Current : Interfaces.Unsigned_32 :=
              Interfaces.Unsigned_32 (Request.Code_Point_Ranges (Range_Index).First);
            Last : constant Interfaces.Unsigned_32 :=
              Interfaces.Unsigned_32 (Request.Code_Point_Ranges (Range_Index).Last);
            Glyph : Glyph_ID;
            Mapping : Fonts.Mapping_Status;
         begin
            while Current <= Last loop
               if not Is_Surrogate (Current) then
                  Mapping := Fonts.Map_Nominal_Glyph (Font, Code_Point (Current), Glyph);
                  if Mapping = Fonts.Mapped then
                     Add_Glyph (Glyph, Transitively_Required);
                     if not Results.Is_Success (Status) then
                        return;
                     end if;
                  end if;
               end if;

               exit when Current = Last;
               Current := Current + 1;
            end loop;
         end;
      end loop;

      Result.Axis_Count := Request.Axis_Count;
      for Index in 1 .. Request.Axis_Count loop
         Result.Axes (Index) := Request.Axes (Index);
      end loop;

      Result.Named_Instance_Count := Request.Named_Instance_Count;
      for Index in 1 .. Request.Named_Instance_Count loop
         Result.Named_Instances (Index) := Request.Named_Instances (Index);
      end loop;

      Result.Axis_Pin_Count := Request.Axis_Pin_Count;
      for Index in 1 .. Request.Axis_Pin_Count loop
         Result.Axis_Pins (Index) := Request.Axis_Pins (Index);
      end loop;

      Result.Palette_Count := Request.Palette_Count;
      for Index in 1 .. Request.Palette_Count loop
         Result.Palettes (Index) := Request.Palettes (Index);
      end loop;

      Result.Feature_Selections := Request.Feature_Selections;

      Result.Script_Count := Request.Script_Count;
      for Index in 1 .. Request.Script_Count loop
         Result.Script_Selections (Index) := Request.Script_Selections (Index);
      end loop;

      Result.Language_Count := Request.Language_Count;
      for Index in 1 .. Request.Language_Count loop
         Result.Language_Selections (Index) := Request.Language_Selections (Index);
      end loop;

      Result.Code_Point_Range_Count := Request.Code_Point_Range_Count;
      for Index in 1 .. Request.Code_Point_Range_Count loop
         Result.Code_Point_Ranges (Index) := Request.Code_Point_Ranges (Index);
      end loop;

      Result.Name_Count := Request.Name_Count;
      for Index in 1 .. Request.Name_Count loop
         Result.Names (Index) := Request.Names (Index);
      end loop;

      Result.Dependency_Count := Request.Dependency_Count;
      for Index in 1 .. Request.Dependency_Count loop
         Result.Dependencies (Index) := Request.Dependencies (Index);
      end loop;
   end Publish_Request_Metadata;

   procedure Publish_Table_Metadata
     (Source         : Faces.Face;
      Tables         : Table_Selection_Array;
      Retained_Count : Natural;
      Result         : in out Subset_Result;
      Status         : out Results.Status)
     with SPARK_Mode => Off
   is
      Checksum : Interfaces.Unsigned_32;
   begin
      Result.Tables := Retained_Count;
      for Rank in 1 .. Retained_Count loop
         declare
            Index : constant Positive := Rank_Index (Tables, Retained_Count, Rank);
            Info  : constant Faces.Table_Info := Tables (Index).Info;
         begin
            Status := Table_Checksum (Source, Info, Checksum);
            if not Results.Is_Success (Status) then
               return;
            end if;

            Result.Table_Tags (Rank) := Faces.Tag (Info);
            Result.Table_Reasons (Rank) := Tables (Index).Reason;
            Result.Table_Lengths (Rank) := Faces.Original_Length (Info);
            Result.Table_Checksums (Rank) := Table_Checksum_Value (Checksum);
         end;
      end loop;

      Status := Results.Success;
   end Publish_Table_Metadata;

   procedure Publish_Closure_Metadata
     (Request        : Subset_Request;
      Tables         : Table_Selection_Array;
      Retained_Count : Natural;
      Workspace      : in out Subset_Workspace;
      Result         : in out Subset_Result;
      Status         : out Results.Status)
   is
      Graph : Internal.Subset_Graphs.Subset_Graph;
      Added : Boolean;
      Rounds : Natural;

      procedure Add_Root (Node : Internal.Subset_Graphs.Graph_Node);

      function Table_Node (Tag : Tags.Table_Tag) return Internal.Subset_Graphs.Graph_Node;

      function Public_Node
        (Node : Internal.Subset_Graphs.Graph_Node) return Explicit_Dependency;

      function Has_Selected_Table (Tag : Tags.Table_Tag) return Boolean;

      procedure Add_Table_Edge
        (From : Tags.Table_Tag;
         To   : Tags.Table_Tag);

      function Dependency_Node
        (Dependency : Explicit_Dependency) return Internal.Subset_Graphs.Graph_Node;

      procedure Add_Root (Node : Internal.Subset_Graphs.Graph_Node) is
      begin
         if Results.Is_Success (Status) then
            Internal.Subset_Graphs.Include_Root (Graph, Node, Added, Status);
         end if;
      end Add_Root;

      function Table_Node (Tag : Tags.Table_Tag) return Internal.Subset_Graphs.Graph_Node is
      begin
         return
           (Kind => Internal.Subset_Graphs.Table_Node,
            Identifier => Internal.Subset_Graphs.Node_ID (Packed_Tag (Tag)));
      end Table_Node;

      function Public_Node
        (Node : Internal.Subset_Graphs.Graph_Node) return Explicit_Dependency
      is
         Kind : Dependency_Kind;
      begin
         case Node.Kind is
            when Internal.Subset_Graphs.Unicode_Node =>
               Kind := Unicode_Dependency;
            when Internal.Subset_Graphs.Glyph_Node =>
               Kind := Glyph_Dependency;
            when Internal.Subset_Graphs.Layout_Node =>
               Kind := Layout_Dependency;
            when Internal.Subset_Graphs.Color_Node =>
               Kind := Color_Dependency;
            when Internal.Subset_Graphs.Variation_Node =>
               Kind := Variation_Dependency;
            when Internal.Subset_Graphs.Metadata_Node =>
               Kind := Metadata_Dependency;
            when Internal.Subset_Graphs.Table_Node =>
               Kind := Table_Dependency;
         end case;

         return
           (Kind => Kind,
            Identifier => Dependency_ID (Node.Identifier));
      end Public_Node;

      function Has_Selected_Table (Tag : Tags.Table_Tag) return Boolean is
      begin
         for Index in 1 .. Retained_Count loop
            if Faces.Tag (Tables (Index).Info) = Tag then
               return True;
            end if;
         end loop;

         return False;
      end Has_Selected_Table;

      procedure Add_Table_Edge
        (From : Tags.Table_Tag;
         To   : Tags.Table_Tag)
      is
      begin
         if Results.Is_Success (Status)
           and then Has_Selected_Table (From)
           and then Has_Selected_Table (To)
         then
            Internal.Subset_Graphs.Include_Edge
              (Graph => Graph,
               From => Table_Node (From),
               To => Table_Node (To),
               Added => Added,
               Status => Status);
         end if;
      end Add_Table_Edge;

      function Dependency_Node
        (Dependency : Explicit_Dependency) return Internal.Subset_Graphs.Graph_Node
      is
         Kind : Internal.Subset_Graphs.Node_Kind;
      begin
         case Dependency.Kind is
            when Unicode_Dependency =>
               Kind := Internal.Subset_Graphs.Unicode_Node;
            when Glyph_Dependency =>
               Kind := Internal.Subset_Graphs.Glyph_Node;
            when Layout_Dependency =>
               Kind := Internal.Subset_Graphs.Layout_Node;
            when Color_Dependency =>
               Kind := Internal.Subset_Graphs.Color_Node;
            when Variation_Dependency =>
               Kind := Internal.Subset_Graphs.Variation_Node;
            when Metadata_Dependency =>
               Kind := Internal.Subset_Graphs.Metadata_Node;
            when Table_Dependency =>
               Kind := Internal.Subset_Graphs.Table_Node;
         end case;

         return (Kind => Kind, Identifier => Internal.Subset_Graphs.Node_ID (Dependency.Identifier));
      end Dependency_Node;
   begin
      Internal.Subset_Graphs.Clear (Graph);
      Status := Results.Success;

      for Rank in 1 .. Retained_Count loop
         declare
            Index : constant Positive := Rank_Index (Tables, Retained_Count, Rank);
            Tag : constant Tags.Table_Tag := Faces.Tag (Tables (Index).Info);
         begin
            if Tables (Index).Reason /= Transitively_Required then
               Add_Root (Table_Node (Tag));
            end if;
         end;
      end loop;

      Add_Table_Edge (Tag_Glyf, Tag_Loca);
      Add_Table_Edge (Tag_Glyf, Tag_Maxp);
      Add_Table_Edge (Tag_Loca, Tag_Head);
      Add_Table_Edge (Tag_Loca, Tag_Maxp);
      Add_Table_Edge (Tag_Hmtx, Tag_Hhea);
      Add_Table_Edge (Tag_Hmtx, Tag_Maxp);
      Add_Table_Edge (Tag_Vmtx, Tag_Vhea);
      Add_Table_Edge (Tag_Vmtx, Tag_Maxp);
      Add_Table_Edge (Tag_Cmap, Tag_Maxp);
      Add_Table_Edge (Tags.Table_GSUB, Tags.Table_GDEF);
      Add_Table_Edge (Tags.Table_GPOS, Tags.Table_GDEF);
      Add_Table_Edge (Tag_COLR, Tag_CPAL);
      Add_Table_Edge (Tag_CBDT, Tag_CBLC);
      Add_Table_Edge (Tag_CBLC, Tag_Maxp);
      Add_Table_Edge (Tag_Sbix, Tag_Maxp);
      Add_Table_Edge (Tag_SVG, Tag_Maxp);
      Add_Table_Edge (Tag_CFF, Tag_Maxp);
      Add_Table_Edge (Tag_CFF2, Tag_Maxp);

      for Index in 1 .. Request.Glyph_Count loop
         Add_Root
           ((Kind => Internal.Subset_Graphs.Glyph_Node,
             Identifier => Internal.Subset_Graphs.Node_ID (Request.Glyphs (Index))));
      end loop;

      for Index in 1 .. Request.Glyph_Range_Count loop
         Add_Root
           ((Kind => Internal.Subset_Graphs.Glyph_Node,
             Identifier => Internal.Subset_Graphs.Node_ID (Request.Glyph_Ranges (Index).First)));
         if Request.Glyph_Ranges (Index).Last /= Request.Glyph_Ranges (Index).First then
            Add_Root
              ((Kind => Internal.Subset_Graphs.Glyph_Node,
                Identifier => Internal.Subset_Graphs.Node_ID (Request.Glyph_Ranges (Index).Last)));
         end if;
      end loop;

      for Index in 1 .. Request.Code_Point_Range_Count loop
         Add_Root
           ((Kind => Internal.Subset_Graphs.Unicode_Node,
             Identifier => Internal.Subset_Graphs.Node_ID (Request.Code_Point_Ranges (Index).First)));
         if Request.Code_Point_Ranges (Index).Last /= Request.Code_Point_Ranges (Index).First then
            Add_Root
              ((Kind => Internal.Subset_Graphs.Unicode_Node,
                Identifier => Internal.Subset_Graphs.Node_ID (Request.Code_Point_Ranges (Index).Last)));
         end if;
      end loop;

      for Index in 1 .. Request.Axis_Count loop
         Add_Root
           ((Kind => Internal.Subset_Graphs.Variation_Node,
             Identifier => Internal.Subset_Graphs.Node_ID (Packed_Tag (Tags.Table_Tag (Request.Axes (Index))))));
      end loop;

      for Index in 1 .. Request.Named_Instance_Count loop
         Add_Root
           ((Kind => Internal.Subset_Graphs.Variation_Node,
             Identifier => Internal.Subset_Graphs.Node_ID (Request.Named_Instances (Index))));
      end loop;

      for Index in 1 .. Request.Axis_Pin_Count loop
         Add_Root
           ((Kind => Internal.Subset_Graphs.Variation_Node,
             Identifier => Internal.Subset_Graphs.Node_ID
               (Packed_Tag (Tags.Table_Tag (Request.Axis_Pins (Index).Tag)))));
      end loop;

      for Index in 1 .. Request.Palette_Count loop
         Add_Root
           ((Kind => Internal.Subset_Graphs.Color_Node,
             Identifier => Internal.Subset_Graphs.Node_ID (Request.Palettes (Index))));
      end loop;

      for Index in 1 .. Features.Count (Request.Feature_Selections) loop
         Add_Root
           ((Kind => Internal.Subset_Graphs.Layout_Node,
             Identifier => Internal.Subset_Graphs.Node_ID
               (Packed_Tag (Tags.Table_Tag (Features.Tag_At (Request.Feature_Selections, Index))))));
      end loop;

      for Index in 1 .. Request.Script_Count loop
         Add_Root
           ((Kind => Internal.Subset_Graphs.Layout_Node,
             Identifier => Internal.Subset_Graphs.Node_ID (Request.Script_Selections (Index))));
      end loop;

      for Index in 1 .. Request.Language_Count loop
         Add_Root
           ((Kind => Internal.Subset_Graphs.Layout_Node,
             Identifier => Internal.Subset_Graphs.Node_ID (Request.Language_Selections (Index))));
      end loop;

      for Index in 1 .. Request.Name_Count loop
         Add_Root
           ((Kind => Internal.Subset_Graphs.Metadata_Node,
             Identifier => Internal.Subset_Graphs.Node_ID (Request.Names (Index))));
      end loop;

      for Index in 1 .. Request.Dependency_Count loop
         Add_Root (Dependency_Node (Request.Dependencies (Index)));
      end loop;

      if not Results.Is_Success (Status) then
         return;
      end if;

      Internal.Subset_Graphs.Compute_Closure (Graph, Rounds, Status);
      if not Results.Is_Success (Status) then
         return;
      end if;

      Workspace.Closure_Nodes := Internal.Subset_Graphs.Node_Count (Graph);
      Workspace.Closure_Edges := Internal.Subset_Graphs.Edge_Count (Graph);
      Workspace.Closure_Rounds := Rounds;
      Result.Closure_Nodes := Workspace.Closure_Nodes;
      Result.Closure_Edges := Workspace.Closure_Edges;
      Result.Closure_Rounds := Workspace.Closure_Rounds;

      for Index in 1 .. Result.Closure_Nodes loop
         Result.Closure_Node_Items (Index) :=
           Public_Node (Internal.Subset_Graphs.Node_At (Graph, Index));
      end loop;

      for Index in 1 .. Result.Closure_Edges loop
         declare
            Edge : constant Internal.Subset_Graphs.Graph_Edge_Info :=
              Internal.Subset_Graphs.Edge_At (Graph, Index);
         begin
            Result.Closure_Edge_Items (Index) :=
              (From => Public_Node (Edge.From),
               To => Public_Node (Edge.To));
         end;
      end loop;
   end Publish_Closure_Metadata;

   function Defaults return Subset_Request
     with SPARK_Mode
   is
   begin
      return (Glyph_Policy => Retain_Original_Glyph_IDs,
              Table_Policy => Retain_All_Tables,
              Target_Format => Containers.SFNT_Format,
              Unknown_Policy => Preserve_Unknown_Tables_When_Glyph_IDs_Stable,
              Output_Limit => Default_Max_Subset_Output_Length,
              Source_Face => 0,
              Glyphs => [others => 0],
              Glyph_Count => 0,
              Glyph_Ranges => [others => <>],
              Glyph_Range_Count => 0,
              Tables => [others => Tags.Table_GDEF],
              Table_Count => 0,
              Axes => [others => [others => 0]],
              Axis_Count => 0,
              Named_Instances => [others => Fonts.No_Named_Instance],
              Named_Instance_Count => 0,
              Axis_Pins => [others => <>],
              Axis_Pin_Count => 0,
              Palettes => [others => Palette_Index'Last],
              Palette_Count => 0,
              Feature_Selections => Features.Empty,
              Script_Selections => [others => Scripts.Unknown_Script],
              Script_Count => 0,
              Language_Selections => [others => Languages.Default_Language],
              Language_Count => 0,
              Code_Point_Ranges => [others => <>],
              Code_Point_Range_Count => 0,
              Names => [others => OpenType.Names.Copyright_Notice],
              Name_Count => 0,
              Dependencies => [others => <>],
              Dependency_Count => 0);
   end Defaults;

   function With_Glyph_ID_Policy
     (Request : Subset_Request;
      Policy  : Glyph_ID_Policy) return Subset_Request
     with SPARK_Mode
   is
      Updated : Subset_Request := Request;
   begin
      Updated.Glyph_Policy := Policy;
      return Updated;
   end With_Glyph_ID_Policy;

   function With_Table_Retention
     (Request : Subset_Request;
      Policy  : Table_Retention_Policy) return Subset_Request
     with SPARK_Mode
   is
      Updated : Subset_Request := Request;
   begin
      Updated.Table_Policy := Policy;
      return Updated;
   end With_Table_Retention;

   function With_Unknown_Table_Policy
     (Request : Subset_Request;
      Policy  : Unknown_Table_Policy) return Subset_Request
     with SPARK_Mode
   is
      Updated : Subset_Request := Request;
   begin
      Updated.Unknown_Policy := Policy;
      return Updated;
   end With_Unknown_Table_Policy;

   function With_Source_Face_Index
     (Request : Subset_Request;
      Index   : Face_Index) return Subset_Request
     with SPARK_Mode
   is
      Updated : Subset_Request := Request;
   begin
      Updated.Source_Face := Index;
      return Updated;
   end With_Source_Face_Index;

   function Set_Output_Format
     (Request : Subset_Request;
      Format  : Containers.Container_Format;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Set_Output_Format_Checked (Request, Format, Result, Status);
      return Status;
   end Set_Output_Format;

   procedure Set_Output_Format_Checked
     (Request : Subset_Request;
      Format  : Containers.Container_Format;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode
   is
   begin
      Result := Request;
      case Format is
         when Containers.SFNT_Format | Containers.WOFF_Format | Containers.WOFF2_Format =>
            Result.Target_Format := Format;
            Status := Results.Success;

         when Containers.TTC_Format | Containers.OTC_Format =>
            Status := Results.Failure (Errors.Invalid_Argument);
      end case;
   end Set_Output_Format_Checked;

   function Requested_Output_Format
     (Request : Subset_Request) return Containers.Container_Format
     with SPARK_Mode
   is
   begin
      return Request.Target_Format;
   end Requested_Output_Format;

   function Requested_Unknown_Table_Policy
     (Request : Subset_Request) return Unknown_Table_Policy
     with SPARK_Mode
   is
   begin
      return Request.Unknown_Policy;
   end Requested_Unknown_Table_Policy;

   function Set_Output_Length_Limit
     (Request : Subset_Request;
      Limit   : Byte_Count;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Set_Output_Length_Limit_Checked (Request, Limit, Result, Status);
      return Status;
   end Set_Output_Length_Limit;

   procedure Set_Output_Length_Limit_Checked
     (Request : Subset_Request;
      Limit   : Byte_Count;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode
   is
   begin
      Result := Request;
      if Limit = 0 then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      Result.Output_Limit := Limit;
      Status := Results.Success;
   end Set_Output_Length_Limit_Checked;

   function Requested_Output_Length_Limit (Request : Subset_Request) return Byte_Count
     with SPARK_Mode
   is
   begin
      return Request.Output_Limit;
   end Requested_Output_Length_Limit;

   function Requested_Source_Face_Index (Request : Subset_Request) return Face_Index
     with SPARK_Mode
   is
   begin
      return Request.Source_Face;
   end Requested_Source_Face_Index;

   function Include_Glyph
     (Request : Subset_Request;
      Glyph   : Glyph_ID;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Glyph_Checked (Request, Glyph, Result, Status);
      return Status;
   end Include_Glyph;

   procedure Include_Glyph_Checked
     (Request : Subset_Request;
      Glyph   : Glyph_ID;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode
   is
   begin
      Result := Request;
      if Contains_Glyph (Request, Glyph) then
         Status := Results.Success;
         return;
      end if;

      if Request.Glyph_Count = Max_Subset_Glyphs then
         Result := Request;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Result.Glyph_Count := Request.Glyph_Count + 1;
      Result.Glyphs (Result.Glyph_Count) := Glyph;
      Status := Results.Success;
   end Include_Glyph_Checked;

   function Include_Glyph_Range
     (Request : Subset_Request;
      First   : Glyph_ID;
      Last    : Glyph_ID;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Glyph_Range_Checked (Request, First, Last, Result, Status);
      return Status;
   end Include_Glyph_Range;

   procedure Include_Glyph_Range_Checked
     (Request : Subset_Request;
      First   : Glyph_ID;
      Last    : Glyph_ID;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode
   is
   begin
      Result := Request;
      if First > Last then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      if Contains_Glyph_Range (Request, First, Last) then
         Status := Results.Success;
         return;
      end if;

      if Request.Glyph_Range_Count = Max_Subset_Glyph_Ranges then
         Result := Request;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Result.Glyph_Range_Count := Request.Glyph_Range_Count + 1;
      Result.Glyph_Ranges (Result.Glyph_Range_Count) := (First => First, Last => Last);
      Status := Results.Success;
   end Include_Glyph_Range_Checked;

   function Include_Table
     (Request : Subset_Request;
      Tag     : Tags.Table_Tag;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Table_Checked (Request, Tag, Result, Status);
      return Status;
   end Include_Table;

   procedure Include_Table_Checked
     (Request : Subset_Request;
      Tag     : Tags.Table_Tag;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode
   is
   begin
      Result := Request;
      if Contains_Table (Request, Tag) then
         Status := Results.Success;
         return;
      end if;

      if Request.Table_Count = Max_Subset_Tables then
         Result := Request;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Result.Table_Count := Request.Table_Count + 1;
      Result.Tables (Result.Table_Count) := Tag;
      Status := Results.Success;
   end Include_Table_Checked;

   function Include_Axis
     (Request : Subset_Request;
      Tag     : Tags.Axis_Tag;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Axis_Checked (Request, Tag, Result, Status);
      return Status;
   end Include_Axis;

   procedure Include_Axis_Checked
     (Request : Subset_Request;
      Tag     : Tags.Axis_Tag;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode
   is
   begin
      Result := Request;
      if Contains_Axis (Request, Tag) then
         Status := Results.Success;
         return;
      end if;

      if Request.Axis_Count = Max_Subset_Axes then
         Result := Request;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Result.Axis_Count := Request.Axis_Count + 1;
      Result.Axes (Result.Axis_Count) := Tag;
      Status := Results.Success;
   end Include_Axis_Checked;

   function Include_Named_Instance
     (Request  : Subset_Request;
      Instance : Fonts.Named_Instance_ID;
      Result   : out Subset_Request) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Named_Instance_Checked (Request, Instance, Result, Status);
      return Status;
   end Include_Named_Instance;

   procedure Include_Named_Instance_Checked
     (Request  : Subset_Request;
      Instance : Fonts.Named_Instance_ID;
      Result   : out Subset_Request;
      Status   : out Results.Status)
     with SPARK_Mode
   is
      use type Fonts.Named_Instance_ID;
   begin
      Result := Request;
      if Instance = Fonts.No_Named_Instance then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      if Contains_Named_Instance (Request, Instance) then
         Status := Results.Success;
         return;
      end if;

      if Request.Named_Instance_Count = Max_Subset_Named_Instances then
         Result := Request;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Result.Named_Instance_Count := Request.Named_Instance_Count + 1;
      Result.Named_Instances (Result.Named_Instance_Count) := Instance;
      Status := Results.Success;
   end Include_Named_Instance_Checked;

   function Include_Axis_Pin
     (Request : Subset_Request;
      Pin     : Axis_Pin;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Axis_Pin_Checked (Request, Pin, Result, Status);
      return Status;
   end Include_Axis_Pin;

   procedure Include_Axis_Pin_Checked
     (Request : Subset_Request;
      Pin     : Axis_Pin;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode
   is
      use type Tags.Axis_Tag;
   begin
      Result := Request;
      if Pin.Tag = Tags.Axis_Tag'([others => 0]) then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      for Index in 1 .. Request.Axis_Pin_Count loop
         if Request.Axis_Pins (Index).Tag = Pin.Tag then
            Result.Axis_Pins (Index) := Pin;
            Status := Results.Success;
            return;
         end if;
      end loop;

      if Request.Axis_Pin_Count = Max_Subset_Axis_Pins then
         Result := Request;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Result.Axis_Pin_Count := Request.Axis_Pin_Count + 1;
      Result.Axis_Pins (Result.Axis_Pin_Count) := Pin;
      Status := Results.Success;
   end Include_Axis_Pin_Checked;

   function Include_Palette
     (Request : Subset_Request;
      Palette : Palette_Index;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Palette_Checked (Request, Palette, Result, Status);
      return Status;
   end Include_Palette;

   procedure Include_Palette_Checked
     (Request : Subset_Request;
      Palette : Palette_Index;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode
   is
   begin
      Result := Request;
      if Contains_Palette (Request, Palette) then
         Status := Results.Success;
         return;
      end if;

      if Request.Palette_Count = Max_Subset_Palettes then
         Result := Request;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Result.Palette_Count := Request.Palette_Count + 1;
      Result.Palettes (Result.Palette_Count) := Palette;
      Status := Results.Success;
   end Include_Palette_Checked;

   function Include_Color_Glyph
     (Request : Subset_Request;
      Glyph   : Glyph_ID;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Color_Glyph_Checked (Request, Glyph, Result, Status);
      return Status;
   end Include_Color_Glyph;

   procedure Include_Color_Glyph_Checked
     (Request : Subset_Request;
      Glyph   : Glyph_ID;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode
   is
   begin
      if Interfaces.Unsigned_32 (Glyph) > Interfaces.Unsigned_32 (Dependency_ID'Last) then
         Result := Request;
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      Include_Dependency_Checked
        (Request,
         (Kind => Color_Dependency, Identifier => Dependency_ID (Glyph)),
         Result,
         Status);
   end Include_Color_Glyph_Checked;

   function Include_Feature
     (Request : Subset_Request;
      Tag     : Tags.Feature_Tag;
      Value   : Features.Feature_Value;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Feature_Checked (Request, Tag, Value, Result, Status);
      return Status;
   end Include_Feature;

   procedure Include_Feature_Checked
     (Request : Subset_Request;
      Tag     : Tags.Feature_Tag;
      Value   : Features.Feature_Value;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode
   is
   begin
      Result := Request;
      Features.Include_Checked
        (Set => Request.Feature_Selections,
         Tag => Tag,
         Value => Value,
         Result => Result.Feature_Selections,
         Status => Status);

      if not Results.Is_Success (Status) then
         Result := Request;
      end if;
   end Include_Feature_Checked;

   function Include_Feature_Range
     (Request       : Subset_Request;
      Tag           : Tags.Feature_Tag;
      Value         : Features.Feature_Value;
      First_Cluster : Cluster_ID;
      Last_Cluster  : Cluster_ID;
      Result        : out Subset_Request) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Feature_Range_Checked
        (Request => Request,
         Tag => Tag,
         Value => Value,
         First_Cluster => First_Cluster,
         Last_Cluster => Last_Cluster,
         Result => Result,
         Status => Status);
      return Status;
   end Include_Feature_Range;

   procedure Include_Feature_Range_Checked
     (Request       : Subset_Request;
      Tag           : Tags.Feature_Tag;
      Value         : Features.Feature_Value;
      First_Cluster : Cluster_ID;
      Last_Cluster  : Cluster_ID;
      Result        : out Subset_Request;
      Status        : out Results.Status)
     with SPARK_Mode
   is
   begin
      Result := Request;
      Features.Include_Range_Checked
        (Set => Request.Feature_Selections,
         Tag => Tag,
         Value => Value,
         First_Cluster => First_Cluster,
         Last_Cluster => Last_Cluster,
         Result => Result.Feature_Selections,
         Status => Status);

      if not Results.Is_Success (Status) then
         Result := Request;
      end if;
   end Include_Feature_Range_Checked;

   function Include_Script
     (Request : Subset_Request;
      Script  : Scripts.Script_ID;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Script_Checked (Request, Script, Result, Status);
      return Status;
   end Include_Script;

   procedure Include_Script_Checked
     (Request : Subset_Request;
      Script  : Scripts.Script_ID;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode
   is
   begin
      Result := Request;
      if Script = Scripts.Unknown_Script then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      if Contains_Script (Request, Script) then
         Status := Results.Success;
         return;
      end if;

      if Request.Script_Count = Max_Subset_Scripts then
         Result := Request;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Result.Script_Count := Request.Script_Count + 1;
      Result.Script_Selections (Result.Script_Count) := Script;
      Status := Results.Success;
   end Include_Script_Checked;

   function Include_Language
     (Request  : Subset_Request;
      Language : Languages.Language_ID;
      Result   : out Subset_Request) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Language_Checked (Request, Language, Result, Status);
      return Status;
   end Include_Language;

   procedure Include_Language_Checked
     (Request  : Subset_Request;
      Language : Languages.Language_ID;
      Result   : out Subset_Request;
      Status   : out Results.Status)
     with SPARK_Mode
   is
   begin
      Result := Request;
      if Contains_Language (Request, Language) then
         Status := Results.Success;
         return;
      end if;

      if Request.Language_Count = Max_Subset_Languages then
         Result := Request;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Result.Language_Count := Request.Language_Count + 1;
      Result.Language_Selections (Result.Language_Count) := Language;
      Status := Results.Success;
   end Include_Language_Checked;

   function Include_Code_Point
     (Request : Subset_Request;
      Scalar  : Code_Point;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off
   is
   begin
      return Include_Code_Point_Range (Request, Scalar, Scalar, Result);
   end Include_Code_Point;

   procedure Include_Code_Point_Checked
     (Request : Subset_Request;
      Scalar  : Code_Point;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode
   is
   begin
      Include_Code_Point_Range_Checked (Request, Scalar, Scalar, Result, Status);
   end Include_Code_Point_Checked;

   function Include_Code_Point_Range
     (Request : Subset_Request;
      First   : Code_Point;
      Last    : Code_Point;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Code_Point_Range_Checked (Request, First, Last, Result, Status);
      return Status;
   end Include_Code_Point_Range;

   procedure Include_Code_Point_Range_Checked
     (Request : Subset_Request;
      First   : Code_Point;
      Last    : Code_Point;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode
   is
   begin
      Result := Request;
      if First > Last then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      if Contains_Code_Point_Range (Request, First, Last) then
         Status := Results.Success;
         return;
      end if;

      if Request.Code_Point_Range_Count = Max_Subset_Code_Point_Ranges then
         Result := Request;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Result.Code_Point_Range_Count := Request.Code_Point_Range_Count + 1;
      Result.Code_Point_Ranges (Result.Code_Point_Range_Count) :=
        (First => First, Last => Last);
      Status := Results.Success;
   end Include_Code_Point_Range_Checked;

   function Include_Name
     (Request : Subset_Request;
      Name    : OpenType.Names.Name_ID;
      Result  : out Subset_Request) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Name_Checked (Request, Name, Result, Status);
      return Status;
   end Include_Name;

   procedure Include_Name_Checked
     (Request : Subset_Request;
      Name    : OpenType.Names.Name_ID;
      Result  : out Subset_Request;
      Status  : out Results.Status)
     with SPARK_Mode
   is
   begin
      Result := Request;
      if Contains_Name (Request, Name) then
         Status := Results.Success;
         return;
      end if;

      if Request.Name_Count = Max_Subset_Names then
         Result := Request;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Result.Name_Count := Request.Name_Count + 1;
      Result.Names (Result.Name_Count) := Name;
      Status := Results.Success;
   end Include_Name_Checked;

   function Include_Dependency
     (Request    : Subset_Request;
      Dependency : Explicit_Dependency;
      Result     : out Subset_Request) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Dependency_Checked (Request, Dependency, Result, Status);
      return Status;
   end Include_Dependency;

   procedure Include_Dependency_Checked
     (Request    : Subset_Request;
      Dependency : Explicit_Dependency;
      Result     : out Subset_Request;
      Status     : out Results.Status)
     with SPARK_Mode
   is
   begin
      Result := Request;
      if Contains_Dependency (Request, Dependency) then
         Status := Results.Success;
         return;
      end if;

      if Request.Dependency_Count = Max_Subset_Dependencies then
         Result := Request;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Result.Dependency_Count := Request.Dependency_Count + 1;
      Result.Dependencies (Result.Dependency_Count) := Dependency;
      Status := Results.Success;
   end Include_Dependency_Checked;

   procedure Reset (Workspace : out Subset_Workspace)
     with SPARK_Mode
   is
   begin
      Workspace := (Retained_Tables => 0,
                    Closure_Nodes => 0,
                    Closure_Edges => 0,
                    Closure_Rounds => 0);
   end Reset;

   function Estimate_SFNT_Output_Length
     (Source   : Faces.Face;
      Request  : Subset_Request;
      Required : out Byte_Count) return Results.Status
     with SPARK_Mode => Off
   is
      Tables : Table_Selection_Array;
      Retained_Count : Natural := 0;
      Status : Results.Status;
      Total : Interfaces.Unsigned_64;
   begin
      Required := 0;
      Select_Tables (Source, Request, Tables, Retained_Count, Status);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Total := Interfaces.Unsigned_64 (Header_Size);
      for Rank in 1 .. Retained_Count loop
         declare
            Index : constant Positive := Rank_Index (Tables, Retained_Count, Rank);
            Info : constant Faces.Table_Info := Tables (Index).Info;
         begin
            Total :=
              Total
              + Interfaces.Unsigned_64 (Record_Size)
              + Interfaces.Unsigned_64 (Aligned_Length (Byte_Count (Faces.Original_Length (Info))));
         end;
      end loop;

      if Total > Interfaces.Unsigned_64 (Byte_Count'Last) then
         return Results.Failure (Errors.Arithmetic_Overflow);
      end if;

      Required := Byte_Count (Total);
      return Check_Output_Limit (Request, Required);
   end Estimate_SFNT_Output_Length;

   function Estimate_WOFF_Output_Length
     (Source   : Faces.Face;
      Request  : Subset_Request;
      Required : out Byte_Count) return Results.Status
     with SPARK_Mode => Off
   is
      Tables : Table_Selection_Array;
      Retained_Count : Natural := 0;
      Status : Results.Status;
      Total : Interfaces.Unsigned_64;
   begin
      Required := 0;
      Select_Tables (Source, Request, Tables, Retained_Count, Status);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Total := Interfaces.Unsigned_64 (WOFF_Header_Size);
      for Rank in 1 .. Retained_Count loop
         declare
            Index : constant Positive := Rank_Index (Tables, Retained_Count, Rank);
            Info : constant Faces.Table_Info := Tables (Index).Info;
         begin
            Total :=
              Total
              + Interfaces.Unsigned_64 (WOFF_Record_Size)
              + Interfaces.Unsigned_64 (Aligned_Length (Byte_Count (Faces.Original_Length (Info))));
         end;
      end loop;

      if Total > Interfaces.Unsigned_64 (Byte_Count'Last) then
         return Results.Failure (Errors.Arithmetic_Overflow);
      end if;

      Required := Byte_Count (Total);
      return Check_Output_Limit (Request, Required);
   end Estimate_WOFF_Output_Length;

   function Estimate_WOFF2_Output_Length
     (Source   : Faces.Face;
      Request  : Subset_Request;
      Required : out Byte_Count) return Results.Status
     with SPARK_Mode => Off
   is
      Tables : Table_Selection_Array;
      Retained_Count : Natural := 0;
      Status : Results.Status;
      Total : Interfaces.Unsigned_64;
      Tag_Index : Natural;
   begin
      Required := 0;
      Select_Tables (Source, Request, Tables, Retained_Count, Status);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Total := Interfaces.Unsigned_64 (WOFF2_Header_Size);
      for Rank in 1 .. Retained_Count loop
         declare
            Index : constant Positive := Rank_Index (Tables, Retained_Count, Rank);
            Info : constant Faces.Table_Info := Tables (Index).Info;
            Length : constant Byte_Count := Byte_Count (Faces.Original_Length (Info));
         begin
            if Length = 0 then
               return Results.Failure (Errors.Invalid_Argument);
            end if;

            Total := Total + 1 + Interfaces.Unsigned_64 (Base_128_Length (Length));
            if not WOFF2_Known_Tag_Index (Faces.Tag (Info), Tag_Index) then
               Total := Total + 4;
            end if;

            Total := Total + Interfaces.Unsigned_64 (Length);
         end;
      end loop;

      if Total > Interfaces.Unsigned_64 (Byte_Count'Last) then
         return Results.Failure (Errors.Arithmetic_Overflow);
      end if;

      Required := Byte_Count (Total);
      return Check_Output_Limit (Request, Required);
   end Estimate_WOFF2_Output_Length;

   function Estimate_Output_Length
     (Source   : Faces.Face;
      Request  : Subset_Request;
      Required : out Byte_Count) return Results.Status
     with SPARK_Mode => Off
   is
   begin
      case Request.Target_Format is
         when Containers.SFNT_Format =>
            return Estimate_SFNT_Output_Length (Source, Request, Required);

         when Containers.WOFF_Format =>
            return Estimate_WOFF_Output_Length (Source, Request, Required);

         when Containers.WOFF2_Format =>
            return Estimate_WOFF2_Output_Length (Source, Request, Required);

         when Containers.TTC_Format | Containers.OTC_Format =>
            Required := 0;
            return Results.Failure (Errors.Invalid_Argument);
      end case;
   end Estimate_Output_Length;

   function Subset_To_SFNT
     (Source    : Faces.Face;
      Request   : Subset_Request;
      Workspace : in out Subset_Workspace;
      Output    : not null Output_Buffer_Access;
      Result    : out Subset_Result) return Results.Status
     with SPARK_Mode => Off
   is
      Writer : Internal.Byte_Writers.Byte_Writer :=
        Internal.Byte_Writers.Create (Internal.Byte_Writers.Writable_Byte_Array_Access (Output));
      Tables : Table_Selection_Array;
      Retained_Count : Natural := 0;
      Status : Results.Status;
      Search_Range : Natural := 16;
      Entry_Selector : Natural := 0;
      Range_Shift : Natural := 0;
      Power : Natural := 1;
      Payload_Offset : Byte_Count;
      Cursor : Byte_Count;
      Stored_Checksum : Interfaces.Unsigned_32;
      Font_Checksum : Interfaces.Unsigned_32;
      Adjustment : Interfaces.Unsigned_32;
      Head_Adjustment_Offset : Byte_Count := 0;
      Has_Head_Adjustment : Boolean := False;
      Reopened : Faces.Face;
      Required : Byte_Count;
   begin
      Clear_Result (Request, Result);
      Reset (Workspace);

      Status := Estimate_SFNT_Output_Length (Source, Request, Required);
      if not Results.Is_Success (Status) then
         if Results.Code (Status) = Errors.Resource_Limit_Exceeded then
            Append_Output_Limit_Diagnostic (Result);
         end if;
         return Status;
      elsif Required > Byte_Count (Output.all'Length) then
         Append_Output_Capacity_Diagnostic (Result);
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      Select_Tables (Source, Request, Tables, Retained_Count, Status);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      while Power * 2 <= Retained_Count loop
         Power := Power * 2;
         Entry_Selector := Entry_Selector + 1;
      end loop;

      Search_Range := Power * 16;
      Range_Shift := Retained_Count * 16 - Search_Range;
      Payload_Offset := Header_Size + Byte_Count (Retained_Count) * Record_Size;
      Cursor := Payload_Offset;

      Status := Internal.Byte_Writers.Write_U32_BE (Writer, Signature_TrueType);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Internal.Byte_Writers.Write_U16_BE (Writer, Retained_Count);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Internal.Byte_Writers.Write_U16_BE (Writer, Search_Range);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Internal.Byte_Writers.Write_U16_BE (Writer, Entry_Selector);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Internal.Byte_Writers.Write_U16_BE (Writer, Range_Shift);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      for Rank in 1 .. Retained_Count loop
         declare
            Index : constant Positive := Rank_Index (Tables, Retained_Count, Rank);
            Info : constant Faces.Table_Info := Tables (Index).Info;
         begin
            Status := Table_Checksum (Source, Info, Stored_Checksum);
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Status :=
              Internal.Byte_Writers.Write_U32_BE
                (Writer, Packed_Tag (Faces.Tag (Info)));
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Status := Internal.Byte_Writers.Write_U32_BE (Writer, Stored_Checksum);
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Status := Internal.Byte_Writers.Write_U32_BE (Writer, Interfaces.Unsigned_32 (Cursor));
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Status :=
              Internal.Byte_Writers.Write_U32_BE
                (Writer, Interfaces.Unsigned_32 (Faces.Original_Length (Info)));
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Cursor := Cursor + Aligned_Length (Byte_Count (Faces.Original_Length (Info)));
         end;
      end loop;

      for Rank in 1 .. Retained_Count loop
         declare
            Index : constant Positive := Rank_Index (Tables, Retained_Count, Rank);
            Info : constant Faces.Table_Info := Tables (Index).Info;
            Start : Byte_Count;
         begin
            Start := Internal.Byte_Writers.Length (Writer);
            Status := Write_Table (Source, Info, Writer);
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            if Faces.Tag (Info) = Tag_Head and then Faces.Original_Length (Info) >= 12 then
               Head_Adjustment_Offset := Start + 8;
               Has_Head_Adjustment := True;
               Status := Internal.Byte_Writers.Write_U32_BE_At (Writer, Head_Adjustment_Offset, 0);
               if not Results.Is_Success (Status) then
                  return Status;
               end if;
            end if;

            Status := Internal.Byte_Writers.Pad_To (Writer, 4);
            if not Results.Is_Success (Status) then
               return Status;
            end if;
         end;
      end loop;

      Result.Written := Internal.Byte_Writers.Length (Writer);
      if Has_Head_Adjustment then
         Status := Whole_Checksum (Output, Result.Written, Font_Checksum);
         if not Results.Is_Success (Status) then
            Result.Written := 0;
            return Status;
         end if;

         Adjustment := Checksum_Adjustment_Target - Font_Checksum;
         Status := Internal.Byte_Writers.Write_U32_BE_At (Writer, Head_Adjustment_Offset, Adjustment);
         if not Results.Is_Success (Status) then
            Result.Written := 0;
            return Status;
         end if;
      end if;

      Status := Faces.From_Borrowed_Bytes (Output.all'Unrestricted_Access, Reopened);
      if not Results.Is_Success (Status) then
         Result.Written := 0;
         return Status;
      end if;

      Result.Successful := True;
      Result.Format := Containers.SFNT_Format;
      Publish_Table_Metadata (Source, Tables, Retained_Count, Result, Status);
      if not Results.Is_Success (Status) then
         Result.Written := 0;
         Result.Successful := False;
         return Status;
      end if;
      Result.Face := Reopened;
      Status := Faces.Fingerprints.SHA256 (Result.Face, Result.Fingerprint);
      if not Results.Is_Success (Status) then
         Result.Written := 0;
         Result.Successful := False;
         return Status;
      end if;
      Status := Faces.Fingerprints.SHA256 (Source, Result.Source_Fingerprint_Value);
      if not Results.Is_Success (Status) then
         Result.Written := 0;
         Result.Successful := False;
         return Status;
      end if;
      Publish_Request_Metadata (Source, Request, Result, Status);
      if not Results.Is_Success (Status) then
         Result.Written := 0;
         Result.Successful := False;
         return Status;
      end if;
      Workspace.Retained_Tables := Retained_Count;
      Publish_Closure_Metadata (Request, Tables, Retained_Count, Workspace, Result, Status);
      if not Results.Is_Success (Status) then
         Result.Written := 0;
         Result.Successful := False;
         return Status;
      end if;

      return Results.Success;
   end Subset_To_SFNT;

   function Subset_To_WOFF
     (Source    : Faces.Face;
      Request   : Subset_Request;
      Workspace : in out Subset_Workspace;
      Output    : not null Output_Buffer_Access;
      Result    : out Subset_Result) return Results.Status
     with SPARK_Mode => Off
   is
      Writer : Internal.Byte_Writers.Byte_Writer :=
        Internal.Byte_Writers.Create (Internal.Byte_Writers.Writable_Byte_Array_Access (Output));
      Tables : Table_Selection_Array;
      Retained_Count : Natural := 0;
      Status : Results.Status;
      Payload_Offset : Byte_Count;
      Cursor : Byte_Count;
      Total_SFNT_Size : Byte_Count;
      Reopened : Faces.Face;
      Stored_Checksum : Interfaces.Unsigned_32;
      Required : Byte_Count;
   begin
      Clear_Result (Request, Result);
      Reset (Workspace);

      Status := Estimate_WOFF_Output_Length (Source, Request, Required);
      if not Results.Is_Success (Status) then
         if Results.Code (Status) = Errors.Resource_Limit_Exceeded then
            Append_Output_Limit_Diagnostic (Result);
         end if;
         return Status;
      elsif Required /= Byte_Count (Output.all'Length) then
         Append_Output_Capacity_Diagnostic (Result);
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      Select_Tables (Source, Request, Tables, Retained_Count, Status);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Payload_Offset := WOFF_Header_Size + Byte_Count (Retained_Count) * WOFF_Record_Size;
      Cursor := Payload_Offset;
      Total_SFNT_Size := Header_Size + Byte_Count (Retained_Count) * Record_Size;

      for Rank in 1 .. Retained_Count loop
         declare
            Index : constant Positive := Rank_Index (Tables, Retained_Count, Rank);
            Info : constant Faces.Table_Info := Tables (Index).Info;
         begin
            Total_SFNT_Size := Total_SFNT_Size + Aligned_Length (Byte_Count (Faces.Original_Length (Info)));
            Cursor := Cursor + Aligned_Length (Byte_Count (Faces.Original_Length (Info)));
         end;
      end loop;

      Status := Internal.Byte_Writers.Write_U32_BE (Writer, Signature_WOFF);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Internal.Byte_Writers.Write_U32_BE (Writer, Signature_TrueType);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Internal.Byte_Writers.Write_U32_BE (Writer, Interfaces.Unsigned_32 (Cursor));
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Internal.Byte_Writers.Write_U16_BE (Writer, Retained_Count);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Internal.Byte_Writers.Write_U32_BE (Writer, Interfaces.Unsigned_32 (Total_SFNT_Size));
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      for Ignored in 1 .. 5 loop
         Status := Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         if not Results.Is_Success (Status) then
            return Status;
         end if;
      end loop;

      Cursor := Payload_Offset;
      for Rank in 1 .. Retained_Count loop
         declare
            Index : constant Positive := Rank_Index (Tables, Retained_Count, Rank);
            Info : constant Faces.Table_Info := Tables (Index).Info;
            Length : constant Byte_Count := Byte_Count (Faces.Original_Length (Info));
         begin
            Status := Table_Checksum (Source, Info, Stored_Checksum);
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Status := Internal.Byte_Writers.Write_U32_BE (Writer, Packed_Tag (Faces.Tag (Info)));
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Status := Internal.Byte_Writers.Write_U32_BE (Writer, Interfaces.Unsigned_32 (Cursor));
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Status := Internal.Byte_Writers.Write_U32_BE (Writer, Interfaces.Unsigned_32 (Length));
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Status := Internal.Byte_Writers.Write_U32_BE (Writer, Interfaces.Unsigned_32 (Length));
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Status := Internal.Byte_Writers.Write_U32_BE (Writer, Stored_Checksum);
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Cursor := Cursor + Aligned_Length (Length);
         end;
      end loop;

      for Rank in 1 .. Retained_Count loop
         declare
            Index : constant Positive := Rank_Index (Tables, Retained_Count, Rank);
         begin
            Status := Write_Table (Source, Tables (Index).Info, Writer);
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Status := Internal.Byte_Writers.Pad_To (Writer, 4);
            if not Results.Is_Success (Status) then
               return Status;
            end if;
         end;
      end loop;

      Result.Written := Internal.Byte_Writers.Length (Writer);
      Status := Faces.From_Borrowed_Bytes (Output.all'Unrestricted_Access, Reopened);
      if not Results.Is_Success (Status) then
         Result.Written := 0;
         return Status;
      end if;

      Result.Successful := True;
      Result.Format := Containers.WOFF_Format;
      Publish_Table_Metadata (Source, Tables, Retained_Count, Result, Status);
      if not Results.Is_Success (Status) then
         Result.Written := 0;
         Result.Successful := False;
         return Status;
      end if;
      Result.Face := Reopened;
      Status := Faces.Fingerprints.SHA256 (Result.Face, Result.Fingerprint);
      if not Results.Is_Success (Status) then
         Result.Written := 0;
         Result.Successful := False;
         return Status;
      end if;
      Status := Faces.Fingerprints.SHA256 (Source, Result.Source_Fingerprint_Value);
      if not Results.Is_Success (Status) then
         Result.Written := 0;
         Result.Successful := False;
         return Status;
      end if;
      Publish_Request_Metadata (Source, Request, Result, Status);
      if not Results.Is_Success (Status) then
         Result.Written := 0;
         Result.Successful := False;
         return Status;
      end if;
      Workspace.Retained_Tables := Retained_Count;
      Publish_Closure_Metadata (Request, Tables, Retained_Count, Workspace, Result, Status);
      if not Results.Is_Success (Status) then
         Result.Written := 0;
         Result.Successful := False;
         return Status;
      end if;
      return Results.Success;
   end Subset_To_WOFF;

   function Subset_To_WOFF2
     (Source    : Faces.Face;
      Request   : Subset_Request;
      Workspace : in out Subset_Workspace;
      Output    : not null Output_Buffer_Access;
      Result    : out Subset_Result) return Results.Status
     with SPARK_Mode => Off
   is
      Writer : Internal.Byte_Writers.Byte_Writer :=
        Internal.Byte_Writers.Create (Internal.Byte_Writers.Writable_Byte_Array_Access (Output));
      Tables : Table_Selection_Array;
      Retained_Count : Natural := 0;
      Status : Results.Status;
      Required : Byte_Count;
      Total_SFNT_Size : Interfaces.Unsigned_32;
      Total_Payload_Size : Interfaces.Unsigned_32 := 0;
      Reopened : Faces.Face;
      Tag_Index : Natural;
   begin
      Clear_Result (Request, Result);
      Reset (Workspace);

      Status := Estimate_WOFF2_Output_Length (Source, Request, Required);
      if not Results.Is_Success (Status) then
         if Results.Code (Status) = Errors.Resource_Limit_Exceeded then
            Append_Output_Limit_Diagnostic (Result);
         end if;
         return Status;
      elsif Required /= Byte_Count (Output.all'Length) then
         Append_Output_Capacity_Diagnostic (Result);
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      Select_Tables (Source, Request, Tables, Retained_Count, Status);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Total_SFNT_Size :=
        Interfaces.Unsigned_32 (Header_Size + Byte_Count (Retained_Count) * Record_Size);
      for Rank in 1 .. Retained_Count loop
         declare
            Index : constant Positive := Rank_Index (Tables, Retained_Count, Rank);
            Length : constant Byte_Count := Byte_Count (Faces.Original_Length (Tables (Index).Info));
         begin
            Total_SFNT_Size := Total_SFNT_Size + Interfaces.Unsigned_32 (Aligned_Length (Length));
            Total_Payload_Size := Total_Payload_Size + Interfaces.Unsigned_32 (Length);
         end;
      end loop;

      Status := Internal.Byte_Writers.Write_U32_BE (Writer, Signature_WOFF2);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Internal.Byte_Writers.Write_U32_BE (Writer, Signature_TrueType);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Internal.Byte_Writers.Write_U32_BE (Writer, Interfaces.Unsigned_32 (Required));
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Internal.Byte_Writers.Write_U16_BE (Writer, Retained_Count);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Internal.Byte_Writers.Write_U32_BE (Writer, Total_SFNT_Size);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Internal.Byte_Writers.Write_U32_BE (Writer, Total_Payload_Size);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Internal.Byte_Writers.Write_U16_BE (Writer, 0);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      for Ignored in 1 .. 5 loop
         Status := Internal.Byte_Writers.Write_U32_BE (Writer, 0);
         if not Results.Is_Success (Status) then
            return Status;
         end if;
      end loop;

      for Rank in 1 .. Retained_Count loop
         declare
            Index : constant Positive := Rank_Index (Tables, Retained_Count, Rank);
            Info : constant Faces.Table_Info := Tables (Index).Info;
            Length : constant Byte_Count := Byte_Count (Faces.Original_Length (Info));
         begin
            if WOFF2_Known_Tag_Index (Faces.Tag (Info), Tag_Index) then
               Status := Internal.Byte_Writers.Write_Byte (Writer, Byte (Tag_Index));
            else
               Status := Internal.Byte_Writers.Write_Byte (Writer, 63);
               if Results.Is_Success (Status) then
                  Status := Internal.Byte_Writers.Write_U32_BE (Writer, Packed_Tag (Faces.Tag (Info)));
               end if;
            end if;
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Status := Write_Base_128 (Writer, Length);
            if not Results.Is_Success (Status) then
               return Status;
            end if;
         end;
      end loop;

      for Rank in 1 .. Retained_Count loop
         declare
            Index : constant Positive := Rank_Index (Tables, Retained_Count, Rank);
         begin
            Status := Write_Table (Source, Tables (Index).Info, Writer);
            if not Results.Is_Success (Status) then
               return Status;
            end if;
         end;
      end loop;

      Result.Written := Internal.Byte_Writers.Length (Writer);
      Status := Faces.From_Borrowed_Bytes (Output.all'Unrestricted_Access, Reopened);
      if not Results.Is_Success (Status) then
         Result.Written := 0;
         return Status;
      end if;

      Result.Successful := True;
      Result.Format := Containers.WOFF2_Format;
      Publish_Table_Metadata (Source, Tables, Retained_Count, Result, Status);
      if not Results.Is_Success (Status) then
         Result.Written := 0;
         Result.Successful := False;
         return Status;
      end if;
      Result.Face := Reopened;
      Status := Faces.Fingerprints.SHA256 (Result.Face, Result.Fingerprint);
      if not Results.Is_Success (Status) then
         Result.Written := 0;
         Result.Successful := False;
         return Status;
      end if;
      Status := Faces.Fingerprints.SHA256 (Source, Result.Source_Fingerprint_Value);
      if not Results.Is_Success (Status) then
         Result.Written := 0;
         Result.Successful := False;
         return Status;
      end if;
      Publish_Request_Metadata (Source, Request, Result, Status);
      if not Results.Is_Success (Status) then
         Result.Written := 0;
         Result.Successful := False;
         return Status;
      end if;
      Workspace.Retained_Tables := Retained_Count;
      Publish_Closure_Metadata (Request, Tables, Retained_Count, Workspace, Result, Status);
      if not Results.Is_Success (Status) then
         Result.Written := 0;
         Result.Successful := False;
         return Status;
      end if;

      return Results.Success;
   end Subset_To_WOFF2;

   function Subset_To_Output
     (Source    : Faces.Face;
      Request   : Subset_Request;
      Workspace : in out Subset_Workspace;
      Output    : not null Output_Buffer_Access;
      Result    : out Subset_Result) return Results.Status
     with SPARK_Mode => Off
   is
   begin
      case Request.Target_Format is
         when Containers.SFNT_Format =>
            return Subset_To_SFNT (Source, Request, Workspace, Output, Result);

         when Containers.WOFF_Format =>
            return Subset_To_WOFF (Source, Request, Workspace, Output, Result);

         when Containers.WOFF2_Format =>
            return Subset_To_WOFF2 (Source, Request, Workspace, Output, Result);

         when Containers.TTC_Format | Containers.OTC_Format =>
            Clear_Result (Request, Result);
            Reset (Workspace);
            return Results.Failure (Errors.Invalid_Argument);
      end case;
   end Subset_To_Output;

   function Write_Output
     (Result : Subset_Result;
      Output : not null Output_Buffer_Access;
      Sink   : in out Output_Sink'Class) return Results.Status
     with SPARK_Mode => Off
   is
      Last : constant Byte_Count := Output_Length (Result);
      Last_Index : Positive;
   begin
      if not Is_Success (Result)
        or else Last = 0
        or else Last > Byte_Count (Output.all'Length)
      then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Last_Index := Output.all'First + Natural (Last) - 1;
      return Write (Sink, Output.all (Output.all'First .. Last_Index));
   end Write_Output;

   function Write_Output_File
     (Result         : Subset_Result;
      Output         : not null Output_Buffer_Access;
      Path           : String;
      Temporary_Path : String) return Results.Status
     with SPARK_Mode => Off
   is
      File : Ada.Streams.Stream_IO.File_Type;
      Item : Ada.Streams.Stream_Element_Array (1 .. 1);
      Last : constant Byte_Count := Output_Length (Result);
   begin
      if not Is_Success (Result)
        or else Last = 0
        or else Last > Byte_Count (Output.all'Length)
        or else Path'Length = 0
        or else Temporary_Path'Length = 0
        or else Path = Temporary_Path
        or else Ada.Directories.Exists (Path)
      then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      if Ada.Directories.Exists (Temporary_Path) then
         Ada.Directories.Delete_File (Temporary_Path);
      end if;

      Ada.Streams.Stream_IO.Create
        (File => File,
         Mode => Ada.Streams.Stream_IO.Out_File,
         Name => Temporary_Path);

      for Index in 1 .. Last loop
         Item (1) := Ada.Streams.Stream_Element (Output.all (Positive (Index)));
         Ada.Streams.Stream_IO.Write (File, Item);
      end loop;

      Ada.Streams.Stream_IO.Close (File);

      Ada.Directories.Rename
        (Old_Name => Temporary_Path,
         New_Name => Path);

      return Results.Success;
   exception
      when others =>
         if Ada.Streams.Stream_IO.Is_Open (File) then
            begin
               Ada.Streams.Stream_IO.Close (File);
            exception
               when others =>
                  null;
            end;
         end if;

         if Ada.Directories.Exists (Temporary_Path) then
            begin
               Ada.Directories.Delete_File (Temporary_Path);
            exception
               when others =>
                  null;
            end;
         end if;

         return Results.Failure (Errors.Internal_Error);
   end Write_Output_File;

   function Is_Success (Result : Subset_Result) return Boolean
     with SPARK_Mode
   is
   begin
      return Result.Successful;
   end Is_Success;

   function Output_Length (Result : Subset_Result) return Byte_Count
     with SPARK_Mode
   is
   begin
      return Result.Written;
   end Output_Length;

   function Output_Format (Result : Subset_Result) return Containers.Container_Format
     with SPARK_Mode
   is
   begin
      if not Result.Successful then
         return Containers.SFNT_Format;
      end if;

      return Result.Format;
   end Output_Format;

   function Output_Glyph_ID_Policy (Result : Subset_Result) return Glyph_ID_Policy
     with SPARK_Mode
   is
   begin
      if not Result.Successful then
         return Retain_Original_Glyph_IDs;
      end if;

      return Result.Policy;
   end Output_Glyph_ID_Policy;

   function Output_Table_Retention_Policy
     (Result : Subset_Result) return Table_Retention_Policy
     with SPARK_Mode
   is
   begin
      if not Result.Successful then
         return Retain_All_Tables;
      end if;

      return Result.Table_Policy;
   end Output_Table_Retention_Policy;

   function Output_Unknown_Table_Policy
     (Result : Subset_Result) return Unknown_Table_Policy
     with SPARK_Mode
   is
   begin
      if not Result.Successful then
         return Preserve_Unknown_Tables_When_Glyph_IDs_Stable;
      end if;

      return Result.Unknown_Policy;
   end Output_Unknown_Table_Policy;

   function Image (Policy : Glyph_ID_Policy) return String is
   begin
      case Policy is
         when Retain_Original_Glyph_IDs =>
            return "retain-original-glyph-ids";
         when Dense_Renumbering =>
            return "dense-renumbering";
      end case;
   end Image;

   function Image (Policy : Table_Retention_Policy) return String is
   begin
      case Policy is
         when Retain_All_Tables =>
            return "retain-all-tables";
         when Retain_Requested_Tables =>
            return "retain-requested-tables";
      end case;
   end Image;

   function Image (Policy : Unknown_Table_Policy) return String is
   begin
      case Policy is
         when Drop_Unknown_Tables =>
            return "drop-unknown-tables";
         when Preserve_Unknown_Tables_When_Glyph_IDs_Stable =>
            return "preserve-unknown-tables-when-glyph-ids-stable";
         when Preserve_Unknown_Tables_Unconditionally =>
            return "preserve-unknown-tables-unconditionally";
      end case;
   end Image;

   function Image (Reason : Retention_Reason) return String is
   begin
      case Reason is
         when Directly_Requested =>
            return "directly-requested";
         when Transitively_Required =>
            return "transitively-required";
         when Policy_Retained =>
            return "policy-retained";
         when Compatibility_Retained =>
            return "compatibility-retained";
      end case;
   end Image;

   function Image (Kind : Dependency_Kind) return String is
   begin
      case Kind is
         when Unicode_Dependency =>
            return "unicode";
         when Glyph_Dependency =>
            return "glyph";
         when Layout_Dependency =>
            return "layout";
         when Color_Dependency =>
            return "color";
         when Variation_Dependency =>
            return "variation";
         when Metadata_Dependency =>
            return "metadata";
         when Table_Dependency =>
            return "table";
      end case;
   end Image;

   function Output_Length_Limit (Result : Subset_Result) return Byte_Count
     with SPARK_Mode
   is
   begin
      if not Result.Successful then
         return Default_Max_Subset_Output_Length;
      end if;

      return Result.Output_Limit;
   end Output_Length_Limit;

   function Output_Source_Face_Index (Result : Subset_Result) return Face_Index
     with SPARK_Mode
   is
   begin
      if not Result.Successful then
         return 0;
      end if;

      return Result.Source_Face;
   end Output_Source_Face_Index;

   function Output_Fingerprint
     (Result : Subset_Result) return Faces.Fingerprints.SHA256_Fingerprint
     with SPARK_Mode
   is
   begin
      if not Result.Successful then
         return [others => 0];
      end if;

      return Result.Fingerprint;
   end Output_Fingerprint;

   function Source_Fingerprint
     (Result : Subset_Result) return Faces.Fingerprints.SHA256_Fingerprint
     with SPARK_Mode
   is
   begin
      if not Result.Successful then
         return [others => 0];
      end if;

      return Result.Source_Fingerprint_Value;
   end Source_Fingerprint;

   function Diagnostic_Count (Result : Subset_Result) return Natural
     with SPARK_Mode
   is
   begin
      return Diagnostics.Count (Result.Diagnostic_Items);
   end Diagnostic_Count;

   function Diagnostic_At
     (Result : Subset_Result;
      Index  : Positive) return Diagnostics.Diagnostic
     with SPARK_Mode
   is
   begin
      return Diagnostics.Diagnostic_At (Result.Diagnostic_Items, Index);
   end Diagnostic_At;

   function Closure_Node_Count (Result : Subset_Result) return Natural
     with SPARK_Mode
   is
   begin
      return Result.Closure_Nodes;
   end Closure_Node_Count;

   function Closure_Node
     (Result : Subset_Result;
      Index  : Positive) return Explicit_Dependency
     with SPARK_Mode
   is
   begin
      if Index > Result.Closure_Nodes then
         return (Kind => Glyph_Dependency, Identifier => 0);
      end if;

      return Result.Closure_Node_Items (Index);
   end Closure_Node;

   function Closure_Edge_Count (Result : Subset_Result) return Natural
     with SPARK_Mode
   is
   begin
      return Result.Closure_Edges;
   end Closure_Edge_Count;

   function Closure_Graph_Edge
     (Result : Subset_Result;
      Index  : Positive) return Closure_Edge
     with SPARK_Mode
   is
      Default : constant Explicit_Dependency :=
        (Kind => Glyph_Dependency, Identifier => 0);
   begin
      if Index > Result.Closure_Edges then
         return (From => Default, To => Default);
      end if;

      return Result.Closure_Edge_Items (Index);
   end Closure_Graph_Edge;

   function Closure_Round_Count (Result : Subset_Result) return Natural
     with SPARK_Mode
   is
   begin
      return Result.Closure_Rounds;
   end Closure_Round_Count;

   function Retained_Table_Count (Result : Subset_Result) return Natural
     with SPARK_Mode
   is
   begin
      return Result.Tables;
   end Retained_Table_Count;

   function Retained_Table
     (Result : Subset_Result;
      Index  : Positive) return Tags.Table_Tag
     with SPARK_Mode
   is
   begin
      if Index > Result.Tables then
         return Tags.Table_GDEF;
      end if;

      return Result.Table_Tags (Index);
   end Retained_Table;

   function Retained_Table_Reason
     (Result : Subset_Result;
      Index  : Positive) return Retention_Reason
     with SPARK_Mode
   is
   begin
      if Index > Result.Tables then
         return Policy_Retained;
      end if;

      return Result.Table_Reasons (Index);
   end Retained_Table_Reason;

   function Retained_Table_Length
     (Result : Subset_Result;
      Index  : Positive) return Table_Length
     with SPARK_Mode
   is
   begin
      if Index > Result.Tables then
         return 0;
      end if;

      return Result.Table_Lengths (Index);
   end Retained_Table_Length;

   function Retained_Table_Checksum
     (Result : Subset_Result;
      Index  : Positive) return Table_Checksum_Value
     with SPARK_Mode
   is
   begin
      if Index > Result.Tables then
         return 0;
      end if;

      return Result.Table_Checksums (Index);
   end Retained_Table_Checksum;

   function Retained_Glyph_Count (Result : Subset_Result) return Natural
     with SPARK_Mode
   is
   begin
      return Result.Glyph_Count;
   end Retained_Glyph_Count;

   function Retained_Glyph
     (Result : Subset_Result;
      Index  : Positive) return Glyph_ID
     with SPARK_Mode
   is
   begin
      if Index > Result.Glyph_Count then
         return 0;
      end if;

      return Result.Glyphs (Index);
   end Retained_Glyph;

   function Retained_Glyph_Reason
     (Result : Subset_Result;
      Index  : Positive) return Retention_Reason
     with SPARK_Mode
   is
   begin
      if Index > Result.Glyph_Count then
         return Policy_Retained;
      end if;

      return Result.Glyph_Reasons (Index);
   end Retained_Glyph_Reason;

   function Retained_Glyph_Range_Count (Result : Subset_Result) return Natural
     with SPARK_Mode
   is
   begin
      return Result.Glyph_Range_Count;
   end Retained_Glyph_Range_Count;

   function Retained_Glyph_Range
     (Result : Subset_Result;
      Index  : Positive) return Glyph_Range
     with SPARK_Mode
   is
   begin
      if Index > Result.Glyph_Range_Count then
         return (First => 0, Last => 0);
      end if;

      return Result.Glyph_Ranges (Index);
   end Retained_Glyph_Range;

   function Retained_Glyph_Range_Reason
     (Result : Subset_Result;
      Index  : Positive) return Retention_Reason
     with SPARK_Mode
   is
   begin
      if Index > Result.Glyph_Range_Count then
         return Policy_Retained;
      end if;

      return Result.Glyph_Range_Reasons (Index);
   end Retained_Glyph_Range_Reason;

   function Retained_Axis_Count (Result : Subset_Result) return Natural
     with SPARK_Mode
   is
   begin
      return Result.Axis_Count;
   end Retained_Axis_Count;

   function Retained_Axis
     (Result : Subset_Result;
      Index  : Positive) return Tags.Axis_Tag
     with SPARK_Mode
   is
   begin
      if Index > Result.Axis_Count then
         return [others => 0];
      end if;

      return Result.Axes (Index);
   end Retained_Axis;

   function Retained_Named_Instance_Count (Result : Subset_Result) return Natural
     with SPARK_Mode
   is
   begin
      return Result.Named_Instance_Count;
   end Retained_Named_Instance_Count;

   function Retained_Named_Instance
     (Result : Subset_Result;
      Index  : Positive) return Fonts.Named_Instance_ID
     with SPARK_Mode
   is
   begin
      if Index > Result.Named_Instance_Count then
         return Fonts.No_Named_Instance;
      end if;

      return Result.Named_Instances (Index);
   end Retained_Named_Instance;

   function Retained_Axis_Pin_Count (Result : Subset_Result) return Natural
     with SPARK_Mode
   is
   begin
      return Result.Axis_Pin_Count;
   end Retained_Axis_Pin_Count;

   function Retained_Axis_Pin
     (Result : Subset_Result;
      Index  : Positive) return Axis_Pin
     with SPARK_Mode
   is
   begin
      if Index > Result.Axis_Pin_Count then
         return (Tag => [others => 0], Coordinate => 0);
      end if;

      return Result.Axis_Pins (Index);
   end Retained_Axis_Pin;

   function Retained_Palette_Count (Result : Subset_Result) return Natural
     with SPARK_Mode
   is
   begin
      return Result.Palette_Count;
   end Retained_Palette_Count;

   function Retained_Palette
     (Result : Subset_Result;
      Index  : Positive) return Palette_Index
     with SPARK_Mode
   is
   begin
      if Index > Result.Palette_Count then
         return Palette_Index'Last;
      end if;

      return Result.Palettes (Index);
   end Retained_Palette;

   function Retained_Feature_Count (Result : Subset_Result) return Natural
     with SPARK_Mode
   is
   begin
      return Features.Count (Result.Feature_Selections);
   end Retained_Feature_Count;

   function Retained_Feature_Tag
     (Result : Subset_Result;
      Index  : Positive) return Tags.Feature_Tag
     with SPARK_Mode
   is
   begin
      return Features.Tag_At (Result.Feature_Selections, Index);
   end Retained_Feature_Tag;

   function Retained_Feature_Value
     (Result : Subset_Result;
      Index  : Positive) return Features.Feature_Value
     with SPARK_Mode
   is
   begin
      return Features.Value_At (Result.Feature_Selections, Index);
   end Retained_Feature_Value;

   function Retained_Feature_First_Cluster
     (Result : Subset_Result;
      Index  : Positive) return Cluster_ID
     with SPARK_Mode
   is
   begin
      return Features.First_Cluster_At (Result.Feature_Selections, Index);
   end Retained_Feature_First_Cluster;

   function Retained_Feature_Last_Cluster
     (Result : Subset_Result;
      Index  : Positive) return Cluster_ID
     with SPARK_Mode
   is
   begin
      return Features.Last_Cluster_At (Result.Feature_Selections, Index);
   end Retained_Feature_Last_Cluster;

   function Retained_Script_Count (Result : Subset_Result) return Natural
     with SPARK_Mode
   is
   begin
      return Result.Script_Count;
   end Retained_Script_Count;

   function Retained_Script
     (Result : Subset_Result;
      Index  : Positive) return Scripts.Script_ID
     with SPARK_Mode
   is
   begin
      if Index > Result.Script_Count then
         return Scripts.Unknown_Script;
      end if;

      return Result.Script_Selections (Index);
   end Retained_Script;

   function Retained_Language_Count (Result : Subset_Result) return Natural
     with SPARK_Mode
   is
   begin
      return Result.Language_Count;
   end Retained_Language_Count;

   function Retained_Language
     (Result : Subset_Result;
      Index  : Positive) return Languages.Language_ID
     with SPARK_Mode
   is
   begin
      if Index > Result.Language_Count then
         return Languages.Default_Language;
      end if;

      return Result.Language_Selections (Index);
   end Retained_Language;

   function Retained_Code_Point_Range_Count (Result : Subset_Result) return Natural
     with SPARK_Mode
   is
   begin
      return Result.Code_Point_Range_Count;
   end Retained_Code_Point_Range_Count;

   function Retained_Code_Point_Range
     (Result : Subset_Result;
      Index  : Positive) return Code_Point_Range
     with SPARK_Mode
   is
   begin
      if Index > Result.Code_Point_Range_Count then
         return (First => 0, Last => 0);
      end if;

      return Result.Code_Point_Ranges (Index);
   end Retained_Code_Point_Range;

   function Retained_Name_Count (Result : Subset_Result) return Natural
     with SPARK_Mode
   is
   begin
      return Result.Name_Count;
   end Retained_Name_Count;

   function Retained_Name
     (Result : Subset_Result;
      Index  : Positive) return OpenType.Names.Name_ID
     with SPARK_Mode
   is
   begin
      if Index > Result.Name_Count then
         return OpenType.Names.Copyright_Notice;
      end if;

      return Result.Names (Index);
   end Retained_Name;

   function Retained_Dependency_Count (Result : Subset_Result) return Natural
     with SPARK_Mode
   is
   begin
      return Result.Dependency_Count;
   end Retained_Dependency_Count;

   function Retained_Dependency
     (Result : Subset_Result;
      Index  : Positive) return Explicit_Dependency
     with SPARK_Mode
   is
   begin
      if Index > Result.Dependency_Count then
         return (Kind => Glyph_Dependency, Identifier => 0);
      end if;

      return Result.Dependencies (Index);
   end Retained_Dependency;

   function Serialize_Result
     (Result  : Subset_Result;
      Output  : in out String;
      Written : out Natural) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Serialize_Result_Checked (Result, Output, Written, Status);
      return Status;
   end Serialize_Result;

   procedure Serialize_Result_Checked
     (Result  : Subset_Result;
      Output  : in out String;
      Written : out Natural;
      Status  : out Results.Status)
     with SPARK_Mode
   is
      Cursor : Natural := 0;
      Dense_Base : Interfaces.Unsigned_64;

      function Has_Capacity (Length : Natural) return Boolean is
        (Cursor <= Output'Length and then Length <= Output'Length - Cursor);

      procedure Put (Text : String; Status : in out Results.Status);

      procedure Put_Boolean (Value : Boolean; Status : in out Results.Status);

      procedure Put_U64 (Value : Interfaces.Unsigned_64; Status : in out Results.Status);

      procedure Put_I64 (Value : Long_Long_Integer; Status : in out Results.Status);

      procedure Put_Tag_Bytes
        (Value  : Tags.Tag_Value;
         Status : in out Results.Status);

      procedure Put_Fingerprint
        (Value  : Faces.Fingerprints.SHA256_Fingerprint;
         Status : in out Results.Status);

      procedure Put_Dependency
        (Value  : Explicit_Dependency;
         Status : in out Results.Status);

      procedure Put_Diagnostic
        (Value  : Diagnostics.Diagnostic;
         Status : in out Results.Status);

      procedure Put (Text : String; Status : in out Results.Status) is
      begin
         if not Results.Is_Success (Status) then
            return;
         end if;

         if not Has_Capacity (Text'Length) then
            Status := Results.Failure (Errors.Capacity_Exceeded);
            return;
         end if;

         for Index in Text'Range loop
            Cursor := Cursor + 1;
            Output (Output'First + Cursor - 1) := Text (Index);
         end loop;
      end Put;

      procedure Put_Boolean (Value : Boolean; Status : in out Results.Status) is
      begin
         Put ((if Value then "true" else "false"), Status);
      end Put_Boolean;

      procedure Put_U64 (Value : Interfaces.Unsigned_64; Status : in out Results.Status) is
         Buffer : String (1 .. 20) := [others => '0'];
         First : Positive := Buffer'Last;
         Current : Interfaces.Unsigned_64 := Value;
      begin
         loop
            Buffer (First) :=
              Character'Val
                (Character'Pos ('0')
                 + Natural (Current mod Interfaces.Unsigned_64 (10)));
            Current := Current / Interfaces.Unsigned_64 (10);
            exit when Current = 0;
            First := First - 1;
         end loop;

         Put (Buffer (First .. Buffer'Last), Status);
      end Put_U64;

      procedure Put_I64 (Value : Long_Long_Integer; Status : in out Results.Status) is
      begin
         if Value < 0 then
            Put ("-", Status);
            Put_U64 (Interfaces.Unsigned_64 (-Value), Status);
         else
            Put_U64 (Interfaces.Unsigned_64 (Value), Status);
         end if;
      end Put_I64;

      procedure Put_Tag_Bytes
        (Value  : Tags.Tag_Value;
         Status : in out Results.Status)
      is
      begin
         Put ("[", Status);
         for Index in Value'Range loop
            if Index > Value'First then
               Put (",", Status);
            end if;

            Put_U64 (Interfaces.Unsigned_64 (Value (Index)), Status);
         end loop;
         Put ("]", Status);
      end Put_Tag_Bytes;

      procedure Put_Fingerprint
        (Value  : Faces.Fingerprints.SHA256_Fingerprint;
         Status : in out Results.Status)
      is
         Hex : constant String := "0123456789abcdef";
      begin
         Put ("""", Status);
         for Index in Value'Range loop
            Put
              (Hex (Natural (Value (Index) / 16) + 1)
               & Hex (Natural (Value (Index) mod 16) + 1),
               Status);
         end loop;
         Put ("""", Status);
      end Put_Fingerprint;

      procedure Put_Dependency
        (Value  : Explicit_Dependency;
         Status : in out Results.Status)
      is
      begin
         Put ("{""kind"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Dependency_Kind'Pos (Value.Kind)), Status);
         Put (",""identifier"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Value.Identifier), Status);
         Put ("}", Status);
      end Put_Dependency;

      procedure Put_Diagnostic
        (Value  : Diagnostics.Diagnostic;
         Status : in out Results.Status)
      is
      begin
         Put ("{""id"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Diagnostics.ID (Value)), Status);
         Put (",""severity"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Errors.Severity'Pos (Diagnostics.Level (Value))), Status);
         Put (",""subsystem"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Diagnostics.Subsystem'Pos (Diagnostics.Area (Value))), Status);
         Put (",""code"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Errors.Error_Code'Pos (Diagnostics.Code (Value))), Status);
         Put ("}", Status);
      end Put_Diagnostic;
   begin
      Status := Results.Success;
      Put ("{""schema_version"":1,""kind"":""subset_result"",""success"":", Status);
      Put_Boolean (Result.Successful, Status);
      Put (",""output_length"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Result.Written), Status);
      Put (",""output_length_limit"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Output_Length_Limit (Result)), Status);
      Put (",""source_face_index"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Output_Source_Face_Index (Result)), Status);
      Put (",""output_format"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Containers.Container_Format'Pos (Output_Format (Result))), Status);
      Put (",""glyph_id_policy"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Glyph_ID_Policy'Pos (Output_Glyph_ID_Policy (Result))), Status);
      Put (",""table_retention_policy"":", Status);
      Put_U64
        (Interfaces.Unsigned_64 (Table_Retention_Policy'Pos (Output_Table_Retention_Policy (Result))), Status);
      Put (",""unknown_table_policy"":", Status);
      Put_U64
        (Interfaces.Unsigned_64 (Unknown_Table_Policy'Pos (Output_Unknown_Table_Policy (Result))), Status);
      Put (",""output_fingerprint"":", Status);
      Put_Fingerprint (Output_Fingerprint (Result), Status);
      Put (",""source_fingerprint"":", Status);
      Put_Fingerprint (Source_Fingerprint (Result), Status);
      Put (",""closure_node_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Result.Closure_Nodes), Status);
      Put (",""closure_edge_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Result.Closure_Edges), Status);
      Put (",""closure_round_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Result.Closure_Rounds), Status);
      Put (",""closure_nodes"":[", Status);
      for Index in 1 .. Result.Closure_Nodes loop
         if Index > 1 then
            Put (",", Status);
         end if;

         Put_Dependency (Result.Closure_Node_Items (Index), Status);
      end loop;
      Put ("]", Status);
      Put (",""closure_edges"":[", Status);
      for Index in 1 .. Result.Closure_Edges loop
         if Index > 1 then
            Put (",", Status);
         end if;

         Put ("{""from"":", Status);
         Put_Dependency (Result.Closure_Edge_Items (Index).From, Status);
         Put (",""to"":", Status);
         Put_Dependency (Result.Closure_Edge_Items (Index).To, Status);
         Put ("}", Status);
      end loop;
      Put ("]", Status);
      Put (",""table_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Result.Tables), Status);
      Put (",""glyph_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Result.Glyph_Count), Status);
      Put (",""glyph_range_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Result.Glyph_Range_Count), Status);
      Put (",""code_point_range_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Result.Code_Point_Range_Count), Status);
      Put (",""axis_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Result.Axis_Count), Status);
      Put (",""named_instance_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Result.Named_Instance_Count), Status);
      Put (",""axis_pin_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Result.Axis_Pin_Count), Status);
      Put (",""palette_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Result.Palette_Count), Status);
      Put (",""feature_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Features.Count (Result.Feature_Selections)), Status);
      Put (",""script_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Result.Script_Count), Status);
      Put (",""language_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Result.Language_Count), Status);
      Put (",""name_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Result.Name_Count), Status);
      Put (",""dependency_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Result.Dependency_Count), Status);
      Put (",""diagnostic_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Diagnostic_Count (Result)), Status);
      Put (",""tables"":[", Status);
      for Index in 1 .. Result.Tables loop
         if Index > 1 then
            Put (",", Status);
         end if;

         Put ("{""tag_bytes"":", Status);
         Put_Tag_Bytes (Tags.Tag_Value (Result.Table_Tags (Index)), Status);
         Put (",""reason"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Retention_Reason'Pos (Result.Table_Reasons (Index))), Status);
         Put (",""length"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Result.Table_Lengths (Index)), Status);
         Put (",""checksum"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Result.Table_Checksums (Index)), Status);
         Put ("}", Status);
      end loop;
      Put ("]", Status);
      Put (",""glyphs"":[", Status);
      for Index in 1 .. Result.Glyph_Count loop
         if Index > 1 then
            Put (",", Status);
         end if;

         Put_U64 (Interfaces.Unsigned_64 (Result.Glyphs (Index)), Status);
      end loop;
      Put ("]", Status);
      Put (",""glyph_reasons"":[", Status);
      for Index in 1 .. Result.Glyph_Count loop
         if Index > 1 then
            Put (",", Status);
         end if;

         Put_U64 (Interfaces.Unsigned_64 (Retention_Reason'Pos (Result.Glyph_Reasons (Index))), Status);
      end loop;
      Put ("]", Status);
      Put (",""glyph_ranges"":[", Status);
      for Index in 1 .. Result.Glyph_Range_Count loop
         if Index > 1 then
            Put (",", Status);
         end if;

         Put ("{""first"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Result.Glyph_Ranges (Index).First), Status);
         Put (",""last"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Result.Glyph_Ranges (Index).Last), Status);
         Put ("}", Status);
      end loop;
      Put ("]", Status);
      Put (",""glyph_range_reasons"":[", Status);
      for Index in 1 .. Result.Glyph_Range_Count loop
         if Index > 1 then
            Put (",", Status);
         end if;

         Put_U64 (Interfaces.Unsigned_64 (Retention_Reason'Pos (Result.Glyph_Range_Reasons (Index))), Status);
      end loop;
      Put ("]", Status);
      Put (",""glyph_map_entries"":[", Status);
      for Index in 1 .. Result.Glyph_Count loop
         if Index > 1 then
            Put (",", Status);
         end if;

         Put ("{""old_first"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Result.Glyphs (Index)), Status);
         Put (",""old_last"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Result.Glyphs (Index)), Status);
         Put (",""new_first"":", Status);
         if Result.Policy = Dense_Renumbering then
            Put_U64 (Interfaces.Unsigned_64 (Index - 1), Status);
         else
            Put_U64 (Interfaces.Unsigned_64 (Result.Glyphs (Index)), Status);
         end if;
         Put ("}", Status);
      end loop;
      Dense_Base := Interfaces.Unsigned_64 (Result.Glyph_Count);
      for Index in 1 .. Result.Glyph_Range_Count loop
         if Result.Glyph_Count > 0 or else Index > 1 then
            Put (",", Status);
         end if;

         Put ("{""old_first"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Result.Glyph_Ranges (Index).First), Status);
         Put (",""old_last"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Result.Glyph_Ranges (Index).Last), Status);
         Put (",""new_first"":", Status);
         if Result.Policy = Dense_Renumbering then
            Put_U64 (Dense_Base, Status);
         else
            Put_U64 (Interfaces.Unsigned_64 (Result.Glyph_Ranges (Index).First), Status);
         end if;
         Put ("}", Status);
         Dense_Base :=
           Dense_Base
           + Interfaces.Unsigned_64 (Result.Glyph_Ranges (Index).Last)
           - Interfaces.Unsigned_64 (Result.Glyph_Ranges (Index).First)
           + 1;
      end loop;
      Put ("]", Status);
      Put (",""code_point_ranges"":[", Status);
      for Index in 1 .. Result.Code_Point_Range_Count loop
         if Index > 1 then
            Put (",", Status);
         end if;

         Put ("{""first"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Result.Code_Point_Ranges (Index).First), Status);
         Put (",""last"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Result.Code_Point_Ranges (Index).Last), Status);
         Put ("}", Status);
      end loop;
      Put ("]", Status);
      Put (",""axes"":[", Status);
      for Index in 1 .. Result.Axis_Count loop
         if Index > 1 then
            Put (",", Status);
         end if;

         Put_Tag_Bytes (Tags.Tag_Value (Result.Axes (Index)), Status);
      end loop;
      Put ("]", Status);
      Put (",""named_instances"":[", Status);
      for Index in 1 .. Result.Named_Instance_Count loop
         if Index > 1 then
            Put (",", Status);
         end if;

         Put_U64 (Interfaces.Unsigned_64 (Result.Named_Instances (Index)), Status);
      end loop;
      Put ("]", Status);
      Put (",""axis_pins"":[", Status);
      for Index in 1 .. Result.Axis_Pin_Count loop
         if Index > 1 then
            Put (",", Status);
         end if;

         Put ("{""tag_bytes"":", Status);
         Put_Tag_Bytes (Tags.Tag_Value (Result.Axis_Pins (Index).Tag), Status);
         Put (",""coordinate"":", Status);
         Put_I64 (Long_Long_Integer (Result.Axis_Pins (Index).Coordinate), Status);
         Put ("}", Status);
      end loop;
      Put ("]", Status);
      Put (",""palettes"":[", Status);
      for Index in 1 .. Result.Palette_Count loop
         if Index > 1 then
            Put (",", Status);
         end if;

         Put_U64 (Interfaces.Unsigned_64 (Result.Palettes (Index)), Status);
      end loop;
      Put ("]", Status);
      Put (",""features"":[", Status);
      for Index in 1 .. Features.Count (Result.Feature_Selections) loop
         if Index > 1 then
            Put (",", Status);
         end if;

         Put ("{""tag_bytes"":", Status);
         Put_Tag_Bytes (Tags.Tag_Value (Features.Tag_At (Result.Feature_Selections, Index)), Status);
         Put (",""value"":", Status);
         Put_I64 (Long_Long_Integer (Features.Value_At (Result.Feature_Selections, Index)), Status);
         Put (",""first_cluster"":", Status);
         Put_U64
           (Interfaces.Unsigned_64 (Features.First_Cluster_At (Result.Feature_Selections, Index)), Status);
         Put (",""last_cluster"":", Status);
         Put_U64
           (Interfaces.Unsigned_64 (Features.Last_Cluster_At (Result.Feature_Selections, Index)), Status);
         Put ("}", Status);
      end loop;
      Put ("]", Status);
      Put (",""scripts"":[", Status);
      for Index in 1 .. Result.Script_Count loop
         if Index > 1 then
            Put (",", Status);
         end if;

         Put_U64 (Interfaces.Unsigned_64 (Result.Script_Selections (Index)), Status);
      end loop;
      Put ("]", Status);
      Put (",""languages"":[", Status);
      for Index in 1 .. Result.Language_Count loop
         if Index > 1 then
            Put (",", Status);
         end if;

         Put_U64 (Interfaces.Unsigned_64 (Result.Language_Selections (Index)), Status);
      end loop;
      Put ("]", Status);
      Put (",""names"":[", Status);
      for Index in 1 .. Result.Name_Count loop
         if Index > 1 then
            Put (",", Status);
         end if;

         Put_U64 (Interfaces.Unsigned_64 (Result.Names (Index)), Status);
      end loop;
      Put ("]", Status);
      Put (",""dependencies"":[", Status);
      for Index in 1 .. Result.Dependency_Count loop
         if Index > 1 then
            Put (",", Status);
         end if;

         Put_Dependency (Result.Dependencies (Index), Status);
      end loop;
      Put ("]", Status);
      Put (",""diagnostics"":[", Status);
      for Index in 1 .. Diagnostic_Count (Result) loop
         if Index > 1 then
            Put (",", Status);
         end if;

         Put_Diagnostic (Diagnostic_At (Result, Index), Status);
      end loop;
      Put ("]", Status);
      Put ("}", Status);

      if not Results.Is_Success (Status) then
         Written := 0;
         return;
      end if;

      Written := Cursor;
      Status := Results.Success;
   end Serialize_Result_Checked;

   function Reopened_Face (Result : Subset_Result) return Faces.Face
     with SPARK_Mode => Off
   is
   begin
      return Result.Face;
   end Reopened_Face;

   function Old_To_New_Glyph
     (Result    : Subset_Result;
      Old_Glyph : Glyph_ID;
      New_Glyph : out Glyph_ID) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Old_To_New_Glyph_Checked (Result, Old_Glyph, New_Glyph, Status);
      return Status;
   end Old_To_New_Glyph;

   procedure Old_To_New_Glyph_Checked
     (Result    : Subset_Result;
      Old_Glyph : Glyph_ID;
      New_Glyph : out Glyph_ID;
      Status    : out Results.Status)
     with SPARK_Mode
   is
      Dense_Base : Interfaces.Unsigned_64 := Interfaces.Unsigned_64 (Result.Glyph_Count);
      New_Index  : Interfaces.Unsigned_64;
   begin
      New_Glyph := 0;
      if not Result.Successful then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      for Index in 1 .. Result.Glyph_Count loop
         if Result.Glyphs (Index) = Old_Glyph then
            if Result.Policy = Dense_Renumbering then
               New_Glyph := Glyph_ID (Index - 1);
            else
               New_Glyph := Old_Glyph;
            end if;
            Status := Results.Success;
            return;
         end if;
      end loop;

      for Index in 1 .. Result.Glyph_Range_Count loop
         declare
            First : constant Glyph_ID := Result.Glyph_Ranges (Index).First;
            Last  : constant Glyph_ID := Result.Glyph_Ranges (Index).Last;
         begin
            if Old_Glyph >= First and then Old_Glyph <= Last then
               if Result.Policy = Dense_Renumbering then
                  New_Index :=
                    Dense_Base + Interfaces.Unsigned_64 (Old_Glyph - First);
                  if New_Index > Interfaces.Unsigned_64 (Glyph_ID'Last) then
                     Status := Results.Failure (Errors.Arithmetic_Overflow);
                     return;
                  end if;

                  New_Glyph := Glyph_ID (New_Index);
               else
                  New_Glyph := Old_Glyph;
               end if;
               Status := Results.Success;
               return;
            end if;

            Dense_Base :=
              Dense_Base
              + Interfaces.Unsigned_64 (Last)
              - Interfaces.Unsigned_64 (First)
              + 1;
         end;
      end loop;

      Status := Results.Failure (Errors.Invalid_Argument);
   end Old_To_New_Glyph_Checked;

   function New_To_Old_Glyph
     (Result    : Subset_Result;
      New_Glyph : Glyph_ID;
      Old_Glyph : out Glyph_ID) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      New_To_Old_Glyph_Checked (Result, New_Glyph, Old_Glyph, Status);
      return Status;
   end New_To_Old_Glyph;

   procedure New_To_Old_Glyph_Checked
     (Result    : Subset_Result;
      New_Glyph : Glyph_ID;
      Old_Glyph : out Glyph_ID;
      Status    : out Results.Status)
     with SPARK_Mode
   is
      Dense_Index : Interfaces.Unsigned_64 := Interfaces.Unsigned_64 (New_Glyph);
      Range_Size  : Interfaces.Unsigned_64;
      Old_Index   : Interfaces.Unsigned_64;
   begin
      Old_Glyph := 0;
      if not Result.Successful then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      if Result.Policy /= Dense_Renumbering then
         for Index in 1 .. Result.Glyph_Count loop
            if Result.Glyphs (Index) = New_Glyph then
               Old_Glyph := New_Glyph;
               Status := Results.Success;
               return;
            end if;
         end loop;

         for Index in 1 .. Result.Glyph_Range_Count loop
            if New_Glyph >= Result.Glyph_Ranges (Index).First
              and then New_Glyph <= Result.Glyph_Ranges (Index).Last
            then
               Old_Glyph := New_Glyph;
               Status := Results.Success;
               return;
            end if;
         end loop;

         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      if Dense_Index < Interfaces.Unsigned_64 (Result.Glyph_Count) then
         Old_Glyph := Result.Glyphs (Positive (Dense_Index + 1));
         Status := Results.Success;
         return;
      end if;

      Dense_Index := Dense_Index - Interfaces.Unsigned_64 (Result.Glyph_Count);
      for Index in 1 .. Result.Glyph_Range_Count loop
         Range_Size :=
           Interfaces.Unsigned_64 (Result.Glyph_Ranges (Index).Last)
           - Interfaces.Unsigned_64 (Result.Glyph_Ranges (Index).First)
           + 1;

         if Dense_Index < Range_Size then
            Old_Index :=
              Interfaces.Unsigned_64 (Result.Glyph_Ranges (Index).First)
              + Dense_Index;
            if Old_Index > Interfaces.Unsigned_64 (Glyph_ID'Last) then
               Status := Results.Failure (Errors.Arithmetic_Overflow);
               return;
            end if;

            Old_Glyph := Glyph_ID (Old_Index);
            Status := Results.Success;
            return;
         end if;

         Dense_Index := Dense_Index - Range_Size;
      end loop;

      Status := Results.Failure (Errors.Invalid_Argument);
   end New_To_Old_Glyph_Checked;
end Shaping.Subsetting;
