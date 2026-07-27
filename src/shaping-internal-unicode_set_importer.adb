with Interfaces;
with Shaping.Errors;

package body Shaping.Internal.Unicode_Set_Importer is
   use type Interfaces.Unsigned_32;

   function Empty_Model return Code_Point_Set_File;

   function Hex_Value
     (Value : Character;
      Digit : out Interfaces.Unsigned_32) return Boolean;

   function Parse_Code
     (Source : String;
      First  : Natural;
      Last   : Natural;
      Value  : out Interfaces.Unsigned_32) return Results.Status;

   function Empty_Model return Code_Point_Set_File is
   begin
      return (Ranges => [others => <>], Total => 0);
   end Empty_Model;

   function Hex_Value
     (Value : Character;
      Digit : out Interfaces.Unsigned_32) return Boolean
   is
   begin
      Digit := 0;
      if Value in '0' .. '9' then
         Digit := Interfaces.Unsigned_32 (Character'Pos (Value) - Character'Pos ('0'));
         return True;
      elsif Value in 'A' .. 'F' then
         Digit := Interfaces.Unsigned_32 (Character'Pos (Value) - Character'Pos ('A') + 10);
         return True;
      elsif Value in 'a' .. 'f' then
         Digit := Interfaces.Unsigned_32 (Character'Pos (Value) - Character'Pos ('a') + 10);
         return True;
      end if;

      return False;
   end Hex_Value;

   function Parse_Code
     (Source : String;
      First  : Natural;
      Last   : Natural;
      Value  : out Interfaces.Unsigned_32) return Results.Status
   is
      Digit : Interfaces.Unsigned_32;
   begin
      Value := 0;
      if First > Last then
         return Results.Failure (Errors.Invalid_Text);
      end if;

      for Index in First .. Last loop
         if not Hex_Value (Source (Index), Digit) then
            Value := 0;
            return Results.Failure (Errors.Invalid_Text);
         end if;

         if Value > (16#10_FFFF# - Digit) / 16 then
            Value := 0;
            return Results.Failure (Errors.Arithmetic_Overflow);
         end if;

         Value := Value * 16 + Digit;
      end loop;

      if Value > 16#10_FFFF# or else Value in 16#D800# .. 16#DFFF# then
         Value := 0;
         return Results.Failure (Errors.Invalid_Text);
      end if;

      return Results.Success;
   end Parse_Code;

   function Import
     (Source : not null access constant String;
      Model  : out Code_Point_Set_File) return Results.Status
   is
      Line_First : Natural := Source'First;
      Line_Last : Natural;
      Next_Line_First : Natural;
      Hash : Natural;
      Range_Dot : Natural;
      First_Value : Interfaces.Unsigned_32;
      Last_Value : Interfaces.Unsigned_32;
      Status : Results.Status;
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
            Range_Dot := Line_First;
            while Range_Dot + 1 <= Line_Last
              and then Source (Range_Dot .. Range_Dot + 1) /= ".."
            loop
               Range_Dot := Range_Dot + 1;
            end loop;

            if Range_Dot + 1 <= Line_Last then
               Status := Parse_Code (Source.all, Line_First, Range_Dot - 1, First_Value);
               if not Results.Is_Success (Status) then
                  Model := Empty_Model;
                  return Status;
               end if;

               Status := Parse_Code (Source.all, Range_Dot + 2, Line_Last, Last_Value);
            else
               Status := Parse_Code (Source.all, Line_First, Line_Last, First_Value);
               Last_Value := First_Value;
            end if;

            if not Results.Is_Success (Status) or else First_Value > Last_Value then
               Model := Empty_Model;
               return Results.Failure (Errors.Invalid_Text);
            end if;

            if Model.Total = Max_Ranges
              or else (Model.Total > 0
                       and then First_Value <= Interfaces.Unsigned_32 (Model.Ranges (Model.Total).Last))
            then
               Model := Empty_Model;
               return Results.Failure (Errors.Invalid_Text);
            end if;

            Model.Total := Model.Total + 1;
            Model.Ranges (Model.Total) :=
              (First => Code_Point (First_Value),
               Last => Code_Point (Last_Value));
         end if;

         Line_First := Next_Line_First;
      end loop;

      return Results.Success;
   end Import;

   function Range_Count (Model : Code_Point_Set_File) return Natural is
   begin
      return Model.Total;
   end Range_Count;

   function First_Code
     (Model : Code_Point_Set_File;
      Index : Positive) return Code_Point
   is
   begin
      if Index > Model.Total then
         return 0;
      end if;

      return Model.Ranges (Index).First;
   end First_Code;

   function Last_Code
     (Model : Code_Point_Set_File;
      Index : Positive) return Code_Point
   is
   begin
      if Index > Model.Total then
         return 0;
      end if;

      return Model.Ranges (Index).Last;
   end Last_Code;

   function Contains
     (Model : Code_Point_Set_File;
      Value : Code_Point) return Boolean
   is
      Scalar : constant Interfaces.Unsigned_32 := Interfaces.Unsigned_32 (Value);
   begin
      for Index in 1 .. Model.Total loop
         if Scalar >= Interfaces.Unsigned_32 (Model.Ranges (Index).First)
           and then Scalar <= Interfaces.Unsigned_32 (Model.Ranges (Index).Last)
         then
            return True;
         end if;
      end loop;

      return False;
   end Contains;
end Shaping.Internal.Unicode_Set_Importer;
