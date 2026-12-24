with Shaping.Faces.Storage;
with Shaping.Containers.WOFF;
with Shaping.Containers.WOFF.Reconstruction;
with Shaping.Containers.WOFF2;
with Shaping.Containers.WOFF2.Reconstruction;
with Shaping.Errors;
with Shaping.Generated.OpenType_Avar;
with Shaping.Generated.OpenType_CBDT;
with Shaping.Generated.OpenType_CBLC;
with Shaping.Generated.OpenType_COLR;
with Shaping.Generated.OpenType_CPAL;
with Shaping.Generated.OpenType_Fvar;
with Shaping.Generated.OpenType_Gvar;
with Shaping.Generated.OpenType_Hvar;
with Shaping.Generated.OpenType_Mvar;
with Shaping.Generated.OpenType_Sbix;
with Shaping.Generated.OpenType_SVG;
with Shaping.Generated.OpenType_Vvar;
with Shaping.Internal.SFNT;

package body Shaping.Faces is
   use type Containers.Container_Format;
   use type Errors.Error_Code;
   use type Interfaces.Unsigned_32;
   use type Interfaces.Unsigned_64;
   use type Tags.Table_Tag;

   function Packed_Tag (Tag : Tags.Table_Tag) return Interfaces.Unsigned_32;

   function To_Table_Tag (Value : Interfaces.Unsigned_32) return Tags.Table_Tag;

   function To_Table_Info
     (Info : Internal.SFNT.Table_Directory_Record) return Table_Info;

   function View (Item : Face) return Internal.Byte_Views.Byte_View;

   function Invalid_Status return Results.Status;

   function Has_Table_Bytes
     (Item : Face;
      Info : Table_Info) return Boolean;

   function Absolute_Offset
     (View   : Table_View;
      Offset : Table_Offset;
      Count  : Table_Length;
      Value  : out Byte_Count) return Results.Status;

   function Same_WOFF_Table
     (Left  : Table_Info;
      Right : Containers.WOFF.Table_Info) return Boolean;

   function Same_WOFF2_Table
     (Left  : Table_Info;
      Right : Containers.WOFF2.Table_Info) return Boolean;

   function Read_CPAL
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_CPAL.CPAL_Table) return Results.Status;

   function Read_Avar
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_Avar.Avar_Table) return Results.Status;

   function Read_Fvar
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_Fvar.Fvar_Table) return Results.Status;

   function Read_Mvar
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_Mvar.Mvar_Table) return Results.Status;

   function Read_Hvar
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_Hvar.Hvar_Table) return Results.Status;

   function Read_Gvar
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_Gvar.Gvar_Table) return Results.Status;

   function Read_Vvar
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_Vvar.Vvar_Table) return Results.Status;

   function Read_CBDT
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_CBDT.CBDT_Table) return Results.Status;

   function Read_CBLC
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_CBLC.CBLC_Table) return Results.Status;

   function Read_COLR
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_COLR.COLR_Table) return Results.Status;

   function Read_Sbix
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_Sbix.Sbix_Table) return Results.Status;

   function Read_Maxp_Glyph_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status;

   function Read_SVG
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_SVG.SVG_Table) return Results.Status;

   function Packed_Tag (Tag : Tags.Table_Tag) return Interfaces.Unsigned_32 is
   begin
      return
        Interfaces.Unsigned_32 (Tag (1)) * 16#01_00_00_00#
        + Interfaces.Unsigned_32 (Tag (2)) * 16#00_01_00_00#
        + Interfaces.Unsigned_32 (Tag (3)) * 16#00_00_01_00#
        + Interfaces.Unsigned_32 (Tag (4));
   end Packed_Tag;

   function To_Table_Tag (Value : Interfaces.Unsigned_32) return Tags.Table_Tag is
   begin
      return
        [1 => Byte ((Value / 16#01_00_00_00#) mod 16#100#),
         2 => Byte ((Value / 16#00_01_00_00#) mod 16#100#),
         3 => Byte ((Value / 16#00_00_01_00#) mod 16#100#),
         4 => Byte (Value mod 16#100#)];
   end To_Table_Tag;

   function To_Table_Info
     (Info : Internal.SFNT.Table_Directory_Record) return Table_Info
   is
   begin
      return
        (Stored_Tag => To_Table_Tag (Info.Tag),
         Stored_Offset => Table_Offset (Info.Offset),
         Stored_Length => Table_Length (Info.Length),
         Stored_Original_Length => Table_Length (Info.Original_Length),
         Stored_Transformed_Length => Table_Length (Info.Transformed_Length),
         Stored_Transform_Version => Info.Transform_Version,
         Stored_Checksum => Info.Checksum);
   end To_Table_Info;

   function View (Item : Face) return Internal.Byte_Views.Byte_View is
   begin
      return Internal.Byte_Views.Borrow (Item.Data);
   end View;

   function Invalid_Status return Results.Status is
   begin
      return Results.Failure (Errors.Invalid_Argument);
   end Invalid_Status;

   procedure Adjust (Item : in out Face) is
      Copy : Owned_Byte_Array_Access;
   begin
      if Item.Owned_Data = null then
         return;
      end if;

      Copy := new Byte_Array'(Item.Owned_Data.all);
      Item.Owned_Data := Copy;
      Item.Data := Byte_Array_Access (Copy);
   end Adjust;

   procedure Finalize (Item : in out Face) is
   begin
      if Item.Owned_Data /= null then
         Storage.Release (Item.Owned_Data);
      end if;

      Item.Valid := False;
      Item.Data := null;
      Item.Format := Containers.SFNT_Format;
      Item.Faces := 0;
      Item.First_Tables := 0;
   end Finalize;

   function Has_Table_Bytes
     (Item : Face;
      Info : Table_Info) return Boolean
   is
      Source : constant Internal.Byte_Views.Byte_View := View (Item);
   begin
      return Item.Valid
        and then Internal.Byte_Views.Has_Bytes
          (Source,
           Byte_Count (Info.Stored_Offset),
           Byte_Count (Info.Stored_Length));
   end Has_Table_Bytes;

   function Direct_Table
     (Item : Face;
      Info : Table_Info;
      View : out Internal.Byte_Views.Byte_View) return Boolean
   is
   begin
      View := Internal.Byte_Views.Borrow (Item.Data);
      if not Item.Valid or else Item.Data = null
        or else Item.Format in Containers.WOFF_Format | Containers.WOFF2_Format
        or else not Internal.Byte_Views.Has_Bytes
          (View, Byte_Count (Info.Stored_Offset), Byte_Count (Info.Stored_Original_Length))
      then
         return False;
      end if;
      View := Internal.Byte_Views.Borrow_Slice
        (Item.Data, Byte_Count (Info.Stored_Offset), Byte_Count (Info.Stored_Original_Length));
      return True;
   end Direct_Table;

   function Absolute_Offset
     (View   : Table_View;
      Offset : Table_Offset;
      Count  : Table_Length;
      Value  : out Byte_Count) return Results.Status
   is
      End_Offset : constant Interfaces.Unsigned_64 :=
        Interfaces.Unsigned_64 (Offset) + Interfaces.Unsigned_64 (Count);
      Absolute : constant Interfaces.Unsigned_64 :=
        Interfaces.Unsigned_64 (View.Stored_Offset)
        + Interfaces.Unsigned_64 (Offset);
   begin
      Value := 0;

      if not View.Valid or else End_Offset > Interfaces.Unsigned_64 (View.Stored_Length) then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      if Absolute > Interfaces.Unsigned_64 (Byte_Count'Last) then
         return Results.Failure (Errors.Arithmetic_Overflow);
      end if;

      Value := Byte_Count (Absolute);
      return Results.Success;
   end Absolute_Offset;

   function Same_WOFF_Table
     (Left  : Table_Info;
      Right : Containers.WOFF.Table_Info) return Boolean
   is
   begin
      return Left.Stored_Tag = Containers.WOFF.Tag (Right)
        and then Left.Stored_Offset = Containers.WOFF.Offset (Right)
        and then Left.Stored_Length = Containers.WOFF.Length (Right)
        and then Left.Stored_Original_Length = Containers.WOFF.Original_Length (Right)
        and then Left.Stored_Checksum = Containers.WOFF.Checksum (Right);
   end Same_WOFF_Table;

   function Same_WOFF2_Table
     (Left  : Table_Info;
      Right : Containers.WOFF2.Table_Info) return Boolean
   is
   begin
      return Left.Stored_Tag = Containers.WOFF2.Tag (Right)
        and then Left.Stored_Offset = Containers.WOFF2.Offset (Right)
        and then Left.Stored_Length = Containers.WOFF2.Length (Right)
        and then Left.Stored_Original_Length = Containers.WOFF2.Original_Length (Right)
        and then Left.Stored_Transformed_Length = Containers.WOFF2.Transformed_Length (Right)
        and then Left.Stored_Transform_Version = Containers.WOFF2.Transform_Version (Right)
        and then Left.Stored_Checksum = Containers.WOFF2.Checksum (Right);
   end Same_WOFF2_Table;

   function Read_CPAL
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_CPAL.CPAL_Table) return Results.Status
   is
      CPAL_Tag : constant Tags.Table_Tag :=
        [1 => 16#43#, 2 => 16#50#, 3 => 16#41#, 4 => 16#4C#];
      Max_CPAL_Bytes : constant Table_Length :=
        Table_Length (12 + Generated.OpenType_CPAL.Max_Palettes * 2
                      + 12
                      + Generated.OpenType_CPAL.Max_Palettes * 4
                      + Generated.OpenType_CPAL.Max_Palettes * 2
                      + Generated.OpenType_CPAL.Max_Palette_Entries * 2
                      + Generated.OpenType_CPAL.Max_Palettes
                      * Generated.OpenType_CPAL.Max_Palette_Entries * 4);
      Info : Table_Info;
      Status : Results.Status;
   begin
      Status := Find_Table (Item, Face_Number, CPAL_Tag, Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Info.Stored_Original_Length = 0 then
         return Results.Failure (Errors.Malformed_Font);
      elsif Info.Stored_Original_Length > Max_CPAL_Bytes then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      declare
         Data : aliased Byte_Array := [1 .. Positive (Info.Stored_Original_Length) => 0];
         Written : Natural;
         View : Internal.Byte_Views.Byte_View;
      begin
         Status := Reconstruct_Table_Data (Item, Info, Data, Written);
         if not Results.Is_Success (Status) then
            return Status;
         elsif Written /= Data'Length then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         View := Internal.Byte_Views.Borrow (Data'Unchecked_Access);
         return Generated.OpenType_CPAL.Read (View, Table);
      end;
   end Read_CPAL;

   function Read_Avar
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_Avar.Avar_Table) return Results.Status
   is
      Avar_Tag : constant Tags.Table_Tag :=
        [1 => 16#61#, 2 => 16#76#, 3 => 16#61#, 4 => 16#72#];
      Max_Avar_Bytes : constant Table_Length :=
        Table_Length (4_096);
      Info : Table_Info;
      Status : Results.Status;
   begin
      Status := Find_Table (Item, Face_Number, Avar_Tag, Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Info.Stored_Original_Length = 0 then
         return Results.Failure (Errors.Malformed_Font);
      elsif Info.Stored_Original_Length > Max_Avar_Bytes then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      declare
         Data : aliased Byte_Array := [1 .. Positive (Info.Stored_Original_Length) => 0];
         Written : Natural;
         View : Internal.Byte_Views.Byte_View;
      begin
         Status := Reconstruct_Table_Data (Item, Info, Data, Written);
         if not Results.Is_Success (Status) then
            return Status;
         elsif Written /= Data'Length then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         View := Internal.Byte_Views.Borrow (Data'Unchecked_Access);
         return Generated.OpenType_Avar.Read (View, Table);
      end;
   end Read_Avar;

   function Read_Fvar
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_Fvar.Fvar_Table) return Results.Status
   is
      Fvar_Tag : constant Tags.Table_Tag :=
        [1 => 16#66#, 2 => 16#76#, 3 => 16#61#, 4 => 16#72#];
      Max_Fvar_Bytes : constant Table_Length :=
        Table_Length (4_096);
      Info : Table_Info;
      Status : Results.Status;
   begin
      Status := Find_Table (Item, Face_Number, Fvar_Tag, Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Info.Stored_Original_Length = 0 then
         return Results.Failure (Errors.Malformed_Font);
      elsif Info.Stored_Original_Length > Max_Fvar_Bytes then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      declare
         Data : aliased Byte_Array := [1 .. Positive (Info.Stored_Original_Length) => 0];
         Written : Natural;
         View : Internal.Byte_Views.Byte_View;
      begin
         Status := Reconstruct_Table_Data (Item, Info, Data, Written);
         if not Results.Is_Success (Status) then
            return Status;
         elsif Written /= Data'Length then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         View := Internal.Byte_Views.Borrow (Data'Unchecked_Access);
         return Generated.OpenType_Fvar.Read (View, Table);
      end;
   end Read_Fvar;

   function Read_Mvar
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_Mvar.Mvar_Table) return Results.Status
   is
      Mvar_Tag : constant Tags.Table_Tag :=
        [1 => 16#4D#, 2 => 16#56#, 3 => 16#41#, 4 => 16#52#];
      Max_Mvar_Bytes : constant Table_Length :=
        Table_Length (4_096);
      Info : Table_Info;
      Status : Results.Status;
   begin
      Status := Find_Table (Item, Face_Number, Mvar_Tag, Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Info.Stored_Original_Length = 0 then
         return Results.Failure (Errors.Malformed_Font);
      elsif Info.Stored_Original_Length > Max_Mvar_Bytes then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      declare
         Data : aliased Byte_Array := [1 .. Positive (Info.Stored_Original_Length) => 0];
         Written : Natural;
         View : Internal.Byte_Views.Byte_View;
      begin
         Status := Reconstruct_Table_Data (Item, Info, Data, Written);
         if not Results.Is_Success (Status) then
            return Status;
         elsif Written /= Data'Length then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         View := Internal.Byte_Views.Borrow (Data'Unchecked_Access);
         return Generated.OpenType_Mvar.Read (View, Table);
      end;
   end Read_Mvar;

   function Read_Hvar
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_Hvar.Hvar_Table) return Results.Status
   is
      Hvar_Tag : constant Tags.Table_Tag :=
        [1 => 16#48#, 2 => 16#56#, 3 => 16#41#, 4 => 16#52#];
      Max_Hvar_Bytes : constant Table_Length :=
        Table_Length (4_096);
      Info : Table_Info;
      Status : Results.Status;
   begin
      Status := Find_Table (Item, Face_Number, Hvar_Tag, Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Info.Stored_Original_Length = 0 then
         return Results.Failure (Errors.Malformed_Font);
      elsif Info.Stored_Original_Length > Max_Hvar_Bytes then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      declare
         Data : aliased Byte_Array := [1 .. Positive (Info.Stored_Original_Length) => 0];
         Written : Natural;
         View : Internal.Byte_Views.Byte_View;
      begin
         Status := Reconstruct_Table_Data (Item, Info, Data, Written);
         if not Results.Is_Success (Status) then
            return Status;
         elsif Written /= Data'Length then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         View := Internal.Byte_Views.Borrow (Data'Unchecked_Access);
         return Generated.OpenType_Hvar.Read (View, Table);
      end;
   end Read_Hvar;

   function Read_Gvar
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_Gvar.Gvar_Table) return Results.Status
   is
      Gvar_Tag : constant Tags.Table_Tag :=
        [1 => 16#67#, 2 => 16#76#, 3 => 16#61#, 4 => 16#72#];
      Max_Gvar_Bytes : constant Table_Length :=
        Table_Length (4_096);
      Info : Table_Info;
      Status : Results.Status;
   begin
      Status := Find_Table (Item, Face_Number, Gvar_Tag, Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Info.Stored_Original_Length = 0 then
         return Results.Failure (Errors.Malformed_Font);
      elsif Info.Stored_Original_Length > Max_Gvar_Bytes then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      declare
         Data : aliased Byte_Array := [1 .. Positive (Info.Stored_Original_Length) => 0];
         Written : Natural;
         View : Internal.Byte_Views.Byte_View;
      begin
         Status := Reconstruct_Table_Data (Item, Info, Data, Written);
         if not Results.Is_Success (Status) then
            return Status;
         elsif Written /= Data'Length then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         View := Internal.Byte_Views.Borrow (Data'Unchecked_Access);
         return Generated.OpenType_Gvar.Read (View, Table);
      end;
   end Read_Gvar;

   function Read_Vvar
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_Vvar.Vvar_Table) return Results.Status
   is
      Vvar_Tag : constant Tags.Table_Tag :=
        [1 => 16#56#, 2 => 16#56#, 3 => 16#41#, 4 => 16#52#];
      Max_Vvar_Bytes : constant Table_Length :=
        Table_Length (4_096);
      Info : Table_Info;
      Status : Results.Status;
   begin
      Status := Find_Table (Item, Face_Number, Vvar_Tag, Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Info.Stored_Original_Length = 0 then
         return Results.Failure (Errors.Malformed_Font);
      elsif Info.Stored_Original_Length > Max_Vvar_Bytes then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      declare
         Data : aliased Byte_Array := [1 .. Positive (Info.Stored_Original_Length) => 0];
         Written : Natural;
         View : Internal.Byte_Views.Byte_View;
      begin
         Status := Reconstruct_Table_Data (Item, Info, Data, Written);
         if not Results.Is_Success (Status) then
            return Status;
         elsif Written /= Data'Length then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         View := Internal.Byte_Views.Borrow (Data'Unchecked_Access);
         return Generated.OpenType_Vvar.Read (View, Table);
      end;
   end Read_Vvar;

   function Read_CBDT
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_CBDT.CBDT_Table) return Results.Status
   is
      CBDT_Tag : constant Tags.Table_Tag :=
        [1 => 16#43#, 2 => 16#42#, 3 => 16#44#, 4 => 16#54#];
      Max_CBDT_Bytes : constant Table_Length :=
        Table_Length (4_096);
      Info : Table_Info;
      Status : Results.Status;
   begin
      Status := Find_Table (Item, Face_Number, CBDT_Tag, Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Info.Stored_Original_Length = 0 then
         return Results.Failure (Errors.Malformed_Font);
      elsif Info.Stored_Original_Length > Max_CBDT_Bytes then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      declare
         Data : aliased Byte_Array := [1 .. Positive (Info.Stored_Original_Length) => 0];
         Written : Natural;
         View : Internal.Byte_Views.Byte_View;
      begin
         Status := Reconstruct_Table_Data (Item, Info, Data, Written);
         if not Results.Is_Success (Status) then
            return Status;
         elsif Written /= Data'Length then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         View := Internal.Byte_Views.Borrow (Data'Unchecked_Access);
         return Generated.OpenType_CBDT.Read (View, Table);
      end;
   end Read_CBDT;

   function Read_CBLC
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_CBLC.CBLC_Table) return Results.Status
   is
      CBLC_Tag : constant Tags.Table_Tag :=
        [1 => 16#43#, 2 => 16#42#, 3 => 16#4C#, 4 => 16#43#];
      Max_CBLC_Bytes : constant Table_Length :=
        Table_Length (4_096);
      Info : Table_Info;
      Status : Results.Status;
   begin
      Status := Find_Table (Item, Face_Number, CBLC_Tag, Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Info.Stored_Original_Length = 0 then
         return Results.Failure (Errors.Malformed_Font);
      elsif Info.Stored_Original_Length > Max_CBLC_Bytes then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      declare
         Data : aliased Byte_Array := [1 .. Positive (Info.Stored_Original_Length) => 0];
         Written : Natural;
         View : Internal.Byte_Views.Byte_View;
      begin
         Status := Reconstruct_Table_Data (Item, Info, Data, Written);
         if not Results.Is_Success (Status) then
            return Status;
         elsif Written /= Data'Length then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         View := Internal.Byte_Views.Borrow (Data'Unchecked_Access);
         return Generated.OpenType_CBLC.Read (View, Table);
      end;
   end Read_CBLC;

   function Read_COLR
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_COLR.COLR_Table) return Results.Status
   is
      COLR_Tag : constant Tags.Table_Tag :=
        [1 => 16#43#, 2 => 16#4F#, 3 => 16#4C#, 4 => 16#52#];
      Max_COLR_Bytes : constant Table_Length :=
        Table_Length (4_096);
      Info : Table_Info;
      Status : Results.Status;
   begin
      Status := Find_Table (Item, Face_Number, COLR_Tag, Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Info.Stored_Original_Length = 0 then
         return Results.Failure (Errors.Malformed_Font);
      elsif Info.Stored_Original_Length > Max_COLR_Bytes then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      declare
         Data : aliased Byte_Array := [1 .. Positive (Info.Stored_Original_Length) => 0];
         Written : Natural;
         View : Internal.Byte_Views.Byte_View;
      begin
         Status := Reconstruct_Table_Data (Item, Info, Data, Written);
         if not Results.Is_Success (Status) then
            return Status;
         elsif Written /= Data'Length then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         View := Internal.Byte_Views.Borrow (Data'Unchecked_Access);
         return Generated.OpenType_COLR.Read (View, Table);
      end;
   end Read_COLR;

   function Read_Sbix
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_Sbix.Sbix_Table) return Results.Status
   is
      Sbix_Tag : constant Tags.Table_Tag :=
        [1 => 16#73#, 2 => 16#62#, 3 => 16#69#, 4 => 16#78#];
      Max_Sbix_Bytes : constant Table_Length :=
        Table_Length (4_096);
      Info : Table_Info;
      Glyph_Count : Natural;
      Status : Results.Status;
   begin
      Status := Read_Maxp_Glyph_Count (Item, Face_Number, Glyph_Count);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Find_Table (Item, Face_Number, Sbix_Tag, Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Info.Stored_Original_Length = 0 then
         return Results.Failure (Errors.Malformed_Font);
      elsif Info.Stored_Original_Length > Max_Sbix_Bytes then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      declare
         Data : aliased Byte_Array := [1 .. Positive (Info.Stored_Original_Length) => 0];
         Written : Natural;
         View : Internal.Byte_Views.Byte_View;
      begin
         Status := Reconstruct_Table_Data (Item, Info, Data, Written);
         if not Results.Is_Success (Status) then
            return Status;
         elsif Written /= Data'Length then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         View := Internal.Byte_Views.Borrow (Data'Unchecked_Access);
         return Generated.OpenType_Sbix.Read (View, Glyph_Count, Table);
      end;
   end Read_Sbix;

   function Read_Maxp_Glyph_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status
   is
      Maxp_Tag : constant Tags.Table_Tag :=
        [1 => 16#6D#, 2 => 16#61#, 3 => 16#78#, 4 => 16#70#];
      Max_Maxp_Bytes : constant Table_Length := Table_Length (4_096);
      Info : Table_Info;
      Status : Results.Status;
   begin
      Count := 0;
      Status := Find_Table (Item, Face_Number, Maxp_Tag, Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Info.Stored_Original_Length < 6 then
         return Results.Failure (Errors.Malformed_Font);
      elsif Info.Stored_Original_Length > Max_Maxp_Bytes then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      declare
         Data : aliased Byte_Array := [1 .. Positive (Info.Stored_Original_Length) => 0];
         Written : Natural;
         View : Internal.Byte_Views.Byte_View;
      begin
         Status := Reconstruct_Table_Data (Item, Info, Data, Written);
         if not Results.Is_Success (Status) then
            return Status;
         elsif Written /= Data'Length then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         View := Internal.Byte_Views.Borrow (Data'Unchecked_Access);
         return Internal.Byte_Views.Read_U16_BE (View, 4, Count);
      end;
   end Read_Maxp_Glyph_Count;

   function Read_SVG
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : out Generated.OpenType_SVG.SVG_Table) return Results.Status
   is
      SVG_Tag : constant Tags.Table_Tag :=
        [1 => 16#53#, 2 => 16#56#, 3 => 16#47#, 4 => 16#20#];
      Max_SVG_Bytes : constant Table_Length :=
        Table_Length (4_096);
      Info : Table_Info;
      Status : Results.Status;
   begin
      Status := Find_Table (Item, Face_Number, SVG_Tag, Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Info.Stored_Original_Length = 0 then
         return Results.Failure (Errors.Malformed_Font);
      elsif Info.Stored_Original_Length > Max_SVG_Bytes then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      declare
         Data : aliased Byte_Array := [1 .. Positive (Info.Stored_Original_Length) => 0];
         Written : Natural;
         View : Internal.Byte_Views.Byte_View;
      begin
         Status := Reconstruct_Table_Data (Item, Info, Data, Written);
         if not Results.Is_Success (Status) then
            return Status;
         elsif Written /= Data'Length then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         View := Internal.Byte_Views.Borrow (Data'Unchecked_Access);
         return Generated.OpenType_SVG.Read (View, Table);
      end;
   end Read_SVG;

   function Empty return Face is
   begin
      return
        (Ada.Finalization.Controlled with
         Valid => False,
         Owned_Data => null,
         Data => null,
         Format => Containers.SFNT_Format,
         Faces => 0,
         First_Tables => 0);
   end Empty;

   function Is_Valid (Item : Face) return Boolean is
   begin
      return Item.Valid;
   end Is_Valid;

   function Face_Count (Item : Face) return Natural is
   begin
      return Item.Faces;
   end Face_Count;

   function Source_Length (Item : Face) return Byte_Count is
   begin
      if Item.Valid then
         return Byte_Count (Item.Data'Length);
      end if;

      return 0;
   end Source_Length;

   function Read_Source_Byte
     (Item   : Face;
      Offset : Byte_Count;
      Value  : out Byte) return Results.Status
   is
      Source : Internal.Byte_Views.Byte_View;
   begin
      Value := 0;
      if not Item.Valid then
         return Invalid_Status;
      end if;

      Source := View (Item);
      return Internal.Byte_Views.Read_Byte (Source, Offset, Value);
   end Read_Source_Byte;

   function First_Table_Count (Item : Face) return Natural is
   begin
      return Item.First_Tables;
   end First_Table_Count;

   function Table_Count
     (Item  : Face;
      Index : Face_Index;
      Count : out Natural) return Results.Status
   is
   begin
      Count := 0;
      if not Item.Valid then
         return Invalid_Status;
      end if;

      return Internal.SFNT.Table_Count (View (Item), Index, Count);
   end Table_Count;

   function Container (Item : Face) return Containers.Container_Format is
   begin
      return Item.Format;
   end Container;

   function Container_Image (Item : Face) return String is
   begin
      return Containers.Image (Item.Format);
   end Container_Image;

   function Is_Collection (Item : Face) return Boolean is
   begin
      return Item.Format in Containers.TTC_Format | Containers.OTC_Format;
   end Is_Collection;

   function Table
     (Item        : Face;
      Face_Number : Face_Index;
      Table       : Positive;
      Info        : out Table_Info) return Results.Status
   is
      Internal_Info : Internal.SFNT.Table_Directory_Record;
      Status : Results.Status;
   begin
      Info :=
        (Stored_Tag => Tags.Table_GDEF,
         Stored_Offset => 0,
         Stored_Length => 0,
         Stored_Original_Length => 0,
         Stored_Transformed_Length => 0,
         Stored_Transform_Version => 0,
         Stored_Checksum => 0);

      if not Item.Valid then
         return Invalid_Status;
      end if;

      Status :=
        Internal.SFNT.Table_Record
          (View => View (Item),
           Face => Face_Number,
           Index => Table,
           Info => Internal_Info);

      if Results.Is_Success (Status) then
         Info := To_Table_Info (Internal_Info);
      end if;

      return Status;
   end Table;

   function Find_Table
     (Item        : Face;
      Face_Number : Face_Index;
      Tag         : Tags.Table_Tag;
      Info        : out Table_Info) return Results.Status
   is
      Internal_Info : Internal.SFNT.Table_Directory_Record;
      Status : Results.Status;
   begin
      Info :=
        (Stored_Tag => Tags.Table_GDEF,
         Stored_Offset => 0,
         Stored_Length => 0,
         Stored_Original_Length => 0,
         Stored_Transformed_Length => 0,
         Stored_Transform_Version => 0,
         Stored_Checksum => 0);

      if not Item.Valid then
         return Invalid_Status;
      end if;

      Status :=
        Internal.SFNT.Find_Table
          (View => View (Item),
           Face => Face_Number,
           Tag => Packed_Tag (Tag),
           Info => Internal_Info);

      if Results.Is_Success (Status) then
         Info := To_Table_Info (Internal_Info);
      end if;

      return Status;
   end Find_Table;

   function Contains_Table
     (Item        : Face;
      Face_Number : Face_Index;
      Tag         : Tags.Table_Tag) return Boolean
   is
      Info : Table_Info;
      Status : constant Results.Status :=
        Find_Table
          (Item => Item,
           Face_Number => Face_Number,
           Tag => Tag,
           Info => Info);
   begin
      return Results.Is_Success (Status);
   end Contains_Table;

   function Iterate_Tables
     (Item        : Face;
      Face_Number : Face_Index) return Table_Iterator
   is
      Count : Natural;
      Status : Results.Status;
   begin
      if not Item.Valid then
         return
           (Source => Item,
            Face_Number => Face_Number,
            Current => 1,
            Count => 0,
            Valid => False);
      end if;

      Status := Table_Count (Item, Face_Number, Count);
      if not Results.Is_Success (Status) then
         return
           (Source => Item,
            Face_Number => Face_Number,
            Current => 1,
            Count => 0,
            Valid => False);
      end if;

      return
        (Source => Item,
         Face_Number => Face_Number,
         Current => 1,
         Count => Count,
         Valid => Count > 0);
   end Iterate_Tables;

   function Has_Element (Cursor : Table_Iterator) return Boolean is
   begin
      return Cursor.Valid
        and then Cursor.Current >= 1
        and then Cursor.Current <= Cursor.Count;
   end Has_Element;

   function Element
     (Cursor : Table_Iterator;
      Info   : out Table_Info) return Results.Status
   is
   begin
      Info :=
        (Stored_Tag => Tags.Table_GDEF,
         Stored_Offset => 0,
         Stored_Length => 0,
         Stored_Original_Length => 0,
         Stored_Transformed_Length => 0,
         Stored_Transform_Version => 0,
         Stored_Checksum => 0);

      if not Has_Element (Cursor) then
         return Invalid_Status;
      end if;

      return Table
        (Item => Cursor.Source,
         Face_Number => Cursor.Face_Number,
         Table => Cursor.Current,
         Info => Info);
   end Element;

   function Next (Cursor : in out Table_Iterator) return Results.Status is
   begin
      if not Cursor.Valid then
         return Results.Success;
      end if;

      if Cursor.Current < Cursor.Count then
         Cursor.Current := Cursor.Current + 1;
      else
         Cursor.Valid := False;
      end if;

      return Results.Success;
   end Next;

   function Tag (Info : Table_Info) return Tags.Table_Tag is
   begin
      return Info.Stored_Tag;
   end Tag;

   function Offset (Info : Table_Info) return Table_Offset is
   begin
      return Info.Stored_Offset;
   end Offset;

   function Length (Info : Table_Info) return Table_Length is
   begin
      return Info.Stored_Length;
   end Length;

   function Original_Length (Info : Table_Info) return Table_Length is
   begin
      return Info.Stored_Original_Length;
   end Original_Length;

   function Transformed_Length (Info : Table_Info) return Table_Length is
   begin
      return Info.Stored_Transformed_Length;
   end Transformed_Length;

   function Transform_Version (Info : Table_Info) return Natural is
   begin
      return Info.Stored_Transform_Version;
   end Transform_Version;

   function Is_Compressed (Info : Table_Info) return Boolean is
   begin
      return Info.Stored_Length < Info.Stored_Original_Length;
   end Is_Compressed;

   function Is_Transformed (Info : Table_Info) return Boolean is
   begin
      return Info.Stored_Transform_Version /= 0;
   end Is_Transformed;

   function Checksum (Info : Table_Info) return Interfaces.Unsigned_32 is
   begin
      return Info.Stored_Checksum;
   end Checksum;

   function Table_Data
     (Item : Face;
      Info : Table_Info;
      View : out Table_View) return Results.Status
   is
   begin
      View :=
        (Valid => False,
         Source => Empty,
         Stored_Offset => 0,
         Stored_Length => 0);

      if (Item.Format = Containers.WOFF2_Format and then Info.Stored_Transform_Version /= 0)
        or else (Item.Format = Containers.WOFF_Format
                 and then Info.Stored_Length < Info.Stored_Original_Length)
      then
         return Results.Failure (Errors.Unsupported_Format);
      end if;

      if not Has_Table_Bytes (Item, Info) then
         return Invalid_Status;
      end if;

      View :=
        (Valid => True,
         Source => Item,
         Stored_Offset => Info.Stored_Offset,
         Stored_Length => Info.Stored_Length);
      return Results.Success;
   end Table_Data;

   function Reconstruct_Table_Data
     (Item    : Face;
      Info    : Table_Info;
      Output  : in out Byte_Array;
      Written : out Natural) return Results.Status
   is
      Source_View : Table_View;
      Required : constant Natural := Natural (Info.Stored_Original_Length);
      Status : Results.Status;
      Byte_Value : Byte;
   begin
      Written := 0;
      if not Item.Valid then
         return Invalid_Status;
      end if;

      case Item.Format is
         when Containers.WOFF_Format =>
            declare
               WOFF_Info : Containers.WOFF.Table_Info;
            begin
               Status := Containers.WOFF.Find_Table (Item.Data, Info.Stored_Tag, WOFF_Info);
               if not Results.Is_Success (Status) then
                  return Invalid_Status;
               elsif not Same_WOFF_Table (Info, WOFF_Info) then
                  return Invalid_Status;
               end if;

               return
                 Containers.WOFF.Reconstruction.Reconstruct_Table
                   (Data => Item.Data,
                    Info => WOFF_Info,
                    Output => Output,
                    Written => Written);
            end;
         when Containers.WOFF2_Format =>
            declare
               WOFF2_Info : Containers.WOFF2.Table_Info;
            begin
               Status := Containers.WOFF2.Find_Table (Item.Data, Info.Stored_Tag, WOFF2_Info);
               if not Results.Is_Success (Status) then
                  return Invalid_Status;
               elsif not Same_WOFF2_Table (Info, WOFF2_Info) then
                  return Invalid_Status;
               end if;

               return
                 Containers.WOFF2.Reconstruction.Reconstruct_Table
                   (Data => Item.Data,
                    Info => WOFF2_Info,
                    Output => Output,
                    Written => Written);
            end;
         when others =>
            if Required = 0 then
               return Results.Success;
            elsif Output'Length < Required then
               return Results.Failure (Errors.Capacity_Exceeded);
            end if;

            Status := Table_Data (Item, Info, Source_View);
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            for Index in 0 .. Required - 1 loop
               Status := Read_Byte (Source_View, Table_Offset (Index), Byte_Value);
               if not Results.Is_Success (Status) then
                  Written := 0;
                  return Status;
               end if;
               Output (Output'First + Index) := Byte_Value;
            end loop;

            Written := Required;
            return Results.Success;
      end case;
   end Reconstruct_Table_Data;

   function Byte_Length (View : Table_View) return Table_Length is
   begin
      if View.Valid then
         return View.Stored_Length;
      end if;

      return 0;
   end Byte_Length;

   function Read_Byte
     (View   : Table_View;
      Offset : Table_Offset;
      Value  : out Byte) return Results.Status
   is
      Source : Internal.Byte_Views.Byte_View;
      Absolute : Byte_Count;
      Status : Results.Status;
   begin
      Value := 0;
      if not View.Valid then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Status := Absolute_Offset (View, Offset, 1, Absolute);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Source := Shaping.Faces.View (View.Source);
      return Internal.Byte_Views.Read_Byte (Source, Absolute, Value);
   end Read_Byte;

   function Read_U16_BE
     (View   : Table_View;
      Offset : Table_Offset;
      Value  : out Natural) return Results.Status
   is
      Source : Internal.Byte_Views.Byte_View;
      Absolute : Byte_Count;
      Status : Results.Status;
   begin
      Value := 0;
      if not View.Valid then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Status := Absolute_Offset (View, Offset, 2, Absolute);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Source := Shaping.Faces.View (View.Source);
      return Internal.Byte_Views.Read_U16_BE (Source, Absolute, Value);
   end Read_U16_BE;

   function Read_U32_BE
     (View   : Table_View;
      Offset : Table_Offset;
      Value  : out Interfaces.Unsigned_32) return Results.Status
   is
      Source : Internal.Byte_Views.Byte_View;
      Absolute : Byte_Count;
      Status : Results.Status;
   begin
      Value := 0;
      if not View.Valid then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Status := Absolute_Offset (View, Offset, 4, Absolute);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Source := Shaping.Faces.View (View.Source);
      return Internal.Byte_Views.Read_U32_BE (Source, Absolute, Value);
   end Read_U32_BE;

   function CPAL_Palette_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status
   is
      Table : Generated.OpenType_CPAL.CPAL_Table;
      Status : Results.Status;
   begin
      Count := 0;
      Status := Read_CPAL (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Count := Generated.OpenType_CPAL.Palette_Count (Table);
      return Results.Success;
   end CPAL_Palette_Count;

   function CPAL_Entry_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status
   is
      Table : Generated.OpenType_CPAL.CPAL_Table;
      Status : Results.Status;
   begin
      Count := 0;
      Status := Read_CPAL (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Count := Generated.OpenType_CPAL.Entry_Count (Table);
      return Results.Success;
   end CPAL_Entry_Count;

   function CPAL_Color
     (Item        : Face;
      Face_Number : Face_Index;
      Palette     : Positive;
      Color_Entry : Positive;
      Color       : out OpenType.Color.Palette_Color) return Results.Status
   is
      Table : Generated.OpenType_CPAL.CPAL_Table;
      Status : Results.Status;
   begin
      Color := (Red => 0, Green => 0, Blue => 0, Alpha => 0);
      Status := Read_CPAL (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Palette > Generated.OpenType_CPAL.Palette_Count (Table)
        or else Color_Entry > Generated.OpenType_CPAL.Entry_Count (Table)
      then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Color := Generated.OpenType_CPAL.Color (Table, Palette, Color_Entry);
      return Results.Success;
   end CPAL_Color;

   function CPAL_Palette_Metadata
     (Item        : Face;
      Face_Number : Face_Index;
      Palette     : Positive;
      Metadata    : out OpenType.Color.Palette_Metadata) return Results.Status
   is
      Table : Generated.OpenType_CPAL.CPAL_Table;
      Status : Results.Status;
   begin
      Metadata := (others => <>);
      Status := Read_CPAL (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Palette > Generated.OpenType_CPAL.Palette_Count (Table) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Metadata := Generated.OpenType_CPAL.Palette_Metadata (Table, Palette);
      return Results.Success;
   end CPAL_Palette_Metadata;

   function CPAL_Palette_Entry_Label
     (Item        : Face;
      Face_Number : Face_Index;
      Color_Entry : Positive;
      Label       : out OpenType.Names.Name_ID) return Results.Status
   is
      Table : Generated.OpenType_CPAL.CPAL_Table;
      Status : Results.Status;
   begin
      Label := OpenType.Color.No_Palette_Label;
      Status := Read_CPAL (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Color_Entry > Generated.OpenType_CPAL.Entry_Count (Table) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Label := Generated.OpenType_CPAL.Palette_Entry_Label (Table, Color_Entry);
      return Results.Success;
   end CPAL_Palette_Entry_Label;

   function COLR_V0_Layer_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Base_Glyph  : Glyph_ID;
      Count       : out Natural) return Results.Status
   is
      Table : Generated.OpenType_COLR.COLR_Table;
      Status : Results.Status;
   begin
      Count := 0;
      Status := Read_COLR (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Generated.OpenType_COLR.Version (Table) /= 0 then
         return Results.Failure (Errors.Unsupported_Format);
      end if;

      for Index in 1 .. Generated.OpenType_COLR.Base_Glyph_Count (Table) loop
         if Generated.OpenType_COLR.Base_Glyph (Table, Index) = Base_Glyph then
            Count := Generated.OpenType_COLR.Layers_For_Base (Table, Index);
            return Results.Success;
         end if;
      end loop;

      return Results.Failure (Errors.Invalid_Argument);
   end COLR_V0_Layer_Count;

   function COLR_V0_Layer
     (Item        : Face;
      Face_Number : Face_Index;
      Base_Glyph  : Glyph_ID;
      Layer_Index : Positive;
      Layer       : out OpenType.Color.COLR_V0_Layer) return Results.Status
   is
      Table : Generated.OpenType_COLR.COLR_Table;
      First : Natural;
      Count : Natural;
      Status : Results.Status;
   begin
      Layer :=
        (Glyph => 0,
         Palette => OpenType.Color.Foreground_Palette_Entry);
      Status := Read_COLR (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Generated.OpenType_COLR.Version (Table) /= 0 then
         return Results.Failure (Errors.Unsupported_Format);
      end if;

      for Index in 1 .. Generated.OpenType_COLR.Base_Glyph_Count (Table) loop
         if Generated.OpenType_COLR.Base_Glyph (Table, Index) = Base_Glyph then
            First := Generated.OpenType_COLR.First_Layer (Table, Index);
            Count := Generated.OpenType_COLR.Layers_For_Base (Table, Index);
            if Layer_Index > Count then
               return Results.Failure (Errors.Invalid_Argument);
            end if;

            Layer := Generated.OpenType_COLR.Layer (Table, First + Layer_Index - 1);
            return Results.Success;
         end if;
      end loop;

      return Results.Failure (Errors.Invalid_Argument);
   end COLR_V0_Layer;

   function COLR_V1_Paint_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status
   is
      Table : Generated.OpenType_COLR.COLR_Table;
      Status : Results.Status;
   begin
      Count := 0;
      Status := Read_COLR (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Generated.OpenType_COLR.Version (Table) /= 1 then
         return Results.Failure (Errors.Unsupported_Format);
      end if;

      Count := Generated.OpenType_COLR.Paint_Count (Table);
      return Results.Success;
   end COLR_V1_Paint_Count;

   function COLR_V1_Base_Paint
     (Item        : Face;
      Face_Number : Face_Index;
      Base_Glyph  : Glyph_ID;
      Paint       : out Paint_Node_Index) return Results.Status
   is
      Table : Generated.OpenType_COLR.COLR_Table;
      Status : Results.Status;
   begin
      Paint := 0;
      Status := Read_COLR (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Generated.OpenType_COLR.Version (Table) /= 1 then
         return Results.Failure (Errors.Unsupported_Format);
      end if;

      for Index in 1 .. Generated.OpenType_COLR.Base_Glyph_Count (Table) loop
         if Generated.OpenType_COLR.Base_Glyph (Table, Index) = Base_Glyph then
            Paint := Generated.OpenType_COLR.Base_Paint (Table, Index);
            return Results.Success;
         end if;
      end loop;

      return Results.Failure (Errors.Invalid_Argument);
   end COLR_V1_Base_Paint;

   function COLR_V1_Layer_Paint
     (Item        : Face;
      Face_Number : Face_Index;
      Layer_Index : Positive;
      Paint       : out Paint_Node_Index) return Results.Status
   is
      Table : Generated.OpenType_COLR.COLR_Table;
      Status : Results.Status;
   begin
      Paint := 0;
      Status := Read_COLR (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Generated.OpenType_COLR.Version (Table) /= 1 then
         return Results.Failure (Errors.Unsupported_Format);
      elsif Layer_Index > Generated.OpenType_COLR.Layer_Count (Table) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Paint := Generated.OpenType_COLR.Layer_Paint (Table, Layer_Index);
      return Results.Success;
   end COLR_V1_Layer_Paint;

   function COLR_V1_Paint
     (Item        : Face;
      Face_Number : Face_Index;
      Paint_Index : Positive;
      Paint       : out OpenType.Color.Paint_Node) return Results.Status
   is
      Table : Generated.OpenType_COLR.COLR_Table;
      Status : Results.Status;
   begin
      Paint := (Kind => OpenType.Color.Paint_None,
                Glyph => 0,
                Palette => OpenType.Color.Foreground_Palette_Entry,
                Child => 0,
                Backdrop => 0,
                Composite_Mode => 0,
                First_Layer => 0,
                Layer_Count => 0,
                Alpha => 0,
                Alpha_Variation => OpenType.Color.Zero_Variable_Value,
                Translate_X => OpenType.Color.Zero_Variable_Value,
                Translate_Y => OpenType.Color.Zero_Variable_Value,
                Scale_X => OpenType.Color.Zero_Variable_Value,
                Scale_Y => OpenType.Color.Zero_Variable_Value,
                Scale_Center_X => OpenType.Color.Zero_Variable_Value,
                Scale_Center_Y => OpenType.Color.Zero_Variable_Value,
                Rotate_Angle => OpenType.Color.Zero_Variable_Value,
                Rotate_Center_X => OpenType.Color.Zero_Variable_Value,
                Rotate_Center_Y => OpenType.Color.Zero_Variable_Value,
                Skew_X_Angle => OpenType.Color.Zero_Variable_Value,
                Skew_Y_Angle => OpenType.Color.Zero_Variable_Value,
                Skew_Center_X => OpenType.Color.Zero_Variable_Value,
                Skew_Center_Y => OpenType.Color.Zero_Variable_Value,
                others => <>);
      Status := Read_COLR (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Generated.OpenType_COLR.Version (Table) /= 1 then
         return Results.Failure (Errors.Unsupported_Format);
      elsif Paint_Index > Generated.OpenType_COLR.Paint_Count (Table) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Paint := Generated.OpenType_COLR.Paint (Table, Paint_Index);
      return Results.Success;
   end COLR_V1_Paint;

   function COLR_V1_Visit_Paints
     (Item        : Face;
      Face_Number : Face_Index;
      Visitor     : in out OpenType.Color.Paint_Visitor'Class;
      Visited     : out Natural) return Results.Status
   is
      Table : Generated.OpenType_COLR.COLR_Table;
      Status : Results.Status;
      Continue : Boolean := True;
      Paint : OpenType.Color.Paint_Node;
   begin
      Visited := 0;
      Status := Read_COLR (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Generated.OpenType_COLR.Version (Table) /= 1 then
         return Results.Failure (Errors.Unsupported_Format);
      end if;

      for Paint_Index in 1 .. Generated.OpenType_COLR.Paint_Count (Table) loop
         Paint := Generated.OpenType_COLR.Paint (Table, Paint_Index);
         OpenType.Color.Visit
           (Visitor,
            Paint_Node_Index (Paint_Index),
            Paint,
            Continue);
         Visited := Visited + 1;
         exit when not Continue;
      end loop;

      return Results.Success;
   end COLR_V1_Visit_Paints;

   function COLR_V1_Color_Stop_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status
   is
      Table : Generated.OpenType_COLR.COLR_Table;
      Status : Results.Status;
   begin
      Count := 0;
      Status := Read_COLR (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Generated.OpenType_COLR.Version (Table) /= 1 then
         return Results.Failure (Errors.Unsupported_Format);
      end if;

      Count := Generated.OpenType_COLR.Color_Stop_Count (Table);
      return Results.Success;
   end COLR_V1_Color_Stop_Count;

   function COLR_V1_Color_Stop
     (Item        : Face;
      Face_Number : Face_Index;
      Stop_Index  : Positive;
      Stop        : out OpenType.Color.Color_Stop) return Results.Status
   is
      Table : Generated.OpenType_COLR.COLR_Table;
      Status : Results.Status;
   begin
      Stop := (others => <>);
      Status := Read_COLR (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Generated.OpenType_COLR.Version (Table) /= 1 then
         return Results.Failure (Errors.Unsupported_Format);
      elsif Stop_Index > Generated.OpenType_COLR.Color_Stop_Count (Table) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Stop := Generated.OpenType_COLR.Color_Stop (Table, Stop_Index);
      return Results.Success;
   end COLR_V1_Color_Stop;

   function COLR_V1_Variation_Directory
     (Item        : Face;
      Face_Number : Face_Index;
      Directory   : out OpenType.Color.COLR_V1_Variation_Directory) return Results.Status
   is
      Table : Generated.OpenType_COLR.COLR_Table;
      Status : Results.Status;
   begin
      Directory := (others => <>);
      Status := Read_COLR (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Generated.OpenType_COLR.Version (Table) /= 1 then
         return Results.Failure (Errors.Unsupported_Format);
      end if;

      Directory := Generated.OpenType_COLR.Variation_Directory (Table);
      return Results.Success;
   end COLR_V1_Variation_Directory;

   function COLR_V1_Delta_Set_Index_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status
   is
      Table : Generated.OpenType_COLR.COLR_Table;
      Status : Results.Status;
   begin
      Count := 0;
      Status := Read_COLR (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Generated.OpenType_COLR.Version (Table) /= 1 then
         return Results.Failure (Errors.Unsupported_Format);
      end if;

      Count := Generated.OpenType_COLR.Delta_Set_Index_Count (Table);
      return Results.Success;
   end COLR_V1_Delta_Set_Index_Count;

   function COLR_V1_Delta_Set_Index
     (Item        : Face;
      Face_Number : Face_Index;
      Map_Index   : Positive;
      Delta_Set   : out OpenType.Variations.Delta_Set_Index) return Results.Status
   is
      Table : Generated.OpenType_COLR.COLR_Table;
      Status : Results.Status;
   begin
      Delta_Set := (others => <>);
      Status := Read_COLR (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Generated.OpenType_COLR.Version (Table) /= 1 then
         return Results.Failure (Errors.Unsupported_Format);
      elsif Map_Index > Generated.OpenType_COLR.Delta_Set_Index_Count (Table) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Delta_Set := Generated.OpenType_COLR.Delta_Set_Index (Table, Map_Index);
      return Results.Success;
   end COLR_V1_Delta_Set_Index;

   function COLR_V1_Item_Variation_Store_Counts
     (Item         : Face;
      Face_Number  : Face_Index;
      Axis_Count   : out Natural;
      Region_Count : out Natural;
      Data_Count   : out Natural) return Results.Status
   is
      Table : Generated.OpenType_COLR.COLR_Table;
      Status : Results.Status;
   begin
      Axis_Count := 0;
      Region_Count := 0;
      Data_Count := 0;
      Status := Read_COLR (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Generated.OpenType_COLR.Version (Table) /= 1 then
         return Results.Failure (Errors.Unsupported_Format);
      end if;

      Axis_Count := Generated.OpenType_COLR.Item_Variation_Axis_Count (Table);
      Region_Count := Generated.OpenType_COLR.Item_Variation_Region_Count (Table);
      Data_Count := Generated.OpenType_COLR.Item_Variation_Data_Count (Table);
      return Results.Success;
   end COLR_V1_Item_Variation_Store_Counts;

   function COLR_V1_Clip_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status
   is
      Table : Generated.OpenType_COLR.COLR_Table;
      Status : Results.Status;
   begin
      Count := 0;
      Status := Read_COLR (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Generated.OpenType_COLR.Version (Table) /= 1 then
         return Results.Failure (Errors.Unsupported_Format);
      end if;

      Count := Generated.OpenType_COLR.Clip_Count (Table);
      return Results.Success;
   end COLR_V1_Clip_Count;

   function COLR_V1_Clip_Box
     (Item        : Face;
      Face_Number : Face_Index;
      Clip_Index  : Positive;
      Clip        : out OpenType.Color.Clip_Box) return Results.Status
   is
      Table : Generated.OpenType_COLR.COLR_Table;
      Status : Results.Status;
   begin
      Clip := (others => <>);
      Status := Read_COLR (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Generated.OpenType_COLR.Version (Table) /= 1 then
         return Results.Failure (Errors.Unsupported_Format);
      elsif Clip_Index > Generated.OpenType_COLR.Clip_Count (Table) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Clip := Generated.OpenType_COLR.Clip_Box (Table, Clip_Index);
      return Results.Success;
   end COLR_V1_Clip_Box;

   function SVG_Document_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status
   is
      Table : Generated.OpenType_SVG.SVG_Table;
      Status : Results.Status;
   begin
      Count := 0;
      Status := Read_SVG (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Count := Generated.OpenType_SVG.Document_Count (Table);
      return Results.Success;
   end SVG_Document_Count;

   function SVG_Document
     (Item           : Face;
      Face_Number    : Face_Index;
      Document_Index : Positive;
      Document_Range : out OpenType.Color.SVG_Document_Range) return Results.Status
   is
      Table : Generated.OpenType_SVG.SVG_Table;
      Status : Results.Status;
   begin
      Document_Range :=
        (First_Glyph => 0,
         Last_Glyph => 0,
         Offset => 0,
         Length => 0);
      Status := Read_SVG (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Document_Index > Generated.OpenType_SVG.Document_Count (Table) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Document_Range := Generated.OpenType_SVG.Document (Table, Document_Index);
      return Results.Success;
   end SVG_Document;

   function SVG_Document_Data
     (Item           : Face;
      Face_Number    : Face_Index;
      Document_Index : Positive;
      View           : out Table_View) return Results.Status
   is
      SVG_Tag : constant Tags.Table_Tag :=
        [1 => 16#53#, 2 => 16#56#, 3 => 16#47#, 4 => 16#20#];
      Info : Table_Info;
      Table : Generated.OpenType_SVG.SVG_Table;
      Document_Range : OpenType.Color.SVG_Document_Range;
      Status : Results.Status;
      Absolute : Interfaces.Unsigned_64;
   begin
      View :=
        (Valid => False,
         Source => Empty,
         Stored_Offset => 0,
         Stored_Length => 0);

      Status := Read_SVG (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Document_Index > Generated.OpenType_SVG.Document_Count (Table) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Status := Find_Table (Item, Face_Number, SVG_Tag, Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif (Item.Format = Containers.WOFF2_Format and then Info.Stored_Transform_Version /= 0)
        or else (Item.Format = Containers.WOFF_Format
                 and then Info.Stored_Length < Info.Stored_Original_Length)
      then
         return Results.Failure (Errors.Unsupported_Format);
      end if;

      Document_Range := Generated.OpenType_SVG.Document (Table, Document_Index);
      if Interfaces.Unsigned_64 (Document_Range.Offset)
        + Interfaces.Unsigned_64 (Document_Range.Length)
        > Interfaces.Unsigned_64 (Info.Stored_Length)
      then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      Absolute := Interfaces.Unsigned_64 (Info.Stored_Offset) + Interfaces.Unsigned_64 (Document_Range.Offset);
      if Absolute > Interfaces.Unsigned_64 (Table_Offset'Last) then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      View :=
        (Valid => True,
         Source => Item,
         Stored_Offset => Table_Offset (Absolute),
         Stored_Length => Document_Range.Length);
      return Results.Success;
   end SVG_Document_Data;

   function CBLC_Strike_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status
   is
      Table : Generated.OpenType_CBLC.CBLC_Table;
      Status : Results.Status;
   begin
      Count := 0;
      Status := Read_CBLC (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Count := Generated.OpenType_CBLC.Strike_Count (Table);
      return Results.Success;
   end CBLC_Strike_Count;

   function CBLC_Strike
     (Item         : Face;
      Face_Number  : Face_Index;
      Strike_Index : Positive;
      Strike       : out OpenType.Color.Bitmap_Strike) return Results.Status
   is
      Table : Generated.OpenType_CBLC.CBLC_Table;
      Status : Results.Status;
   begin
      Strike := (others => <>);
      Status := Read_CBLC (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Strike_Index > Generated.OpenType_CBLC.Strike_Count (Table) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Strike := Generated.OpenType_CBLC.Strike (Table, Strike_Index);
      return Results.Success;
   end CBLC_Strike;

   function CBDT_Payload
     (Item        : Face;
      Face_Number : Face_Index;
      Payload     : out OpenType.Color.Bitmap_Payload_Range) return Results.Status
   is
      Table : Generated.OpenType_CBDT.CBDT_Table;
      Status : Results.Status;
   begin
      Payload := (Offset => 0, Length => 0);
      Status := Read_CBDT (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Payload := Generated.OpenType_CBDT.Payload (Table);
      return Results.Success;
   end CBDT_Payload;

   function CBDT_Payload_Data
     (Item        : Face;
      Face_Number : Face_Index;
      View        : out Table_View) return Results.Status
   is
      CBDT_Tag : constant Tags.Table_Tag :=
        [1 => 16#43#, 2 => 16#42#, 3 => 16#44#, 4 => 16#54#];
      Info : Table_Info;
      Table : Generated.OpenType_CBDT.CBDT_Table;
      Payload : OpenType.Color.Bitmap_Payload_Range;
      Status : Results.Status;
      Absolute : Interfaces.Unsigned_64;
   begin
      View :=
        (Valid => False,
         Source => Empty,
         Stored_Offset => 0,
         Stored_Length => 0);

      Status := Read_CBDT (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Find_Table (Item, Face_Number, CBDT_Tag, Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif (Item.Format = Containers.WOFF2_Format and then Info.Stored_Transform_Version /= 0)
        or else (Item.Format = Containers.WOFF_Format
                 and then Info.Stored_Length < Info.Stored_Original_Length)
      then
         return Results.Failure (Errors.Unsupported_Format);
      end if;

      Payload := Generated.OpenType_CBDT.Payload (Table);
      if Interfaces.Unsigned_64 (Payload.Offset) + Interfaces.Unsigned_64 (Payload.Length)
        > Interfaces.Unsigned_64 (Info.Stored_Length)
      then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      Absolute := Interfaces.Unsigned_64 (Info.Stored_Offset) + Interfaces.Unsigned_64 (Payload.Offset);
      if Absolute > Interfaces.Unsigned_64 (Table_Offset'Last) then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      View :=
        (Valid => True,
         Source => Item,
         Stored_Offset => Table_Offset (Absolute),
         Stored_Length => Payload.Length);
      return Results.Success;
   end CBDT_Payload_Data;

   function Sbix_Strike_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status
   is
      Table : Generated.OpenType_Sbix.Sbix_Table;
      Status : Results.Status;
   begin
      Count := 0;
      Status := Read_Sbix (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Count := Generated.OpenType_Sbix.Strike_Count (Table);
      return Results.Success;
   end Sbix_Strike_Count;

   function Sbix_Strike
     (Item         : Face;
      Face_Number  : Face_Index;
      Strike_Index : Positive;
      Strike       : out OpenType.Color.Bitmap_Strike) return Results.Status
   is
      Table : Generated.OpenType_Sbix.Sbix_Table;
      Status : Results.Status;
   begin
      Strike := (others => <>);
      Status := Read_Sbix (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Strike_Index > Generated.OpenType_Sbix.Strike_Count (Table) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Strike := Generated.OpenType_Sbix.Strike (Table, Strike_Index);
      return Results.Success;
   end Sbix_Strike;

   function Sbix_Glyph_Record
     (Item         : Face;
      Face_Number  : Face_Index;
      Record_Index : Positive;
      Glyph_Record : out OpenType.Color.Bitmap_Glyph_Record) return Results.Status
   is
      Table : Generated.OpenType_Sbix.Sbix_Table;
      Status : Results.Status;
   begin
      Glyph_Record := (others => <>);
      Status := Read_Sbix (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Record_Index > Generated.OpenType_Sbix.Glyph_Record_Count (Table) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Glyph_Record := Generated.OpenType_Sbix.Glyph_Record (Table, Record_Index);
      return Results.Success;
   end Sbix_Glyph_Record;

   function Sbix_Glyph_Data
     (Item         : Face;
      Face_Number  : Face_Index;
      Record_Index : Positive;
      View         : out Table_View) return Results.Status
   is
      Sbix_Tag : constant Tags.Table_Tag :=
        [1 => 16#73#, 2 => 16#62#, 3 => 16#69#, 4 => 16#78#];
      Info : Table_Info;
      Table : Generated.OpenType_Sbix.Sbix_Table;
      Glyph_Record : OpenType.Color.Bitmap_Glyph_Record;
      Status : Results.Status;
      Absolute : Interfaces.Unsigned_64;
   begin
      View :=
        (Valid => False,
         Source => Empty,
         Stored_Offset => 0,
         Stored_Length => 0);

      Status := Read_Sbix (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Record_Index > Generated.OpenType_Sbix.Glyph_Record_Count (Table) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Status := Find_Table (Item, Face_Number, Sbix_Tag, Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif (Item.Format = Containers.WOFF2_Format and then Info.Stored_Transform_Version /= 0)
        or else (Item.Format = Containers.WOFF_Format
                 and then Info.Stored_Length < Info.Stored_Original_Length)
      then
         return Results.Failure (Errors.Unsupported_Format);
      end if;

      Glyph_Record := Generated.OpenType_Sbix.Glyph_Record (Table, Record_Index);
      if Interfaces.Unsigned_64 (Glyph_Record.Payload.Offset)
        + Interfaces.Unsigned_64 (Glyph_Record.Payload.Length)
        > Interfaces.Unsigned_64 (Info.Stored_Length)
      then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      Absolute := Interfaces.Unsigned_64 (Info.Stored_Offset)
        + Interfaces.Unsigned_64 (Glyph_Record.Payload.Offset);
      if Absolute > Interfaces.Unsigned_64 (Table_Offset'Last) then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      View :=
        (Valid => True,
         Source => Item,
         Stored_Offset => Table_Offset (Absolute),
         Stored_Length => Glyph_Record.Payload.Length);
      return Results.Success;
   end Sbix_Glyph_Data;

   function Fvar_Axis_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status
   is
      Table : Generated.OpenType_Fvar.Fvar_Table;
      Status : Results.Status;
   begin
      Count := 0;
      Status := Read_Fvar (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Count := Generated.OpenType_Fvar.Axis_Count (Table);
      return Results.Success;
   end Fvar_Axis_Count;

   function Fvar_Axis
     (Item        : Face;
      Face_Number : Face_Index;
      Axis_Index  : Positive;
      Axis        : out OpenType.Variations.Axis_Record) return Results.Status
   is
      Table : Generated.OpenType_Fvar.Fvar_Table;
      Status : Results.Status;
   begin
      Axis := (others => <>);
      Status := Read_Fvar (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Axis_Index > Generated.OpenType_Fvar.Axis_Count (Table) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Axis := Generated.OpenType_Fvar.Axis (Table, Axis_Index);
      return Results.Success;
   end Fvar_Axis;

   function Avar_Axis_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status
   is
      Table : Generated.OpenType_Avar.Avar_Table;
      Status : Results.Status;
   begin
      Count := 0;
      Status := Read_Avar (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Count := Generated.OpenType_Avar.Axis_Count (Table);
      return Results.Success;
   end Avar_Axis_Count;

   function Avar_Axis_Map
     (Item        : Face;
      Face_Number : Face_Index;
      Axis_Index  : Positive;
      Map         : out OpenType.Variations.Axis_Map) return Results.Status
   is
      Table : Generated.OpenType_Avar.Avar_Table;
      Status : Results.Status;
   begin
      Map := OpenType.Variations.Empty_Axis_Map;
      Status := Read_Avar (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Axis_Index > Generated.OpenType_Avar.Axis_Count (Table) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Map := Generated.OpenType_Avar.Axis_Map (Table, Axis_Index);
      return Results.Success;
   end Avar_Axis_Map;

   function MVAR_Value_Record_Count
     (Item        : Face;
      Face_Number : Face_Index;
      Count       : out Natural) return Results.Status
   is
      Table : Generated.OpenType_Mvar.Mvar_Table;
      Status : Results.Status;
   begin
      Count := 0;
      Status := Read_Mvar (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Count := Generated.OpenType_Mvar.Value_Record_Count (Table);
      return Results.Success;
   end MVAR_Value_Record_Count;

   function MVAR_Item_Variation_Store_Offset
     (Item        : Face;
      Face_Number : Face_Index;
      Offset      : out Table_Offset) return Results.Status
   is
      Table : Generated.OpenType_Mvar.Mvar_Table;
      Status : Results.Status;
   begin
      Offset := 0;
      Status := Read_Mvar (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Offset := Generated.OpenType_Mvar.Item_Variation_Store_Offset (Table);
      return Results.Success;
   end MVAR_Item_Variation_Store_Offset;

   function MVAR_Value_Record
     (Item         : Face;
      Face_Number  : Face_Index;
      Record_Index : Positive;
      Value_Record : out OpenType.Variations.MVAR_Value_Record) return Results.Status
   is
      Table : Generated.OpenType_Mvar.Mvar_Table;
      Generated_Record : Generated.OpenType_Mvar.Mvar_Value_Record;
      Status : Results.Status;
   begin
      Value_Record := (others => <>);
      Status := Read_Mvar (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Record_Index > Generated.OpenType_Mvar.Value_Record_Count (Table) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Generated_Record := Generated.OpenType_Mvar.Value_Record (Table, Record_Index);
      Value_Record :=
        (Value_Tag => Generated_Record.Value_Tag,
         Delta_Set_Outer_Index => Generated_Record.Delta_Set_Outer_Index,
         Delta_Set_Inner_Index => Generated_Record.Delta_Set_Inner_Index);
      return Results.Success;
   end MVAR_Value_Record;

   function HVAR_Directory
     (Item        : Face;
      Face_Number : Face_Index;
      Directory   : out OpenType.Variations.HVAR_Directory) return Results.Status
   is
      Table : Generated.OpenType_Hvar.Hvar_Table;
      Status : Results.Status;
   begin
      Directory := (others => <>);
      Status := Read_Hvar (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Directory :=
        (Item_Variation_Store_Offset => Generated.OpenType_Hvar.Item_Variation_Store_Offset (Table),
         Advance_Width_Mapping_Offset => Generated.OpenType_Hvar.Advance_Width_Mapping_Offset (Table),
         Left_Side_Bearing_Mapping_Offset =>
           Generated.OpenType_Hvar.Left_Side_Bearing_Mapping_Offset (Table),
         Right_Side_Bearing_Mapping_Offset =>
           Generated.OpenType_Hvar.Right_Side_Bearing_Mapping_Offset (Table));
      return Results.Success;
   end HVAR_Directory;

   function VVAR_Directory
     (Item        : Face;
      Face_Number : Face_Index;
      Directory   : out OpenType.Variations.VVAR_Directory) return Results.Status
   is
      Table : Generated.OpenType_Vvar.Vvar_Table;
      Status : Results.Status;
   begin
      Directory := (others => <>);
      Status := Read_Vvar (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Directory :=
        (Item_Variation_Store_Offset => Generated.OpenType_Vvar.Item_Variation_Store_Offset (Table),
         Advance_Height_Mapping_Offset => Generated.OpenType_Vvar.Advance_Height_Mapping_Offset (Table),
         Top_Side_Bearing_Mapping_Offset =>
           Generated.OpenType_Vvar.Top_Side_Bearing_Mapping_Offset (Table),
         Bottom_Side_Bearing_Mapping_Offset =>
           Generated.OpenType_Vvar.Bottom_Side_Bearing_Mapping_Offset (Table),
         Vertical_Origin_Mapping_Offset => Generated.OpenType_Vvar.Vertical_Origin_Mapping_Offset (Table));
      return Results.Success;
   end VVAR_Directory;

   function GVAR_Directory
     (Item        : Face;
      Face_Number : Face_Index;
      Directory   : out OpenType.Variations.GVAR_Directory) return Results.Status
   is
      Table : Generated.OpenType_Gvar.Gvar_Table;
      Status : Results.Status;
   begin
      Directory := (others => <>);
      Status := Read_Gvar (Item, Face_Number, Table);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Directory :=
        (Axis_Count => Generated.OpenType_Gvar.Axis_Count (Table),
         Shared_Tuple_Count => Generated.OpenType_Gvar.Shared_Tuple_Count (Table),
         Glyph_Count => Generated.OpenType_Gvar.Glyph_Count (Table),
         Shared_Tuple_Offset => Generated.OpenType_Gvar.Shared_Tuple_Offset (Table),
         Glyph_Variation_Data_Offset => Generated.OpenType_Gvar.Glyph_Variation_Data_Offset (Table),
         Flags => Generated.OpenType_Gvar.Flags (Table));
      return Results.Success;
   end GVAR_Directory;

   function From_Owned_Bytes
     (Data : not null Byte_Array_Access;
      Item : out Face) return Results.Status
   is
      Owned : Owned_Byte_Array_Access := new Byte_Array'(Data.all);
      View : constant Internal.Byte_Views.Byte_View :=
        Internal.Byte_Views.Borrow (Byte_Array_Access (Owned));
      Format : Containers.Container_Format;
      Faces : Natural;
      Tables : Natural;
      Status : Results.Status;
   begin
      Status :=
        Internal.SFNT.Validate_Container
          (View => View,
           Format => Format,
           Face_Count => Faces,
           First_Table_Count => Tables);

      if Results.Is_Success (Status) then
         Item := Empty;
         Item.Valid := True;
         Item.Owned_Data := Owned;
         Item.Data := Byte_Array_Access (Owned);
         Item.Format := Format;
         Item.Faces := Faces;
         Item.First_Tables := Tables;
         return Results.Success;
      end if;

      Item := Empty;
      Storage.Release (Owned);
      if Results.Code (Status) = Errors.Malformed_Font then
         return Status;
      end if;

      return Results.Failure (Errors.Unsupported_Format);
   end From_Owned_Bytes;

   function From_Borrowed_Bytes
     (Data : not null Byte_Array_Access;
      Item : out Face) return Results.Status
   is
      View : constant Internal.Byte_Views.Byte_View :=
        Internal.Byte_Views.Borrow (Data);
      Format : Containers.Container_Format;
      Faces : Natural;
      Tables : Natural;
      Status : Results.Status;
   begin
      Status :=
        Internal.SFNT.Validate_Container
          (View => View,
           Format => Format,
           Face_Count => Faces,
           First_Table_Count => Tables);

      if Results.Is_Success (Status) then
         Item := Empty;
         Item.Valid := True;
         Item.Owned_Data := null;
         Item.Data := Data;
         Item.Format := Format;
         Item.Faces := Faces;
         Item.First_Tables := Tables;
         return Results.Success;
      end if;

      Item := Empty;
      if Results.Code (Status) = Errors.Malformed_Font then
         return Status;
      end if;

      return Results.Failure (Errors.Unsupported_Format);
   end From_Borrowed_Bytes;

end Shaping.Faces;
