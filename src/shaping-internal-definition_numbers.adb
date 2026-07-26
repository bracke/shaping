with Shaping.Errors;

package body Shaping.Internal.Definition_Numbers is
   use type Interfaces.Unsigned_64;

   function Add_Digit
     (Base  : Natural;
      Digit : Natural;
      Value : in out Interfaces.Unsigned_64) return Results.Status;

   function Digit_Value
     (Value : Character;
      Digit : out Natural) return Boolean;

   function Failure return Results.Status;

   function Parse_Base
     (Text  : String;
      First : Natural;
      Last  : Natural;
      Base  : out Natural) return Results.Status;

   function Parse_Digits
     (Text  : String;
      First : Natural;
      Last  : Natural;
      Base  : Natural;
      Value : out Interfaces.Unsigned_64) return Results.Status;

   function Add_Digit
     (Base  : Natural;
      Digit : Natural;
      Value : in out Interfaces.Unsigned_64) return Results.Status
   is
      Limit : constant Interfaces.Unsigned_64 :=
        Interfaces.Unsigned_64 (Interfaces.Unsigned_32'Last);
   begin
      if Value > Limit / Interfaces.Unsigned_64 (Base) then
         Value := 0;
         return Results.Failure (Errors.Arithmetic_Overflow);
      end if;

      Value := Value * Interfaces.Unsigned_64 (Base);
      if Interfaces.Unsigned_64 (Digit) > Limit - Value then
         Value := 0;
         return Results.Failure (Errors.Arithmetic_Overflow);
      end if;

      Value := Value + Interfaces.Unsigned_64 (Digit);
      return Results.Success;
   end Add_Digit;

   function Digit_Value
     (Value : Character;
      Digit : out Natural) return Boolean
   is
   begin
      if Value in '0' .. '9' then
         Digit := Character'Pos (Value) - Character'Pos ('0');
         return True;
      elsif Value in 'A' .. 'F' then
         Digit := Character'Pos (Value) - Character'Pos ('A') + 10;
         return True;
      elsif Value in 'a' .. 'f' then
         Digit := Character'Pos (Value) - Character'Pos ('a') + 10;
         return True;
      end if;

      Digit := 0;
      return False;
   end Digit_Value;

   function Failure return Results.Status is
   begin
      return Results.Failure (Errors.Invalid_Text);
   end Failure;

   function Parse_Base
     (Text  : String;
      First : Natural;
      Last  : Natural;
      Base  : out Natural) return Results.Status
   is
      Accumulated : Interfaces.Unsigned_64 := 0;
      Status : Results.Status;
   begin
      Base := 0;

      if First > Last then
         return Failure;
      end if;

      Status := Parse_Digits (Text, First, Last, 10, Accumulated);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Accumulated < 2 or else Accumulated > 16 then
         return Failure;
      end if;

      Base := Natural (Accumulated);
      return Results.Success;
   end Parse_Base;

   function Parse_Digits
     (Text  : String;
      First : Natural;
      Last  : Natural;
      Base  : Natural;
      Value : out Interfaces.Unsigned_64) return Results.Status
   is
      Digit : Natural;
      Previous_Was_Underscore : Boolean := False;
      Saw_Digit : Boolean := False;
      Status : Results.Status;
   begin
      Value := 0;

      if First > Last then
         return Failure;
      end if;

      for Index in First .. Last loop
         if Text (Index) = '_' then
            if not Saw_Digit or else Previous_Was_Underscore then
               Value := 0;
               return Failure;
            end if;

            Previous_Was_Underscore := True;
         else
            if not Digit_Value (Text (Index), Digit) or else Digit >= Base then
               Value := 0;
               return Failure;
            end if;

            Status := Add_Digit (Base, Digit, Value);
            if not Results.Is_Success (Status) then
               Value := 0;
               return Status;
            end if;

            Saw_Digit := True;
            Previous_Was_Underscore := False;
         end if;
      end loop;

      if not Saw_Digit or else Previous_Was_Underscore then
         Value := 0;
         return Failure;
      end if;

      return Results.Success;
   end Parse_Digits;

   function Parse_U32
     (Text  : String;
      Value : out Interfaces.Unsigned_32) return Results.Status
   is
      First_Hash : Natural := 0;
      Second_Hash : Natural := 0;
      Base : Natural := 10;
      Wide_Value : Interfaces.Unsigned_64;
      Status : Results.Status;
   begin
      Value := 0;

      if Text'Length = 0 then
         return Failure;
      end if;

      for Index in Text'Range loop
         if Text (Index) = '#' then
            if First_Hash = 0 then
               First_Hash := Index;
            elsif Second_Hash = 0 then
               Second_Hash := Index;
            else
               return Failure;
            end if;
         end if;
      end loop;

      if First_Hash = 0 then
         Status := Parse_Digits (Text, Text'First, Text'Last, 10, Wide_Value);
      elsif Second_Hash = 0
        or else First_Hash = Text'First
        or else Second_Hash < First_Hash + 2
      then
         return Failure;
      else
         Status := Parse_Base (Text, Text'First, First_Hash - 1, Base);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         Status :=
           Parse_Digits (Text, First_Hash + 1, Second_Hash - 1, Base, Wide_Value);
         if Results.Is_Success (Status) and then Second_Hash /= Text'Last then
            Status := Failure;
         end if;
      end if;

      if not Results.Is_Success (Status) then
         Value := 0;
         return Status;
      end if;

      Value := Interfaces.Unsigned_32 (Wide_Value);
      return Results.Success;
   end Parse_U32;

end Shaping.Internal.Definition_Numbers;
