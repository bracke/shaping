with Shaping.Errors;
with Shaping.Generated.OpenType_Head;
with Shaping.Internal.Byte_Views;

package body Shaping.Fonts is
   use type Interfaces.Unsigned_32;
   use type Tags.Axis_Tag;

   Head_Tag : constant Tags.Table_Tag :=
     [1 => 16#68#, 2 => 16#65#, 3 => 16#61#, 4 => 16#64#];
   Maxp_Tag : constant Tags.Table_Tag :=
     [1 => 16#6D#, 2 => 16#61#, 3 => 16#78#, 4 => 16#70#];
   Cmap_Tag : constant Tags.Table_Tag :=
     [1 => 16#63#, 2 => 16#6D#, 3 => 16#61#, 4 => 16#70#];
   Post_Tag : constant Tags.Table_Tag :=
     [1 => 16#70#, 2 => 16#6F#, 3 => 16#73#, 4 => 16#74#];
   Hhea_Tag : constant Tags.Table_Tag :=
     [1 => 16#68#, 2 => 16#68#, 3 => 16#65#, 4 => 16#61#];
   Hmtx_Tag : constant Tags.Table_Tag :=
     [1 => 16#68#, 2 => 16#6D#, 3 => 16#74#, 4 => 16#78#];
   Vhea_Tag : constant Tags.Table_Tag :=
     [1 => 16#76#, 2 => 16#68#, 3 => 16#65#, 4 => 16#61#];
   Vmtx_Tag : constant Tags.Table_Tag :=
     [1 => 16#76#, 2 => 16#6D#, 3 => 16#74#, 4 => 16#78#];
   VORG_Tag : constant Tags.Table_Tag :=
     [1 => 16#56#, 2 => 16#4F#, 3 => 16#52#, 4 => 16#47#];
   Loca_Tag : constant Tags.Table_Tag :=
     [1 => 16#6C#, 2 => 16#6F#, 3 => 16#63#, 4 => 16#61#];
   Glyf_Tag : constant Tags.Table_Tag :=
     [1 => 16#67#, 2 => 16#6C#, 3 => 16#79#, 4 => 16#66#];

   function Map_Cmap_Format_0
     (View  : Internal.Byte_Views.Byte_View;
      Start : Table_Offset;
      Value : Code_Point;
      Glyph : out Glyph_ID) return Mapping_Status;

   function Map_Cmap_Format_2
     (View  : Internal.Byte_Views.Byte_View;
      Start : Table_Offset;
      Value : Code_Point;
      Glyph : out Glyph_ID) return Mapping_Status;

   function Map_Cmap_Format_4
     (View  : Internal.Byte_Views.Byte_View;
      Start : Table_Offset;
      Value : Code_Point;
      Glyph : out Glyph_ID) return Mapping_Status;

   function Map_Cmap_Format_6
     (View  : Internal.Byte_Views.Byte_View;
      Start : Table_Offset;
      Value : Code_Point;
      Glyph : out Glyph_ID) return Mapping_Status;

   function Map_Cmap_Format_10
     (View  : Internal.Byte_Views.Byte_View;
      Start : Table_Offset;
      Value : Code_Point;
      Glyph : out Glyph_ID) return Mapping_Status;

   function Map_Cmap_Format_8
     (View  : Internal.Byte_Views.Byte_View;
      Start : Table_Offset;
      Value : Code_Point;
      Glyph : out Glyph_ID) return Mapping_Status;

   function Map_Cmap_Format_12
     (View  : Internal.Byte_Views.Byte_View;
      Start : Table_Offset;
      Value : Code_Point;
      Glyph : out Glyph_ID) return Mapping_Status;

   function Map_Cmap_Format_13
     (View  : Internal.Byte_Views.Byte_View;
      Start : Table_Offset;
      Value : Code_Point;
      Glyph : out Glyph_ID) return Mapping_Status;

   function Map_Cmap_Format_14
     (View     : Internal.Byte_Views.Byte_View;
      Start    : Table_Offset;
      Base     : Code_Point;
      Selector : Code_Point;
      Glyph    : out Glyph_ID;
      Default_Applies : out Boolean) return Mapping_Status;

   function Apply_Cmap_Delta
     (Glyph : Natural;
      Delta_Value : Natural) return Glyph_ID;

   function Read_U24_BE
     (View   : Internal.Byte_Views.Byte_View;
      Offset : Table_Offset;
      Value  : out Interfaces.Unsigned_32) return Results.Status;

   function Byte_Length
     (View : Internal.Byte_Views.Byte_View) return Table_Length;

   function Read_Byte
     (View   : Internal.Byte_Views.Byte_View;
      Offset : Table_Offset;
      Value  : out Byte) return Results.Status;

   function Read_U16_BE
     (View   : Internal.Byte_Views.Byte_View;
      Offset : Table_Offset;
      Value  : out Natural) return Results.Status;

   function Read_U32_BE
     (View   : Internal.Byte_Views.Byte_View;
      Offset : Table_Offset;
      Value  : out Interfaces.Unsigned_32) return Results.Status;

   function Read_I16_BE
     (View   : Internal.Byte_Views.Byte_View;
      Offset : Table_Offset;
      Value  : out Integer) return Results.Status;

   function Reconstruct_Table
     (Item : Font;
      Info : Faces.Table_Info;
      Data : in out Byte_Array) return Results.Status;

   function Read_Head_Loc_Format
     (Item  : Font;
      Value : out Integer) return Results.Status;

   function Copy_Name
     (Name    : String;
      Output  : in out String;
      Written : out Natural) return Results.Status;

   function Standard_Glyph_Name
     (Index   : Natural;
      Output  : in out String;
      Written : out Natural) return Results.Status;

   function Valid_Post_Name_Byte (Value : Byte) return Boolean;

   function Validate_Glyph_When_Maxp_Present
     (Item  : Font;
      Glyph : Glyph_ID) return Results.Status;

   function Apply_Cmap_Delta
     (Glyph : Natural;
      Delta_Value : Natural) return Glyph_ID
   is
      Signed_Delta : Integer;
      Mapped_Value : Integer;
   begin
      if Delta_Value >= 16#8000# then
         Signed_Delta := Delta_Value - 16#1_0000#;
      else
         Signed_Delta := Delta_Value;
      end if;

      Mapped_Value := (Glyph + Signed_Delta) mod 16#1_0000#;
      return Glyph_ID (Mapped_Value);
   end Apply_Cmap_Delta;

   function Read_U24_BE
     (View   : Internal.Byte_Views.Byte_View;
      Offset : Table_Offset;
      Value  : out Interfaces.Unsigned_32) return Results.Status
   is
      First : Byte;
      Second : Byte;
      Third : Byte;
      Status : Results.Status;
   begin
      Value := 0;
      Status := Read_Byte (View, Offset, First);
      if Results.Is_Success (Status) then
         Status := Read_Byte (View, Offset + 1, Second);
      end if;
      if Results.Is_Success (Status) then
         Status := Read_Byte (View, Offset + 2, Third);
      end if;
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Value :=
        Interfaces.Unsigned_32 (First) * Interfaces.Unsigned_32 (16#1_0000#)
        + Interfaces.Unsigned_32 (Second) * Interfaces.Unsigned_32 (16#100#)
        + Interfaces.Unsigned_32 (Third);
      return Results.Success;
   end Read_U24_BE;

   function Byte_Length
     (View : Internal.Byte_Views.Byte_View) return Table_Length
   is
   begin
      return Table_Length (Internal.Byte_Views.Length (View));
   end Byte_Length;

   function Read_Byte
     (View   : Internal.Byte_Views.Byte_View;
      Offset : Table_Offset;
      Value  : out Byte) return Results.Status
   is
   begin
      return Internal.Byte_Views.Read_Byte (View, Byte_Count (Offset), Value);
   end Read_Byte;

   function Read_U16_BE
     (View   : Internal.Byte_Views.Byte_View;
      Offset : Table_Offset;
      Value  : out Natural) return Results.Status
   is
   begin
      return Internal.Byte_Views.Read_U16_BE (View, Byte_Count (Offset), Value);
   end Read_U16_BE;

   function Read_U32_BE
     (View   : Internal.Byte_Views.Byte_View;
      Offset : Table_Offset;
      Value  : out Interfaces.Unsigned_32) return Results.Status
   is
   begin
      return Internal.Byte_Views.Read_U32_BE (View, Byte_Count (Offset), Value);
   end Read_U32_BE;

   function Read_I16_BE
     (View   : Internal.Byte_Views.Byte_View;
      Offset : Table_Offset;
      Value  : out Integer) return Results.Status
   is
      Raw : Natural;
      Status : Results.Status;
   begin
      Value := 0;
      Status := Read_U16_BE (View, Offset, Raw);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Raw >= 16#8000# then
         Value := Raw - 16#1_0000#;
      else
         Value := Raw;
      end if;

      return Results.Success;
   end Read_I16_BE;

   function Reconstruct_Table
     (Item : Font;
      Info : Faces.Table_Info;
      Data : in out Byte_Array) return Results.Status
   is
      Status : Results.Status;
      Written : Natural;
   begin
      Status := Faces.Reconstruct_Table_Data (Item.Source_Face, Info, Data, Written);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Written /= Data'Length then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      return Results.Success;
   end Reconstruct_Table;

   function Read_Head_Loc_Format
     (Item  : Font;
      Value : out Integer) return Results.Status
   is
      Info : Faces.Table_Info;
      Head : Generated.OpenType_Head.Head_Table;
      Status : Results.Status;
   begin
      Value := 0;

      Status := Faces.Find_Table (Item.Source_Face, Item.Source_Index, Head_Tag, Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Faces.Original_Length (Info) < 54 then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      declare
         Direct : Internal.Byte_Views.Byte_View;
         In_Place : constant Boolean := Faces.Direct_Table (Item.Source_Face, Info, Direct);
         Data : aliased Byte_Array :=
           [1 .. (if In_Place then 0 else Natural (Faces.Original_Length (Info))) => 0];
         View : constant Internal.Byte_Views.Byte_View :=
           (if In_Place then Direct else Internal.Byte_Views.Borrow (Data'Unchecked_Access));
      begin
         Status := (if In_Place then Results.Success else Reconstruct_Table (Item, Info, Data));
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         Status := Generated.OpenType_Head.Read (View, Head);
         if not Results.Is_Success (Status) then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         Value := Generated.OpenType_Head.Index_To_Loc_Format (Head);
         return Results.Success;
      end;
   end Read_Head_Loc_Format;

   function Copy_Name
     (Name    : String;
      Output  : in out String;
      Written : out Natural) return Results.Status
   is
   begin
      Written := 0;
      if Output'Length < Name'Length then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      for Index in Name'Range loop
         Output (Output'First + Index - Name'First) := Name (Index);
      end loop;

      Written := Name'Length;
      return Results.Success;
   end Copy_Name;

   function Standard_Glyph_Name
     (Index   : Natural;
      Output  : in out String;
      Written : out Natural) return Results.Status
   is
   begin
      case Index is
         when 0 =>
            return Copy_Name (".notdef", Output, Written);
         when 1 =>
            return Copy_Name (".null", Output, Written);
         when 2 =>
            return Copy_Name ("nonmarkingreturn", Output, Written);
         when 3 =>
            return Copy_Name ("space", Output, Written);
         when 4 =>
            return Copy_Name ("exclam", Output, Written);
         when 5 =>
            return Copy_Name ("quotedbl", Output, Written);
         when 6 =>
            return Copy_Name ("numbersign", Output, Written);
         when 7 =>
            return Copy_Name ("dollar", Output, Written);
         when 8 =>
            return Copy_Name ("percent", Output, Written);
         when 9 =>
            return Copy_Name ("ampersand", Output, Written);
         when 10 =>
            return Copy_Name ("quotesingle", Output, Written);
         when 11 =>
            return Copy_Name ("parenleft", Output, Written);
         when 12 =>
            return Copy_Name ("parenright", Output, Written);
         when 13 =>
            return Copy_Name ("asterisk", Output, Written);
         when 14 =>
            return Copy_Name ("plus", Output, Written);
         when 15 =>
            return Copy_Name ("comma", Output, Written);
         when 16 =>
            return Copy_Name ("hyphen", Output, Written);
         when 17 =>
            return Copy_Name ("period", Output, Written);
         when 18 =>
            return Copy_Name ("slash", Output, Written);
         when 19 =>
            return Copy_Name ("zero", Output, Written);
         when 20 =>
            return Copy_Name ("one", Output, Written);
         when 21 =>
            return Copy_Name ("two", Output, Written);
         when 22 =>
            return Copy_Name ("three", Output, Written);
         when 23 =>
            return Copy_Name ("four", Output, Written);
         when 24 =>
            return Copy_Name ("five", Output, Written);
         when 25 =>
            return Copy_Name ("six", Output, Written);
         when 26 =>
            return Copy_Name ("seven", Output, Written);
         when 27 =>
            return Copy_Name ("eight", Output, Written);
         when 28 =>
            return Copy_Name ("nine", Output, Written);
         when 29 =>
            return Copy_Name ("colon", Output, Written);
         when 30 =>
            return Copy_Name ("semicolon", Output, Written);
         when 31 =>
            return Copy_Name ("less", Output, Written);
         when 32 =>
            return Copy_Name ("equal", Output, Written);
         when 33 =>
            return Copy_Name ("greater", Output, Written);
         when 34 =>
            return Copy_Name ("question", Output, Written);
         when 35 =>
            return Copy_Name ("at", Output, Written);
         when 36 =>
            return Copy_Name ("A", Output, Written);
         when 37 =>
            return Copy_Name ("B", Output, Written);
         when 38 =>
            return Copy_Name ("C", Output, Written);
         when 39 =>
            return Copy_Name ("D", Output, Written);
         when 40 =>
            return Copy_Name ("E", Output, Written);
         when 41 =>
            return Copy_Name ("F", Output, Written);
         when 42 =>
            return Copy_Name ("G", Output, Written);
         when 43 =>
            return Copy_Name ("H", Output, Written);
         when 44 =>
            return Copy_Name ("I", Output, Written);
         when 45 =>
            return Copy_Name ("J", Output, Written);
         when 46 =>
            return Copy_Name ("K", Output, Written);
         when 47 =>
            return Copy_Name ("L", Output, Written);
         when 48 =>
            return Copy_Name ("M", Output, Written);
         when 49 =>
            return Copy_Name ("N", Output, Written);
         when 50 =>
            return Copy_Name ("O", Output, Written);
         when 51 =>
            return Copy_Name ("P", Output, Written);
         when 52 =>
            return Copy_Name ("Q", Output, Written);
         when 53 =>
            return Copy_Name ("R", Output, Written);
         when 54 =>
            return Copy_Name ("S", Output, Written);
         when 55 =>
            return Copy_Name ("T", Output, Written);
         when 56 =>
            return Copy_Name ("U", Output, Written);
         when 57 =>
            return Copy_Name ("V", Output, Written);
         when 58 =>
            return Copy_Name ("W", Output, Written);
         when 59 =>
            return Copy_Name ("X", Output, Written);
         when 60 =>
            return Copy_Name ("Y", Output, Written);
         when 61 =>
            return Copy_Name ("Z", Output, Written);
         when 62 =>
            return Copy_Name ("bracketleft", Output, Written);
         when 63 =>
            return Copy_Name ("backslash", Output, Written);
         when 64 =>
            return Copy_Name ("bracketright", Output, Written);
         when 65 =>
            return Copy_Name ("asciicircum", Output, Written);
         when 66 =>
            return Copy_Name ("underscore", Output, Written);
         when 67 =>
            return Copy_Name ("grave", Output, Written);
         when 68 =>
            return Copy_Name ("a", Output, Written);
         when 69 =>
            return Copy_Name ("b", Output, Written);
         when 70 =>
            return Copy_Name ("c", Output, Written);
         when 71 =>
            return Copy_Name ("d", Output, Written);
         when 72 =>
            return Copy_Name ("e", Output, Written);
         when 73 =>
            return Copy_Name ("f", Output, Written);
         when 74 =>
            return Copy_Name ("g", Output, Written);
         when 75 =>
            return Copy_Name ("h", Output, Written);
         when 76 =>
            return Copy_Name ("i", Output, Written);
         when 77 =>
            return Copy_Name ("j", Output, Written);
         when 78 =>
            return Copy_Name ("k", Output, Written);
         when 79 =>
            return Copy_Name ("l", Output, Written);
         when 80 =>
            return Copy_Name ("m", Output, Written);
         when 81 =>
            return Copy_Name ("n", Output, Written);
         when 82 =>
            return Copy_Name ("o", Output, Written);
         when 83 =>
            return Copy_Name ("p", Output, Written);
         when 84 =>
            return Copy_Name ("q", Output, Written);
         when 85 =>
            return Copy_Name ("r", Output, Written);
         when 86 =>
            return Copy_Name ("s", Output, Written);
         when 87 =>
            return Copy_Name ("t", Output, Written);
         when 88 =>
            return Copy_Name ("u", Output, Written);
         when 89 =>
            return Copy_Name ("v", Output, Written);
         when 90 =>
            return Copy_Name ("w", Output, Written);
         when 91 =>
            return Copy_Name ("x", Output, Written);
         when 92 =>
            return Copy_Name ("y", Output, Written);
         when 93 =>
            return Copy_Name ("z", Output, Written);
         when 94 =>
            return Copy_Name ("braceleft", Output, Written);
         when 95 =>
            return Copy_Name ("bar", Output, Written);
         when 96 =>
            return Copy_Name ("braceright", Output, Written);
         when 97 =>
            return Copy_Name ("asciitilde", Output, Written);
         when 98 =>
            return Copy_Name ("Adieresis", Output, Written);
         when 99 =>
            return Copy_Name ("Aring", Output, Written);
         when 100 =>
            return Copy_Name ("Ccedilla", Output, Written);
         when 101 =>
            return Copy_Name ("Eacute", Output, Written);
         when 102 =>
            return Copy_Name ("Ntilde", Output, Written);
         when 103 =>
            return Copy_Name ("Odieresis", Output, Written);
         when 104 =>
            return Copy_Name ("Udieresis", Output, Written);
         when 105 =>
            return Copy_Name ("aacute", Output, Written);
         when 106 =>
            return Copy_Name ("agrave", Output, Written);
         when 107 =>
            return Copy_Name ("acircumflex", Output, Written);
         when 108 =>
            return Copy_Name ("adieresis", Output, Written);
         when 109 =>
            return Copy_Name ("atilde", Output, Written);
         when 110 =>
            return Copy_Name ("aring", Output, Written);
         when 111 =>
            return Copy_Name ("ccedilla", Output, Written);
         when 112 =>
            return Copy_Name ("eacute", Output, Written);
         when 113 =>
            return Copy_Name ("egrave", Output, Written);
         when 114 =>
            return Copy_Name ("ecircumflex", Output, Written);
         when 115 =>
            return Copy_Name ("edieresis", Output, Written);
         when 116 =>
            return Copy_Name ("iacute", Output, Written);
         when 117 =>
            return Copy_Name ("igrave", Output, Written);
         when 118 =>
            return Copy_Name ("icircumflex", Output, Written);
         when 119 =>
            return Copy_Name ("idieresis", Output, Written);
         when 120 =>
            return Copy_Name ("ntilde", Output, Written);
         when 121 =>
            return Copy_Name ("oacute", Output, Written);
         when 122 =>
            return Copy_Name ("ograve", Output, Written);
         when 123 =>
            return Copy_Name ("ocircumflex", Output, Written);
         when 124 =>
            return Copy_Name ("odieresis", Output, Written);
         when 125 =>
            return Copy_Name ("otilde", Output, Written);
         when 126 =>
            return Copy_Name ("uacute", Output, Written);
         when 127 =>
            return Copy_Name ("ugrave", Output, Written);
         when 128 =>
            return Copy_Name ("ucircumflex", Output, Written);
         when 129 =>
            return Copy_Name ("udieresis", Output, Written);
         when 130 =>
            return Copy_Name ("dagger", Output, Written);
         when 131 =>
            return Copy_Name ("degree", Output, Written);
         when 132 =>
            return Copy_Name ("cent", Output, Written);
         when 133 =>
            return Copy_Name ("sterling", Output, Written);
         when 134 =>
            return Copy_Name ("section", Output, Written);
         when 135 =>
            return Copy_Name ("bullet", Output, Written);
         when 136 =>
            return Copy_Name ("paragraph", Output, Written);
         when 137 =>
            return Copy_Name ("germandbls", Output, Written);
         when 138 =>
            return Copy_Name ("registered", Output, Written);
         when 139 =>
            return Copy_Name ("copyright", Output, Written);
         when 140 =>
            return Copy_Name ("trademark", Output, Written);
         when 141 =>
            return Copy_Name ("acute", Output, Written);
         when 142 =>
            return Copy_Name ("dieresis", Output, Written);
         when 143 =>
            return Copy_Name ("notequal", Output, Written);
         when 144 =>
            return Copy_Name ("AE", Output, Written);
         when 145 =>
            return Copy_Name ("Oslash", Output, Written);
         when 146 =>
            return Copy_Name ("infinity", Output, Written);
         when 147 =>
            return Copy_Name ("plusminus", Output, Written);
         when 148 =>
            return Copy_Name ("lessequal", Output, Written);
         when 149 =>
            return Copy_Name ("greaterequal", Output, Written);
         when 150 =>
            return Copy_Name ("yen", Output, Written);
         when 151 =>
            return Copy_Name ("mu", Output, Written);
         when 152 =>
            return Copy_Name ("partialdiff", Output, Written);
         when 153 =>
            return Copy_Name ("summation", Output, Written);
         when 154 =>
            return Copy_Name ("product", Output, Written);
         when 155 =>
            return Copy_Name ("pi", Output, Written);
         when 156 =>
            return Copy_Name ("integral", Output, Written);
         when 157 =>
            return Copy_Name ("ordfeminine", Output, Written);
         when 158 =>
            return Copy_Name ("ordmasculine", Output, Written);
         when 159 =>
            return Copy_Name ("Omega", Output, Written);
         when 160 =>
            return Copy_Name ("ae", Output, Written);
         when 161 =>
            return Copy_Name ("oslash", Output, Written);
         when 162 =>
            return Copy_Name ("questiondown", Output, Written);
         when 163 =>
            return Copy_Name ("exclamdown", Output, Written);
         when 164 =>
            return Copy_Name ("logicalnot", Output, Written);
         when 165 =>
            return Copy_Name ("radical", Output, Written);
         when 166 =>
            return Copy_Name ("florin", Output, Written);
         when 167 =>
            return Copy_Name ("approxequal", Output, Written);
         when 168 =>
            return Copy_Name ("Delta", Output, Written);
         when 169 =>
            return Copy_Name ("guillemotleft", Output, Written);
         when 170 =>
            return Copy_Name ("guillemotright", Output, Written);
         when 171 =>
            return Copy_Name ("ellipsis", Output, Written);
         when 172 =>
            return Copy_Name ("nonbreakingspace", Output, Written);
         when 173 =>
            return Copy_Name ("Agrave", Output, Written);
         when 174 =>
            return Copy_Name ("Atilde", Output, Written);
         when 175 =>
            return Copy_Name ("Otilde", Output, Written);
         when 176 =>
            return Copy_Name ("OE", Output, Written);
         when 177 =>
            return Copy_Name ("oe", Output, Written);
         when 178 =>
            return Copy_Name ("endash", Output, Written);
         when 179 =>
            return Copy_Name ("emdash", Output, Written);
         when 180 =>
            return Copy_Name ("quotedblleft", Output, Written);
         when 181 =>
            return Copy_Name ("quotedblright", Output, Written);
         when 182 =>
            return Copy_Name ("quoteleft", Output, Written);
         when 183 =>
            return Copy_Name ("quoteright", Output, Written);
         when 184 =>
            return Copy_Name ("divide", Output, Written);
         when 185 =>
            return Copy_Name ("lozenge", Output, Written);
         when 186 =>
            return Copy_Name ("ydieresis", Output, Written);
         when 187 =>
            return Copy_Name ("Ydieresis", Output, Written);
         when 188 =>
            return Copy_Name ("fraction", Output, Written);
         when 189 =>
            return Copy_Name ("currency", Output, Written);
         when 190 =>
            return Copy_Name ("guilsinglleft", Output, Written);
         when 191 =>
            return Copy_Name ("guilsinglright", Output, Written);
         when 192 =>
            return Copy_Name ("fi", Output, Written);
         when 193 =>
            return Copy_Name ("fl", Output, Written);
         when 194 =>
            return Copy_Name ("daggerdbl", Output, Written);
         when 195 =>
            return Copy_Name ("periodcentered", Output, Written);
         when 196 =>
            return Copy_Name ("quotesinglbase", Output, Written);
         when 197 =>
            return Copy_Name ("quotedblbase", Output, Written);
         when 198 =>
            return Copy_Name ("perthousand", Output, Written);
         when 199 =>
            return Copy_Name ("Acircumflex", Output, Written);
         when 200 =>
            return Copy_Name ("Ecircumflex", Output, Written);
         when 201 =>
            return Copy_Name ("Aacute", Output, Written);
         when 202 =>
            return Copy_Name ("Edieresis", Output, Written);
         when 203 =>
            return Copy_Name ("Egrave", Output, Written);
         when 204 =>
            return Copy_Name ("Iacute", Output, Written);
         when 205 =>
            return Copy_Name ("Icircumflex", Output, Written);
         when 206 =>
            return Copy_Name ("Idieresis", Output, Written);
         when 207 =>
            return Copy_Name ("Igrave", Output, Written);
         when 208 =>
            return Copy_Name ("Oacute", Output, Written);
         when 209 =>
            return Copy_Name ("Ocircumflex", Output, Written);
         when 210 =>
            return Copy_Name ("apple", Output, Written);
         when 211 =>
            return Copy_Name ("Ograve", Output, Written);
         when 212 =>
            return Copy_Name ("Uacute", Output, Written);
         when 213 =>
            return Copy_Name ("Ucircumflex", Output, Written);
         when 214 =>
            return Copy_Name ("Ugrave", Output, Written);
         when 215 =>
            return Copy_Name ("dotlessi", Output, Written);
         when 216 =>
            return Copy_Name ("circumflex", Output, Written);
         when 217 =>
            return Copy_Name ("tilde", Output, Written);
         when 218 =>
            return Copy_Name ("macron", Output, Written);
         when 219 =>
            return Copy_Name ("breve", Output, Written);
         when 220 =>
            return Copy_Name ("dotaccent", Output, Written);
         when 221 =>
            return Copy_Name ("ring", Output, Written);
         when 222 =>
            return Copy_Name ("cedilla", Output, Written);
         when 223 =>
            return Copy_Name ("hungarumlaut", Output, Written);
         when 224 =>
            return Copy_Name ("ogonek", Output, Written);
         when 225 =>
            return Copy_Name ("caron", Output, Written);
         when 226 =>
            return Copy_Name ("Lslash", Output, Written);
         when 227 =>
            return Copy_Name ("lslash", Output, Written);
         when 228 =>
            return Copy_Name ("Scaron", Output, Written);
         when 229 =>
            return Copy_Name ("scaron", Output, Written);
         when 230 =>
            return Copy_Name ("Zcaron", Output, Written);
         when 231 =>
            return Copy_Name ("zcaron", Output, Written);
         when 232 =>
            return Copy_Name ("brokenbar", Output, Written);
         when 233 =>
            return Copy_Name ("Eth", Output, Written);
         when 234 =>
            return Copy_Name ("eth", Output, Written);
         when 235 =>
            return Copy_Name ("Yacute", Output, Written);
         when 236 =>
            return Copy_Name ("yacute", Output, Written);
         when 237 =>
            return Copy_Name ("Thorn", Output, Written);
         when 238 =>
            return Copy_Name ("thorn", Output, Written);
         when 239 =>
            return Copy_Name ("minus", Output, Written);
         when 240 =>
            return Copy_Name ("multiply", Output, Written);
         when 241 =>
            return Copy_Name ("onesuperior", Output, Written);
         when 242 =>
            return Copy_Name ("twosuperior", Output, Written);
         when 243 =>
            return Copy_Name ("threesuperior", Output, Written);
         when 244 =>
            return Copy_Name ("onehalf", Output, Written);
         when 245 =>
            return Copy_Name ("onequarter", Output, Written);
         when 246 =>
            return Copy_Name ("threequarters", Output, Written);
         when 247 =>
            return Copy_Name ("franc", Output, Written);
         when 248 =>
            return Copy_Name ("Gbreve", Output, Written);
         when 249 =>
            return Copy_Name ("gbreve", Output, Written);
         when 250 =>
            return Copy_Name ("Idotaccent", Output, Written);
         when 251 =>
            return Copy_Name ("Scedilla", Output, Written);
         when 252 =>
            return Copy_Name ("scedilla", Output, Written);
         when 253 =>
            return Copy_Name ("Cacute", Output, Written);
         when 254 =>
            return Copy_Name ("cacute", Output, Written);
         when 255 =>
            return Copy_Name ("Ccaron", Output, Written);
         when 256 =>
            return Copy_Name ("ccaron", Output, Written);
         when 257 =>
            return Copy_Name ("dcroat", Output, Written);
         when others =>
            Written := 0;
            return Results.Failure (Errors.Unsupported_Format);
      end case;
   end Standard_Glyph_Name;

   function Valid_Post_Name_Byte (Value : Byte) return Boolean is
   begin
      return Value in Character'Pos ('A') .. Character'Pos ('Z')
        or else Value in Character'Pos ('a') .. Character'Pos ('z')
        or else Value in Character'Pos ('0') .. Character'Pos ('9')
        or else Value = Character'Pos ('.')
        or else Value = Character'Pos ('_');
   end Valid_Post_Name_Byte;

   function Validate_Glyph_When_Maxp_Present
     (Item  : Font;
      Glyph : Glyph_ID) return Results.Status
   is
      use type Interfaces.Unsigned_64;

      Count : Natural;
      Glyph_Number : constant Interfaces.Unsigned_64 := Interfaces.Unsigned_64 (Glyph);
      Status : Results.Status;
   begin
      if not Faces.Contains_Table (Item.Source_Face, Item.Source_Index, Maxp_Tag) then
         return Results.Success;
      end if;

      Status := Glyph_Count (Item, Count);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Glyph_Number >= Interfaces.Unsigned_64 (Count) then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      return Results.Success;
   end Validate_Glyph_When_Maxp_Present;

   function Map_Cmap_Format_0
     (View  : Internal.Byte_Views.Byte_View;
      Start : Table_Offset;
      Value : Code_Point;
      Glyph : out Glyph_ID) return Mapping_Status
   is
      Format : Natural;
      Length : Natural;
      Byte_Value : Byte;
      Status : Results.Status;
   begin
      Glyph := 0;

      if Value > 16#00FF# then
         return Unsupported_Mapping;
      elsif Byte_Length (View) < Table_Length (Start + 262) then
         return Unsupported_Mapping;
      end if;

      Status := Read_U16_BE (View, Start, Format);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Format /= 0 then
         return Unsupported_Mapping;
      end if;

      Status := Read_U16_BE (View, Start + 2, Length);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Length < 262
        or else Table_Length (Start + Table_Offset (Length)) > Byte_Length (View)
      then
         return Unsupported_Mapping;
      end if;

      Status := Read_Byte (View, Start + 6 + Table_Offset (Value), Byte_Value);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Byte_Value = 0 then
         return Missing_Glyph;
      end if;

      Glyph := Glyph_ID (Byte_Value);
      return Mapped;
   end Map_Cmap_Format_0;

   function Map_Cmap_Format_2
     (View  : Internal.Byte_Views.Byte_View;
      Start : Table_Offset;
      Value : Code_Point;
      Glyph : out Glyph_ID) return Mapping_Status
   is
      Format : Natural;
      Length : Natural;
      Scalar : constant Natural := Natural (Value);
      High_Byte : Natural;
      Low_Byte : Natural;
      Key : Natural;
      Max_Key : Natural := 0;
      Subheader_Count : Natural;
      Subheader_Offset : Table_Offset;
      First_Code : Natural;
      Entry_Count : Natural;
      Delta_Value : Natural;
      Range_Offset : Natural;
      Glyph_Value : Natural;
      Glyph_Offset : Table_Offset;
      Status : Results.Status;
   begin
      Glyph := 0;

      if Value > 16#FFFF# then
         return Unsupported_Mapping;
      elsif Byte_Length (View) < Table_Length (Start + 526) then
         return Unsupported_Mapping;
      end if;

      Status := Read_U16_BE (View, Start, Format);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Format /= 2 then
         return Unsupported_Mapping;
      end if;

      Status := Read_U16_BE (View, Start + 2, Length);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Length < 526
        or else Table_Length (Start + Table_Offset (Length)) > Byte_Length (View)
      then
         return Unsupported_Mapping;
      end if;

      for Index in 0 .. 255 loop
         Status := Read_U16_BE (View, Start + 6 + Table_Offset (2 * Index), Key);
         if not Results.Is_Success (Status) then
            return Unsupported_Mapping;
         elsif Key mod 8 /= 0 then
            return Unsupported_Mapping;
         elsif Key > Max_Key then
            Max_Key := Key;
         end if;
      end loop;

      Subheader_Count := Max_Key / 8 + 1;
      if 518 + 8 * Subheader_Count > Length then
         return Unsupported_Mapping;
      end if;

      if Scalar <= 16#FF# then
         High_Byte := 0;
         Low_Byte := Scalar;
      else
         High_Byte := Scalar / 16#100#;
         Low_Byte := Scalar mod 16#100#;
      end if;

      Status := Read_U16_BE (View, Start + 6 + Table_Offset (2 * High_Byte), Key);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Scalar > 16#FF# and then Key = 0 then
         return Missing_Glyph;
      end if;

      Subheader_Offset := Start + 518 + Table_Offset (Key);
      Status := Read_U16_BE (View, Subheader_Offset, First_Code);
      if Results.Is_Success (Status) then
         Status := Read_U16_BE (View, Subheader_Offset + 2, Entry_Count);
      end if;
      if Results.Is_Success (Status) then
         Status := Read_U16_BE (View, Subheader_Offset + 4, Delta_Value);
      end if;
      if Results.Is_Success (Status) then
         Status := Read_U16_BE (View, Subheader_Offset + 6, Range_Offset);
      end if;
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Entry_Count = 0
        or else Low_Byte < First_Code
        or else Low_Byte >= First_Code + Entry_Count
      then
         return Missing_Glyph;
      end if;

      Glyph_Offset :=
        Subheader_Offset
        + 6
        + Table_Offset (Range_Offset)
        + Table_Offset (2 * (Low_Byte - First_Code));
      if Glyph_Offset + 2 > Start + Table_Offset (Length) then
         return Unsupported_Mapping;
      end if;

      Status := Read_U16_BE (View, Glyph_Offset, Glyph_Value);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Glyph_Value = 0 then
         return Missing_Glyph;
      end if;

      Glyph := Apply_Cmap_Delta (Glyph_Value, Delta_Value);
      if Glyph = 0 then
         return Missing_Glyph;
      end if;

      return Mapped;
   end Map_Cmap_Format_2;

   function Map_Cmap_Format_4
     (View  : Internal.Byte_Views.Byte_View;
      Start : Table_Offset;
      Value : Code_Point;
      Glyph : out Glyph_ID) return Mapping_Status
   is
      Format : Natural;
      Length : Natural;
      Seg_Count_X2 : Natural;
      Seg_Count : Natural;
      Scalar : constant Natural := Natural (Value);
      End_Array : Table_Offset;
      Start_Array : Table_Offset;
      Delta_Array : Table_Offset;
      Range_Array : Table_Offset;
      End_Code : Natural;
      Start_Code : Natural;
      Delta_Value : Natural;
      Range_Offset : Natural;
      Glyph_Value : Natural;
      Glyph_Offset : Table_Offset;
      Status : Results.Status;
   begin
      Glyph := 0;

      if Value > 16#FFFF# then
         return Unsupported_Mapping;
      elsif Byte_Length (View) < Table_Length (Start + 16) then
         return Unsupported_Mapping;
      end if;

      Status := Read_U16_BE (View, Start, Format);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Format /= 4 then
         return Unsupported_Mapping;
      end if;

      Status := Read_U16_BE (View, Start + 2, Length);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Length < 16
        or else Table_Length (Start + Table_Offset (Length)) > Byte_Length (View)
      then
         return Unsupported_Mapping;
      end if;

      Status := Read_U16_BE (View, Start + 6, Seg_Count_X2);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Seg_Count_X2 = 0 or else Seg_Count_X2 mod 2 /= 0 then
         return Unsupported_Mapping;
      end if;

      Seg_Count := Seg_Count_X2 / 2;
      if 16 + 8 * Seg_Count > Length then
         return Unsupported_Mapping;
      end if;

      End_Array := Start + 14;
      Start_Array := End_Array + Table_Offset (2 * Seg_Count + 2);
      Delta_Array := Start_Array + Table_Offset (2 * Seg_Count);
      Range_Array := Delta_Array + Table_Offset (2 * Seg_Count);

      for Segment in 0 .. Seg_Count - 1 loop
         Status :=
           Read_U16_BE
             (View, End_Array + Table_Offset (2 * Segment), End_Code);
         if not Results.Is_Success (Status) then
            return Unsupported_Mapping;
         end if;

         if Scalar <= End_Code then
            Status :=
              Read_U16_BE
                (View, Start_Array + Table_Offset (2 * Segment), Start_Code);
            if not Results.Is_Success (Status) then
               return Unsupported_Mapping;
            elsif Scalar < Start_Code then
               return Missing_Glyph;
            end if;

            Status :=
              Read_U16_BE
                (View, Delta_Array + Table_Offset (2 * Segment), Delta_Value);
            if Results.Is_Success (Status) then
               Status :=
                 Read_U16_BE
                   (View, Range_Array + Table_Offset (2 * Segment), Range_Offset);
            end if;
            if not Results.Is_Success (Status) then
               return Unsupported_Mapping;
            end if;

            if Range_Offset = 0 then
               Glyph := Apply_Cmap_Delta (Scalar, Delta_Value);
            else
               Glyph_Offset :=
                 Range_Array
                 + Table_Offset (2 * Segment)
                 + Table_Offset (Range_Offset)
                 + Table_Offset (2 * (Scalar - Start_Code));

               if Glyph_Offset + 2 > Start + Table_Offset (Length) then
                  return Unsupported_Mapping;
               end if;

               Status := Read_U16_BE (View, Glyph_Offset, Glyph_Value);
               if not Results.Is_Success (Status) then
                  return Unsupported_Mapping;
               elsif Glyph_Value = 0 then
                  return Missing_Glyph;
               end if;

               Glyph := Apply_Cmap_Delta (Glyph_Value, Delta_Value);
            end if;

            if Glyph = 0 then
               return Missing_Glyph;
            end if;

            return Mapped;
         end if;
      end loop;

      return Missing_Glyph;
   end Map_Cmap_Format_4;

   function Map_Cmap_Format_6
     (View  : Internal.Byte_Views.Byte_View;
      Start : Table_Offset;
      Value : Code_Point;
      Glyph : out Glyph_ID) return Mapping_Status
   is
      Format : Natural;
      Length : Natural;
      First_Code : Natural;
      Entry_Count : Natural;
      Scalar : constant Natural := Natural (Value);
      Glyph_Value : Natural;
      Glyph_Index : Natural;
      Status : Results.Status;
   begin
      Glyph := 0;

      if Value > 16#FFFF# then
         return Unsupported_Mapping;
      elsif Byte_Length (View) < Table_Length (Start + 10) then
         return Unsupported_Mapping;
      end if;

      Status := Read_U16_BE (View, Start, Format);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Format /= 6 then
         return Unsupported_Mapping;
      end if;

      Status := Read_U16_BE (View, Start + 2, Length);
      if Results.Is_Success (Status) then
         Status := Read_U16_BE (View, Start + 6, First_Code);
      end if;
      if Results.Is_Success (Status) then
         Status := Read_U16_BE (View, Start + 8, Entry_Count);
      end if;
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Length < 10
        or else Entry_Count = 0
        or else Entry_Count > 16#1_0000# - First_Code
        or else 10 + 2 * Entry_Count > Length
        or else Table_Length (Start + Table_Offset (Length)) > Byte_Length (View)
      then
         return Unsupported_Mapping;
      end if;

      if Scalar < First_Code or else Scalar >= First_Code + Entry_Count then
         return Missing_Glyph;
      end if;

      Glyph_Index := Scalar - First_Code;
      Status :=
        Read_U16_BE
          (View => View,
           Offset => Start + 10 + Table_Offset (2 * Glyph_Index),
           Value => Glyph_Value);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Glyph_Value = 0 then
         return Missing_Glyph;
      end if;

      Glyph := Glyph_ID (Glyph_Value);
      return Mapped;
   end Map_Cmap_Format_6;

   function Map_Cmap_Format_10
     (View  : Internal.Byte_Views.Byte_View;
      Start : Table_Offset;
      Value : Code_Point;
      Glyph : out Glyph_ID) return Mapping_Status
   is
      Format : Natural;
      Length : Interfaces.Unsigned_32;
      Start_Code : Interfaces.Unsigned_32;
      Entry_Count : Interfaces.Unsigned_32;
      Scalar : constant Interfaces.Unsigned_32 := Interfaces.Unsigned_32 (Value);
      Glyph_Value : Natural;
      Glyph_Index : Interfaces.Unsigned_32;
      Status : Results.Status;
   begin
      Glyph := 0;

      if Byte_Length (View) < Table_Length (Start + 20) then
         return Unsupported_Mapping;
      end if;

      Status := Read_U16_BE (View, Start, Format);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Format /= 10 then
         return Unsupported_Mapping;
      end if;

      Status := Read_U32_BE (View, Start + 4, Length);
      if Results.Is_Success (Status) then
         Status := Read_U32_BE (View, Start + 12, Start_Code);
      end if;
      if Results.Is_Success (Status) then
         Status := Read_U32_BE (View, Start + 16, Entry_Count);
      end if;
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Length < 20
        or else Entry_Count = 0
        or else Start_Code > 16#10_FFFF#
        or else Entry_Count > 16#11_0000# - Start_Code
        or else 20 + 2 * Entry_Count > Length
        or else Table_Length (Start + Table_Offset (Length)) > Byte_Length (View)
      then
         return Unsupported_Mapping;
      end if;

      if Scalar < Start_Code or else Scalar >= Start_Code + Entry_Count then
         return Missing_Glyph;
      end if;

      Glyph_Index := Scalar - Start_Code;
      Status :=
        Read_U16_BE
          (View => View,
           Offset => Start + 20 + Table_Offset (2 * Glyph_Index),
           Value => Glyph_Value);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Glyph_Value = 0 then
         return Missing_Glyph;
      end if;

      Glyph := Glyph_ID (Glyph_Value);
      return Mapped;
   end Map_Cmap_Format_10;

   function Map_Cmap_Format_8
     (View  : Internal.Byte_Views.Byte_View;
      Start : Table_Offset;
      Value : Code_Point;
      Glyph : out Glyph_ID) return Mapping_Status
   is
      use type Interfaces.Unsigned_64;

      Format : Natural;
      Length : Interfaces.Unsigned_32;
      Group_Count : Interfaces.Unsigned_32;
      Group_Offset : Table_Offset;
      First_Code : Interfaces.Unsigned_32;
      Last_Code : Interfaces.Unsigned_32;
      First_Glyph : Interfaces.Unsigned_32;
      Glyph_Value : Interfaces.Unsigned_64;
      Scalar : constant Interfaces.Unsigned_32 := Interfaces.Unsigned_32 (Value);
      Status : Results.Status;
   begin
      Glyph := 0;

      if Byte_Length (View) < Table_Length (Start + 8_212) then
         return Unsupported_Mapping;
      end if;

      Status := Read_U16_BE (View, Start, Format);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Format /= 8 then
         return Unsupported_Mapping;
      end if;

      Status := Read_U32_BE (View, Start + 4, Length);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Length < 8_212
        or else Table_Length (Start + Table_Offset (Length)) > Byte_Length (View)
      then
         return Unsupported_Mapping;
      end if;

      Status := Read_U32_BE (View, Start + 8_208, Group_Count);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Group_Count = 0 then
         return Missing_Glyph;
      elsif Interfaces.Unsigned_64 (8_212) + Interfaces.Unsigned_64 (Group_Count) * 12
        > Interfaces.Unsigned_64 (Length)
      then
         return Unsupported_Mapping;
      end if;

      for Index in 0 .. Natural (Group_Count) - 1 loop
         Group_Offset := Start + 8_212 + Table_Offset (Index * 12);
         Status := Read_U32_BE (View, Group_Offset, First_Code);
         if Results.Is_Success (Status) then
            Status := Read_U32_BE (View, Group_Offset + 4, Last_Code);
         end if;
         if Results.Is_Success (Status) then
            Status := Read_U32_BE (View, Group_Offset + 8, First_Glyph);
         end if;
         if not Results.Is_Success (Status) then
            return Unsupported_Mapping;
         elsif First_Code > Last_Code then
            return Unsupported_Mapping;
         elsif Scalar >= First_Code and then Scalar <= Last_Code then
            Glyph_Value :=
              Interfaces.Unsigned_64 (First_Glyph)
              + Interfaces.Unsigned_64 (Scalar - First_Code);
            if Glyph_Value > Interfaces.Unsigned_64 (Glyph_ID'Last) then
               return Unsupported_Mapping;
            end if;

            Glyph := Glyph_ID (Glyph_Value);
            if Glyph = 0 then
               return Missing_Glyph;
            end if;

            return Mapped;
         end if;
      end loop;

      return Missing_Glyph;
   end Map_Cmap_Format_8;

   function Map_Cmap_Format_12
     (View  : Internal.Byte_Views.Byte_View;
      Start : Table_Offset;
      Value : Code_Point;
      Glyph : out Glyph_ID) return Mapping_Status
   is
      use type Interfaces.Unsigned_64;

      Format : Natural;
      Length : Interfaces.Unsigned_32;
      Group_Count : Interfaces.Unsigned_32;
      Group_Offset : Table_Offset;
      First_Code : Interfaces.Unsigned_32;
      Last_Code : Interfaces.Unsigned_32;
      First_Glyph : Interfaces.Unsigned_32;
      Glyph_Value : Interfaces.Unsigned_64;
      Scalar : constant Interfaces.Unsigned_32 := Interfaces.Unsigned_32 (Value);
      Status : Results.Status;
   begin
      Glyph := 0;

      if Byte_Length (View) < Table_Length (Start + 16) then
         return Unsupported_Mapping;
      end if;

      Status := Read_U16_BE (View, Start, Format);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Format /= 12 then
         return Unsupported_Mapping;
      end if;

      Status := Read_U32_BE (View, Start + 4, Length);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Length < 16
        or else Table_Length (Start + Table_Offset (Length)) > Byte_Length (View)
      then
         return Unsupported_Mapping;
      end if;

      Status := Read_U32_BE (View, Start + 12, Group_Count);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Group_Count = 0 then
         return Missing_Glyph;
      elsif Interfaces.Unsigned_64 (16) + Interfaces.Unsigned_64 (Group_Count) * 12
        > Interfaces.Unsigned_64 (Length)
      then
         return Unsupported_Mapping;
      end if;

      for Index in 0 .. Natural (Group_Count) - 1 loop
         Group_Offset := Start + 16 + Table_Offset (Index * 12);
         Status := Read_U32_BE (View, Group_Offset, First_Code);
         if Results.Is_Success (Status) then
            Status := Read_U32_BE (View, Group_Offset + 4, Last_Code);
         end if;
         if Results.Is_Success (Status) then
            Status := Read_U32_BE (View, Group_Offset + 8, First_Glyph);
         end if;
         if not Results.Is_Success (Status) then
            return Unsupported_Mapping;
         elsif First_Code > Last_Code then
            return Unsupported_Mapping;
         elsif Scalar >= First_Code and then Scalar <= Last_Code then
            Glyph_Value :=
              Interfaces.Unsigned_64 (First_Glyph)
              + Interfaces.Unsigned_64 (Scalar - First_Code);
            if Glyph_Value > Interfaces.Unsigned_64 (Glyph_ID'Last) then
               return Unsupported_Mapping;
            end if;

            Glyph := Glyph_ID (Glyph_Value);
            if Glyph = 0 then
               return Missing_Glyph;
            end if;

            return Mapped;
         end if;
      end loop;

      return Missing_Glyph;
   end Map_Cmap_Format_12;

   function Map_Cmap_Format_13
     (View  : Internal.Byte_Views.Byte_View;
      Start : Table_Offset;
      Value : Code_Point;
      Glyph : out Glyph_ID) return Mapping_Status
   is
      use type Interfaces.Unsigned_64;

      Format : Natural;
      Length : Interfaces.Unsigned_32;
      Group_Count : Interfaces.Unsigned_32;
      Group_Offset : Table_Offset;
      First_Code : Interfaces.Unsigned_32;
      Last_Code : Interfaces.Unsigned_32;
      Glyph_Value : Interfaces.Unsigned_32;
      Scalar : constant Interfaces.Unsigned_32 := Interfaces.Unsigned_32 (Value);
      Status : Results.Status;
   begin
      Glyph := 0;

      if Byte_Length (View) < Table_Length (Start + 16) then
         return Unsupported_Mapping;
      end if;

      Status := Read_U16_BE (View, Start, Format);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Format /= 13 then
         return Unsupported_Mapping;
      end if;

      Status := Read_U32_BE (View, Start + 4, Length);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Length < 16
        or else Table_Length (Start + Table_Offset (Length)) > Byte_Length (View)
      then
         return Unsupported_Mapping;
      end if;

      Status := Read_U32_BE (View, Start + 12, Group_Count);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Group_Count = 0 then
         return Missing_Glyph;
      elsif Interfaces.Unsigned_64 (16) + Interfaces.Unsigned_64 (Group_Count) * 12
        > Interfaces.Unsigned_64 (Length)
      then
         return Unsupported_Mapping;
      end if;

      for Index in 0 .. Natural (Group_Count) - 1 loop
         Group_Offset := Start + 16 + Table_Offset (Index * 12);
         Status := Read_U32_BE (View, Group_Offset, First_Code);
         if Results.Is_Success (Status) then
            Status := Read_U32_BE (View, Group_Offset + 4, Last_Code);
         end if;
         if Results.Is_Success (Status) then
            Status := Read_U32_BE (View, Group_Offset + 8, Glyph_Value);
         end if;
         if not Results.Is_Success (Status) then
            return Unsupported_Mapping;
         elsif First_Code > Last_Code then
            return Unsupported_Mapping;
         elsif Scalar >= First_Code and then Scalar <= Last_Code then
            Glyph := Glyph_ID (Glyph_Value);
            if Glyph = 0 then
               return Missing_Glyph;
            end if;

            return Mapped;
         end if;
      end loop;

      return Missing_Glyph;
   end Map_Cmap_Format_13;

   function Map_Cmap_Format_14
     (View     : Internal.Byte_Views.Byte_View;
      Start    : Table_Offset;
      Base     : Code_Point;
      Selector : Code_Point;
      Glyph    : out Glyph_ID;
      Default_Applies : out Boolean) return Mapping_Status
   is
      use type Interfaces.Unsigned_64;

      Format : Natural;
      Length : Interfaces.Unsigned_32;
      Record_Count : Interfaces.Unsigned_32;
      Selector_Value : Interfaces.Unsigned_32;
      Default_Offset : Interfaces.Unsigned_32;
      Mapping_Offset : Interfaces.Unsigned_32;
      Mapping_Count : Interfaces.Unsigned_32;
      Range_Count : Interfaces.Unsigned_32;
      Entry_Base : Interfaces.Unsigned_32;
      Entry_Glyph : Natural;
      Range_First : Interfaces.Unsigned_32;
      Range_Last : Interfaces.Unsigned_64;
      Additional_Count : Byte;
      Record_Offset : Table_Offset;
      Entry_Offset : Table_Offset;
      Base_Value : constant Interfaces.Unsigned_32 := Interfaces.Unsigned_32 (Base);
      Requested_Selector : constant Interfaces.Unsigned_32 := Interfaces.Unsigned_32 (Selector);
      Status : Results.Status;
   begin
      Glyph := 0;
      Default_Applies := False;

      if Base_Value > 16#FF_FFFF#
        or else Requested_Selector > 16#FF_FFFF#
        or else Byte_Length (View) < Table_Length (Start + 10)
      then
         return Unsupported_Mapping;
      end if;

      Status := Read_U16_BE (View, Start, Format);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Format /= 14 then
         return Unsupported_Mapping;
      end if;

      Status := Read_U32_BE (View, Start + 2, Length);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Length < 10
        or else Table_Length (Start + Table_Offset (Length)) > Byte_Length (View)
      then
         return Unsupported_Mapping;
      end if;

      Status := Read_U32_BE (View, Start + 6, Record_Count);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      elsif Record_Count = 0 then
         return Missing_Glyph;
      elsif Interfaces.Unsigned_64 (10) + Interfaces.Unsigned_64 (Record_Count) * 11
        > Interfaces.Unsigned_64 (Length)
      then
         return Unsupported_Mapping;
      end if;

      for Index in 0 .. Natural (Record_Count) - 1 loop
         Record_Offset := Start + 10 + Table_Offset (Index * 11);
         Status := Read_U24_BE (View, Record_Offset, Selector_Value);
         if Results.Is_Success (Status) then
            Status := Read_U32_BE (View, Record_Offset + 3, Default_Offset);
         end if;
         if Results.Is_Success (Status) then
            Status := Read_U32_BE (View, Record_Offset + 7, Mapping_Offset);
         end if;
         if not Results.Is_Success (Status) then
            return Unsupported_Mapping;
         elsif Selector_Value = Requested_Selector then
            if Mapping_Offset /= 0 then
               if Mapping_Offset > Length - 4 then
                  return Unsupported_Mapping;
               end if;

               Status :=
                 Read_U32_BE
                   (View, Start + Table_Offset (Mapping_Offset), Mapping_Count);
               if not Results.Is_Success (Status) then
                  return Unsupported_Mapping;
               elsif Interfaces.Unsigned_64 (Mapping_Offset)
                 + 4
                 + Interfaces.Unsigned_64 (Mapping_Count) * 5
                 > Interfaces.Unsigned_64 (Length)
               then
                  return Unsupported_Mapping;
               end if;

               for Mapping_Index in 0 .. Natural (Mapping_Count) - 1 loop
                  Entry_Offset :=
                    Start + Table_Offset (Mapping_Offset) + 4 + Table_Offset (Mapping_Index * 5);
                  Status := Read_U24_BE (View, Entry_Offset, Entry_Base);
                  if Results.Is_Success (Status) then
                     Status := Read_U16_BE (View, Entry_Offset + 3, Entry_Glyph);
                  end if;
                  if not Results.Is_Success (Status) then
                     return Unsupported_Mapping;
                  elsif Entry_Base = Base_Value then
                     if Entry_Glyph = 0 then
                        return Missing_Glyph;
                     end if;

                     Glyph := Glyph_ID (Entry_Glyph);
                     return Mapped;
                  end if;
               end loop;
            end if;

            if Default_Offset = 0 then
               return Missing_Glyph;
            elsif Default_Offset > Length - 4 then
               return Unsupported_Mapping;
            end if;

            Status :=
              Read_U32_BE
                   (View, Start + Table_Offset (Default_Offset), Range_Count);
            if not Results.Is_Success (Status) then
               return Unsupported_Mapping;
            elsif Interfaces.Unsigned_64 (Default_Offset)
              + 4
              + Interfaces.Unsigned_64 (Range_Count) * 4
              > Interfaces.Unsigned_64 (Length)
            then
               return Unsupported_Mapping;
            end if;

            for Range_Index in 0 .. Natural (Range_Count) - 1 loop
               Entry_Offset :=
                 Start + Table_Offset (Default_Offset) + 4 + Table_Offset (Range_Index * 4);
               Status := Read_U24_BE (View, Entry_Offset, Range_First);
               if Results.Is_Success (Status) then
                  Status := Read_Byte (View, Entry_Offset + 3, Additional_Count);
               end if;
               if not Results.Is_Success (Status) then
                  return Unsupported_Mapping;
               end if;

               Range_Last :=
                 Interfaces.Unsigned_64 (Range_First)
                 + Interfaces.Unsigned_64 (Additional_Count);
               if Interfaces.Unsigned_64 (Base_Value) >= Interfaces.Unsigned_64 (Range_First)
                 and then Interfaces.Unsigned_64 (Base_Value) <= Range_Last
               then
                  Default_Applies := True;
                  return Unsupported_Mapping;
               end if;
            end loop;

            return Missing_Glyph;
         end if;
      end loop;

      return Missing_Glyph;
   end Map_Cmap_Format_14;

   function Image (Status : Mapping_Status) return String is
   begin
      case Status is
         when Mapped =>
            return "mapped";
         when Missing_Glyph =>
            return "missing-glyph";
         when Font_Invalid =>
            return "font-invalid";
         when Unsupported_Mapping =>
            return "unsupported-mapping";
      end case;
   end Image;

   function Create (Source : Faces.Face) return Font is
   begin
      return Create (Source, 0);
   end Create;

   function Create
     (Source : Faces.Face;
      Index  : Face_Index) return Font
   is
   begin
      return
        (Source_Face => Source,
         Source_Index => Index,
         X_Scale => 0,
         Y_Scale => 0,
         Variations => Empty_Variations,
         Instance => No_Named_Instance,
         Service => null);
   end Create;

   function Is_Valid (Item : Font) return Boolean is
   begin
      return Faces.Is_Valid (Item.Source_Face);
   end Is_Valid;

   function Source_Face (Item : Font) return Faces.Face is
   begin
      return Item.Source_Face;
   end Source_Face;

   function Face_Number (Item : Font) return Face_Index is
   begin
      return Item.Source_Index;
   end Face_Number;

   function With_Scale
     (Item    : Font;
      X_Scale : Design_Units;
      Y_Scale : Design_Units) return Font
   is
   begin
      return
        (Source_Face => Item.Source_Face,
         Source_Index => Item.Source_Index,
         X_Scale => X_Scale,
         Y_Scale => Y_Scale,
         Variations => Item.Variations,
         Instance => Item.Instance,
         Service => Item.Service);
   end With_Scale;

   function X_Scale (Item : Font) return Design_Units is
   begin
      return Item.X_Scale;
   end X_Scale;

   function Y_Scale (Item : Font) return Design_Units is
   begin
      return Item.Y_Scale;
   end Y_Scale;

   function Empty_Variations return Variation_Set
      with SPARK_Mode
   is
   begin
      return (Entries => [others => <>], Total => 0);
   end Empty_Variations;

   function Include
     (Item       : Variation_Set;
      Tag        : Tags.Axis_Tag;
      Coordinate : Variation_Coordinate;
      Result     : out Variation_Set) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Checked (Item, Tag, Coordinate, Result, Status);
      return Status;
   end Include;

   procedure Include_Checked
     (Item       : Variation_Set;
      Tag        : Tags.Axis_Tag;
      Coordinate : Variation_Coordinate;
      Result     : out Variation_Set;
      Status     : out Results.Status)
      with SPARK_Mode
   is
   begin
      Result := Item;

      for Index in 1 .. Result.Total loop
         if Result.Entries (Index).Tag = Tag then
            Result.Entries (Index).Coordinate := Coordinate;
            Status := Results.Success;
            return;
         end if;
      end loop;

      if Result.Total = Max_Variation_Coordinates then
         Result := Empty_Variations;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Result.Total := Result.Total + 1;
      Result.Entries (Result.Total) := (Tag => Tag, Coordinate => Coordinate);
      Status := Results.Success;
   end Include_Checked;

   function Variation_Count (Item : Variation_Set) return Natural
      with SPARK_Mode
   is
   begin
      return Item.Total;
   end Variation_Count;

   function Variation_Tag
     (Item  : Variation_Set;
      Index : Positive) return Tags.Axis_Tag
      with SPARK_Mode
   is
   begin
      if Index > Item.Total then
         return [others => 0];
      end if;

      return Item.Entries (Index).Tag;
   end Variation_Tag;

   function Variation_Coordinate_At
     (Item  : Variation_Set;
      Index : Positive) return Variation_Coordinate
      with SPARK_Mode
   is
   begin
      if Index > Item.Total then
         return 0;
      end if;

      return Item.Entries (Index).Coordinate;
   end Variation_Coordinate_At;

   function With_Variations
     (Item       : Font;
      Variations : Variation_Set) return Font
   is
   begin
      return
        (Source_Face => Item.Source_Face,
         Source_Index => Item.Source_Index,
         X_Scale => Item.X_Scale,
         Y_Scale => Item.Y_Scale,
         Variations => Variations,
         Instance => Item.Instance,
         Service => Item.Service);
   end With_Variations;

   function With_Service
     (Item    : Font;
      Service : Font_Service_Access) return Font
   is
   begin
      return
        (Source_Face => Item.Source_Face,
         Source_Index => Item.Source_Index,
         X_Scale => Item.X_Scale,
         Y_Scale => Item.Y_Scale,
         Variations => Item.Variations,
         Instance => Item.Instance,
         Service => Service);
   end With_Service;

   function Has_Custom_Service (Item : Font) return Boolean is
   begin
      return Item.Service /= null;
   end Has_Custom_Service;

   function Variation_Count (Item : Font) return Natural is
   begin
      return Item.Variations.Total;
   end Variation_Count;

   function Variation_Tag
     (Item  : Font;
      Index : Positive) return Tags.Axis_Tag
   is
   begin
      return Variation_Tag (Item.Variations, Index);
   end Variation_Tag;

   function Variation_Coordinate_At
     (Item  : Font;
      Index : Positive) return Variation_Coordinate
   is
   begin
      return Variation_Coordinate_At (Item.Variations, Index);
   end Variation_Coordinate_At;

   function With_Named_Instance
     (Item     : Font;
      Instance : Named_Instance_ID) return Font
   is
   begin
      return
        (Source_Face => Item.Source_Face,
         Source_Index => Item.Source_Index,
         X_Scale => Item.X_Scale,
         Y_Scale => Item.Y_Scale,
         Variations => Item.Variations,
         Instance => Instance,
         Service => Item.Service);
   end With_Named_Instance;

   function Named_Instance (Item : Font) return Named_Instance_ID is
   begin
      return Item.Instance;
   end Named_Instance;

   function Has_Named_Instance (Item : Font) return Boolean is
   begin
      return Item.Instance /= No_Named_Instance;
   end Has_Named_Instance;

   function Units_Per_Em
     (Item  : Font;
      Units : out Natural) return Results.Status
   is
      Info : Faces.Table_Info;
      Head : Generated.OpenType_Head.Head_Table;
      Status : Results.Status;
   begin
      Units := 0;

      if not Is_Valid (Item) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Status := Faces.Find_Table (Item.Source_Face, Item.Source_Index, Head_Tag, Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Faces.Original_Length (Info) < 54 then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      declare
         Direct : Internal.Byte_Views.Byte_View;
         In_Place : constant Boolean := Faces.Direct_Table (Item.Source_Face, Info, Direct);
         Data : aliased Byte_Array :=
           [1 .. (if In_Place then 0 else Natural (Faces.Original_Length (Info))) => 0];
         View : constant Internal.Byte_Views.Byte_View :=
           (if In_Place then Direct else Internal.Byte_Views.Borrow (Data'Unchecked_Access));
      begin
         Status := (if In_Place then Results.Success else Reconstruct_Table (Item, Info, Data));
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         Status := Generated.OpenType_Head.Read (View, Head);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         Units := Generated.OpenType_Head.Units_Per_Em (Head);
         return Results.Success;
      end;
   end Units_Per_Em;

   function Glyph_Count
     (Item  : Font;
      Count : out Natural) return Results.Status
   is
      Info : Faces.Table_Info;
      Major : Natural;
      Minor : Natural;
      Status : Results.Status;
   begin
      Count := 0;

      if not Is_Valid (Item) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Status := Faces.Find_Table (Item.Source_Face, Item.Source_Index, Maxp_Tag, Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Faces.Original_Length (Info) < 6 then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      declare
         Direct : Internal.Byte_Views.Byte_View;
         In_Place : constant Boolean := Faces.Direct_Table (Item.Source_Face, Info, Direct);
         Data : aliased Byte_Array :=
           [1 .. (if In_Place then 0 else Natural (Faces.Original_Length (Info))) => 0];
         View : constant Internal.Byte_Views.Byte_View :=
           (if In_Place then Direct else Internal.Byte_Views.Borrow (Data'Unchecked_Access));
      begin
         Status := (if In_Place then Results.Success else Reconstruct_Table (Item, Info, Data));
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         Status := Read_U16_BE (View, 0, Major);
         if Results.Is_Success (Status) then
            Status := Read_U16_BE (View, 2, Minor);
         end if;
         if Results.Is_Success (Status) then
            Status := Read_U16_BE (View, 4, Count);
         end if;
         if not Results.Is_Success (Status) then
            Count := 0;
            return Status;
         elsif not ((Major = 0 and then Minor = 16#5000#) or else (Major = 1 and then Minor = 0)) then
            Count := 0;
            return Results.Failure (Errors.Malformed_Font);
         end if;

         return Results.Success;
      end;
   end Glyph_Count;

   function Horizontal_Advance
     (Item    : Font;
      Glyph   : Glyph_ID;
      Advance : out Design_Units) return Results.Status
   is
      use type Interfaces.Unsigned_64;

      Hhea_Info : Faces.Table_Info;
      Hmtx_Info : Faces.Table_Info;
      Metric_Count : Natural;
      Advance_Value : Natural;
      Glyph_Number : constant Interfaces.Unsigned_64 := Interfaces.Unsigned_64 (Glyph);
      Metric_Total : Interfaces.Unsigned_64;
      Metric_Offset : Interfaces.Unsigned_64;
      Required_Length : Interfaces.Unsigned_64;
      Status : Results.Status;
   begin
      Advance := 0;

      if not Is_Valid (Item) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Status := Validate_Glyph_When_Maxp_Present (Item, Glyph);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Faces.Find_Table (Item.Source_Face, Item.Source_Index, Hhea_Tag, Hhea_Info);
      if Results.Is_Success (Status) then
         Status := Faces.Find_Table (Item.Source_Face, Item.Source_Index, Hmtx_Tag, Hmtx_Info);
      end if;
      if not Results.Is_Success (Status) then
         return Status;
      elsif Faces.Original_Length (Hhea_Info) < 36 then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      declare
         Hhea_Direct : Internal.Byte_Views.Byte_View;
         Hhea_In_Place : constant Boolean := Faces.Direct_Table (Item.Source_Face, Hhea_Info, Hhea_Direct);
         Hhea_Data : aliased Byte_Array :=
           [1 .. (if Hhea_In_Place then 0 else Natural (Faces.Original_Length (Hhea_Info))) => 0];
         Hmtx_Direct : Internal.Byte_Views.Byte_View;
         Hmtx_In_Place : constant Boolean := Faces.Direct_Table (Item.Source_Face, Hmtx_Info, Hmtx_Direct);
         Hmtx_Data : aliased Byte_Array :=
           [1 .. (if Hmtx_In_Place then 0 else Natural (Faces.Original_Length (Hmtx_Info))) => 0];
         Hhea_View : constant Internal.Byte_Views.Byte_View :=
           (if Hhea_In_Place then Hhea_Direct else Internal.Byte_Views.Borrow (Hhea_Data'Unchecked_Access));
         Hmtx_View : constant Internal.Byte_Views.Byte_View :=
           (if Hmtx_In_Place then Hmtx_Direct else Internal.Byte_Views.Borrow (Hmtx_Data'Unchecked_Access));
      begin
         Status := (if Hhea_In_Place then Results.Success else Reconstruct_Table (Item, Hhea_Info, Hhea_Data));
         if Results.Is_Success (Status) then
            Status := (if Hmtx_In_Place then Results.Success else Reconstruct_Table (Item, Hmtx_Info, Hmtx_Data));
         end if;
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         Status := Read_U16_BE (Hhea_View, 34, Metric_Count);
         if not Results.Is_Success (Status) then
            return Status;
         elsif Metric_Count = 0 then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         Metric_Total := Interfaces.Unsigned_64 (Metric_Count);
         if Glyph_Number < Metric_Total then
            Metric_Offset := Glyph_Number * 4;
            Required_Length := Metric_Offset + 4;
         else
            Metric_Offset := (Metric_Total - 1) * 4;
            Required_Length :=
              Metric_Total * 4
              + (Glyph_Number - Metric_Total + 1) * 2;
         end if;

         if Required_Length > Interfaces.Unsigned_64 (Byte_Length (Hmtx_View)) then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         Status :=
           Read_U16_BE
             (View => Hmtx_View,
              Offset => Table_Offset (Metric_Offset),
              Value => Advance_Value);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         Advance := Design_Units (Advance_Value);
         return Results.Success;
      end;
   end Horizontal_Advance;

   function Vertical_Advance
     (Item    : Font;
      Glyph   : Glyph_ID;
      Advance : out Design_Units) return Results.Status
   is
      use type Interfaces.Unsigned_64;

      Vhea_Info : Faces.Table_Info;
      Vmtx_Info : Faces.Table_Info;
      Metric_Count : Natural;
      Advance_Value : Natural;
      Glyph_Number : constant Interfaces.Unsigned_64 := Interfaces.Unsigned_64 (Glyph);
      Metric_Total : Interfaces.Unsigned_64;
      Metric_Offset : Interfaces.Unsigned_64;
      Required_Length : Interfaces.Unsigned_64;
      Status : Results.Status;
   begin
      Advance := 0;

      if not Is_Valid (Item) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Status := Validate_Glyph_When_Maxp_Present (Item, Glyph);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Faces.Find_Table (Item.Source_Face, Item.Source_Index, Vhea_Tag, Vhea_Info);
      if Results.Is_Success (Status) then
         Status := Faces.Find_Table (Item.Source_Face, Item.Source_Index, Vmtx_Tag, Vmtx_Info);
      end if;
      if not Results.Is_Success (Status) then
         return Status;
      elsif Faces.Original_Length (Vhea_Info) < 36 then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      declare
         Vhea_Direct : Internal.Byte_Views.Byte_View;
         Vhea_In_Place : constant Boolean := Faces.Direct_Table (Item.Source_Face, Vhea_Info, Vhea_Direct);
         Vhea_Data : aliased Byte_Array :=
           [1 .. (if Vhea_In_Place then 0 else Natural (Faces.Original_Length (Vhea_Info))) => 0];
         Vmtx_Direct : Internal.Byte_Views.Byte_View;
         Vmtx_In_Place : constant Boolean := Faces.Direct_Table (Item.Source_Face, Vmtx_Info, Vmtx_Direct);
         Vmtx_Data : aliased Byte_Array :=
           [1 .. (if Vmtx_In_Place then 0 else Natural (Faces.Original_Length (Vmtx_Info))) => 0];
         Vhea_View : constant Internal.Byte_Views.Byte_View :=
           (if Vhea_In_Place then Vhea_Direct else Internal.Byte_Views.Borrow (Vhea_Data'Unchecked_Access));
         Vmtx_View : constant Internal.Byte_Views.Byte_View :=
           (if Vmtx_In_Place then Vmtx_Direct else Internal.Byte_Views.Borrow (Vmtx_Data'Unchecked_Access));
      begin
         Status := (if Vhea_In_Place then Results.Success else Reconstruct_Table (Item, Vhea_Info, Vhea_Data));
         if Results.Is_Success (Status) then
            Status := (if Vmtx_In_Place then Results.Success else Reconstruct_Table (Item, Vmtx_Info, Vmtx_Data));
         end if;
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         Status := Read_U16_BE (Vhea_View, 34, Metric_Count);
         if not Results.Is_Success (Status) then
            return Status;
         elsif Metric_Count = 0 then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         Metric_Total := Interfaces.Unsigned_64 (Metric_Count);
         if Glyph_Number < Metric_Total then
            Metric_Offset := Glyph_Number * 4;
            Required_Length := Metric_Offset + 4;
         else
            Metric_Offset := (Metric_Total - 1) * 4;
            Required_Length :=
              Metric_Total * 4
              + (Glyph_Number - Metric_Total + 1) * 2;
         end if;

         if Required_Length > Interfaces.Unsigned_64 (Byte_Length (Vmtx_View)) then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         Status :=
           Read_U16_BE
             (View => Vmtx_View,
              Offset => Table_Offset (Metric_Offset),
              Value => Advance_Value);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         Advance := Design_Units (Advance_Value);
         return Results.Success;
      end;
   end Vertical_Advance;

   function Horizontal_Origin
     (Item   : Font;
      Glyph  : Glyph_ID;
      Origin : out Design_Units) return Results.Status
   is
      Status : Results.Status;
   begin
      Origin := 0;

      if not Is_Valid (Item) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Status := Validate_Glyph_When_Maxp_Present (Item, Glyph);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      return Results.Success;
   end Horizontal_Origin;

   function Vertical_Origin
     (Item   : Font;
      Glyph  : Glyph_ID;
      Origin : out Design_Units) return Results.Status
   is
      use type Interfaces.Unsigned_64;

      VORG_Info : Faces.Table_Info;
      Major : Natural;
      Minor : Natural;
      Default_Origin : Integer;
      Record_Count : Natural;
      Record_Offset : Interfaces.Unsigned_64;
      Record_Glyph : Natural;
      Record_Origin : Integer;
      Glyph_Number : constant Interfaces.Unsigned_64 := Interfaces.Unsigned_64 (Glyph);
      Status : Results.Status;
   begin
      Origin := 0;

      if not Is_Valid (Item) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Status := Validate_Glyph_When_Maxp_Present (Item, Glyph);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Faces.Find_Table (Item.Source_Face, Item.Source_Index, VORG_Tag, VORG_Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Faces.Original_Length (VORG_Info) < 8 then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      declare
         VORG_Direct : Internal.Byte_Views.Byte_View;
         VORG_In_Place : constant Boolean := Faces.Direct_Table (Item.Source_Face, VORG_Info, VORG_Direct);
         VORG_Data : aliased Byte_Array :=
           [1 .. (if VORG_In_Place then 0 else Natural (Faces.Original_Length (VORG_Info))) => 0];
         VORG_View : constant Internal.Byte_Views.Byte_View :=
           (if VORG_In_Place then VORG_Direct else Internal.Byte_Views.Borrow (VORG_Data'Unchecked_Access));
      begin
         Status := (if VORG_In_Place then Results.Success else Reconstruct_Table (Item, VORG_Info, VORG_Data));
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         Status := Read_U16_BE (VORG_View, 0, Major);
         if Results.Is_Success (Status) then
            Status := Read_U16_BE (VORG_View, 2, Minor);
         end if;
         if Results.Is_Success (Status) then
            Status := Read_I16_BE (VORG_View, 4, Default_Origin);
         end if;
         if Results.Is_Success (Status) then
            Status := Read_U16_BE (VORG_View, 6, Record_Count);
         end if;
         if not Results.Is_Success (Status) then
            return Status;
         elsif Major /= 1 or else Minor /= 0 then
            return Results.Failure (Errors.Malformed_Font);
         elsif Interfaces.Unsigned_64 (8) + Interfaces.Unsigned_64 (Record_Count) * 4
           > Interfaces.Unsigned_64 (Byte_Length (VORG_View))
         then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         if Record_Count > 0 then
            for Index in 0 .. Record_Count - 1 loop
               Record_Offset := Interfaces.Unsigned_64 (8) + Interfaces.Unsigned_64 (Index) * 4;
               Status := Read_U16_BE (VORG_View, Table_Offset (Record_Offset), Record_Glyph);
               if Results.Is_Success (Status) then
                  Status := Read_I16_BE (VORG_View, Table_Offset (Record_Offset + 2), Record_Origin);
               end if;
               if not Results.Is_Success (Status) then
                  return Status;
               elsif Interfaces.Unsigned_64 (Record_Glyph) = Glyph_Number then
                  Origin := Design_Units (Record_Origin);
                  return Results.Success;
               end if;
            end loop;
         end if;
      end;

      Origin := Design_Units (Default_Origin);
      return Results.Success;
   end Vertical_Origin;

   function Glyph_Extents
     (Item    : Font;
      Glyph   : Glyph_ID;
      Metrics : out OpenType.Metrics.Metric_Record) return Results.Status
   is
      use type Interfaces.Unsigned_64;

      Loca_Info : Faces.Table_Info;
      Glyf_Info : Faces.Table_Info;
      Loc_Format : Integer;
      Short_Start : Natural;
      Short_End : Natural;
      Long_Start : Interfaces.Unsigned_32;
      Long_End : Interfaces.Unsigned_32;
      Glyph_Number : constant Interfaces.Unsigned_64 := Interfaces.Unsigned_64 (Glyph);
      Loca_Entry_Offset : Interfaces.Unsigned_64;
      Glyph_Start : Interfaces.Unsigned_64;
      Glyph_End : Interfaces.Unsigned_64;
      X_Min : Integer;
      Y_Min : Integer;
      X_Max : Integer;
      Y_Max : Integer;
      Status : Results.Status;
   begin
      Metrics := OpenType.Metrics.Zero;

      if not Is_Valid (Item) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Status := Validate_Glyph_When_Maxp_Present (Item, Glyph);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Read_Head_Loc_Format (Item, Loc_Format);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Faces.Find_Table (Item.Source_Face, Item.Source_Index, Loca_Tag, Loca_Info);
      if Results.Is_Success (Status) then
         Status := Faces.Find_Table (Item.Source_Face, Item.Source_Index, Glyf_Tag, Glyf_Info);
      end if;
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      declare
         Loca_Direct : Internal.Byte_Views.Byte_View;
         Loca_In_Place : constant Boolean := Faces.Direct_Table (Item.Source_Face, Loca_Info, Loca_Direct);
         Loca_Data : aliased Byte_Array :=
           [1 .. (if Loca_In_Place then 0 else Natural (Faces.Original_Length (Loca_Info))) => 0];
         Glyf_Direct : Internal.Byte_Views.Byte_View;
         Glyf_In_Place : constant Boolean := Faces.Direct_Table (Item.Source_Face, Glyf_Info, Glyf_Direct);
         Glyf_Data : aliased Byte_Array :=
           [1 .. (if Glyf_In_Place then 0 else Natural (Faces.Original_Length (Glyf_Info))) => 0];
         Loca_View : constant Internal.Byte_Views.Byte_View :=
           (if Loca_In_Place then Loca_Direct else Internal.Byte_Views.Borrow (Loca_Data'Unchecked_Access));
         Glyf_View : constant Internal.Byte_Views.Byte_View :=
           (if Glyf_In_Place then Glyf_Direct else Internal.Byte_Views.Borrow (Glyf_Data'Unchecked_Access));
      begin
         Status := (if Loca_In_Place then Results.Success else Reconstruct_Table (Item, Loca_Info, Loca_Data));
         if Results.Is_Success (Status) then
            Status := (if Glyf_In_Place then Results.Success else Reconstruct_Table (Item, Glyf_Info, Glyf_Data));
         end if;
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         if Loc_Format = 0 then
            Loca_Entry_Offset := Glyph_Number * 2;
            if Loca_Entry_Offset + 4 > Interfaces.Unsigned_64 (Byte_Length (Loca_View)) then
               return Results.Failure (Errors.Malformed_Font);
            end if;

            Status := Read_U16_BE (Loca_View, Table_Offset (Loca_Entry_Offset), Short_Start);
            if Results.Is_Success (Status) then
               Status := Read_U16_BE (Loca_View, Table_Offset (Loca_Entry_Offset + 2), Short_End);
            end if;
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Glyph_Start := Interfaces.Unsigned_64 (Short_Start) * 2;
            Glyph_End := Interfaces.Unsigned_64 (Short_End) * 2;
         else
            Loca_Entry_Offset := Glyph_Number * 4;
            if Loca_Entry_Offset + 8 > Interfaces.Unsigned_64 (Byte_Length (Loca_View)) then
               return Results.Failure (Errors.Malformed_Font);
            end if;

            Status := Read_U32_BE (Loca_View, Table_Offset (Loca_Entry_Offset), Long_Start);
            if Results.Is_Success (Status) then
               Status := Read_U32_BE (Loca_View, Table_Offset (Loca_Entry_Offset + 4), Long_End);
            end if;
            if not Results.Is_Success (Status) then
               return Status;
            end if;

            Glyph_Start := Interfaces.Unsigned_64 (Long_Start);
            Glyph_End := Interfaces.Unsigned_64 (Long_End);
         end if;

         if Glyph_Start > Glyph_End
           or else Glyph_End > Interfaces.Unsigned_64 (Byte_Length (Glyf_View))
         then
            return Results.Failure (Errors.Malformed_Font);
         elsif Glyph_Start = Glyph_End then
            return Results.Success;
         elsif Glyph_End - Glyph_Start < 10 then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         Status := Read_I16_BE (Glyf_View, Table_Offset (Glyph_Start + 2), X_Min);
         if Results.Is_Success (Status) then
            Status := Read_I16_BE (Glyf_View, Table_Offset (Glyph_Start + 4), Y_Min);
         end if;
         if Results.Is_Success (Status) then
            Status := Read_I16_BE (Glyf_View, Table_Offset (Glyph_Start + 6), X_Max);
         end if;
         if Results.Is_Success (Status) then
            Status := Read_I16_BE (Glyf_View, Table_Offset (Glyph_Start + 8), Y_Max);
         end if;
         if not Results.Is_Success (Status) then
            return Status;
         elsif X_Max < X_Min or else Y_Max < Y_Min then
            return Results.Failure (Errors.Malformed_Font);
         end if;
      end;

      Metrics :=
        (X_Advance => 0,
         Y_Advance => 0,
         X_Origin => 0,
         Y_Origin => 0,
         X_Bearing => Design_Units (X_Min),
         Y_Bearing => Design_Units (Y_Max),
         Width => Design_Units (X_Max - X_Min),
         Height => Design_Units (Y_Max - Y_Min));
      return Results.Success;
   end Glyph_Extents;

   function Glyph_Metrics
     (Item    : Font;
      Glyph   : Glyph_ID;
      Metrics : out OpenType.Metrics.Metric_Record) return Results.Status
   is
      Status : Results.Status;
      Advance : Design_Units;
      Origin : Design_Units;
      Extents : OpenType.Metrics.Metric_Record;
   begin
      Metrics := OpenType.Metrics.Zero;

      if not Is_Valid (Item) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Status := Validate_Glyph_When_Maxp_Present (Item, Glyph);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Horizontal_Origin (Item, Glyph, Origin);
      if not Results.Is_Success (Status) then
         return Status;
      end if;
      Metrics.X_Origin := Origin;

      if Faces.Contains_Table (Item.Source_Face, Item.Source_Index, Hhea_Tag)
        or else Faces.Contains_Table (Item.Source_Face, Item.Source_Index, Hmtx_Tag)
      then
         Status := Horizontal_Advance (Item, Glyph, Advance);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         Metrics.X_Advance := Advance;
      end if;

      if Faces.Contains_Table (Item.Source_Face, Item.Source_Index, Vhea_Tag)
        or else Faces.Contains_Table (Item.Source_Face, Item.Source_Index, Vmtx_Tag)
      then
         Status := Vertical_Advance (Item, Glyph, Advance);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         Metrics.Y_Advance := Advance;
      end if;

      if Faces.Contains_Table (Item.Source_Face, Item.Source_Index, VORG_Tag) then
         Status := Vertical_Origin (Item, Glyph, Origin);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         Metrics.Y_Origin := Origin;
      end if;

      if Faces.Contains_Table (Item.Source_Face, Item.Source_Index, Head_Tag)
        and then Faces.Contains_Table (Item.Source_Face, Item.Source_Index, Loca_Tag)
        and then Faces.Contains_Table (Item.Source_Face, Item.Source_Index, Glyf_Tag)
      then
         Status := Glyph_Extents (Item, Glyph, Extents);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         Metrics.X_Bearing := Extents.X_Bearing;
         Metrics.Y_Bearing := Extents.Y_Bearing;
         Metrics.Width := Extents.Width;
         Metrics.Height := Extents.Height;
      end if;

      return Results.Success;
   end Glyph_Metrics;

   function Glyph_Name
     (Item    : Font;
      Glyph   : Glyph_ID;
      Output  : in out String;
      Written : out Natural) return Results.Status
   is
      use type Interfaces.Unsigned_64;

      Post_Info : Faces.Table_Info;
      Format : Interfaces.Unsigned_32;
      Glyph_Count : Natural;
      Name_Index : Natural;
      Custom_Target : Natural;
      Custom_Index : Natural := 0;
      Cursor : Interfaces.Unsigned_64;
      Length : Byte;
      Byte_Value : Byte;
      Standard_Index : Integer;
      Glyph_Number : constant Interfaces.Unsigned_64 := Interfaces.Unsigned_64 (Glyph);
      Status : Results.Status;
   begin
      Written := 0;

      if not Is_Valid (Item) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Status := Validate_Glyph_When_Maxp_Present (Item, Glyph);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Faces.Find_Table (Item.Source_Face, Item.Source_Index, Post_Tag, Post_Info);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Faces.Original_Length (Post_Info) < 32 then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      declare
         Post_Direct : Internal.Byte_Views.Byte_View;
         Post_In_Place : constant Boolean := Faces.Direct_Table (Item.Source_Face, Post_Info, Post_Direct);
         Post_Data : aliased Byte_Array :=
           [1 .. (if Post_In_Place then 0 else Natural (Faces.Original_Length (Post_Info))) => 0];
         Post_View : constant Internal.Byte_Views.Byte_View :=
           (if Post_In_Place then Post_Direct else Internal.Byte_Views.Borrow (Post_Data'Unchecked_Access));
      begin
         Status := (if Post_In_Place then Results.Success else Reconstruct_Table (Item, Post_Info, Post_Data));
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         Status := Read_U32_BE (Post_View, 0, Format);
         if not Results.Is_Success (Status) then
            return Status;
         elsif Format = 16#0001_0000# then
            if Glyph_Number > 257 then
               return Results.Failure (Errors.Malformed_Font);
            end if;

            return Standard_Glyph_Name (Natural (Glyph), Output, Written);
         elsif Format = 16#0002_5000# then
            if Faces.Original_Length (Post_Info) < 34 then
               return Results.Failure (Errors.Malformed_Font);
            end if;

            Status := Read_U16_BE (Post_View, 32, Glyph_Count);
            if not Results.Is_Success (Status) then
               return Status;
            elsif Glyph_Number >= Interfaces.Unsigned_64 (Glyph_Count) then
               return Results.Failure (Errors.Malformed_Font);
            elsif Interfaces.Unsigned_64 (34) + Interfaces.Unsigned_64 (Glyph_Count)
              > Interfaces.Unsigned_64 (Byte_Length (Post_View))
            then
               return Results.Failure (Errors.Malformed_Font);
            end if;

            Status :=
              Read_Byte
                (View => Post_View,
                 Offset => Table_Offset (Interfaces.Unsigned_64 (34) + Glyph_Number),
                 Value => Byte_Value);
            if not Results.Is_Success (Status) then
               return Status;
            elsif Byte_Value < 128 then
               Standard_Index := Integer (Glyph) + Integer (Byte_Value);
            else
               Standard_Index := Integer (Glyph) + Integer (Byte_Value) - 256;
            end if;

            if Standard_Index < 0 or else Standard_Index > 257 then
               return Results.Failure (Errors.Malformed_Font);
            end if;

            return Standard_Glyph_Name (Natural (Standard_Index), Output, Written);
         elsif Format /= 16#0002_0000# then
            return Results.Failure (Errors.Unsupported_Format);
         elsif Faces.Original_Length (Post_Info) < 34 then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         Status := Read_U16_BE (Post_View, 32, Glyph_Count);
         if not Results.Is_Success (Status) then
            return Status;
         elsif Glyph_Number >= Interfaces.Unsigned_64 (Glyph_Count) then
            return Results.Failure (Errors.Malformed_Font);
         elsif Interfaces.Unsigned_64 (34) + Interfaces.Unsigned_64 (Glyph_Count) * 2
           > Interfaces.Unsigned_64 (Byte_Length (Post_View))
         then
            return Results.Failure (Errors.Malformed_Font);
         end if;

         Status :=
           Read_U16_BE
             (View => Post_View,
              Offset => Table_Offset (Interfaces.Unsigned_64 (34) + Glyph_Number * 2),
              Value => Name_Index);
         if not Results.Is_Success (Status) then
            return Status;
         elsif Name_Index <= 257 then
            return Standard_Glyph_Name (Name_Index, Output, Written);
         end if;

         Custom_Target := Name_Index - 258;
         Cursor := Interfaces.Unsigned_64 (34) + Interfaces.Unsigned_64 (Glyph_Count) * 2;
         loop
            if Cursor >= Interfaces.Unsigned_64 (Byte_Length (Post_View)) then
               return Results.Failure (Errors.Malformed_Font);
            end if;

            Status := Read_Byte (Post_View, Table_Offset (Cursor), Length);
            if not Results.Is_Success (Status) then
               return Status;
            elsif Length > 63 then
               return Results.Failure (Errors.Malformed_Font);
            elsif Cursor + 1 + Interfaces.Unsigned_64 (Length)
              > Interfaces.Unsigned_64 (Byte_Length (Post_View))
            then
               return Results.Failure (Errors.Malformed_Font);
            end if;

            if Custom_Index = Custom_Target then
               for Offset in 1 .. Natural (Length) loop
                  Status :=
                    Read_Byte
                      (Post_View, Table_Offset (Cursor + Interfaces.Unsigned_64 (Offset)), Byte_Value);
                  if not Results.Is_Success (Status) then
                     Written := 0;
                     return Status;
                  elsif not Valid_Post_Name_Byte (Byte_Value) then
                     return Results.Failure (Errors.Malformed_Font);
                  end if;
               end loop;

               if Output'Length < Natural (Length) then
                  return Results.Failure (Errors.Capacity_Exceeded);
               end if;

               for Offset in 1 .. Natural (Length) loop
                  Status :=
                    Read_Byte
                      (Post_View, Table_Offset (Cursor + Interfaces.Unsigned_64 (Offset)), Byte_Value);
                  if not Results.Is_Success (Status) then
                     Written := 0;
                     return Status;
                  end if;

                  Output (Output'First + Offset - 1) := Character'Val (Byte_Value);
               end loop;

               Written := Natural (Length);
               return Results.Success;
            end if;

            Custom_Index := Custom_Index + 1;
            Cursor := Cursor + 1 + Interfaces.Unsigned_64 (Length);
         end loop;
      end;
   end Glyph_Name;

   function Map_Nominal_Glyph
     (Item  : Font;
      Value : Code_Point;
      Glyph : out Glyph_ID) return Mapping_Status
   is
      Info : Faces.Table_Info;
      Table_Count : Natural;
      Platform_ID : Natural;
      Encoding_ID : Natural;
      Subtable_Offset : Interfaces.Unsigned_32;
      Status : Results.Status;
      Mapping : Mapping_Status;
      Saw_Missing : Boolean := False;
   begin
      Glyph := 0;

      if not Is_Valid (Item) then
         return Font_Invalid;
      end if;

      if Item.Service /= null then
         return Nominal_Glyph (Item.Service.all, Value, Glyph);
      end if;

      Status := Faces.Find_Table (Item.Source_Face, Item.Source_Index, Cmap_Tag, Info);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      end if;

      declare
         --  A plain face's cmap is read in place: looking up each character
         --  no longer copies the whole table, which for a CJK face is large.
         Direct : Internal.Byte_Views.Byte_View;
         In_Place : constant Boolean := Faces.Direct_Table (Item.Source_Face, Info, Direct);
         Data : aliased Byte_Array := [1 .. (if In_Place then 0 else Natural (Faces.Original_Length (Info))) => 0];
         View : constant Internal.Byte_Views.Byte_View :=
           (if In_Place then Direct else Internal.Byte_Views.Borrow (Data'Unchecked_Access));
         Written : Natural := 0;
      begin
         if not In_Place then
            Status := Faces.Reconstruct_Table_Data (Item.Source_Face, Info, Data, Written);
         end if;
         if not In_Place and then (not Results.Is_Success (Status) or else Written /= Data'Length) then
            return Unsupported_Mapping;
         elsif Byte_Length (View) < 12 then
            return Unsupported_Mapping;
         end if;

         Status := Read_U16_BE (View, 2, Table_Count);
         if not Results.Is_Success (Status) then
            return Unsupported_Mapping;
         elsif Table_Count = 0
           or else Byte_Count (4 + Table_Count * 8) > Byte_Count (Byte_Length (View))
         then
            return Unsupported_Mapping;
         end if;

         for Index in 0 .. Table_Count - 1 loop
            declare
               Record_Offset : constant Table_Offset := Table_Offset (4 + Index * 8);
            begin
               if Table_Length (Record_Offset + 8) <= Byte_Length (View) then
                  Status := Read_U16_BE (View, Record_Offset, Platform_ID);
                  if Results.Is_Success (Status) then
                     Status := Read_U16_BE (View, Record_Offset + 2, Encoding_ID);
                  end if;
                  if Results.Is_Success (Status) then
                     Status := Read_U32_BE (View, Record_Offset + 4, Subtable_Offset);
                  end if;

                  if Results.Is_Success (Status)
                    and then
                      ((Platform_ID = 0)
                       or else (Platform_ID = 1 and then Encoding_ID = 0)
                       or else (Platform_ID = 3 and then Encoding_ID in 0 .. 1)
                       or else (Platform_ID = 3 and then Encoding_ID = 10))
                  then
                     Mapping :=
                       Map_Cmap_Format_0
                         (View => View,
                          Start => Table_Offset (Subtable_Offset),
                          Value => Value,
                          Glyph => Glyph);
                     if Mapping = Unsupported_Mapping then
                        Mapping :=
                          Map_Cmap_Format_4
                            (View => View,
                             Start => Table_Offset (Subtable_Offset),
                             Value => Value,
                             Glyph => Glyph);
                     end if;
                     if Mapping = Unsupported_Mapping then
                        Mapping :=
                          Map_Cmap_Format_2
                            (View => View,
                             Start => Table_Offset (Subtable_Offset),
                             Value => Value,
                             Glyph => Glyph);
                     end if;
                     if Mapping = Unsupported_Mapping then
                        Mapping :=
                          Map_Cmap_Format_12
                            (View => View,
                             Start => Table_Offset (Subtable_Offset),
                             Value => Value,
                             Glyph => Glyph);
                     end if;
                     if Mapping = Unsupported_Mapping then
                        Mapping :=
                          Map_Cmap_Format_6
                            (View => View,
                             Start => Table_Offset (Subtable_Offset),
                             Value => Value,
                             Glyph => Glyph);
                     end if;
                     if Mapping = Unsupported_Mapping then
                        Mapping :=
                          Map_Cmap_Format_10
                            (View => View,
                             Start => Table_Offset (Subtable_Offset),
                             Value => Value,
                             Glyph => Glyph);
                     end if;
                     if Mapping = Unsupported_Mapping then
                        Mapping :=
                          Map_Cmap_Format_8
                            (View => View,
                             Start => Table_Offset (Subtable_Offset),
                             Value => Value,
                             Glyph => Glyph);
                     end if;
                     if Mapping = Unsupported_Mapping then
                        Mapping :=
                          Map_Cmap_Format_13
                            (View => View,
                             Start => Table_Offset (Subtable_Offset),
                             Value => Value,
                             Glyph => Glyph);
                     end if;
                     if Mapping = Mapped then
                        return Mapping;
                     elsif Mapping = Missing_Glyph then
                        Saw_Missing := True;
                     end if;
                  end if;
               end if;
            end;
         end loop;
      end;

      Glyph := 0;
      if Saw_Missing then
         return Missing_Glyph;
      end if;

      return Unsupported_Mapping;
   end Map_Nominal_Glyph;

   function Map_Variation_Glyph
     (Item     : Font;
      Base     : Code_Point;
      Selector : Code_Point;
      Glyph    : out Glyph_ID) return Mapping_Status
   is
      Info : Faces.Table_Info;
      Table_Count : Natural;
      Subtable_Offset : Interfaces.Unsigned_32;
      Status : Results.Status;
      Mapping : Mapping_Status;
      Default_Applies : Boolean;
   begin
      Glyph := 0;

      if not Is_Valid (Item) then
         return Font_Invalid;
      end if;

      Status := Faces.Find_Table (Item.Source_Face, Item.Source_Index, Cmap_Tag, Info);
      if not Results.Is_Success (Status) then
         return Unsupported_Mapping;
      end if;

      declare
         --  A plain face's cmap is read in place: looking up each character
         --  no longer copies the whole table, which for a CJK face is large.
         Direct : Internal.Byte_Views.Byte_View;
         In_Place : constant Boolean := Faces.Direct_Table (Item.Source_Face, Info, Direct);
         Data : aliased Byte_Array := [1 .. (if In_Place then 0 else Natural (Faces.Original_Length (Info))) => 0];
         View : constant Internal.Byte_Views.Byte_View :=
           (if In_Place then Direct else Internal.Byte_Views.Borrow (Data'Unchecked_Access));
         Written : Natural := 0;
      begin
         if not In_Place then
            Status := Faces.Reconstruct_Table_Data (Item.Source_Face, Info, Data, Written);
         end if;
         if not In_Place and then (not Results.Is_Success (Status) or else Written /= Data'Length) then
            return Unsupported_Mapping;
         elsif Byte_Length (View) < 12 then
            return Unsupported_Mapping;
         end if;

         Status := Read_U16_BE (View, 2, Table_Count);
         if not Results.Is_Success (Status) then
            return Unsupported_Mapping;
         elsif Table_Count = 0
           or else Byte_Count (4 + Table_Count * 8) > Byte_Count (Byte_Length (View))
         then
            return Unsupported_Mapping;
         end if;

         for Index in 0 .. Table_Count - 1 loop
            declare
               Record_Offset : constant Table_Offset := Table_Offset (4 + Index * 8);
            begin
               Status := Read_U32_BE (View, Record_Offset + 4, Subtable_Offset);
               if Results.Is_Success (Status) then
                  Mapping :=
                    Map_Cmap_Format_14
                      (View => View,
                       Start => Table_Offset (Subtable_Offset),
                       Base => Base,
                       Selector => Selector,
                       Glyph => Glyph,
                       Default_Applies => Default_Applies);
                  if Mapping /= Unsupported_Mapping then
                     return Mapping;
                  elsif Default_Applies then
                     return Map_Nominal_Glyph (Item, Base, Glyph);
                  end if;
               end if;
            end;
         end loop;
      end;

      return Unsupported_Mapping;
   end Map_Variation_Glyph;

end Shaping.Fonts;
