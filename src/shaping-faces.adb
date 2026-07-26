with Ada.Unchecked_Deallocation;
with Shaping.Errors;
with Shaping.Internal.Byte_Views;
with Shaping.Internal.SFNT;

package body Shaping.Faces is
   use type Errors.Error_Code;
   use type Interfaces.Unsigned_32;
   use type Interfaces.Unsigned_64;

   function Packed_Tag (Tag : Tags.Table_Tag) return Interfaces.Unsigned_32;

   function To_Table_Tag (Value : Interfaces.Unsigned_32) return Tags.Table_Tag;

   function To_Table_Info
     (Info : Internal.SFNT.Table_Directory_Record) return Table_Info;

   function View (Item : Face) return Internal.Byte_Views.Byte_View;

   function Invalid_Status return Results.Status;

   procedure Release is new Ada.Unchecked_Deallocation
     (Object => Byte_Array,
      Name   => Owned_Byte_Array_Access);

   function Has_Table_Bytes
     (Item : Face;
      Info : Table_Info) return Boolean;

   function Absolute_Offset
     (View   : Table_View;
      Offset : Table_Offset;
      Count  : Table_Length;
      Value  : out Byte_Count) return Results.Status;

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
         Release (Item.Owned_Data);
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
      Release (Owned);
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
