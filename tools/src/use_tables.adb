with Ada.Command_Line;
with Ada.Containers.Indefinite_Hashed_Maps;
with Ada.Containers.Indefinite_Ordered_Maps;
with Ada.Containers.Indefinite_Vectors;
with Ada.Strings.Fixed;
with Ada.Strings.Hash;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;
with Ada.Text_IO;

--  use_tables UCD_DIRECTORY OUTPUT [--check]: generate
--  src/shaping-universal_data.ads, the Universal Shaping Engine's tables,
--  from a Unicode Character Database directory. HarfBuzz 8.3.0 derives its
--  USE table from Unicode 15.1, so that is the version to give it for
--  HarfBuzz's behaviour. The categories follow HarfBuzz's gen-use-table.py
--  with the Microsoft overrides of its ms-use directory, which are carried
--  here. With --check, the file is compared instead of written, and the
--  exit status says whether it is current.
procedure Use_Tables is
   subtype Code is Natural range 0 .. 16#10FFFF#;

   package String_Vectors is new Ada.Containers.Indefinite_Vectors (Positive, String);
   package Name_Maps is new Ada.Containers.Indefinite_Hashed_Maps (String, Positive, Ada.Strings.Hash, "=");
   package Decomposition_Maps is new Ada.Containers.Indefinite_Ordered_Maps (Code, String);

   --  A property of every code point: 0 for none, else an index in Names.
   type Property is array (Code) of Natural;
   type Property_Access is access Property;
   type Flags is array (Code) of Boolean;
   type Flags_Access is access Flags;

   Names : String_Vectors.Vector;
   Ids : Name_Maps.Map;

   function "+" (S : String) return Unbounded_String renames To_Unbounded_String;

   type Override is record
      First, Last : Code;
      Value : Unbounded_String;
   end record;
   type Override_Array is array (Positive range <>) of Override;
   type Script is record
      Name : Unbounded_String;
      Tag : String (1 .. 4);
      Joins : Boolean;
   end record;
   type Script_Array is array (Positive range <>) of Script;

   --  The data lines of HarfBuzz 8.3.0's src/ms-use/IndicSyllabicCategory-Additional.txt
   --  and IndicPositionalCategory-Additional.txt (MIT licence), which override the
   --  Unicode values as its gen-use-table.py does.
   Syllabic_Overrides : constant Override_Array :=
     [(16#193A#, 16#193A#, +"Bindu"),
      (16#AA29#, 16#AA29#, +"Bindu"),
      (16#10A0D#, 16#10A0D#, +"Bindu"),
      (16#19C1#, 16#19C7#, +"Consonant"),
      (16#25CC#, 16#25CC#, +"Consonant"),
      (16#0F7F#, 16#0F7F#, +"Consonant_Dead"),
      (16#1C36#, 16#1C36#, +"Consonant_Final_Modifier"),
      (16#11134#, 16#11134#, +"Gemination_Mark"),
      (16#0F71#, 16#0F71#, +"Nukta"),
      (16#1BF2#, 16#1BF3#, +"Nukta"),
      (16#1A7B#, 16#1A7C#, +"Tone_Mark"),
      (16#1A7F#, 16#1A7F#, +"Tone_Mark"),
      (16#AAB1#, 16#AAB1#, +"Vowel_Independent"),
      (16#AABA#, 16#AABA#, +"Vowel_Independent"),
      (16#AABD#, 16#AABD#, +"Vowel_Independent"),
      (16#0800#, 16#0815#, +"Consonant"),
      (16#0840#, 16#0858#, +"Consonant"),
      (16#0F00#, 16#0F01#, +"Consonant"),
      (16#0F04#, 16#0F06#, +"Consonant"),
      (16#1800#, 16#1800#, +"Consonant"),
      (16#1807#, 16#1807#, +"Consonant"),
      (16#180A#, 16#180A#, +"Consonant"),
      (16#1820#, 16#1878#, +"Consonant"),
      (16#1843#, 16#1843#, +"Consonant"),
      (16#2D30#, 16#2D67#, +"Consonant"),
      (16#2D6F#, 16#2D6F#, +"Consonant"),
      (16#10570#, 16#1057A#, +"Consonant"),
      (16#1057C#, 16#1058A#, +"Consonant"),
      (16#1058C#, 16#10592#, +"Consonant"),
      (16#10594#, 16#10595#, +"Consonant"),
      (16#10597#, 16#105A1#, +"Consonant"),
      (16#105A3#, 16#105B1#, +"Consonant"),
      (16#105B3#, 16#105B9#, +"Consonant"),
      (16#105BB#, 16#105BC#, +"Consonant"),
      (16#10AC0#, 16#10AC7#, +"Consonant"),
      (16#10AC9#, 16#10AE4#, +"Consonant"),
      (16#10D00#, 16#10D23#, +"Consonant"),
      (16#10E80#, 16#10EA9#, +"Consonant"),
      (16#10EB0#, 16#10EB1#, +"Consonant"),
      (16#10F30#, 16#10F45#, +"Consonant"),
      (16#10F70#, 16#10F81#, +"Consonant"),
      (16#111DA#, 16#111DA#, +"Consonant"),
      (16#16B00#, 16#16B2F#, +"Consonant"),
      (16#16F00#, 16#16F4A#, +"Consonant"),
      (16#16FE4#, 16#16FE4#, +"Consonant"),
      (16#18B00#, 16#18CD5#, +"Consonant"),
      (16#1BC00#, 16#1BC6A#, +"Consonant"),
      (16#1BC70#, 16#1BC7C#, +"Consonant"),
      (16#1BC80#, 16#1BC88#, +"Consonant"),
      (16#1BC90#, 16#1BC99#, +"Consonant"),
      (16#1E100#, 16#1E12C#, +"Consonant"),
      (16#1E137#, 16#1E13D#, +"Consonant"),
      (16#1E14E#, 16#1E14E#, +"Consonant"),
      (16#1E14F#, 16#1E14F#, +"Consonant"),
      (16#1E290#, 16#1E2AD#, +"Consonant"),
      (16#1E2C0#, 16#1E2EB#, +"Consonant"),
      (16#1E4D0#, 16#1E4EA#, +"Consonant"),
      (16#1E4EB#, 16#1E4EB#, +"Consonant"),
      (16#1E900#, 16#1E921#, +"Consonant"),
      (16#1E922#, 16#1E943#, +"Consonant"),
      (16#1E94B#, 16#1E94B#, +"Consonant"),
      (16#1880#, 16#1884#, +"Consonant_Placeholder"),
      (16#10D27#, 16#10D27#, +"Gemination_Mark"),
      (16#FE00#, 16#FE0F#, +"Modifying_Letter"),
      (16#16F50#, 16#16F50#, +"Modifying_Letter"),
      (16#0859#, 16#085B#, +"Nukta"),
      (16#0F39#, 16#0F39#, +"Nukta"),
      (16#1885#, 16#1886#, +"Nukta"),
      (16#18A9#, 16#18A9#, +"Nukta"),
      (16#10AE5#, 16#10AE6#, +"Nukta"),
      (16#16F4F#, 16#16F4F#, +"Nukta"),
      (16#1BC9D#, 16#1BC9E#, +"Nukta"),
      (16#1E944#, 16#1E94A#, +"Nukta"),
      (16#10F82#, 16#10F85#, +"Nukta"),
      (16#10D30#, 16#10D39#, +"Number"),
      (16#10F51#, 16#10F54#, +"Number"),
      (16#16AC0#, 16#16AC9#, +"Number"),
      (16#1E140#, 16#1E149#, +"Number"),
      (16#1E2F0#, 16#1E2F9#, +"Number"),
      (16#1E4F0#, 16#1E4F9#, +"Number"),
      (16#1E950#, 16#1E959#, +"Number"),
      (16#07EB#, 16#07F3#, +"Tone_Mark"),
      (16#07FD#, 16#07FD#, +"Tone_Mark"),
      (16#0F86#, 16#0F87#, +"Tone_Mark"),
      (16#17CF#, 16#17CF#, +"Tone_Mark"),
      (16#10D24#, 16#10D26#, +"Tone_Mark"),
      (16#10F46#, 16#10F50#, +"Tone_Mark"),
      (16#16B30#, 16#16B36#, +"Tone_Mark"),
      (16#16F8F#, 16#16F92#, +"Tone_Mark"),
      (16#1E130#, 16#1E136#, +"Tone_Mark"),
      (16#1E2AE#, 16#1E2AE#, +"Tone_Mark"),
      (16#1E2EC#, 16#1E2EF#, +"Tone_Mark"),
      (16#2D7F#, 16#2D7F#, +"Virama"),
      (16#0B55#, 16#0B55#, +"Vowel_Dependent"),
      (16#10EAB#, 16#10EAC#, +"Vowel_Dependent"),
      (16#16F51#, 16#16F87#, +"Vowel_Dependent"),
      (16#1E4EC#, 16#1E4EF#, +"Vowel_Dependent"),
      (16#1CF8#, 16#1CF9#, +"Cantillation_Mark"),
      (16#1B6B#, 16#1B73#, +"Symbol_Modifier"),
      (16#13000#, 16#1342F#, +"Hieroglyph"),
      (16#1343C#, 16#1343F#, +"Hieroglyph"),
      (16#13441#, 16#13446#, +"Hieroglyph"),
      (16#13430#, 16#13436#, +"Hieroglyph_Joiner"),
      (16#13439#, 16#1343B#, +"Hieroglyph_Joiner"),
      (16#005B#, 16#005B#, +"Hieroglyph_Mark_Begin"),
      (16#007B#, 16#007B#, +"Hieroglyph_Mark_Begin"),
      (16#27E6#, 16#27E6#, +"Hieroglyph_Mark_Begin"),
      (16#27E8#, 16#27E8#, +"Hieroglyph_Mark_Begin"),
      (16#2E22#, 16#2E22#, +"Hieroglyph_Mark_Begin"),
      (16#2E24#, 16#2E24#, +"Hieroglyph_Mark_Begin"),
      (16#005D#, 16#005D#, +"Hieroglyph_Mark_End"),
      (16#007D#, 16#007D#, +"Hieroglyph_Mark_End"),
      (16#27E7#, 16#27E7#, +"Hieroglyph_Mark_End"),
      (16#27E9#, 16#27E9#, +"Hieroglyph_Mark_End"),
      (16#2E23#, 16#2E23#, +"Hieroglyph_Mark_End"),
      (16#2E25#, 16#2E25#, +"Hieroglyph_Mark_End"),
      (16#13437#, 16#13437#, +"Hieroglyph_Segment_Begin"),
      (16#13438#, 16#13438#, +"Hieroglyph_Segment_End"),
      (16#13440#, 16#13440#, +"Hieroglyph_Mirror"),
      (16#13447#, 16#13455#, +"Hieroglyph_Modifier")];
   Positional_Overrides : constant Override_Array :=
     [(16#0F72#, 16#0F72#, +"Bottom"),
      (16#0F7A#, 16#0F7D#, +"Bottom"),
      (16#0F80#, 16#0F80#, +"Bottom"),
      (16#A9BF#, 16#A9BF#, +"Bottom"),
      (16#10A38#, 16#10A38#, +"Bottom"),
      (16#11127#, 16#11129#, +"Bottom"),
      (16#1112D#, 16#1112D#, +"Bottom"),
      (16#11130#, 16#11130#, +"Bottom"),
      (16#1BF2#, 16#1BF3#, +"Bottom"),
      (16#1C29#, 16#1C29#, +"Left"),
      (16#A9BE#, 16#A9BE#, +"Right"),
      (16#10A0C#, 16#10A0C#, +"Right"),
      (16#11942#, 16#11942#, +"Right"),
      (16#0F74#, 16#0F74#, +"Top"),
      (16#1A18#, 16#1A18#, +"Top"),
      (16#AA35#, 16#AA35#, +"Top"),
      (16#1112A#, 16#1112B#, +"Top"),
      (16#11131#, 16#11132#, +"Top"),
      (16#1E4EC#, 16#1E4EF#, +"Top"),
      (16#0E33#, 16#0E33#, +"Top_And_Right"),
      (16#0EB3#, 16#0EB3#, +"Top_And_Right"),
      (16#0859#, 16#085B#, +"Bottom"),
      (16#18A9#, 16#18A9#, +"Bottom"),
      (16#10AE5#, 16#10AE5#, +"Bottom"),
      (16#10AE6#, 16#10AE6#, +"Bottom"),
      (16#10F46#, 16#10F47#, +"Bottom"),
      (16#10F48#, 16#10F4A#, +"Bottom"),
      (16#10F4B#, 16#10F4B#, +"Bottom"),
      (16#10F4C#, 16#10F4C#, +"Bottom"),
      (16#10F4D#, 16#10F50#, +"Bottom"),
      (16#10F82#, 16#10F82#, +"Bottom"),
      (16#10F83#, 16#10F83#, +"Bottom"),
      (16#10F84#, 16#10F84#, +"Bottom"),
      (16#10F85#, 16#10F85#, +"Bottom"),
      (16#16F4F#, 16#16F4F#, +"Bottom"),
      (16#16F51#, 16#16F87#, +"Bottom"),
      (16#16F8F#, 16#16F92#, +"Bottom"),
      (16#13440#, 16#13440#, +"Bottom"),
      (16#13447#, 16#13455#, +"Bottom"),
      (16#103C#, 16#103C#, +"Left"),
      (16#07EB#, 16#07F3#, +"Top"),
      (16#07FD#, 16#07FD#, +"Top"),
      (16#1885#, 16#1886#, +"Top"),
      (16#1CF8#, 16#1CF9#, +"Top"),
      (16#10D24#, 16#10D27#, +"Top"),
      (16#10EAB#, 16#10EAC#, +"Top"),
      (16#16B30#, 16#16B36#, +"Top"),
      (16#1E130#, 16#1E136#, +"Top"),
      (16#1E2AE#, 16#1E2AE#, +"Top"),
      (16#1E2EC#, 16#1E2EF#, +"Top"),
      (16#1E944#, 16#1E94A#, +"Top"),
      (16#1BC9D#, 16#1BC9E#, +"Overstruck"),
      (16#180B#, 16#180D#, +"NA"),
      (16#180F#, 16#180F#, +"NA"),
      (16#2D7F#, 16#2D7F#, +"NA")];
   --  The scripts HarfBuzz 8.3.0's hb_ot_shaper_categorize gives the Universal
   --  Shaping Engine, their OpenType tags, and whether they take joining forms.
   Scripts : constant Script_Array :=
     [(+"Adlam", "adlm", True),
      (+"Ahom", "ahom", False),
      (+"Balinese", "bali", False),
      (+"Batak", "batk", False),
      (+"Bhaiksuki", "bhks", False),
      (+"Brahmi", "brah", False),
      (+"Buginese", "bugi", False),
      (+"Buhid", "buhd", False),
      (+"Chakma", "cakm", False),
      (+"Cham", "cham", False),
      (+"Chorasmian", "chrs", True),
      (+"Cypro_Minoan", "cpmn", False),
      (+"Dives_Akuru", "diak", False),
      (+"Dogra", "dogr", False),
      (+"Duployan", "dupl", False),
      (+"Egyptian_Hieroglyphs", "egyp", False),
      (+"Elymaic", "elym", False),
      (+"Grantha", "gran", False),
      (+"Gunjala_Gondi", "gong", False),
      (+"Hanifi_Rohingya", "rohg", True),
      (+"Hanunoo", "hano", False),
      (+"Javanese", "java", False),
      (+"Kaithi", "kthi", False),
      (+"Kawi", "kawi", False),
      (+"Kayah_Li", "kali", False),
      (+"Kharoshthi", "khar", False),
      (+"Khitan_Small_Script", "kits", False),
      (+"Khojki", "khoj", False),
      (+"Khudawadi", "sind", False),
      (+"Lepcha", "lepc", False),
      (+"Limbu", "limb", False),
      (+"Mahajani", "mahj", False),
      (+"Makasar", "maka", False),
      (+"Mandaic", "mand", True),
      (+"Manichaean", "mani", True),
      (+"Marchen", "marc", False),
      (+"Masaram_Gondi", "gonm", False),
      (+"Medefaidrin", "medf", False),
      (+"Meetei_Mayek", "mtei", False),
      (+"Miao", "plrd", False),
      (+"Modi", "modi", False),
      (+"Mongolian", "mong", True),
      (+"Multani", "mult", False),
      (+"Nag_Mundari", "nagm", False),
      (+"Nandinagari", "nand", False),
      (+"Newa", "newa", False),
      (+"Nko", "nko ", True),
      (+"Nyiakeng_Puachue_Hmong", "hmnp", False),
      (+"Old_Sogdian", "sogo", False),
      (+"Old_Uyghur", "ougr", True),
      (+"Pahawh_Hmong", "hmng", False),
      (+"Phags_Pa", "phag", True),
      (+"Psalter_Pahlavi", "phlp", True),
      (+"Rejang", "rjng", False),
      (+"Saurashtra", "saur", False),
      (+"Sharada", "shrd", False),
      (+"Siddham", "sidd", False),
      (+"Sinhala", "sinh", False),
      (+"Sogdian", "sogd", True),
      (+"Soyombo", "soyo", False),
      (+"Sundanese", "sund", False),
      (+"Syloti_Nagri", "sylo", False),
      (+"Tagalog", "tglg", False),
      (+"Tagbanwa", "tagb", False),
      (+"Tai_Le", "tale", False),
      (+"Tai_Tham", "lana", False),
      (+"Tai_Viet", "tavt", False),
      (+"Takri", "takr", False),
      (+"Tangsa", "tnsa", False),
      (+"Tibetan", "tibt", False),
      (+"Tifinagh", "tfng", False),
      (+"Tirhuta", "tirh", False),
      (+"Toto", "toto", False),
      (+"Vithkuqi", "vith", False),
      (+"Wancho", "wcho", False),
      (+"Yezidi", "yezi", False),
      (+"Zanabazar_Square", "zanb", False)];

   Syllabic, Positional, General, Joining_Type, Script_Of : constant Property_Access := new Property'[others => 0];
   Ignorable, Excluded : constant Flags_Access := new Flags'[others => False];
   --  The Unicode values alone, as gen-indic-table.py reads them, and the blocks.
   Raw_Syllabic, Raw_Positional, Block : constant Property_Access := new Property'[others => 0];
   CCC : constant Property_Access := new Property'[others => 0];
   Decompositions : Decomposition_Maps.Map;

   function Intern (S : String) return Positive;
   function Intern (S : String) return Positive is
   begin
      if not Ids.Contains (S) then
         Names.Append (S);
         Ids.Insert (S, Names.Last_Index);
      end if;
      return Ids.Element (S);
   end Intern;

   function Get (P : Property_Access; C : Code; Default : String) return String is
     (if P (C) = 0 then Default else Names (P (C)));

   function Trim (S : String) return String is (Ada.Strings.Fixed.Trim (S, Ada.Strings.Both));

   --  The fields of a data line, without its comment.
   function Fields (Line : String) return String_Vectors.Vector;
   function Fields (Line : String) return String_Vectors.Vector is
      Hash : constant Natural := Ada.Strings.Fixed.Index (Line, "#");
      Text : constant String := Trim (if Hash = 0 then Line else Line (Line'First .. Hash - 1));
      Result : String_Vectors.Vector;
      From : Positive := Text'First;
   begin
      if Text = "" then
         return Result;
      end if;
      for I in Text'Range loop
         if Text (I) = ';' then
            Result.Append (Trim (Text (From .. I - 1)));
            From := I + 1;
         end if;
      end loop;
      Result.Append (Trim (Text (From .. Text'Last)));
      return Result;
   end Fields;

   function Hex (S : String) return Code is (Code'Value ("16#" & S & "#"));

   procedure Code_Range (S : String; First, Last : out Code);
   procedure Code_Range (S : String; First, Last : out Code) is
      Dots : constant Natural := Ada.Strings.Fixed.Index (S, "..");
   begin
      if Dots = 0 then
         First := Hex (S);
         Last := First;
      else
         First := Hex (S (S'First .. Dots - 1));
         Last := Hex (S (Dots + 2 .. S'Last));
      end if;
   end Code_Range;

   --  Each data line of File: Visit with its range and fields.
   generic
      with procedure Visit (First, Last : Code; Items : String_Vectors.Vector);
   procedure Read (File : String);
   procedure Read (File : String) is
      F : Ada.Text_IO.File_Type;
      First, Last : Code;
   begin
      Ada.Text_IO.Open (F, Ada.Text_IO.In_File, File);
      while not Ada.Text_IO.End_Of_File (F) loop
         declare
            Items : constant String_Vectors.Vector := Fields (Ada.Text_IO.Get_Line (F));
         begin
            if Natural (Items.Length) >= 2 then
               Code_Range (Items (1), First, Last);
               Visit (First, Last, Items);
            end if;
         end;
      end loop;
      Ada.Text_IO.Close (F);
   end Read;

   --  A property's second field, for every code point of a file's lines.
   procedure Read_Property (File : String; Into : Property_Access);
   procedure Read_Property (File : String; Into : Property_Access) is
      procedure Visit (First, Last : Code; Items : String_Vectors.Vector);
      procedure Visit (First, Last : Code; Items : String_Vectors.Vector) is
         Id : constant Positive := Intern (Items (2));
      begin
         Into (First .. Last) := [others => Id];
      end Visit;
      procedure Read_All is new Read (Visit);
   begin
      Read_All (File);
   end Read_Property;

   --  The code points a file gives the binary property Name.
   procedure Read_Flag (File, Name : String; Into : Flags_Access);
   procedure Read_Flag (File, Name : String; Into : Flags_Access) is
      procedure Visit (First, Last : Code; Items : String_Vectors.Vector);
      procedure Visit (First, Last : Code; Items : String_Vectors.Vector) is
      begin
         if Items (2) = Name then
            Into (First .. Last) := [others => True];
         end if;
      end Visit;
      procedure Read_All is new Read (Visit);
   begin
      Read_All (File);
   end Read_Flag;

   --  The combining class and decomposition of each code point of UnicodeData.txt.
   procedure Read_Unicode_Data (File : String);
   procedure Read_Unicode_Data (File : String) is
      procedure Visit (First, Last : Code; Items : String_Vectors.Vector);
      procedure Visit (First, Last : Code; Items : String_Vectors.Vector) is
         pragma Unreferenced (Last);
      begin
         CCC (First) := Natural'Value (Items (4));
         if Items (6) /= "" then
            Decompositions.Include (First, Items (6));
         end if;
      end Visit;
      procedure Read_All is new Read (Visit);
   begin
      Read_All (File);
   end Read_Unicode_Data;

   procedure Apply (Overrides : Override_Array; Into : Property_Access);
   procedure Apply (Overrides : Override_Array; Into : Property_Access) is
   begin
      for O of Overrides loop
         declare
            Id : constant Positive := Intern (To_String (O.Value));
         begin
            Into (O.First .. O.Last) := [others => Id];
         end;
      end loop;
   end Apply;

   --  Whether S is one of the names Options lists, separated by bars.
   function Any (S, Options : String) return Boolean is
     (Ada.Strings.Fixed.Index ("|" & Options & "|", "|" & S & "|") > 0);

   --  The USE category of a code point, after gen-use-table.py, or "" when
   --  no category or more than one applies.
   function Category (U : Code) return String;
   function Category (U : Code) return String is
      Raw : constant String := Get (Syllabic, U, "Other");
      Uisc : constant String :=
        (if U in 16#1CE2# .. 16#1CE8# then "Cantillation_Mark"
         elsif U in 16#F18# .. 16#F19# | 16#F3E# .. 16#F3F# then "Vowel_Dependent"
         elsif U = 16#1CED# then "Tone_Mark"
         elsif Raw = "Consonant_Final_Modifier" then "Syllable_Modifier"
         else Raw);
      Ugc : constant String := Get (General, U, "Cn");
      Ajt : constant String := Get (Joining_Type, U, "U");
      Udi : constant Boolean := Ignorable (U);

      function Base return Boolean is
        (Any (Uisc, "Number|Consonant|Consonant_Head_Letter|Tone_Letter|Vowel_Independent")
         or else (Any (Ajt, "C|D|L|R") and then Uisc /= "Joiner")
         or else (Ugc = "Lo" and then Any (Uisc, "Avagraha|Bindu|Consonant_Final|Consonant_Medial|"
                                                 & "Consonant_Subjoined|Vowel|Vowel_Dependent")));
      function Base_Other return Boolean is
        (Uisc = "Consonant_Placeholder" or else U in 16#2015# | 16#2022# | 16#25FB# .. 16#25FE#);
      function CGJ return Boolean is (Uisc = "Joiner" or else (Udi and then Any (Ugc, "Mc|Me|Mn")));
      function Sym_Mod return Boolean is (Uisc = "Symbol_Modifier");
      function HVM return Boolean is (U = 16#DCA#);
      function Sakot return Boolean is (U = 16#1A60#);
      function WJ return Boolean is
        ((Udi and then U not in 16#115F# | 16#1160# | 16#3164# | 16#FFA0# | 16#1BCA0# .. 16#1BCA3#
          and then Uisc = "Other" and then not CGJ)
         or else Ugc = "Cn");
      function Other return Boolean is
        ((Ugc = "Po" or else Any (Uisc, "Consonant_Dead|Joiner|Modifying_Letter|Other"))
         and then not Base and then not Base_Other and then not CGJ and then not Sym_Mod and then not WJ);

      type Test is record
         Name : Unbounded_String;
         Holds : Boolean;
      end record;
      Tests : constant array (1 .. 29) of Test :=
        [(+"B", Base),
         (+"N", Uisc = "Brahmi_Joining_Number"),
         (+"GB", Base_Other),
         (+"CGJ", CGJ),
         (+"F", (Uisc = "Consonant_Final" and then Ugc /= "Lo") or else Uisc = "Consonant_Succeeding_Repha"),
         (+"FM", Uisc = "Syllable_Modifier"),
         (+"M", (Uisc = "Consonant_Medial" and then Ugc /= "Lo") or else Uisc = "Consonant_Initial_Postfixed"),
         (+"CM", Any (Uisc, "Nukta|Gemination_Mark|Consonant_Killer")),
         (+"SUB", Uisc = "Consonant_Subjoined" and then Ugc /= "Lo"),
         (+"CS", Uisc = "Consonant_With_Stacker"),
         (+"H", Uisc = "Virama" and then not HVM),
         (+"HVM", HVM),
         (+"HN", Uisc = "Number_Joiner"),
         (+"Stacker", Uisc = "Invisible_Stacker" and then not Sakot),
         (+"G", Uisc = "Hieroglyph"),
         (+"HM", Uisc = "Hieroglyph_Modifier"),
         (+"HR", Uisc = "Hieroglyph_Mirror"),
         (+"J", Uisc = "Hieroglyph_Joiner"),
         (+"SB", Any (Uisc, "Hieroglyph_Mark_Begin|Hieroglyph_Segment_Begin")),
         (+"SE", Any (Uisc, "Hieroglyph_Mark_End|Hieroglyph_Segment_End")),
         (+"ZWNJ", Uisc = "Non_Joiner"),
         (+"O", Other),
         (+"RK", Uisc = "Reordering_Killer"),
         (+"R", Any (Uisc, "Consonant_Preceding_Repha|Consonant_Prefixed")),
         (+"Sk", Sakot),
         (+"SM", Sym_Mod),
         (+"V", Uisc = "Pure_Killer" or else (Ugc /= "Lo" and then Any (Uisc, "Vowel|Vowel_Dependent"))),
         (+"VM", Any (Uisc, "Tone_Mark|Cantillation_Mark|Register_Shifter|Visarga")
                 or else (Ugc /= "Lo" and then Uisc = "Bindu")),
         (+"WJ", WJ)];
      Found : Unbounded_String;
      Count : Natural := 0;
      Raw_Position : constant String := Get (Positional, U, "Not_Applicable");
      Uipc : constant String :=
        (if U in 16#11302# | 16#11303# | 16#114C1# then "Top"
         elsif Raw_Position = "NA" then "Not_Applicable"
         else Raw_Position);
   begin
      for T of Tests loop
         if T.Holds then
            Count := Count + 1;
            Found := T.Name;
         end if;
      end loop;
      if Count /= 1 then
         return "";
      end if;
      declare
         K : constant String := To_String (Found);
         function Suffix (Abv, Blw, Pst, Pre : String) return String is
           (if Abv /= "" and then Any (Uipc, Abv) then K & "Abv"
            elsif Blw /= "" and then Any (Uipc, Blw) then K & "Blw"
            elsif Pst /= "" and then Any (Uipc, Pst) then K & "Pst"
            elsif Pre /= "" and then Any (Uipc, Pre) then K & "Pre"
            else "");
      begin
         if K = "F" then
            return Suffix ("Top", "Bottom", "Right", "");
         elsif K = "M" then
            return Suffix ("Top", "Bottom|Bottom_And_Left|Bottom_And_Right", "Right", "Left|Top_And_Bottom_And_Left");
         elsif K = "CM" then
            return Suffix ("Top", "Bottom|Overstruck", "", "");
         elsif K = "V" then
            return Suffix ("Top|Top_And_Bottom|Top_And_Bottom_And_Right|Top_And_Right",
                           "Bottom|Overstruck|Bottom_And_Right", "Right",
                           "Left|Top_And_Left|Top_And_Left_And_Right|Left_And_Right");
         elsif K = "VM" then
            return Suffix ("Top", "Bottom|Overstruck", "Right", "Left");
         elsif K = "SM" then
            return Suffix ("Top", "Bottom", "", "");
         elsif K = "FM" then
            return Suffix ("Top", "Bottom", "Not_Applicable", "");
         else
            return K;
         end if;
      end;
   end Category;

   Output : Unbounded_String;
   procedure Line (S : String);
   procedure Line (S : String) is
   begin
      Append (Output, S & ASCII.LF);
   end Line;

   function Right_Trim (S : Unbounded_String) return String is
     (Ada.Strings.Fixed.Trim (To_String (S), Ada.Strings.Right));

   --  Items separated by commas, wrapped before Width, the first line
   --  starting with Open and the last ending with Close.
   procedure List (Items : String_Vectors.Vector; Open, Close : String; Width : Natural);
   procedure List (Items : String_Vectors.Vector; Open, Close : String; Width : Natural) is
      Current : Unbounded_String := +Open;
   begin
      for I in Items.First_Index .. Items.Last_Index loop
         declare
            Piece : constant String := Items (I) & (if I < Items.Last_Index then ", " else Close);
         begin
            if Length (Current) + Piece'Length > Width then
               Line (Right_Trim (Current));
               Current := +"      ";
            end if;
            Append (Current, Piece);
         end;
      end loop;
      Line (To_String (Current));
   end List;

   function Image (N : Natural) return String is (Trim (N'Image));
   function Hex_Image (N : Natural) return String;
   function Hex_Image (N : Natural) return String is
      Digits_Of : constant String := "0123456789ABCDEF";
      Result : Unbounded_String;
      V : Natural := N;
   begin
      loop
         Result := Digits_Of (V mod 16 + 1) & Result;
         V := V / 16;
         exit when V = 0;
      end loop;
      return "16#" & To_String (Result) & "#";
   end Hex_Image;

   Indic_Categories : constant array (1 .. 35) of Unbounded_String :=
     [+"I_X", +"I_C", +"I_V", +"I_N", +"I_H", +"I_ZWNJ", +"I_ZWJ", +"I_M", +"I_SM", +"I_A", +"I_VD",
      +"I_Placeholder", +"I_Dotted_Circle", +"I_RS", +"I_MPst", +"I_Repha", +"I_Ra", +"I_CM", +"I_Symbol", +"I_CS",
      +"I_VAbv", +"I_VBlw", +"I_VPre", +"I_VPst", +"I_Robatic", +"I_Xgroup", +"I_Ygroup", +"I_As", +"I_MH",
      +"I_MR", +"I_MW", +"I_MY", +"I_PT", +"I_VS", +"I_ML"];

   --  gen-indic-table.py's category_map.
   function Indic_Category_Map (Name : String) return String;
   function Indic_Category_Map (Name : String) return String is
   begin
      if Any (Name, "Other|Consonant_Prefixed|Modifying_Letter|Tone_Letter") then
         return "X";
      elsif Name = "Avagraha" then
         return "Symbol";
      elsif Any (Name, "Bindu|Gemination_Mark|Syllable_Modifier|Visarga") then
         return "SM";
      elsif Any (Name, "Brahmi_Joining_Number|Consonant_Placeholder|Number|Number_Joiner") then
         return "Placeholder";
      elsif Name = "Cantillation_Mark" then
         return "A";
      elsif Any (Name, "Consonant|Consonant_Dead|Consonant_Head_Letter|Consonant_Initial_Postfixed") then
         return "C";
      elsif Any (Name, "Consonant_Final|Consonant_Medial|Consonant_Subjoined|Consonant_Succeeding_Repha") then
         return "CM";
      elsif Any (Name, "Consonant_Killer|Pure_Killer|Vowel_Dependent") then
         return "M";
      elsif Name = "Consonant_Preceding_Repha" then
         return "Repha";
      elsif Name = "Consonant_With_Stacker" then
         return "CS";
      elsif Any (Name, "Invisible_Stacker|Virama") then
         return "H";
      elsif Name = "Joiner" then
         return "ZWJ";
      elsif Name = "Non_Joiner" then
         return "ZWNJ";
      elsif Any (Name, "Nukta|Tone_Mark") then
         return "N";
      elsif Name = "Register_Shifter" then
         return "RS";
      elsif Any (Name, "Vowel|Vowel_Independent") then
         return "V";
      end if;
      raise Program_Error with "no Indic category for " & Name;
   end Indic_Category_Map;

   --  gen-indic-table.py's category_overrides for Khmer, Myanmar and the
   --  scalars they share, or "".
   function Indic_Override (C : Code) return String is
     (case C is
         when 16#FE00# .. 16#FE0F# => "VS",
         when 16#2015# | 16#2022# | 16#25FB# .. 16#25FE# | 16#17D9# | 16#104A# => "Placeholder",
         when 16#25CC# => "Dotted_Circle",
         when 16#179A# | 16#1004# | 16#101B# | 16#105A# => "Ra",
         when 16#17CC# | 16#17C9# | 16#17CA# => "Robatic",
         when 16#17C6# | 16#17CB# | 16#17CD# .. 16#17D1# => "Xgroup",
         when 16#17C7# | 16#17C8# | 16#17DD# | 16#17D3# => "Ygroup",
         when 16#104E# => "C",
         when 16#1032# | 16#1036# => "A",
         when 16#103A# => "As",
         when 16#103E# => "MH",
         when 16#1060# => "ML",
         when 16#103C# => "MR",
         when 16#103D# | 16#1082# => "MW",
         when 16#103B# | 16#105E# | 16#105F# => "MY",
         when 16#1063# | 16#1064# | 16#1069# .. 16#106D# | 16#AA7B# => "PT",
         when 16#1038# | 16#1087# .. 16#108D# | 16#108F# | 16#109A# .. 16#109C# => "SM",
         when others => "");

   --  A Khmer or Myanmar matra's category from its position, as
   --  gen-indic-table.py's position_map and position_to_category give it.
   function Matra_Category (Position : String; C : Code) return String;
   function Matra_Category (Position : String; C : Code) return String is
   begin
      if Position = "Left" then
         return "VPre";
      elsif Any (Position, "Top|Top_And_Left") then
         return "VAbv";
      elsif Any (Position, "Bottom|Top_And_Bottom|Top_And_Bottom_And_Left") then
         return "VBlw";
      elsif Any (Position, "Right|Bottom_And_Right|Left_And_Right|Top_And_Bottom_And_Right|Top_And_Left_And_Right|"
                           & "Top_And_Right")
      then
         return "VPst";
      end if;
      raise Program_Error with "no matra category for " & Hex_Image (C) & " at " & Position;
   end Matra_Category;

   --  The Indic table's category of a scalar, "I_X" for none or outside the
   --  Khmer and Myanmar blocks, General Punctuation, U+00A0 and the overrides.
   function Indic_Category_Of (C : Code) return String;
   function Indic_Category_Of (C : Code) return String is
      Name : constant String := Get (Block, C, "No_Block");
      Southeast : constant Boolean := Any (Name, "Khmer|Myanmar|Myanmar Extended-A|Myanmar Extended-B");
      Listed : constant Boolean := Raw_Syllabic (C) /= 0 or else Raw_Positional (C) /= 0;
      Override : constant String := Indic_Override (C);
   begin
      if Override = "" and then not (Listed and then (Southeast or else Name = "General Punctuation"
                                                      or else C = 16#A0# or else C = 16#25CC#))
      then
         return "I_X";
      end if;
      declare
         Base : constant String :=
           (if Override /= "" then Override else Indic_Category_Map (Get (Raw_Syllabic, C, "Other")));
      begin
         if Southeast and then Any (Base, "M|MPst") then
            return "I_" & Matra_Category (Get (Raw_Positional, C, "Not_Applicable"), C);
         end if;
         return "I_" & Base;
      end;
   end Indic_Category_Of;

   Categories : constant String :=
     "O B N GB CGJ SUB H HN ZWNJ WJ R CS Stacker Sk RK HVM FAbv FBlw FPst FMAbv FMBlw FMPst MAbv MBlw MPst MPre "
     & "CMAbv CMBlw VAbv VBlw VPst VPre VMAbv VMBlw VMPst VMPre SMAbv SMBlw G HM HR J SB SE";

   --  The scripts' tags in order, and each script's place among them.
   Tags : array (Scripts'Range) of String (1 .. 4);
   function Tag_Index (Name : String) return Natural;
   function Tag_Index (Name : String) return Natural is
   begin
      for S of Scripts loop
         if To_String (S.Name) = Name then
            for I in Tags'Range loop
               if Tags (I) = S.Tag then
                  return I;
               end if;
            end loop;
         end if;
      end loop;
      return 0;
   end Tag_Index;

   UCD : constant String := (if Ada.Command_Line.Argument_Count >= 2 then Ada.Command_Line.Argument (1) else "");
begin
   if Ada.Command_Line.Argument_Count not in 2 .. 3
     or else (Ada.Command_Line.Argument_Count = 3 and then Ada.Command_Line.Argument (3) /= "--check")
   then
      Ada.Text_IO.Put_Line (Ada.Text_IO.Standard_Error, "usage: use_tables UCD_DIRECTORY OUTPUT [--check]");
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
      return;
   end if;
   Read_Property (UCD & "/IndicSyllabicCategory.txt", Raw_Syllabic);
   Read_Property (UCD & "/IndicPositionalCategory.txt", Raw_Positional);
   Read_Property (UCD & "/Blocks.txt", Block);
   Read_Property (UCD & "/IndicSyllabicCategory.txt", Syllabic);
   Apply (Syllabic_Overrides, Syllabic);
   Read_Property (UCD & "/IndicPositionalCategory.txt", Positional);
   Apply (Positional_Overrides, Positional);
   Read_Property (UCD & "/extracted/DerivedGeneralCategory.txt", General);
   Read_Property (UCD & "/extracted/DerivedJoiningType.txt", Joining_Type);
   Read_Property (UCD & "/Scripts.txt", Script_Of);
   Read_Flag (UCD & "/DerivedCoreProperties.txt", "Default_Ignorable_Code_Point", Ignorable);
   Read_Flag (UCD & "/DerivedNormalizationProps.txt", "Full_Composition_Exclusion", Excluded);
   Read_Unicode_Data (UCD & "/UnicodeData.txt");

   for I in Scripts'Range loop
      Tags (I) := Scripts (I).Tag;
   end loop;
   for I in Tags'First + 1 .. Tags'Last loop
      for J in reverse Tags'First + 1 .. I loop
         exit when Tags (J - 1) <= Tags (J);
         declare
            T : constant String (1 .. 4) := Tags (J);
         begin
            Tags (J) := Tags (J - 1);
            Tags (J - 1) := T;
         end;
      end loop;
   end loop;

   declare
      F : Ada.Text_IO.File_Type;
   begin
      --  The first line names the file and its version: IndicSyllabicCategory-15.1.0.txt.
      Ada.Text_IO.Open (F, Ada.Text_IO.In_File, UCD & "/IndicSyllabicCategory.txt");
      declare
         First : constant String := Ada.Text_IO.Get_Line (F);
         Dash : constant Natural := Ada.Strings.Fixed.Index (First, "-");
         Dot : constant Natural := Ada.Strings.Fixed.Index (First, ".txt");
      begin
         Ada.Text_IO.Close (F);
         Line ("--  Generated by tools/use_tables from the Unicode Character Database "
               & (if Dash > 0 and then Dot > Dash then First (Dash + 1 .. Dot - 1) else "(unknown version)"));
      end;
   end;
   Line ("--  (IndicSyllabicCategory, IndicPositionalCategory, DerivedGeneralCategory,");
   Line ("--  DerivedJoiningType, DerivedCoreProperties, DerivedNormalizationProps,");
   Line ("--  Scripts, UnicodeData) with HarfBuzz 8.3.0's Universal Shaping Engine");
   Line ("--  overrides and derivation. Do not edit.");
   Line ("private package Shaping.Universal_Data is");
   Line ("   type USE_Category is");
   declare
      Current : Unbounded_String := +"     (";
      From : Positive := Categories'First;
   begin
      for I in Categories'First .. Categories'Last + 1 loop
         if I > Categories'Last or else Categories (I) = ' ' then
            declare
               Piece : constant String := Categories (From .. I - 1) & (if I > Categories'Last then "" else ",");
            begin
               if Length (Current) + Piece'Length + 1 > 110 then
                  Line (Right_Trim (Current));
                  Current := +"      ";
               end if;
               Append (Current, Piece & " ");
               From := I + 1;
            end;
         end if;
      end loop;
      Line (Right_Trim (Current) & ");");
   end;
   Line ("   --  The OpenType script tags of the scripts, in order; 0 is none.");
   Line ("   Tag_Count : constant := " & Image (Tags'Length) & ";");
   Line ("   Tags : constant String (1 .. 4 * Tag_Count) :=");
   declare
      All_Tags : Unbounded_String;
   begin
      for T of Tags loop
         Append (All_Tags, T);
      end loop;
      for Start in 0 .. (Length (All_Tags) - 1) / 96 loop
         Line ((if Start = 0 then "     """ else "     & """)
               & Slice (All_Tags, 96 * Start + 1, Natural'Min (96 * Start + 96, Length (All_Tags)))
               & (if 96 * Start + 96 >= Length (All_Tags) then """;" else """"));
      end loop;
   end;
   Line ("   type Joining_Flags is array (1 .. Tag_Count) of Boolean;");
   Line ("   --  Scripts whose letters join as Arabic does, taking isol, init, medi and fina.");
   declare
      Items : String_Vectors.Vector;
   begin
      for T of Tags loop
         Items.Append ((if (for some S of Scripts => S.Tag = T and then S.Joins) then "True" else "False"));
      end loop;
      List (Items, "   Joining_Scripts : constant Joining_Flags := [", "];", 110);
   end;
   Line ("   type Range_Entry is record");
   Line ("      First, Last : Natural;");
   Line ("      Category : USE_Category;");
   Line ("      Script : Natural range 0 .. Tag_Count;");
   Line ("      --  General category Mn, Mc or Me.");
   Line ("      Mark : Boolean;");
   Line ("   end record;");
   Line ("   type Entry_Array is array (Positive range <>) of Range_Entry;");
   Line ("   Entries : constant Entry_Array :=");
   declare
      Items : String_Vectors.Vector;
      First, Last : Code := 0;
      Kind : Unbounded_String;
      Tag, Previous_Tag : Natural := 0;
      Mark, Previous_Mark : Boolean := False;
      Open : Boolean := False;
      procedure Close;
      procedure Close is
      begin
         if Open then
            Items.Append ("(" & Hex_Image (First) & ", " & Hex_Image (Last) & ", " & To_String (Kind) & ", "
                          & Image (Previous_Tag) & ", " & (if Previous_Mark then "True" else "False") & ")");
         end if;
      end Close;
   begin
      for C in Code loop
         if Script_Of (C) /= 0 then
            declare
               S : constant String := Names (Script_Of (C));
               Ugc : constant String := Get (General, C, "Cn");
               K : Unbounded_String;
               Wanted : Boolean := False;
            begin
               Tag := Tag_Index (S);
               Mark := Ugc (Ugc'First) = 'M';
               if Tag > 0 then
                  K := +Category (C);
                  if K = "" then
                     raise Program_Error with "no single USE category for " & Hex_Image (C);
                  end if;
                  Wanted := True;
               elsif (S = "Common" or else S = "Inherited")
                 and then (Syllabic (C) /= 0 or else (Ignorable (C) and then Any (Ugc, "Mn|Mc|Me")) or else C = 16#34F#)
               then
                  K := +Category (C);
                  Wanted := K /= "" and then K /= "O" and then K /= "WJ";
               end if;
               if Wanted then
                  if Open and then Last = C - 1 and then Kind = K and then Previous_Tag = Tag
                    and then Previous_Mark = Mark
                  then
                     Last := C;
                  else
                     Close;
                     Open := True;
                     First := C;
                     Last := C;
                     Kind := K;
                     Previous_Tag := Tag;
                     Previous_Mark := Mark;
                  end if;
               end if;
            end;
         end if;
      end loop;
      Close;
      List (Items, "     [", "];", 116);
   end;
   declare
      function Wanted (C : Code) return Boolean is
        (Script_Of (C) /= 0
         and then (Tag_Index (Names (Script_Of (C))) > 0
                   or else Any (Names (Script_Of (C)), "Inherited|Khmer|Myanmar")));
      Items : String_Vectors.Vector;
      First, Last, Class : Natural := 0;
   begin
      Line ("   --  Nonzero canonical combining classes of the scripts, Khmer, Myanmar and inherited scalars.");
      Line ("   type Class_Entry is record");
      Line ("      First, Last, Class : Natural;");
      Line ("   end record;");
      Line ("   type Class_Array is array (Positive range <>) of Class_Entry;");
      Line ("   Classes : constant Class_Array :=");
      for C in Code loop
         if Wanted (C) and then CCC (C) /= 0 then
            if Class /= 0 and then Last = C - 1 and then Class = CCC (C) then
               Last := C;
            else
               if Class /= 0 then
                  Items.Append ("(" & Hex_Image (First) & ", " & Hex_Image (Last) & ", " & Image (Class) & ")");
               end if;
               First := C;
               Last := C;
               Class := CCC (C);
            end if;
         end if;
      end loop;
      Items.Append ("(" & Hex_Image (First) & ", " & Hex_Image (Last) & ", " & Image (Class) & ")");
      List (Items, "     [", "];", 116);
      Items.Clear;
      Line ("   --  Canonical decompositions, one step; Composes unless composition excludes it.");
      Line ("   type Decomposition_Entry is record");
      Line ("      Value, First, Second : Natural;");
      Line ("      Composes : Boolean;");
      Line ("   end record;");
      Line ("   type Decomposition_Array is array (Positive range <>) of Decomposition_Entry;");
      Line ("   Decompositions : constant Decomposition_Array :=");
      for Position in Decompositions.Iterate loop
         declare
            C : constant Code := Decomposition_Maps.Key (Position);
            D : constant String := Decomposition_Maps.Element (Position);
            Space : constant Natural := Ada.Strings.Fixed.Index (D, " ");
         begin
            if Wanted (C) and then D (D'First) /= '<' then
               if Space = 0 then
                  Items.Append ("(" & Hex_Image (C) & ", " & Hex_Image (Hex (D)) & ", 16#0#, False)");
               else
                  declare
                     Second : constant String := D (Space + 1 .. D'Last);
                     Two : constant Boolean := Ada.Strings.Fixed.Index (Second, " ") = 0;
                     Rest : constant String :=
                       (if Two then Second else Second (Second'First .. Ada.Strings.Fixed.Index (Second, " ") - 1));
                  begin
                     Items.Append ("(" & Hex_Image (C) & ", " & Hex_Image (Hex (D (D'First .. Space - 1))) & ", "
                                   & Hex_Image (Hex (Rest)) & ", "
                                   & (if Two and then not Excluded (C) then "True" else "False") & ")");
                  end;
               end if;
            end if;
         end;
      end loop;
      List (Items, "     [", "];", 116);
   end;
   Line ("   --  The categories of HarfBuzz's Indic table (gen-indic-table.py) the Khmer and Myanmar");
   Line ("   --  shapers use, for their blocks, General Punctuation and the scalars it overrides.");
   Line ("   type Indic_Category is");
   declare
      Items : String_Vectors.Vector;
   begin
      for N of Indic_Categories loop
         Items.Append (To_String (N));
      end loop;
      List (Items, "     (", ");", 110);
   end;
   Line ("   type Indic_Entry is record");
   Line ("      First, Last : Natural;");
   Line ("      Category : Indic_Category;");
   Line ("      --  General category Mn, Mc or Me.");
   Line ("      Mark : Boolean;");
   Line ("   end record;");
   Line ("   type Indic_Entry_Array is array (Positive range <>) of Indic_Entry;");
   Line ("   Indic_Entries : constant Indic_Entry_Array :=");
   declare
      Items : String_Vectors.Vector;
      First, Last : Code := 0;
      Kind : Unbounded_String;
      Mark, Open : Boolean := False;
      procedure Close;
      procedure Close is
      begin
         Items.Append ("(" & Hex_Image (First) & ", " & Hex_Image (Last) & ", " & To_String (Kind) & ", "
                       & (if Mark then "True" else "False") & ")");
      end Close;
   begin
      for C in Code loop
         declare
            K : constant String := Indic_Category_Of (C);
            Ugc : constant String := Get (General, C, "Cn");
            M : constant Boolean := Ugc (Ugc'First) = 'M';
         begin
            if K /= "I_X" then
               if Open and then Last = C - 1 and then Kind = K and then Mark = M then
                  Last := C;
               else
                  if Open then
                     Close;
                  end if;
                  Open := True;
                  First := C;
                  Last := C;
                  Kind := +K;
                  Mark := M;
               end if;
            end if;
         end;
      end loop;
      Close;
      List (Items, "     [", "];", 116);
   end;
   Line ("end Shaping.Universal_Data;");

   declare
      Path : constant String := Ada.Command_Line.Argument (2);
      F : Ada.Text_IO.File_Type;
   begin
      if Ada.Command_Line.Argument_Count = 3 then
         declare
            Current : Unbounded_String;
         begin
            Ada.Text_IO.Open (F, Ada.Text_IO.In_File, Path);
            while not Ada.Text_IO.End_Of_File (F) loop
               Append (Current, Ada.Text_IO.Get_Line (F) & ASCII.LF);
            end loop;
            Ada.Text_IO.Close (F);
            if Current /= Output then
               Ada.Text_IO.Put_Line (Ada.Text_IO.Standard_Error, Path & " is not current");
               Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
            end if;
         end;
      else
         Ada.Text_IO.Create (F, Ada.Text_IO.Out_File, Path);
         --  Closing ends the last line.
         Ada.Text_IO.Put (F, Slice (Output, 1, Length (Output) - 1));
         Ada.Text_IO.Close (F);
      end if;
   end;
end Use_Tables;
