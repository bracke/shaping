with Ada.Containers.Indefinite_Holders;
with Ada.Containers.Vectors;
with Ada.Streams;
with Interfaces;
with Shaping.Errors;
with Zlib;

package body Shaping.Web_Fonts is
   use type Ada.Streams.Stream_Element_Offset;
   use type Interfaces.Unsigned_32;
   use type Interfaces.Unsigned_64;

   --  Raised while unpacking and turned into a status by To_SFNT.
   Malformed   : exception;
   Unsupported : exception;
   Too_Large   : exception;

   package Byte_Holders is new Ada.Containers.Indefinite_Holders (Byte_Array);

   type Table is record
      Tag   : Interfaces.Unsigned_32 := 0;
      Bytes : Byte_Holders.Holder;
   end record;

   package Table_Lists is new Ada.Containers.Vectors (Positive, Table);
   package Byte_Vectors is new Ada.Containers.Vectors (Positive, Byte);
   package Integer_Vectors is new Ada.Containers.Vectors (Positive, Integer);

   --  A read position Next in a byte array, up to and including Last.
   type Stream is record
      Next : Positive := 1;
      Last : Natural := 0;
   end record;

   WOFF_Signature  : constant Interfaces.Unsigned_32 := 16#774F_4646#;
   WOFF2_Signature : constant Interfaces.Unsigned_32 := 16#774F_4632#;
   Collection_Tag  : constant Interfaces.Unsigned_32 := 16#7474_6366#;

   Known_Tags : constant array (0 .. 62) of String (1 .. 4) :=
     ["cmap", "head", "hhea", "hmtx", "maxp", "name", "OS/2", "post", "cvt ", "fpgm", "glyf", "loca", "prep",
      "CFF ", "VORG", "EBDT", "EBLC", "gasp", "hdmx", "kern", "LTSH", "PCLT", "VDMX", "vhea", "vmtx", "BASE",
      "GDEF", "GPOS", "GSUB", "EBSC", "JSTF", "MATH", "CBDT", "CBLC", "COLR", "CPAL", "SVG ", "sbix", "acnt",
      "avar", "bdat", "bloc", "bsln", "cvar", "fdsc", "feat", "fmtx", "fvar", "gvar", "hsty", "just", "lcar",
      "mort", "morx", "opbd", "prop", "trak", "Zapf", "Silf", "Glat", "Gloc", "Feat", "Sill"];

   function Tag_Of (Name : String) return Interfaces.Unsigned_32;
   function Part (Data : Byte_Array; Offset, Length : Natural) return Stream;
   function Read_8 (Data : Byte_Array; S : in out Stream) return Natural;
   function Read_16 (Data : Byte_Array; S : in out Stream) return Natural;
   function Read_S16 (Data : Byte_Array; S : in out Stream) return Integer;
   function Read_32 (Data : Byte_Array; S : in out Stream) return Interfaces.Unsigned_32;
   function Read_Base_128 (Data : Byte_Array; S : in out Stream) return Natural;
   function Read_255 (Data : Byte_Array; S : in out Stream) return Natural;
   procedure Skip (S : in out Stream; Count : Natural);
   procedure Put_16 (Output : in out Byte_Vectors.Vector; Value : Integer);
   procedure Put_32 (Output : in out Byte_Vectors.Vector; Value : Interfaces.Unsigned_32);
   function To_Bytes (Source : Byte_Vectors.Vector) return Byte_Array;
   function To_Zlib (Data : Byte_Array; First, Count : Natural) return Zlib.Byte_Array;
   function From_Zlib (Data : Zlib.Byte_Array; First, Count : Natural) return Byte_Array;
   function Make (Tag : Interfaces.Unsigned_32; Bytes : Byte_Array) return Table;
   function Inflate (Data : Byte_Array; First, Count, Size : Natural) return Byte_Array;
   procedure Unpack_WOFF
     (Data : Byte_Array; Flavor : out Interfaces.Unsigned_32; Tables : out Table_Lists.Vector; Limit : Natural);
   procedure Rebuild_Glyf
     (Data  : Byte_Array;
      Glyf  : out Byte_Vectors.Vector;
      Loca  : out Byte_Vectors.Vector;
      Lefts : out Integer_Vectors.Vector;
      Limit : Natural);
   function Rebuild_Hmtx
     (Data : Byte_Array; Metrics, Glyphs : Natural; Lefts : Integer_Vectors.Vector) return Byte_Array;
   procedure Unpack_WOFF2
     (Data : Byte_Array; Flavor : out Interfaces.Unsigned_32; Tables : out Table_Lists.Vector; Limit : Natural);
   function Assemble (Flavor : Interfaces.Unsigned_32; Tables : Table_Lists.Vector; Limit : Natural)
     return Byte_Array;

   function Tag_Of (Name : String) return Interfaces.Unsigned_32 is
      Result : Interfaces.Unsigned_32 := 0;
   begin
      for C of Name loop
         Result := Result * 256 + Character'Pos (C);
      end loop;
      return Result;
   end Tag_Of;

   function Part (Data : Byte_Array; Offset, Length : Natural) return Stream is
   begin
      if Offset > Data'Length or else Length > Data'Length - Offset then
         raise Malformed;
      end if;
      return (Next => Data'First + Offset, Last => Data'First + Offset + Length - 1);
   end Part;

   function Read_8 (Data : Byte_Array; S : in out Stream) return Natural is
   begin
      if S.Next > S.Last then
         raise Malformed;
      end if;
      S.Next := S.Next + 1;
      return Natural (Data (S.Next - 1));
   end Read_8;

   function Read_16 (Data : Byte_Array; S : in out Stream) return Natural is
      High : constant Natural := Read_8 (Data, S);
   begin
      return High * 256 + Read_8 (Data, S);
   end Read_16;

   function Read_S16 (Data : Byte_Array; S : in out Stream) return Integer is
      Value : constant Natural := Read_16 (Data, S);
   begin
      return (if Value >= 32_768 then Value - 65_536 else Value);
   end Read_S16;

   function Read_32 (Data : Byte_Array; S : in out Stream) return Interfaces.Unsigned_32 is
      High : constant Natural := Read_16 (Data, S);
   begin
      return Interfaces.Unsigned_32 (High) * 65_536 + Interfaces.Unsigned_32 (Read_16 (Data, S));
   end Read_32;

   function Read_Base_128 (Data : Byte_Array; S : in out Stream) return Natural is
      Result : Interfaces.Unsigned_64 := 0;
      Value : Natural;
   begin
      for I in 1 .. 5 loop
         Value := Read_8 (Data, S);
         if I = 1 and then Value = 16#80# then
            raise Malformed;
         end if;
         Result := Result * 128 + Interfaces.Unsigned_64 (Value mod 128);
         if Result > Interfaces.Unsigned_64 (Natural'Last) then
            raise Malformed;
         end if;
         if Value < 128 then
            return Natural (Result);
         end if;
      end loop;
      raise Malformed;
   end Read_Base_128;

   function Read_255 (Data : Byte_Array; S : in out Stream) return Natural is
      Code : constant Natural := Read_8 (Data, S);
   begin
      case Code is
         when 253 => return Read_16 (Data, S);
         when 254 => return Read_8 (Data, S) + 2 * 253;
         when 255 => return Read_8 (Data, S) + 253;
         when others => return Code;
      end case;
   end Read_255;

   procedure Skip (S : in out Stream; Count : Natural) is
   begin
      if Count > S.Last + 1 - S.Next then
         raise Malformed;
      end if;
      S.Next := S.Next + Count;
   end Skip;

   procedure Put_16 (Output : in out Byte_Vectors.Vector; Value : Integer) is
      Bits : constant Natural := (if Value < 0 then Value + 65_536 else Value);
   begin
      if Value not in -32_768 .. 65_535 then
         raise Malformed;
      end if;
      Output.Append (Byte (Bits / 256));
      Output.Append (Byte (Bits mod 256));
   end Put_16;

   procedure Put_32 (Output : in out Byte_Vectors.Vector; Value : Interfaces.Unsigned_32) is
   begin
      Put_16 (Output, Natural (Value / 65_536));
      Put_16 (Output, Natural (Value mod 65_536));
   end Put_32;

   function To_Bytes (Source : Byte_Vectors.Vector) return Byte_Array is
   begin
      return Result : Byte_Array (1 .. Natural (Source.Length)) do
         for I in Result'Range loop
            Result (I) := Source (I);
         end loop;
      end return;
   end To_Bytes;

   function To_Zlib (Data : Byte_Array; First, Count : Natural) return Zlib.Byte_Array is
   begin
      return Result : Zlib.Byte_Array (0 .. Count - 1) do
         for I in Result'Range loop
            Result (I) := Zlib.Byte (Data (First + I));
         end loop;
      end return;
   end To_Zlib;

   function From_Zlib (Data : Zlib.Byte_Array; First, Count : Natural) return Byte_Array is
   begin
      return Result : Byte_Array (1 .. Count) do
         for I in Result'Range loop
            Result (I) := Byte (Data (First + I - 1));
         end loop;
      end return;
   end From_Zlib;

   function Make (Tag : Interfaces.Unsigned_32; Bytes : Byte_Array) return Table is
     (Tag => Tag, Bytes => Byte_Holders.To_Holder (Bytes));

   --  Inflate the Count zlib bytes at First, which must hold exactly Size bytes.
   function Inflate (Data : Byte_Array; First, Count, Size : Natural) return Byte_Array is
      Filter : Zlib.Filter_Type;
      Input : Ada.Streams.Stream_Element_Array (1 .. 65_536);
      Output : Ada.Streams.Stream_Element_Array (1 .. 65_536);
      In_Last, Out_Last : Ada.Streams.Stream_Element_Offset;
      Next : Natural := First;
      Stop : constant Natural := First + Count - 1;
      Written : Natural := 0;
      Fill : Natural;
   begin
      return Result : Byte_Array (1 .. Size) do
         Zlib.Inflate_Init (Filter, Zlib.Zlib_Header);
         loop
            Fill := Natural'Min (Input'Length, Stop + 1 - Next);
            for I in 1 .. Fill loop
               Input (Ada.Streams.Stream_Element_Offset (I)) :=
                 Ada.Streams.Stream_Element (Data (Next + I - 1));
            end loop;
            Zlib.Translate
              (Filter, Input (1 .. Ada.Streams.Stream_Element_Offset (Fill)), In_Last, Output, Out_Last);
            Next := Next + Natural (In_Last);
            if Written + Natural (Out_Last) > Size then
               raise Malformed;
            end if;
            for I in 1 .. Natural (Out_Last) loop
               Result (Written + I) := Byte (Output (Ada.Streams.Stream_Element_Offset (I)));
            end loop;
            Written := Written + Natural (Out_Last);
            exit when Zlib.Stream_End (Filter);
            if In_Last = 0 and then Out_Last = 0 then
               raise Malformed;
            end if;
         end loop;
         Zlib.Close (Filter, Ignore_Error => True);
         if Written /= Size then
            raise Malformed;
         end if;
      end return;
   exception
      when Zlib.Zlib_Error | Zlib.Status_Error =>
         Zlib.Close (Filter, Ignore_Error => True);
         raise Malformed;
      when others =>
         Zlib.Close (Filter, Ignore_Error => True);
         raise;
   end Inflate;

   procedure Unpack_WOFF
     (Data : Byte_Array; Flavor : out Interfaces.Unsigned_32; Tables : out Table_Lists.Vector; Limit : Natural)
   is
      Header : Stream := Part (Data, 4, 40);
      Count : Natural;
      Total : Natural := 0;
   begin
      Tables.Clear;
      Flavor := Read_32 (Data, Header);
      Skip (Header, 4);
      Count := Read_16 (Data, Header);
      if Flavor = Collection_Tag then
         raise Unsupported;
      elsif Count = 0 then
         raise Malformed;
      end if;
      declare
         Directory : Stream := Part (Data, 44, 20 * Count);
         Tag : Interfaces.Unsigned_32;
         Offset, Stored, Size : Natural;
      begin
         for I in 1 .. Count loop
            Tag := Read_32 (Data, Directory);
            Offset := Natural'Min (Natural'Last, Natural (Interfaces.Unsigned_32'Min
              (Read_32 (Data, Directory), Interfaces.Unsigned_32 (Natural'Last))));
            Stored := Natural (Interfaces.Unsigned_32'Min (Read_32 (Data, Directory), 16#7FFF_FFFF#));
            Size := Natural (Interfaces.Unsigned_32'Min (Read_32 (Data, Directory), 16#7FFF_FFFF#));
            Skip (Directory, 4);
            if Size > Limit - Total then
               raise Too_Large;
            end if;
            Total := Total + Size;
            declare
               Source : constant Stream := Part (Data, Offset, Stored);
            begin
               if Stored > Size then
                  raise Malformed;
               elsif Stored = Size then
                  Tables.Append (Make (Tag, Data (Source.Next .. Source.Last)));
               else
                  Tables.Append (Make (Tag, Inflate (Data, Source.Next, Stored, Size)));
               end if;
            end;
         end loop;
      end;
   end Unpack_WOFF;

   procedure Rebuild_Glyf
     (Data  : Byte_Array;
      Glyf  : out Byte_Vectors.Vector;
      Loca  : out Byte_Vectors.Vector;
      Lefts : out Integer_Vectors.Vector;
      Limit : Natural)
   is
      Header : Stream := Part (Data, 0, 36);
      Options, Glyphs, Format : Natural;
      Sizes : array (1 .. 7) of Natural;
      Streams : array (1 .. 7) of Stream;
      Overlaps : Stream;
      Offset : Natural := 36;
      Boxes_First : Positive;
      Offsets : Integer_Vectors.Vector;
      X, Y : Integer_Vectors.Vector;
      On : Byte_Vectors.Vector;

      Contour_Counts : constant := 1;
      Point_Counts   : constant := 2;
      Flag_Bytes     : constant := 3;
      Glyph_Data     : constant := 4;
      Composites     : constant := 5;
      Boxes          : constant := 6;
      Instructions   : constant := 7;
   begin
      Glyf.Clear;
      Loca.Clear;
      Lefts.Clear;
      if Read_16 (Data, Header) /= 0 then
         raise Malformed;
      end if;
      Options := Read_16 (Data, Header);
      Glyphs := Read_16 (Data, Header);
      Format := Read_16 (Data, Header);
      if Format > 1 then
         raise Malformed;
      end if;
      for I in Sizes'Range loop
         Sizes (I) := Natural (Interfaces.Unsigned_32'Min (Read_32 (Data, Header), 16#7FFF_FFFF#));
         Streams (I) := Part (Data, Offset, Sizes (I));
         Offset := Offset + Sizes (I);
      end loop;
      if Options mod 2 = 1 then
         Overlaps := Part (Data, Offset, (Glyphs + 7) / 8);
      end if;
      Boxes_First := Streams (Boxes).Next;
      Skip (Streams (Boxes), 4 * ((Glyphs + 31) / 32));

      for Glyph in 0 .. Glyphs - 1 loop
         Offsets.Append (Natural (Glyf.Length));
         declare
            Contours : constant Integer := Read_S16 (Data, Streams (Contour_Counts));
            Has_Box : constant Boolean :=
              (Data (Boxes_First + Glyph / 8) and Byte (2 ** (7 - Glyph mod 8))) /= 0;
            X_Min, Y_Min, X_Max, Y_Max : Integer := 0;
            Code_Length : Natural;
         begin
            if Has_Box then
               X_Min := Read_S16 (Data, Streams (Boxes));
               Y_Min := Read_S16 (Data, Streams (Boxes));
               X_Max := Read_S16 (Data, Streams (Boxes));
               Y_Max := Read_S16 (Data, Streams (Boxes));
            end if;
            if Contours = 0 then
               if Has_Box then
                  raise Malformed;
               end if;
            elsif Contours > 0 then
               declare
                  Ends : Integer_Vectors.Vector;
                  Total : Natural := 0;
                  Flag, Low, B0, B1, B2, B3, DX, DY : Integer;
                  Last_X, Last_Y : Integer := 0;
                  Instruction_First : Positive;
               begin
                  for C in 1 .. Contours loop
                     Total := Total + Read_255 (Data, Streams (Point_Counts));
                     if Total > 65_536 then
                        raise Malformed;
                     end if;
                     Ends.Append (Total - 1);
                  end loop;
                  X.Clear;
                  Y.Clear;
                  On.Clear;
                  for P in 1 .. Total loop
                     Flag := Read_8 (Data, Streams (Flag_Bytes));
                     Low := Flag mod 128;
                     On.Append ((if Flag < 128 then 1 else 0));
                     B0 := Read_8 (Data, Streams (Glyph_Data));
                     B1 := (if Low >= 84 then Read_8 (Data, Streams (Glyph_Data)) else 0);
                     B2 := (if Low >= 120 then Read_8 (Data, Streams (Glyph_Data)) else 0);
                     B3 := (if Low >= 124 then Read_8 (Data, Streams (Glyph_Data)) else 0);
                     if Low < 10 then
                        DX := 0;
                        DY := (Low - Low mod 2) * 128 + B0;
                     elsif Low < 20 then
                        DX := ((Low - 10) - (Low - 10) mod 2) * 128 + B0;
                        DY := 0;
                     elsif Low < 84 then
                        DX := 1 + ((Low - 20) / 16) * 16 + B0 / 16;
                        DY := 1 + (((Low - 20) / 4) mod 4) * 16 + B0 mod 16;
                     elsif Low < 120 then
                        DX := 1 + ((Low - 84) / 12) * 256 + B0;
                        DY := 1 + (((Low - 84) mod 12) / 4) * 256 + B1;
                     elsif Low < 124 then
                        DX := B0 * 16 + B1 / 16;
                        DY := (B1 mod 16) * 256 + B2;
                     else
                        DX := B0 * 256 + B1;
                        DY := B2 * 256 + B3;
                     end if;
                     if Low >= 10 and then Low mod 2 = 0 then
                        DX := -DX;
                     end if;
                     if (Low < 10 and then Low mod 2 = 0) or else (Low >= 20 and then (Low / 2) mod 2 = 0) then
                        DY := -DY;
                     end if;
                     Last_X := Last_X + DX;
                     Last_Y := Last_Y + DY;
                     if Last_X not in -32_768 .. 32_767 or else Last_Y not in -32_768 .. 32_767 then
                        raise Malformed;
                     end if;
                     X.Append (Last_X);
                     Y.Append (Last_Y);
                  end loop;
                  Code_Length := Read_255 (Data, Streams (Glyph_Data));
                  Instruction_First := Streams (Instructions).Next;
                  Skip (Streams (Instructions), Code_Length);
                  if not Has_Box and then Total > 0 then
                     X_Min := Integer'Last;
                     Y_Min := Integer'Last;
                     X_Max := Integer'First;
                     Y_Max := Integer'First;
                     for P in 1 .. Total loop
                        X_Min := Integer'Min (X_Min, X (P));
                        Y_Min := Integer'Min (Y_Min, Y (P));
                        X_Max := Integer'Max (X_Max, X (P));
                        Y_Max := Integer'Max (Y_Max, Y (P));
                     end loop;
                  end if;

                  Put_16 (Glyf, Contours);
                  Put_16 (Glyf, X_Min);
                  Put_16 (Glyf, Y_Min);
                  Put_16 (Glyf, X_Max);
                  Put_16 (Glyf, Y_Max);
                  for E of Ends loop
                     Put_16 (Glyf, E);
                  end loop;
                  Put_16 (Glyf, Code_Length);
                  for I in 0 .. Code_Length - 1 loop
                     Glyf.Append (Data (Instruction_First + I));
                  end loop;
                  Last_X := 0;
                  Last_Y := 0;
                  for P in 1 .. Total loop
                     DX := X (P) - Last_X;
                     DY := Y (P) - Last_Y;
                     Flag := Natural (On.Element (P));
                     if P = 1 and then Options mod 2 = 1
                       and then (Data (Overlaps.Next + Glyph / 8) and Byte (2 ** (7 - Glyph mod 8))) /= 0
                     then
                        Flag := Flag + 16#40#;
                     end if;
                     if DX = 0 then
                        Flag := Flag + 16#10#;
                     elsif abs DX < 256 then
                        Flag := Flag + 2 + (if DX > 0 then 16#10# else 0);
                     end if;
                     if DY = 0 then
                        Flag := Flag + 16#20#;
                     elsif abs DY < 256 then
                        Flag := Flag + 4 + (if DY > 0 then 16#20# else 0);
                     end if;
                     Glyf.Append (Byte (Flag));
                     Last_X := X (P);
                     Last_Y := Y (P);
                  end loop;
                  for Pass in 1 .. 2 loop
                     Last_X := 0;
                     for P in 1 .. Total loop
                        DX := (if Pass = 1 then X (P) else Y (P)) - Last_X;
                        if abs DX in 1 .. 255 then
                           Glyf.Append (Byte (abs DX));
                        elsif DX /= 0 then
                           Put_16 (Glyf, DX);
                        end if;
                        Last_X := (if Pass = 1 then X (P) else Y (P));
                     end loop;
                  end loop;
               end;
            elsif Contours = -1 then
               if not Has_Box then
                  raise Malformed;
               end if;
               declare
                  First : constant Positive := Streams (Composites).Next;
                  Flags : Natural;
                  Has_Code : Boolean := False;
               begin
                  loop
                     Flags := Read_16 (Data, Streams (Composites));
                     Skip (Streams (Composites), 2 + (if Flags mod 2 = 1 then 4 else 2));
                     if (Flags / 8) mod 2 = 1 then
                        Skip (Streams (Composites), 2);
                     elsif (Flags / 16#40#) mod 2 = 1 then
                        Skip (Streams (Composites), 4);
                     elsif (Flags / 16#80#) mod 2 = 1 then
                        Skip (Streams (Composites), 8);
                     end if;
                     Has_Code := Has_Code or else (Flags / 16#100#) mod 2 = 1;
                     exit when (Flags / 16#20#) mod 2 = 0;
                  end loop;
                  Put_16 (Glyf, -1);
                  Put_16 (Glyf, X_Min);
                  Put_16 (Glyf, Y_Min);
                  Put_16 (Glyf, X_Max);
                  Put_16 (Glyf, Y_Max);
                  for I in First .. Streams (Composites).Next - 1 loop
                     Glyf.Append (Data (I));
                  end loop;
                  if Has_Code then
                     Code_Length := Read_255 (Data, Streams (Glyph_Data));
                     Put_16 (Glyf, Code_Length);
                     for I in 1 .. Code_Length loop
                        Glyf.Append (Byte (Read_8 (Data, Streams (Instructions))));
                     end loop;
                  end if;
               end;
            else
               raise Malformed;
            end if;
            Lefts.Append (X_Min);
         end;
         while Natural (Glyf.Length) mod 4 /= 0 loop
            Glyf.Append (0);
         end loop;
         if Natural (Glyf.Length) > Limit then
            raise Too_Large;
         end if;
      end loop;
      Offsets.Append (Natural (Glyf.Length));

      for O of Offsets loop
         if Format = 0 then
            if O / 2 > 65_535 then
               raise Malformed;
            end if;
            Put_16 (Loca, O / 2);
         else
            Put_32 (Loca, Interfaces.Unsigned_32 (O));
         end if;
      end loop;
   end Rebuild_Glyf;

   function Rebuild_Hmtx
     (Data : Byte_Array; Metrics, Glyphs : Natural; Lefts : Integer_Vectors.Vector) return Byte_Array
   is
      S : Stream := Part (Data, 0, Data'Length);
      Flags : constant Natural := Read_8 (Data, S);
      Advances : Integer_Vectors.Vector;
      Output : Byte_Vectors.Vector;
   begin
      if Flags > 3 or else Metrics not in 1 .. Glyphs or else Natural (Lefts.Length) /= Glyphs then
         raise Malformed;
      end if;
      for I in 1 .. Metrics loop
         Advances.Append (Read_16 (Data, S));
      end loop;
      for I in 1 .. Glyphs loop
         if I <= Metrics then
            Put_16 (Output, Advances (I));
         end if;
         if (if I <= Metrics then Flags mod 2 = 1 else Flags / 2 = 1) then
            Put_16 (Output, Lefts (I));
         else
            Put_16 (Output, Read_S16 (Data, S));
         end if;
      end loop;
      return To_Bytes (Output);
   end Rebuild_Hmtx;

   procedure Unpack_WOFF2
     (Data : Byte_Array; Flavor : out Interfaces.Unsigned_32; Tables : out Table_Lists.Vector; Limit : Natural)
   is
      Header : Stream := Part (Data, 4, 44);
      Count : Natural;
      Packed : Natural;
      Directory : Stream;
      Glyf_Tag : constant Interfaces.Unsigned_32 := Tag_Of ("glyf");
      Loca_Tag : constant Interfaces.Unsigned_32 := Tag_Of ("loca");
      Hmtx_Tag : constant Interfaces.Unsigned_32 := Tag_Of ("hmtx");

      type Entry_Info is record
         Tag : Interfaces.Unsigned_32;
         Length : Natural;
         Transformed : Boolean;
      end record;
      package Entry_Lists is new Ada.Containers.Vectors (Positive, Entry_Info);
      Entries : Entry_Lists.Vector;
      Total : Natural := 0;
   begin
      Tables.Clear;
      Flavor := Read_32 (Data, Header);
      Skip (Header, 4);
      Count := Read_16 (Data, Header);
      Skip (Header, 6);
      Packed := Natural (Interfaces.Unsigned_32'Min (Read_32 (Data, Header), 16#7FFF_FFFF#));
      if Flavor = Collection_Tag then
         raise Unsupported;
      elsif Count = 0 then
         raise Malformed;
      end if;
      Directory := Part (Data, 48, Data'Length - 48);
      for I in 1 .. Count loop
         declare
            Flags : constant Natural := Read_8 (Data, Directory);
            Tag : constant Interfaces.Unsigned_32 :=
              (if Flags mod 64 = 63 then Read_32 (Data, Directory) else Tag_Of (Known_Tags (Flags mod 64)));
            Version : constant Natural := Flags / 64;
            Original : constant Natural := Read_Base_128 (Data, Directory);
            Transformed : constant Boolean :=
              (if Tag = Glyf_Tag or else Tag = Loca_Tag then Version /= 3 else Version /= 0);
            Length : Natural := Original;
         begin
            if Transformed then
               if Version /= 0 and then Tag /= Hmtx_Tag then
                  raise Unsupported;
               elsif Tag = Hmtx_Tag and then Version /= 1 then
                  raise Unsupported;
               end if;
               Length := Read_Base_128 (Data, Directory);
               if Tag = Loca_Tag and then Length /= 0 then
                  raise Malformed;
               end if;
            end if;
            if Length > Limit - Total then
               raise Too_Large;
            end if;
            Total := Total + Length;
            Entries.Append (Entry_Info'(Tag, Length, Transformed));
         end;
      end loop;

      declare
         Source : constant Stream := Part (Data, Directory.Next - Data'First, Packed);
         Input : constant Zlib.Byte_Array := To_Zlib (Data, Source.Next, Packed);
         Status : Zlib.Status_Code;
      begin
         declare
            use type Zlib.Status_Code;
            Plain : constant Zlib.Byte_Array := Zlib.Brotli (Input, Status, Total);
            Next : Natural := Plain'First;
            Glyf_Table, Hmtx_Table : Natural := 0;
         begin
            if Status = Zlib.Insufficient_Memory then
               raise Too_Large;
            elsif Status /= Zlib.Ok or else Plain'Length /= Total then
               raise Malformed;
            end if;
            for E of Entries loop
               Tables.Append (Make (E.Tag, From_Zlib (Plain, Next, E.Length)));
               Next := Next + E.Length;
               if E.Tag = Glyf_Tag then
                  Glyf_Table := Natural (Tables.Length);
               elsif E.Tag = Hmtx_Tag then
                  Hmtx_Table := Natural (Tables.Length);
               end if;
            end loop;
            for I in Entries.First_Index .. Entries.Last_Index loop
               if Entries (I).Tag = Loca_Tag
                 and then (Glyf_Table = 0 or else Entries (I).Transformed /= Entries (Glyf_Table).Transformed)
               then
                  raise Malformed;
               end if;
            end loop;

            if Glyf_Table /= 0 and then Entries (Glyf_Table).Transformed then
               declare
                  Glyf, Loca : Byte_Vectors.Vector;
                  Lefts : Integer_Vectors.Vector;
                  Loca_Table : Natural := 0;
               begin
                  Rebuild_Glyf (Tables (Glyf_Table).Bytes.Element, Glyf, Loca, Lefts, Limit);
                  for I in Tables.First_Index .. Tables.Last_Index loop
                     if Tables (I).Tag = Loca_Tag then
                        Loca_Table := I;
                     end if;
                  end loop;
                  Tables.Replace_Element (Glyf_Table, Make (Glyf_Tag, To_Bytes (Glyf)));
                  Tables.Replace_Element (Loca_Table, Make (Loca_Tag, To_Bytes (Loca)));
                  if Hmtx_Table /= 0 and then Entries (Hmtx_Table).Transformed then
                     declare
                        Metrics, Glyphs : Natural := 0;
                        S : Stream;
                     begin
                        for T of Tables loop
                           if T.Tag = Tag_Of ("hhea") or else T.Tag = Tag_Of ("maxp") then
                              declare
                                 Bytes : constant Byte_Array := T.Bytes.Element;
                              begin
                                 S := Part (Bytes, (if T.Tag = Tag_Of ("hhea") then 34 else 4), 2);
                                 if T.Tag = Tag_Of ("hhea") then
                                    Metrics := Read_16 (Bytes, S);
                                 else
                                    Glyphs := Read_16 (Bytes, S);
                                 end if;
                              end;
                           end if;
                        end loop;
                        Tables.Replace_Element
                          (Hmtx_Table,
                           Make (Hmtx_Tag, Rebuild_Hmtx (Tables (Hmtx_Table).Bytes.Element, Metrics, Glyphs, Lefts)));
                     end;
                  end if;
               end;
            elsif Hmtx_Table /= 0 and then Entries (Hmtx_Table).Transformed then
               raise Unsupported;
            end if;
         end;
      end;
   end Unpack_WOFF2;

   function Assemble (Flavor : Interfaces.Unsigned_32; Tables : Table_Lists.Vector; Limit : Natural)
     return Byte_Array
   is
      Count : constant Natural := Natural (Tables.Length);
      Order : array (1 .. Count) of Positive;
      Places : array (1 .. Count) of Natural;
      Sizes : array (1 .. Count) of Natural;
      Size : Natural := 12 + 16 * Count;
      Power : Natural := 1;
      Level : Natural := 0;
      Head : Natural := 0;
      Moved : Positive;
   begin
      for I in Order'Range loop
         Order (I) := I;
         Sizes (I) := Natural (Tables (I).Bytes.Constant_Reference.Element'Length);
      end loop;
      for I in 2 .. Count loop
         Moved := Order (I);
         declare
            J : Natural := I - 1;
         begin
            while J >= 1 and then Tables (Order (J)).Tag > Tables (Moved).Tag loop
               Order (J + 1) := Order (J);
               J := J - 1;
            end loop;
            Order (J + 1) := Moved;
         end;
      end loop;
      for I in Order'Range loop
         if I > 1 and then Tables (Order (I)).Tag = Tables (Order (I - 1)).Tag then
            raise Malformed;
         end if;
         Places (I) := Size;
         if Size > Limit or else Sizes (Order (I)) > Limit - Size then
            raise Too_Large;
         end if;
         Size := Size + (Sizes (Order (I)) + 3) / 4 * 4;
      end loop;
      while Power * 2 <= Count loop
         Power := Power * 2;
         Level := Level + 1;
      end loop;

      return Result : Byte_Array (1 .. Size) := [others => 0] do
         declare
            Header : Byte_Vectors.Vector;
            Sum, Whole : Interfaces.Unsigned_32 := 0;

            function Word (Offset : Natural) return Interfaces.Unsigned_32 is
              (Interfaces.Unsigned_32 (Result (Offset + 1)) * 16#100_0000#
               + Interfaces.Unsigned_32 (Result (Offset + 2)) * 16#1_0000#
               + Interfaces.Unsigned_32 (Result (Offset + 3)) * 16#100#
               + Interfaces.Unsigned_32 (Result (Offset + 4)));
         begin
            Put_32 (Header, Flavor);
            Put_16 (Header, Count);
            Put_16 (Header, 16 * Power);
            Put_16 (Header, Level);
            Put_16 (Header, 16 * (Count - Power));
            for I in Order'Range loop
               declare
                  T : Table renames Tables (Order (I));
                  Length : constant Natural := Sizes (Order (I));
               begin
                  Result (Places (I) + 1 .. Places (I) + Length) := T.Bytes.Constant_Reference.Element.all;
                  if T.Tag = Tag_Of ("head") and then Length >= 12 then
                     Head := Places (I);
                     Result (Head + 9 .. Head + 12) := [others => 0];
                  end if;
                  Sum := 0;
                  for W in 0 .. (Length + 3) / 4 - 1 loop
                     Sum := Sum + Word (Places (I) + 4 * W);
                  end loop;
                  Put_32 (Header, T.Tag);
                  Put_32 (Header, Sum);
                  Put_32 (Header, Interfaces.Unsigned_32 (Places (I)));
                  Put_32 (Header, Interfaces.Unsigned_32 (Length));
               end;
            end loop;
            for I in 1 .. Natural (Header.Length) loop
               Result (I) := Header (I);
            end loop;
            if Head /= 0 then
               for W in 0 .. Size / 4 - 1 loop
                  Whole := Whole + Word (4 * W);
               end loop;
               Whole := 16#B1B0_AFBA# - Whole;
               Result (Head + 9) := Byte (Whole / 16#100_0000#);
               Result (Head + 10) := Byte ((Whole / 16#1_0000#) mod 256);
               Result (Head + 11) := Byte ((Whole / 16#100#) mod 256);
               Result (Head + 12) := Byte (Whole mod 256);
            end if;
         end;
      end return;
   end Assemble;

   function Is_Web_Font (Data : Byte_Array) return Boolean is
      S : Stream;
   begin
      if Data'Length < 4 then
         return False;
      end if;
      S := Part (Data, 0, 4);
      declare
         Signature : constant Interfaces.Unsigned_32 := Read_32 (Data, S);
      begin
         return Signature = WOFF_Signature or else Signature = WOFF2_Signature;
      end;
   end Is_Web_Font;

   function To_SFNT
     (Data   : Byte_Array;
      Status : out Results.Status;
      Limit  : Natural := Default_Limit) return Byte_Array
   is
      Empty : constant Byte_Array (1 .. 0) := [others => 0];
      Flavor : Interfaces.Unsigned_32;
      Tables : Table_Lists.Vector;
      S : Stream;
   begin
      Status := Results.Success;
      if not Is_Web_Font (Data) then
         Status := Results.Failure (Errors.Unsupported_Format);
         return Empty;
      end if;
      S := Part (Data, 0, 4);
      if Read_32 (Data, S) = WOFF_Signature then
         Unpack_WOFF (Data, Flavor, Tables, Limit);
      else
         Unpack_WOFF2 (Data, Flavor, Tables, Limit);
      end if;
      return Assemble (Flavor, Tables, Limit);
   exception
      when Unsupported =>
         Status := Results.Failure (Errors.Unsupported_Format);
         return Empty;
      when Too_Large | Storage_Error =>
         Status := Results.Failure (Errors.Resource_Limit_Exceeded);
         return Empty;
      when Malformed | Constraint_Error =>
         Status := Results.Failure (Errors.Malformed_Font);
         return Empty;
   end To_SFNT;

end Shaping.Web_Fonts;
