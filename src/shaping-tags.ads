package Shaping.Tags
  with Pure, SPARK_Mode
is
   type Tag_Value is new Byte_Array (1 .. 4);
   type Table_Tag is new Tag_Value;
   type Script_Tag is new Tag_Value;
   type Language_System_Tag is new Tag_Value;
   type Feature_Tag is new Tag_Value;
   type Axis_Tag is new Tag_Value;
   type Baseline_Tag is new Tag_Value;
   type Variation_Value_Tag is new Tag_Value;

   --  Construct a four-byte tag from exactly four bytes.
   --  @param A First byte.
   --  @param B Second byte.
   --  @param C Third byte.
   --  @param D Fourth byte.
   --  @return Packed tag value.
   function Make (A, B, C, D : Character) return Tag_Value;

   --  Parse a strict four-character tag image.
   --  @param Text Input text. The bounds may be arbitrary, but length must be 4.
   --  @param Value Parsed tag when successful.
   --  @return True when Text is exactly four characters.
   function Try_Parse (Text : String; Value : out Tag_Value) return Boolean
     with SPARK_Mode => Off;

   --  Parse a strict four-character tag image through a SPARK-compatible
   --  procedure profile.
   --  @param Text Input text. The bounds may be arbitrary, but length must be 4.
   --  @param Value Parsed tag when successful.
   --  @param Success True when Text is exactly four characters.
   procedure Parse
     (Text    : String;
      Value   : out Tag_Value;
      Success : out Boolean);

   --  Return the canonical four-character image for a tag.
   --  @param Value Tag to render.
   --  @return Four-character tag image.
   function Image (Value : Tag_Value) return String;

   Table_GSUB : constant Table_Tag;
   Table_GPOS : constant Table_Tag;
   Table_GDEF : constant Table_Tag;
   Feature_Liga : constant Feature_Tag;
   Feature_Rlig : constant Feature_Tag;

private

   Table_GSUB : constant Table_Tag :=
     [1 => 16#47#, 2 => 16#53#, 3 => 16#55#, 4 => 16#42#];
   Table_GPOS : constant Table_Tag :=
     [1 => 16#47#, 2 => 16#50#, 3 => 16#4F#, 4 => 16#53#];
   Table_GDEF : constant Table_Tag :=
     [1 => 16#47#, 2 => 16#44#, 3 => 16#45#, 4 => 16#46#];
   Feature_Liga : constant Feature_Tag :=
     [1 => 16#6C#, 2 => 16#69#, 3 => 16#67#, 4 => 16#61#];
   Feature_Rlig : constant Feature_Tag :=
     [1 => 16#72#, 2 => 16#6C#, 3 => 16#69#, 4 => 16#67#];
end Shaping.Tags;
