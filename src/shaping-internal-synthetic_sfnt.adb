with Shaping.Internal.Byte_Views;
with Shaping.Internal.OpenType_Checksums;

package body Shaping.Internal.Synthetic_SFNT is
   Header_Size : constant Shaping.Byte_Count := 12;
   Record_Size : constant Shaping.Byte_Count := 16;
   Payload_Offset : constant Shaping.Byte_Count := Header_Size + Record_Size;
   Two_Table_Payload_Offset : constant Shaping.Byte_Count :=
     Header_Size + 2 * Record_Size;
   Signature_TrueType : constant Interfaces.Unsigned_32 := 16#0001_0000#;
   Signature_TTCF : constant Interfaces.Unsigned_32 := 16#7474_6366#;
   Version_1 : constant Interfaces.Unsigned_32 := 16#0001_0000#;
   TTC_Header_Size : constant Shaping.Byte_Count := 20;

   function Checksum
     (Payload : Shaping.Byte_Array;
      Value   : out Interfaces.Unsigned_32) return Results.Status;

   function Checksum
     (Payload : Shaping.Byte_Array;
      Value   : out Interfaces.Unsigned_32) return Results.Status
   is
      Payload_View : constant Byte_Views.Byte_View :=
        Byte_Views.Borrow (Payload'Unrestricted_Access);
   begin
      return OpenType_Checksums.Table_Checksum
        (View => Payload_View,
         Offset => 0,
         Length => Shaping.Byte_Count (Payload'Length),
         Value => Value);
   end Checksum;

   function Build_Single_Table
     (Output    : not null Byte_Writers.Writable_Byte_Array_Access;
      Table_Tag : Interfaces.Unsigned_32;
      Payload   : Shaping.Byte_Array;
      Written   : out Shaping.Byte_Count) return Results.Status
   is
      Writer : Byte_Writers.Byte_Writer := Byte_Writers.Create (Output);
      Status : Results.Status;
      Table_Checksum : Interfaces.Unsigned_32;
   begin
      Written := 0;

      Status := Checksum (Payload, Table_Checksum);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U32_BE (Writer, Signature_TrueType);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U16_BE (Writer, 1);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U16_BE (Writer, 0);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U16_BE (Writer, 0);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U16_BE (Writer, 0);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U32_BE (Writer, Table_Tag);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U32_BE (Writer, Table_Checksum);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status :=
        Byte_Writers.Write_U32_BE
          (Writer, Interfaces.Unsigned_32 (Payload_Offset));
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status :=
        Byte_Writers.Write_U32_BE
          (Writer, Interfaces.Unsigned_32 (Payload'Length));
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_Bytes (Writer, Payload);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Pad_To (Writer, 4);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Written := Byte_Writers.Length (Writer);
      return Results.Success;
   end Build_Single_Table;

   function Build_Two_Tables
     (Output         : not null Byte_Writers.Writable_Byte_Array_Access;
      First_Tag      : Interfaces.Unsigned_32;
      First_Payload  : Shaping.Byte_Array;
      Second_Tag     : Interfaces.Unsigned_32;
      Second_Payload : Shaping.Byte_Array;
      Duplicate_Tag  : Boolean;
      Overlap_Tables : Boolean;
      Written        : out Shaping.Byte_Count) return Results.Status
   is
      Writer : Byte_Writers.Byte_Writer := Byte_Writers.Create (Output);
      Status : Results.Status;
      First_Checksum : Interfaces.Unsigned_32;
      Second_Checksum : Interfaces.Unsigned_32;
      First_Length : constant Shaping.Byte_Count :=
        Shaping.Byte_Count (First_Payload'Length);
      Second_Offset : constant Shaping.Byte_Count :=
        (if Overlap_Tables
         then Two_Table_Payload_Offset + 1
         else Two_Table_Payload_Offset + First_Length);
      Effective_Second_Tag : constant Interfaces.Unsigned_32 :=
        (if Duplicate_Tag then First_Tag else Second_Tag);
   begin
      Written := 0;

      Status := Checksum (First_Payload, First_Checksum);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Checksum (Second_Payload, Second_Checksum);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U32_BE (Writer, Signature_TrueType);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U16_BE (Writer, 2);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U16_BE (Writer, 0);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U16_BE (Writer, 0);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U16_BE (Writer, 0);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U32_BE (Writer, First_Tag);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U32_BE (Writer, First_Checksum);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status :=
        Byte_Writers.Write_U32_BE
          (Writer, Interfaces.Unsigned_32 (Two_Table_Payload_Offset));
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status :=
        Byte_Writers.Write_U32_BE
          (Writer, Interfaces.Unsigned_32 (First_Payload'Length));
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U32_BE (Writer, Effective_Second_Tag);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U32_BE (Writer, Second_Checksum);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status :=
        Byte_Writers.Write_U32_BE
          (Writer, Interfaces.Unsigned_32 (Second_Offset));
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status :=
        Byte_Writers.Write_U32_BE
          (Writer, Interfaces.Unsigned_32 (Second_Payload'Length));
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_Bytes (Writer, First_Payload);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Overlap_Tables then
         Status :=
           Byte_Writers.Write_U32_BE_At
             (Writer,
              Second_Offset,
              Second_Checksum);
      else
         Status := Byte_Writers.Write_Bytes (Writer, Second_Payload);
      end if;
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Pad_To (Writer, 4);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Written := Byte_Writers.Length (Writer);
      return Results.Success;
   end Build_Two_Tables;

   function Build_TTC_Two_Faces
     (Output            : not null Byte_Writers.Writable_Byte_Array_Access;
      First_Face        : Shaping.Byte_Array;
      Second_Face       : Shaping.Byte_Array;
      Duplicate_Offsets : Boolean;
      Written           : out Shaping.Byte_Count) return Results.Status
   is
      Writer : Byte_Writers.Byte_Writer := Byte_Writers.Create (Output);
      Status : Results.Status;
      First_Offset : constant Interfaces.Unsigned_32 :=
        Interfaces.Unsigned_32 (TTC_Header_Size);
      Second_Offset : constant Interfaces.Unsigned_32 :=
        (if Duplicate_Offsets
         then First_Offset
         else Interfaces.Unsigned_32
           (TTC_Header_Size + Shaping.Byte_Count (First_Face'Length)));
   begin
      Written := 0;

      Status := Byte_Writers.Write_U32_BE (Writer, Signature_TTCF);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U32_BE (Writer, Version_1);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U32_BE (Writer, 2);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U32_BE (Writer, First_Offset);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U32_BE (Writer, Second_Offset);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_Bytes (Writer, First_Face);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_Bytes (Writer, Second_Face);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Written := Byte_Writers.Length (Writer);
      return Results.Success;
   end Build_TTC_Two_Faces;

end Shaping.Internal.Synthetic_SFNT;
