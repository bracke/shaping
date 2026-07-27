with Interfaces;
with Shaping.Errors;

package body Shaping.Internal.Unicode_Data_Importer is
   use type Interfaces.Unsigned_32;

   Field_Count : constant Positive := 15;

   type Field_Span_Array is array (Positive range 1 .. Field_Count)
     of Source_Span;

   function Empty_Model return Unicode_Data_File;

   function Hex_Value
     (Value : Character;
      Digit : out Interfaces.Unsigned_32) return Boolean;

   function Parse_Code
     (Source : String;
      Span   : Source_Span;
      Value  : out Interfaces.Unsigned_32) return Results.Status;

   function Parse_CCC
     (Source : String;
      Span   : Source_Span;
      Value  : out Natural) return Results.Status;

   function Split_Fields
     (Line_First : Natural;
      Line_Last  : Natural;
      Source     : String;
      Fields     : out Field_Span_Array) return Results.Status;

   function Empty_Model return Unicode_Data_File is
   begin
      return (Records => [others => <>], Total => 0);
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
      Span   : Source_Span;
      Value  : out Interfaces.Unsigned_32) return Results.Status
   is
      First : constant Natural := Natural (Span.First);
      Last : constant Natural := Natural (Span.Last);
      Digit : Interfaces.Unsigned_32;
   begin
      Value := 0;
      if First = 0 or else Last < First then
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

   function Parse_CCC
     (Source : String;
      Span   : Source_Span;
      Value  : out Natural) return Results.Status
   is
      First : constant Natural := Natural (Span.First);
      Last : constant Natural := Natural (Span.Last);
   begin
      Value := 0;
      if First = 0 or else Last < First then
         return Results.Failure (Errors.Invalid_Text);
      end if;

      for Index in First .. Last loop
         if Source (Index) not in '0' .. '9' then
            Value := 0;
            return Results.Failure (Errors.Invalid_Text);
         end if;

         if Value > (255 - (Character'Pos (Source (Index)) - Character'Pos ('0'))) / 10 then
            Value := 0;
            return Results.Failure (Errors.Invalid_Text);
         end if;

         Value := Value * 10 + Character'Pos (Source (Index)) - Character'Pos ('0');
      end loop;

      return Results.Success;
   end Parse_CCC;

   function Split_Fields
     (Line_First : Natural;
      Line_Last  : Natural;
      Source     : String;
      Fields     : out Field_Span_Array) return Results.Status
   is
      Field_Index : Positive := 1;
      Field_First : Natural := Line_First;
   begin
      Fields := [others => (First => 0, Last => 0)];
      for Index in Line_First .. Line_Last loop
         if Source (Index) = ';' then
            if Field_Index > Field_Count then
               return Results.Failure (Errors.Invalid_Text);
            end if;

            Fields (Field_Index) :=
              (First => Definition_Lexer.Source_Position (Field_First),
               Last => Definition_Lexer.Source_Position (Index - 1));
            Field_Index := Field_Index + 1;
            Field_First := Index + 1;
         end if;
      end loop;

      if Field_Index /= Field_Count then
         return Results.Failure (Errors.Invalid_Text);
      end if;

      Fields (Field_Index) :=
        (First => Definition_Lexer.Source_Position (Field_First),
         Last => Definition_Lexer.Source_Position (Line_Last));
      return Results.Success;
   end Split_Fields;

   function Import
     (Source : not null access constant String;
      Model  : out Unicode_Data_File) return Results.Status
   is
      Line_First : Natural := Source'First;
      Line_Last : Natural;
      Next_Line_First : Natural;
      Fields : Field_Span_Array;
      Code_Value : Interfaces.Unsigned_32;
      Class_Value : Natural;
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

         if Line_First <= Line_Last then
            Status := Split_Fields (Line_First, Line_Last, Source.all, Fields);
            if not Results.Is_Success (Status) then
               Model := Empty_Model;
               return Status;
            end if;

            Status := Parse_Code (Source.all, Fields (1), Code_Value);
            if not Results.Is_Success (Status) then
               Model := Empty_Model;
               return Status;
            end if;

            Status := Parse_CCC (Source.all, Fields (4), Class_Value);
            if not Results.Is_Success (Status) then
               Model := Empty_Model;
               return Status;
            end if;

            if Natural (Fields (3).First) = 0
              or else Natural (Fields (3).Last) < Natural (Fields (3).First)
              or else Model.Total = Max_Records
              or else (Model.Total > 0
                       and then Code_Value <= Interfaces.Unsigned_32 (Model.Records (Model.Total).Code))
            then
               Model := Empty_Model;
               return Results.Failure (Errors.Invalid_Text);
            end if;

            Model.Total := Model.Total + 1;
            Model.Records (Model.Total) :=
              (Code => Code_Point (Code_Value),
               Category => Fields (3),
               CCC => Class_Value,
               Decomposition => Fields (6));
         end if;

         Line_First := Next_Line_First;
      end loop;

      return Results.Success;
   end Import;

   function Record_Count (Model : Unicode_Data_File) return Natural is
   begin
      return Model.Total;
   end Record_Count;

   function Code
     (Model : Unicode_Data_File;
      Index : Positive) return Code_Point
   is
   begin
      if Index > Model.Total then
         return 0;
      end if;

      return Model.Records (Index).Code;
   end Code;

   function General_Category_Span
     (Model : Unicode_Data_File;
      Index : Positive) return Source_Span
   is
   begin
      if Index > Model.Total then
         return (First => 0, Last => 0);
      end if;

      return Model.Records (Index).Category;
   end General_Category_Span;

   function Canonical_Combining_Class
     (Model : Unicode_Data_File;
      Index : Positive) return Natural
   is
   begin
      if Index > Model.Total then
         return 0;
      end if;

      return Model.Records (Index).CCC;
   end Canonical_Combining_Class;

   function Decomposition_Span
     (Model : Unicode_Data_File;
      Index : Positive) return Source_Span
   is
   begin
      if Index > Model.Total
        or else Natural (Model.Records (Index).Decomposition.Last)
                < Natural (Model.Records (Index).Decomposition.First)
      then
         return (First => 0, Last => 0);
      end if;

      return Model.Records (Index).Decomposition;
   end Decomposition_Span;
end Shaping.Internal.Unicode_Data_Importer;
