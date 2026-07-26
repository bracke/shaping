with Shaping.Errors;
with Shaping.Internal.Byte_Views;
with Shaping.Internal.OpenType_Checksums;

package body Shaping.Internal.SFNT_Serialization is
   use type Interfaces.Unsigned_32;

   Header_Size : constant Shaping.Byte_Count := 12;
   Record_Size : constant Shaping.Byte_Count := 16;
   Signature_TrueType : constant Interfaces.Unsigned_32 := 16#0001_0000#;
   Tag_Head : constant Interfaces.Unsigned_32 := 16#6865_6164#;
   Checksum_Adjustment_Target : constant Interfaces.Unsigned_32 := 16#B1B0_AFBA#;

   function Aligned_Length (Length : Shaping.Byte_Count) return Shaping.Byte_Count;

   function Checked_U16 (Value : Natural) return Results.Status;

   function Duplicate_Tags (Tables : Table_Source_Array) return Boolean;

   function Head_Checksum
     (Payload : Shaping.Byte_Array;
      Value   : out Interfaces.Unsigned_32) return Results.Status;

   function Payload_Checksum
     (Payload : Shaping.Byte_Array;
      Value   : out Interfaces.Unsigned_32) return Results.Status;

   function Power_Search_Params
     (Count         : Natural;
      Search_Range  : out Natural;
      Entry_Selector : out Natural;
      Range_Shift   : out Natural) return Results.Status;

   function Table_At_Rank
     (Tables : Table_Source_Array;
      Rank   : Positive) return Positive;

   function Whole_Checksum
     (Output  : not null Byte_Writers.Writable_Byte_Array_Access;
      Length  : Shaping.Byte_Count;
      Value   : out Interfaces.Unsigned_32) return Results.Status;

   function Aligned_Length (Length : Shaping.Byte_Count) return Shaping.Byte_Count is
      Remainder : constant Shaping.Byte_Count := Length mod 4;
   begin
      if Remainder = 0 then
         return Length;
      end if;

      return Length + (4 - Remainder);
   end Aligned_Length;

   function Checked_U16 (Value : Natural) return Results.Status is
   begin
      if Value > 16#FFFF# then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      return Results.Success;
   end Checked_U16;

   function Duplicate_Tags (Tables : Table_Source_Array) return Boolean is
   begin
      for Left in Tables'Range loop
         for Right in Left + 1 .. Tables'Last loop
            if Tables (Left).Tag = Tables (Right).Tag then
               return True;
            end if;
         end loop;
      end loop;

      return False;
   end Duplicate_Tags;

   function Head_Checksum
     (Payload : Shaping.Byte_Array;
      Value   : out Interfaces.Unsigned_32) return Results.Status
   is
      Copy : Shaping.Byte_Array (Payload'Range) := Payload;
   begin
      if Copy'Length >= 12 then
         Copy (Copy'First + 8) := 0;
         Copy (Copy'First + 9) := 0;
         Copy (Copy'First + 10) := 0;
         Copy (Copy'First + 11) := 0;
      end if;

      return Payload_Checksum (Copy, Value);
   end Head_Checksum;

   function Payload_Checksum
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
   end Payload_Checksum;

   function Power_Search_Params
     (Count         : Natural;
      Search_Range  : out Natural;
      Entry_Selector : out Natural;
      Range_Shift   : out Natural) return Results.Status
   is
      Power : Natural := 1;
      Selector : Natural := 0;
   begin
      Search_Range := 0;
      Entry_Selector := 0;
      Range_Shift := 0;

      while Power * 2 <= Count loop
         Power := Power * 2;
         Selector := Selector + 1;
      end loop;

      Search_Range := Power * 16;
      Range_Shift := Count * 16 - Search_Range;
      Entry_Selector := Selector;
      return Results.Success;
   end Power_Search_Params;

   function Table_At_Rank
     (Tables : Table_Source_Array;
      Rank   : Positive) return Positive
   is
      Candidate : Positive := Tables'First;
      Candidate_Tag : Interfaces.Unsigned_32;
      Smaller : Natural;
   begin
      for Index in Tables'Range loop
         Candidate_Tag := Tables (Index).Tag;
         Smaller := 0;

         for Other in Tables'Range loop
            if Tables (Other).Tag < Candidate_Tag then
               Smaller := Smaller + 1;
            end if;
         end loop;

         if Smaller = Rank - 1 then
            Candidate := Index;
            exit;
         end if;
      end loop;

      return Candidate;
   end Table_At_Rank;

   function Whole_Checksum
     (Output  : not null Byte_Writers.Writable_Byte_Array_Access;
      Length  : Shaping.Byte_Count;
      Value   : out Interfaces.Unsigned_32) return Results.Status
   is
      Output_View : constant Byte_Views.Byte_View :=
        Byte_Views.Borrow (Output.all'Unrestricted_Access);
   begin
      return OpenType_Checksums.Table_Checksum
        (View => Output_View,
         Offset => 0,
         Length => Length,
         Value => Value);
   end Whole_Checksum;

   function Serialize_Face
     (Output  : not null Byte_Writers.Writable_Byte_Array_Access;
      Tables  : Table_Source_Array;
      Written : out Shaping.Byte_Count) return Results.Status
   is
      Writer : Byte_Writers.Byte_Writer := Byte_Writers.Create (Output);
      Status : Results.Status;
      Count : constant Natural := Tables'Length;
      Search_Range : Natural;
      Entry_Selector : Natural;
      Range_Shift : Natural;
      Payload_Offset : Shaping.Byte_Count;
      Cursor : Shaping.Byte_Count;
      Head_Adjustment_Offset : Shaping.Byte_Count := 0;
      Has_Head_Adjustment : Boolean := False;
      Stored_Checksum : Interfaces.Unsigned_32;
      Font_Checksum : Interfaces.Unsigned_32;
      Adjustment : Interfaces.Unsigned_32;
   begin
      Written := 0;

      if Count = 0 or else Count > 16#FFFF# or else Duplicate_Tags (Tables) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      for Table of Tables loop
         if Table.Payload = null then
            return Results.Failure (Errors.Invalid_Argument);
         end if;
      end loop;

      Status := Power_Search_Params
        (Count => Count,
         Search_Range => Search_Range,
         Entry_Selector => Entry_Selector,
         Range_Shift => Range_Shift);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Checked_U16 (Search_Range);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Checked_U16 (Entry_Selector);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Checked_U16 (Range_Shift);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Payload_Offset := Header_Size + Shaping.Byte_Count (Count) * Record_Size;
      Cursor := Payload_Offset;

      Status := Byte_Writers.Write_U32_BE (Writer, Signature_TrueType);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U16_BE (Writer, Count);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U16_BE (Writer, Search_Range);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U16_BE (Writer, Entry_Selector);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Byte_Writers.Write_U16_BE (Writer, Range_Shift);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      for Rank in 1 .. Count loop
         declare
            Index : constant Positive := Table_At_Rank (Tables, Rank);
            Payload : Shaping.Byte_Array renames Tables (Index).Payload.all;
         begin
            if Tables (Index).Tag = Tag_Head then
               Status := Head_Checksum (Payload, Stored_Checksum);
            else
               Status := Payload_Checksum (Payload, Stored_Checksum);
            end if;
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Status := Byte_Writers.Write_U32_BE (Writer, Tables (Index).Tag);
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Status := Byte_Writers.Write_U32_BE (Writer, Stored_Checksum);
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Status :=
              Byte_Writers.Write_U32_BE (Writer, Interfaces.Unsigned_32 (Cursor));
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Status :=
              Byte_Writers.Write_U32_BE
                (Writer, Interfaces.Unsigned_32 (Payload'Length));
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Cursor := Cursor + Aligned_Length (Shaping.Byte_Count (Payload'Length));
         end;
      end loop;

      for Rank in 1 .. Count loop
         declare
            Index : constant Positive := Table_At_Rank (Tables, Rank);
            Payload : Shaping.Byte_Array renames Tables (Index).Payload.all;
         begin
            Status := Byte_Writers.Write_Bytes (Writer, Payload);
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            if Tables (Index).Tag = Tag_Head and then Payload'Length >= 12 then
               Head_Adjustment_Offset := Byte_Writers.Length (Writer)
                 - Shaping.Byte_Count (Payload'Length)
                 + 8;
               Has_Head_Adjustment := True;

               Status := Byte_Writers.Write_U32_BE_At
                 (Writer, Head_Adjustment_Offset, 0);
               if not Results.Is_Success (Status) then
                  return Status;
               end if;
            end if;

            Status := Byte_Writers.Pad_To (Writer, 4);
            if not Results.Is_Success (Status) then
               return Status;
            end if;
         end;
      end loop;

      Written := Byte_Writers.Length (Writer);

      if Has_Head_Adjustment then
         Status := Whole_Checksum (Output, Written, Font_Checksum);
         if not Results.Is_Success (Status) then
            Written := 0;
            return Status;
         end if;

         Adjustment := Checksum_Adjustment_Target - Font_Checksum;
         Status := Byte_Writers.Write_U32_BE_At
           (Writer, Head_Adjustment_Offset, Adjustment);
         if not Results.Is_Success (Status) then
            Written := 0;
            return Status;
         end if;
      end if;

      return Results.Success;
   end Serialize_Face;

end Shaping.Internal.SFNT_Serialization;
