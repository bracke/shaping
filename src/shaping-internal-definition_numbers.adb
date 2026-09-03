with Shaping.Errors;

package body Shaping.Internal.Definition_Numbers
  with SPARK_Mode
is
   use type Interfaces.Unsigned_64;

   procedure Add_Digit_Checked
     (Base  : Natural;
      Digit : Natural;
      Value : in out Interfaces.Unsigned_64;
      Status : out Results.Status);

   procedure Digit_Value_Checked
     (Value : Character;
      Digit : out Natural;
      Valid : out Boolean);

   function Failure return Results.Status;

   procedure Parse_Base_Checked
     (Text  : String;
      First : Natural;
      Last  : Natural;
      Base  : out Natural;
      Status : out Results.Status);

   procedure Parse_Digits_Checked
     (Text  : String;
      First : Natural;
      Last  : Natural;
      Base  : Natural;
      Value : out Interfaces.Unsigned_64;
      Status : out Results.Status);

   procedure Add_Digit_Checked
     (Base  : Natural;
      Digit : Natural;
      Value : in out Interfaces.Unsigned_64;
      Status : out Results.Status)
   is
      Limit : constant Interfaces.Unsigned_64 :=
        Interfaces.Unsigned_64 (Interfaces.Unsigned_32'Last);
   begin
      if Value > Limit / Interfaces.Unsigned_64 (Base) then
         Value := 0;
         Status := Results.Failure (Errors.Arithmetic_Overflow);
         return;
      end if;

      Value := Value * Interfaces.Unsigned_64 (Base);
      if Interfaces.Unsigned_64 (Digit) > Limit - Value then
         Value := 0;
         Status := Results.Failure (Errors.Arithmetic_Overflow);
         return;
      end if;

      Value := Value + Interfaces.Unsigned_64 (Digit);
      Status := Results.Success;
   end Add_Digit_Checked;

   procedure Digit_Value_Checked
     (Value : Character;
      Digit : out Natural;
      Valid : out Boolean)
   is
   begin
      Valid := True;
      if Value in '0' .. '9' then
         Digit := Character'Pos (Value) - Character'Pos ('0');
      elsif Value in 'A' .. 'F' then
         Digit := Character'Pos (Value) - Character'Pos ('A') + 10;
      elsif Value in 'a' .. 'f' then
         Digit := Character'Pos (Value) - Character'Pos ('a') + 10;
      else
         Digit := 0;
         Valid := False;
      end if;
   end Digit_Value_Checked;

   function Failure return Results.Status is
   begin
      return Results.Failure (Errors.Invalid_Text);
   end Failure;

   procedure Parse_Base_Checked
     (Text  : String;
      First : Natural;
      Last  : Natural;
      Base  : out Natural;
      Status : out Results.Status)
   is
      Accumulated : Interfaces.Unsigned_64;
   begin
      Base := 0;

      if First > Last then
         Status := Failure;
         return;
      end if;

      Parse_Digits_Checked (Text, First, Last, 10, Accumulated, Status);
      if not Results.Is_Success (Status) then
         return;
      end if;

      if Accumulated < 2 or else Accumulated > 16 then
         Status := Failure;
         return;
      end if;

      Base := Natural (Accumulated);
      Status := Results.Success;
   end Parse_Base_Checked;

   procedure Parse_Digits_Checked
     (Text  : String;
      First : Natural;
      Last  : Natural;
      Base  : Natural;
      Value : out Interfaces.Unsigned_64;
      Status : out Results.Status)
   is
      Digit : Natural;
      Valid : Boolean;
      Previous_Was_Underscore : Boolean := False;
      Saw_Digit : Boolean := False;
   begin
      Value := 0;

      if First > Last then
         Status := Failure;
         return;
      end if;

      for Index in First .. Last loop
         if Text (Index) = '_' then
            if not Saw_Digit or else Previous_Was_Underscore then
               Value := 0;
               Status := Failure;
               return;
            end if;

            Previous_Was_Underscore := True;
         else
            Digit_Value_Checked (Text (Index), Digit, Valid);
            if not Valid or else Digit >= Base then
               Value := 0;
               Status := Failure;
               return;
            end if;

            Add_Digit_Checked (Base, Digit, Value, Status);
            if not Results.Is_Success (Status) then
               Value := 0;
               return;
            end if;

            Saw_Digit := True;
            Previous_Was_Underscore := False;
         end if;
      end loop;

      if not Saw_Digit or else Previous_Was_Underscore then
         Value := 0;
         Status := Failure;
         return;
      end if;

      Status := Results.Success;
   end Parse_Digits_Checked;

   function Parse_U32
     (Text  : String;
      Value : out Interfaces.Unsigned_32) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Parse_U32_Checked (Text, Value, Status);
      return Status;
   end Parse_U32;

   procedure Parse_U32_Checked
     (Text   : String;
      Value  : out Interfaces.Unsigned_32;
      Status : out Results.Status)
   is
      First_Hash : Natural := 0;
      Second_Hash : Natural := 0;
      Base : Natural;
      Wide_Value : Interfaces.Unsigned_64;
   begin
      Value := 0;

      if Text'Length = 0 then
         Status := Failure;
         return;
      end if;

      for Index in Text'Range loop
         if Text (Index) = '#' then
            if First_Hash = 0 then
               First_Hash := Index;
            elsif Second_Hash = 0 then
               Second_Hash := Index;
            else
               Status := Failure;
               return;
            end if;
         end if;
      end loop;

      if First_Hash = 0 then
         Parse_Digits_Checked (Text, Text'First, Text'Last, 10, Wide_Value, Status);
      elsif Second_Hash = 0
        or else First_Hash = Text'First
        or else Second_Hash < First_Hash + 2
      then
         Status := Failure;
         return;
      else
         Parse_Base_Checked (Text, Text'First, First_Hash - 1, Base, Status);
         if not Results.Is_Success (Status) then
            return;
         end if;

         Parse_Digits_Checked
           (Text, First_Hash + 1, Second_Hash - 1, Base, Wide_Value, Status);
         if Results.Is_Success (Status) and then Second_Hash /= Text'Last then
            Status := Failure;
         end if;
      end if;

      if not Results.Is_Success (Status) then
         Value := 0;
         return;
      end if;

      Value := Interfaces.Unsigned_32 (Wide_Value);
      Status := Results.Success;
   end Parse_U32_Checked;

end Shaping.Internal.Definition_Numbers;
