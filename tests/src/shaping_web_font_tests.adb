with Ada.Text_IO;
with AUnit.Assertions;
with Interfaces;
with Shaping.Errors;
with Shaping.Results;
with Shaping.Web_Fonts;
with Zlib;

--  WOFF and WOFF2 unpacking. A three-glyph font (empty, simple, composite)
--  is packed as WOFF with zlib, as WOFF2 with null transforms, and as WOFF2
--  with transformed glyf, loca and hmtx tables, written here by hand; each
--  is unpacked and its tables compared with the font's own.
procedure Shaping_Web_Font_Tests is
   procedure Assert (Condition : Boolean; Message : String);
   procedure Assert (Condition : Boolean; Message : String) is
   begin
      if not Condition then
         Ada.Text_IO.Put_Line ("FAIL " & Message);
      end if;
      AUnit.Assertions.Assert (Condition, Message);
   end Assert;
   use type Interfaces.Unsigned_32;
   use type Shaping.Byte_Array;
   use type Shaping.Errors.Error_Code;
   use type Zlib.Status_Code;
   subtype Bytes is Shaping.Byte_Array;

   function U8 (V : Natural) return Bytes is [1 => Shaping.Byte (V)];
   function Unsigned (V : Integer) return Natural is (if V < 0 then V + 65_536 else V);
   function U16 (V : Integer) return Bytes is [Shaping.Byte (Unsigned (V) / 256), Shaping.Byte (Unsigned (V) mod 256)];
   function U32 (V : Natural) return Bytes is (U16 (V / 65_536) & U16 (V mod 65_536));
   function Tag (S : String) return Bytes is [for C of S => Shaping.Byte (Character'Pos (C))];
   --  The leading bytes of a UIntBase128, each with its high bit set.
   function High (V : Natural) return Bytes;
   function High (V : Natural) return Bytes is
     (if V < 128 then U8 (128 + V) else High (V / 128) & U8 (128 + V mod 128));
   function Base_128 (V : Natural) return Bytes is (if V < 128 then U8 (V) else High (V / 128) & U8 (V mod 128));
   function Pad (B : Bytes) return Bytes is (B & [1 .. (4 - B'Length mod 4) mod 4 => 0]);

   --  A Brotli stream of uncompressed meta-blocks holding Data.
   function Stored (Data : Bytes) return Bytes;
   function Stored (Data : Bytes) return Bytes is
      --  WBITS 16, then a meta-block header of four nibbles: ISLAST 0,
      --  MNIBBLES 0, MLEN - 1 in 16 bits, ISUNCOMPRESSED 1, which with the
      --  first bit is 21 bits; three bits of padding end the third byte.
      Size : constant Natural := Data'Length - 1;
      Bits : constant Natural := 2 ** 4 * Size + 2 ** 20;
   begin
      return [Shaping.Byte (Bits mod 256), Shaping.Byte (Bits / 256 mod 256), Shaping.Byte (Bits / 65_536 mod 256)]
        & Data & [Shaping.Byte (2#11#)];
   end Stored;

   Head : constant Bytes :=
     U32 (16#0001_0000#) & U32 (16#0001_0000#) & U32 (0) & U32 (16#5F0F_3CF5#) & U16 (0) & U16 (1000)
     & [1 .. 16 => 0] & U16 (-1305) & U16 (-20) & U16 (745) & U16 (4997) & U16 (0) & U16 (8) & U16 (2) & U16 (0)
     & U16 (0);
   Maxp : constant Bytes := U32 (16#0000_5000#) & U16 (3);
   Hhea : constant Bytes := U32 (16#0001_0000#) & [1 .. 30 => 0] & U16 (2);
   Hmtx : constant Bytes := U16 (500) & U16 (0) & U16 (600) & U16 (-1305) & U16 (-1255);
   Extra : constant Bytes := [1 .. 300 => 7];

   --  Glyph 1: two contours of three points, three bytes of instructions.
   Simple : constant Bytes := Pad
     (U16 (2) & U16 (-1305) & U16 (0) & U16 (695) & U16 (4997) & U16 (2) & U16 (5) & U16 (3) & [16#B0#, 16#01#, 16#2F#]
      & [16#33#, 16#10#, 16#07#, 16#01#, 16#00#, 16#01#]
      & U8 (10) & U8 (15) & U16 (700) & U16 (-2000) & U16 (300)
      & U16 (300) & U8 (3) & U16 (700) & U16 (4000) & U16 (-1000));
   Component : constant Bytes := U16 (16#0103#) & U16 (1) & U16 (50) & U16 (-20);
   Composite : constant Bytes := Pad
     (U16 (-1) & U16 (-1255) & U16 (-20) & U16 (745) & U16 (4977) & Component & U16 (2) & [16#40#, 16#00#]);
   Glyf : constant Bytes := Simple & Composite;
   Loca : constant Bytes := U16 (0) & U16 (0) & U16 (Simple'Length / 2) & U16 (Glyf'Length / 2);

   --  The transformed glyf table: its streams in order, then the header.
   Contour_Stream : constant Bytes := U16 (0) & U16 (2) & U16 (-1);
   Point_Stream : constant Bytes := [3, 3];
   Flag_Stream : constant Bytes := [11, 131, 20, 119, 254, 121];
   Glyph_Stream : constant Bytes :=
     [10, 44, 16#E2#, 187, 187, 16#07#, 16#D0#, 16#0F#, 16#A0#, 16#12#, 16#C3#, 16#E8#] & [3, 2];
   Box_Stream : constant Bytes := [16#20#, 0, 0, 0] & U16 (-1255) & U16 (-20) & U16 (745) & U16 (4977);
   Code_Stream : constant Bytes := [16#B0#, 16#01#, 16#2F#, 16#40#, 16#00#];
   Packed_Glyf : constant Bytes :=
     U16 (0) & U16 (0) & U16 (3) & U16 (0) & U32 (Contour_Stream'Length) & U32 (Point_Stream'Length)
     & U32 (Flag_Stream'Length) & U32 (Glyph_Stream'Length) & U32 (Component'Length) & U32 (Box_Stream'Length)
     & U32 (Code_Stream'Length) & Contour_Stream & Point_Stream & Flag_Stream & Glyph_Stream & Component
     & Box_Stream & Code_Stream;
   Packed_Hmtx : constant Bytes := U8 (3) & U16 (500) & U16 (600);

   --  The bytes of the table Name in an SFNT font, or none.
   function Table_Of (Font : Bytes; Name : String) return Bytes;
   function Table_Of (Font : Bytes; Name : String) return Bytes is
      Count : constant Natural := Natural (Font (Font'First + 4)) * 256 + Natural (Font (Font'First + 5));
      function At_32 (Offset : Natural) return Natural is
        (Natural (Font (Font'First + Offset)) * 16#100_0000# + Natural (Font (Font'First + Offset + 1)) * 16#1_0000#
         + Natural (Font (Font'First + Offset + 2)) * 256 + Natural (Font (Font'First + Offset + 3)));
   begin
      for I in 0 .. Count - 1 loop
         if Font (Font'First + 12 + 16 * I .. Font'First + 15 + 16 * I) = Tag (Name) then
            return Result : Bytes (1 .. At_32 (24 + 16 * I)) do
               Result :=
                 Font (Font'First + At_32 (20 + 16 * I) .. Font'First + At_32 (20 + 16 * I) + Result'Length - 1);
            end return;
         end if;
      end loop;
      return [];
   end Table_Of;

   function Checksum (Font : Bytes) return Interfaces.Unsigned_32;
   function Checksum (Font : Bytes) return Interfaces.Unsigned_32 is
      Sum : Interfaces.Unsigned_32 := 0;
      Word : Interfaces.Unsigned_32;
   begin
      for I in 0 .. Font'Length / 4 - 1 loop
         Word := 0;
         for J in 0 .. 3 loop
            Word := Word * 256 + Interfaces.Unsigned_32 (Font (Font'First + 4 * I + J));
         end loop;
         Sum := Sum + Word;
      end loop;
      return Sum;
   end Checksum;

   procedure Expect_Font (Font : Bytes; Status : Shaping.Results.Status; Message : String);
   procedure Expect_Font (Font : Bytes; Status : Shaping.Results.Status; Message : String) is
      Unpacked_Head : constant Bytes := Table_Of (Font, "head");
   begin
      Assert (Shaping.Results.Is_Success (Status), Message & " unpacks");
      if not Shaping.Results.Is_Success (Status) then
         return;
      end if;
      Assert (Font (1 .. 4) = U32 (16#0001_0000#) and then Font (5 .. 6) = U16 (7), Message & " SFNT header");
      Assert (Unpacked_Head'Length = Head'Length and then Unpacked_Head (1 .. 8) = Head (1 .. 8)
              and then Unpacked_Head (13 .. Head'Length) = Head (13 .. Head'Length), Message & " head");
      Assert (Checksum (Font) = 16#B1B0_AFBA#, Message & " checksum adjustment");
      Assert (Table_Of (Font, "maxp") = Maxp and then Table_Of (Font, "hhea") = Hhea, Message & " maxp and hhea");
      Assert (Table_Of (Font, "hmtx") = Hmtx, Message & " hmtx");
      Assert (Table_Of (Font, "glyf") = Glyf, Message & " glyf");
      Assert (Table_Of (Font, "loca") = Loca, Message & " loca");
      Assert (Table_Of (Font, "zzzz") = Extra, Message & " a table with its own tag");
   end Expect_Font;

   function Deflate (Data : Bytes) return Bytes;
   function Deflate (Data : Bytes) return Bytes is
      Plain : constant Zlib.Byte_Array := [for B of Data => Zlib.Byte (B)];
      Status : Zlib.Status_Code;
      Packed : constant Zlib.Byte_Array := Zlib.Deflate (Plain, Status => Status);
   begin
      Assert (Status = Zlib.Ok, "deflate a WOFF table");
      return [for B of Packed => Shaping.Byte (B)];
   end Deflate;

   --  A WOFF font of the seven tables, the repetitive one compressed.
   function WOFF return Bytes;
   function WOFF return Bytes is
      Packed_Extra : constant Bytes := Deflate (Extra);
      type Entry_List is array (1 .. 7) of access constant Bytes;
      Names : constant array (1 .. 7) of String (1 .. 4) := ["glyf", "head", "hhea", "hmtx", "loca", "maxp", "zzzz"];
      Data : constant Entry_List :=
        [Glyf'Unrestricted_Access, Head'Unrestricted_Access, Hhea'Unrestricted_Access, Hmtx'Unrestricted_Access,
         Loca'Unrestricted_Access, Maxp'Unrestricted_Access, Packed_Extra'Unrestricted_Access];
      Offset : Natural := 44 + 20 * 7;
      function Join (I : Positive; Offset : Natural) return Bytes is
        (if I > 7 then []
         else Tag (Names (I)) & U32 (Offset) & U32 (Data (I)'Length)
              & U32 (if I = 7 then Extra'Length else Data (I)'Length) & U32 (0)
              & Join (I + 1, Offset + Pad (Data (I).all)'Length));
      function Tables (I : Positive) return Bytes is (if I > 7 then [] else Pad (Data (I).all) & Tables (I + 1));
      All_Tables : constant Bytes := Tables (1);
      Header_Rest : constant Bytes := Join (1, Offset);
   begin
      Offset := 44 + Header_Rest'Length + All_Tables'Length;
      return Tag ("wOFF") & U32 (16#0001_0000#) & U32 (Offset) & U16 (7) & U16 (0) & U32 (0) & U16 (1) & U16 (0)
        & U32 (0) & U32 (0) & U32 (0) & U32 (0) & U32 (0) & Header_Rest & All_Tables;
   end WOFF;

   --  A WOFF2 font: the directory and the tables as one Brotli stream.
   function WOFF2 (Transformed : Boolean) return Bytes;
   function WOFF2 (Transformed : Boolean) return Bytes is
      Directory : constant Bytes :=
        U8 (1) & Base_128 (Head'Length) & U8 (2) & Base_128 (Hhea'Length)
        & (if Transformed then U8 (3 + 64) & Base_128 (Hmtx'Length) & Base_128 (Packed_Hmtx'Length)
           else U8 (3) & Base_128 (Hmtx'Length))
        & U8 (4) & Base_128 (Maxp'Length)
        & (if Transformed then U8 (10) & Base_128 (Glyf'Length) & Base_128 (Packed_Glyf'Length)
             & U8 (11) & Base_128 (Loca'Length) & Base_128 (0)
           else U8 (10 + 192) & Base_128 (Glyf'Length) & U8 (11 + 192) & Base_128 (Loca'Length))
        & U8 (63) & Tag ("zzzz") & Base_128 (Extra'Length);
      Tables : constant Bytes :=
        Head & Hhea & (if Transformed then Packed_Hmtx else Hmtx) & Maxp
        & (if Transformed then Packed_Glyf else Glyf & Loca) & Extra;
      Stream : constant Bytes := Stored (Tables);
      Length : constant Natural := 48 + Directory'Length + Stream'Length;
   begin
      return Tag ("wOF2") & U32 (16#0001_0000#) & U32 (Length) & U16 (7) & U16 (0) & U32 (0)
        & U32 (Stream'Length) & U16 (1) & U16 (0) & U32 (0) & U32 (0) & U32 (0) & U32 (0) & U32 (0)
        & Directory & Stream;
   end WOFF2;

   Status : Shaping.Results.Status;
begin
   Assert (Base_128 (63) = [63] and then Base_128 (300) = [16#82#, 16#2C#], "UIntBase128");
   declare
      Packed : constant Bytes := WOFF;
      Font : constant Bytes := Shaping.Web_Fonts.To_SFNT (Packed, Status);
   begin
      Assert (Shaping.Web_Fonts.Is_Web_Font (Packed), "WOFF signature");
      Expect_Font (Font, Status, "WOFF");
   end;
   for Transformed in Boolean loop
      declare
         Packed : constant Bytes := WOFF2 (Transformed);
         Font : constant Bytes := Shaping.Web_Fonts.To_SFNT (Packed, Status);
      begin
         Assert (Shaping.Web_Fonts.Is_Web_Font (Packed), "WOFF2 signature");
         Expect_Font (Font, Status, "WOFF2 " & (if Transformed then "transformed" else "null transform"));
      end;
   end loop;

   declare
      Packed : constant Bytes := WOFF2 (True);
      Collection : Bytes := Packed;
      Empty : constant Bytes (1 .. 0) := [];
   begin
      Assert (Shaping.Web_Fonts.To_SFNT (Head, Status) = Empty
              and then Shaping.Results.Code (Status) = Shaping.Errors.Unsupported_Format, "an SFNT font is refused");
      Assert (Shaping.Web_Fonts.To_SFNT (Packed (1 .. Packed'Length - 9), Status) = Empty
              and then Shaping.Results.Code (Status) = Shaping.Errors.Malformed_Font, "a truncated font");
      Assert (Shaping.Web_Fonts.To_SFNT (Packed, Status, Limit => 200) = Empty
              and then Shaping.Results.Code (Status) = Shaping.Errors.Resource_Limit_Exceeded, "a size limit");
      Collection (5 .. 8) := Tag ("ttcf");
      Assert (Shaping.Web_Fonts.To_SFNT (Collection, Status) = Empty
              and then Shaping.Results.Code (Status) = Shaping.Errors.Unsupported_Format, "a collection");
   end;
end Shaping_Web_Font_Tests;
