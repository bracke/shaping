package body Shaping.Tags
  with SPARK_Mode
is

   function Make (A, B, C, D : Character) return Tag_Value is
   begin
      return
        [1 => Byte (Character'Pos (A)),
         2 => Byte (Character'Pos (B)),
         3 => Byte (Character'Pos (C)),
         4 => Byte (Character'Pos (D))];
   end Make;

   function Try_Parse (Text : String; Value : out Tag_Value) return Boolean
     with SPARK_Mode => Off
   is
      Success : Boolean;
   begin
      Parse (Text, Value, Success);
      return Success;
   end Try_Parse;

   procedure Parse
     (Text    : String;
      Value   : out Tag_Value;
      Success : out Boolean)
   is
   begin
      if Text'Length /= 4 then
         Value := Make (Character'Val (0), Character'Val (0),
                        Character'Val (0), Character'Val (0));
         Success := False;
         return;
      end if;

      Value :=
        Make (Text (Text'First),
              Text (Text'First + 1),
              Text (Text'First + 2),
              Text (Text'First + 3));
      Success := True;
   end Parse;

   function Image (Value : Tag_Value) return String is
      Result : String (1 .. 4);
   begin
      for Index in Result'Range loop
         Result (Index) := Character'Val (Value (Index));
      end loop;

      return Result;
   end Image;

end Shaping.Tags;
