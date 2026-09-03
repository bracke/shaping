with Interfaces;
with Shaping.Errors;

package body Shaping.Internal.Unicode_Property_Importer
  with SPARK_Mode
is
   use type Interfaces.Unsigned_32;

   function Empty_Model return Property_Range_File;

   procedure Hex_Value_Checked
     (Value : Character;
      Digit : out Interfaces.Unsigned_32;
      Valid : out Boolean);

   procedure Parse_Code_Checked
     (Source : String;
      First  : Natural;
      Last   : Natural;
      Value  : out Interfaces.Unsigned_32;
      Status : out Results.Status);

   function Empty_Model return Property_Range_File is
   begin
      return (Ranges => [others => <>], Total => 0);
   end Empty_Model;

   procedure Hex_Value_Checked
     (Value : Character;
      Digit : out Interfaces.Unsigned_32;
      Valid : out Boolean)
   is
   begin
      Digit := 0;
      Valid := True;
      if Value in '0' .. '9' then
         Digit := Interfaces.Unsigned_32 (Character'Pos (Value) - Character'Pos ('0'));
      elsif Value in 'A' .. 'F' then
         Digit := Interfaces.Unsigned_32 (Character'Pos (Value) - Character'Pos ('A') + 10);
      elsif Value in 'a' .. 'f' then
         Digit := Interfaces.Unsigned_32 (Character'Pos (Value) - Character'Pos ('a') + 10);
      else
         Valid := False;
      end if;
   end Hex_Value_Checked;

   procedure Parse_Code_Checked
     (Source : String;
      First  : Natural;
      Last   : Natural;
      Value  : out Interfaces.Unsigned_32;
      Status : out Results.Status)
   is
      Digit : Interfaces.Unsigned_32;
      Valid : Boolean;
   begin
      Value := 0;
      if First > Last then
         Status := Results.Failure (Errors.Invalid_Text);
         return;
      end if;

      for Index in First .. Last loop
         Hex_Value_Checked (Source (Index), Digit, Valid);
         if not Valid then
            Value := 0;
            Status := Results.Failure (Errors.Invalid_Text);
            return;
         end if;

         if Value > (16#10_FFFF# - Digit) / 16 then
            Value := 0;
            Status := Results.Failure (Errors.Arithmetic_Overflow);
            return;
         end if;

         Value := Value * 16 + Digit;
      end loop;

      if Value > 16#10_FFFF# or else Value in 16#D800# .. 16#DFFF# then
         Value := 0;
         Status := Results.Failure (Errors.Invalid_Text);
         return;
      end if;

      Status := Results.Success;
   end Parse_Code_Checked;

   function Import
     (Source : not null access constant String;
      Model  : out Property_Range_File) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Import_Checked (Source, Model, Status);
      return Status;
   end Import;

   procedure Import_Checked
     (Source : not null access constant String;
      Model  : out Property_Range_File;
      Status : out Results.Status)
   is
      Line_First : Natural := Source'First;
      Line_Last : Natural;
      Next_Line_First : Natural;
      Hash : Natural;
      Semicolon : Natural;
      Range_Dot : Natural;
      Code_First : Natural;
      Code_Last : Natural;
      Name_First : Natural;
      Name_Last : Natural;
      First_Value : Interfaces.Unsigned_32;
      Last_Value : Interfaces.Unsigned_32;
   begin
      Model := Empty_Model;

      while Line_First <= Source'Last loop
         Line_Last := Line_First;
         while Line_Last <= Source'Last and then Source (Line_Last) /= Character'Val (10) loop
            Line_Last := Line_Last + 1;
         end loop;
         Next_Line_First := Line_Last + 1;
         Line_Last := Line_Last - 1;

         Hash := Line_First;
         while Hash <= Line_Last and then Source (Hash) /= '#' loop
            Hash := Hash + 1;
         end loop;
         if Hash <= Line_Last then
            Line_Last := Hash - 1;
         end if;

         while Line_First <= Line_Last and then Source (Line_First) = ' ' loop
            Line_First := Line_First + 1;
         end loop;
         while Line_Last >= Line_First and then Source (Line_Last) = ' ' loop
            Line_Last := Line_Last - 1;
         end loop;

         if Line_First <= Line_Last then
            Semicolon := Line_First;
            while Semicolon <= Line_Last and then Source (Semicolon) /= ';' loop
               Semicolon := Semicolon + 1;
            end loop;
            if Semicolon > Line_Last then
               Model := Empty_Model;
               Status := Results.Failure (Errors.Invalid_Text);
               return;
            end if;

            Code_First := Line_First;
            Code_Last := Semicolon - 1;
            while Code_Last >= Code_First and then Source (Code_Last) = ' ' loop
               Code_Last := Code_Last - 1;
            end loop;

            Range_Dot := Code_First;
            while Range_Dot + 1 <= Code_Last
              and then Source (Range_Dot .. Range_Dot + 1) /= ".."
            loop
               Range_Dot := Range_Dot + 1;
            end loop;

            if Range_Dot + 1 <= Code_Last then
               Parse_Code_Checked (Source.all, Code_First, Range_Dot - 1, First_Value, Status);
               if not Results.Is_Success (Status) then
                  Model := Empty_Model;
                  return;
               end if;

               Parse_Code_Checked (Source.all, Range_Dot + 2, Code_Last, Last_Value, Status);
            else
               Parse_Code_Checked (Source.all, Code_First, Code_Last, First_Value, Status);
               Last_Value := First_Value;
            end if;

            if not Results.Is_Success (Status) or else First_Value > Last_Value then
               Model := Empty_Model;
               Status := Results.Failure (Errors.Invalid_Text);
               return;
            end if;

            Name_First := Semicolon + 1;
            while Name_First <= Line_Last and then Source (Name_First) = ' ' loop
               Name_First := Name_First + 1;
            end loop;
            Name_Last := Line_Last;
            while Name_Last >= Name_First and then Source (Name_Last) = ' ' loop
               Name_Last := Name_Last - 1;
            end loop;

            if Name_First > Name_Last or else Model.Total = Max_Ranges then
               Model := Empty_Model;
               Status := Results.Failure (Errors.Invalid_Text);
               return;
            end if;

            if Model.Total > 0
              and then First_Value <= Interfaces.Unsigned_32 (Model.Ranges (Model.Total).Last)
            then
               Model := Empty_Model;
               Status := Results.Failure (Errors.Invalid_Text);
               return;
            end if;

            Model.Total := Model.Total + 1;
            Model.Ranges (Model.Total) :=
              (First => Code_Point (First_Value),
               Last => Code_Point (Last_Value),
               Name =>
                 (First => Definition_Lexer.Source_Position (Name_First),
                  Last => Definition_Lexer.Source_Position (Name_Last)));
         end if;

         Line_First := Next_Line_First;
      end loop;

      Status := Results.Success;
   end Import_Checked;

   function Range_Count (Model : Property_Range_File) return Natural is
   begin
      return Model.Total;
   end Range_Count;

   function First_Code
     (Model : Property_Range_File;
      Index : Positive) return Code_Point
   is
   begin
      if Index > Model.Total then
         return 0;
      end if;

      return Model.Ranges (Index).First;
   end First_Code;

   function Last_Code
     (Model : Property_Range_File;
      Index : Positive) return Code_Point
   is
   begin
      if Index > Model.Total then
         return 0;
      end if;

      return Model.Ranges (Index).Last;
   end Last_Code;

   function Property_Name_Span
     (Model : Property_Range_File;
      Index : Positive) return Source_Span
   is
   begin
      if Index > Model.Total then
         return (First => 0, Last => 0);
      end if;

      return Model.Ranges (Index).Name;
   end Property_Name_Span;
end Shaping.Internal.Unicode_Property_Importer;
