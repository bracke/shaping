with Interfaces;
with Shaping.Errors;

package body Shaping.Internal.Unicode_Data_Generation is
   use type Interfaces.Unsigned_32;

   function Empty_Model return Unicode_Record_Model;

   function Span_Equals
     (Source : String;
      Span   : Unicode_Data_Importer.Source_Span;
      Text   : String) return Boolean;

   function Resolve_Category
     (Source   : String;
      Span     : Unicode_Data_Importer.Source_Span;
      Category : out Shaping.Unicode.General_Category_Kind) return Boolean;

   function Hex_Value
     (Value : Character;
      Digit : out Interfaces.Unsigned_32) return Boolean;

   function Parse_Code
     (Source : String;
      First  : Natural;
      Last   : Natural;
      Value  : out Interfaces.Unsigned_32) return Results.Status;

   function Parse_Decomposition
     (Source  : String;
      Span    : Unicode_Data_Importer.Source_Span;
      Mapping : out Code_Point_Array;
      Length  : out Natural) return Results.Status;

   function Empty_Model return Unicode_Record_Model is
   begin
      return (Records => [others => <>], Total => 0);
   end Empty_Model;

   function Span_Equals
     (Source : String;
      Span   : Unicode_Data_Importer.Source_Span;
      Text   : String) return Boolean
   is
      First : constant Natural := Natural (Span.First);
      Last : constant Natural := Natural (Span.Last);
   begin
      if First = 0
        or else First < Source'First
        or else Last > Source'Last
        or else Last < First
        or else Last - First + 1 /= Text'Length
      then
         return False;
      end if;

      for Offset in 0 .. Text'Length - 1 loop
         if Source (First + Offset) /= Text (Text'First + Offset) then
            return False;
         end if;
      end loop;

      return True;
   end Span_Equals;

   function Resolve_Category
     (Source   : String;
      Span     : Unicode_Data_Importer.Source_Span;
      Category : out Shaping.Unicode.General_Category_Kind) return Boolean
   is
   begin
      Category := Shaping.Unicode.Other_Category;

      if Span_Equals (Source, Span, "Lu") then
         Category := Shaping.Unicode.Uppercase_Letter;
      elsif Span_Equals (Source, Span, "Ll") then
         Category := Shaping.Unicode.Lowercase_Letter;
      elsif Span_Equals (Source, Span, "Lo") then
         Category := Shaping.Unicode.Other_Letter;
      elsif Span_Equals (Source, Span, "Mn") then
         Category := Shaping.Unicode.Nonspacing_Mark;
      elsif Span_Equals (Source, Span, "Nd") then
         Category := Shaping.Unicode.Decimal_Number;
      elsif Span_Equals (Source, Span, "Zs") then
         Category := Shaping.Unicode.Space_Separator;
      elsif Span_Equals (Source, Span, "Cf") then
         Category := Shaping.Unicode.Format;
      elsif Span_Equals (Source, Span, "Cn") then
         Category := Shaping.Unicode.Other_Category;
      else
         return False;
      end if;

      return True;
   end Resolve_Category;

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

   function Parse_Decomposition
     (Source  : String;
      Span    : Unicode_Data_Importer.Source_Span;
      Mapping : out Code_Point_Array;
      Length  : out Natural) return Results.Status
   is
      First : Natural := Natural (Span.First);
      Last : constant Natural := Natural (Span.Last);
      Item_First : Natural;
      Value : Interfaces.Unsigned_32;
      Status : Results.Status;
   begin
      Mapping := [Mapping'Range => 0];
      Length := 0;

      if First = 0 or else Last < First then
         return Results.Success;
      end if;

      if Source (First) = '<' then
         return Results.Failure (Errors.Invalid_Text);
      end if;

      while First <= Last loop
         Item_First := First;
         while First <= Last and then Source (First) /= ' ' loop
            First := First + 1;
         end loop;

         if Length = Mapping'Length then
            Mapping := [Mapping'Range => 0];
            Length := 0;
            return Results.Failure (Errors.Capacity_Exceeded);
         end if;

         Status := Parse_Code (Source, Item_First, First - 1, Value);
         if not Results.Is_Success (Status) then
            Mapping := [Mapping'Range => 0];
            Length := 0;
            return Status;
         end if;

         Length := Length + 1;
         Mapping (Mapping'First + Length - 1) := Code_Point (Value);

         while First <= Last and then Source (First) = ' ' loop
            First := First + 1;
         end loop;
      end loop;

      return Results.Success;
   end Parse_Decomposition;

   function Compile_Records
     (Source   : not null access constant String;
      Imported : Unicode_Data_Importer.Unicode_Data_File;
      Model    : out Unicode_Record_Model) return Results.Status
   is
      Category : Shaping.Unicode.General_Category_Kind;
   begin
      Model := Empty_Model;

      for Index in 1 .. Unicode_Data_Importer.Record_Count (Imported) loop
         if not Resolve_Category
           (Source.all,
            Unicode_Data_Importer.General_Category_Span (Imported, Index),
            Category)
         then
            Model := Empty_Model;
            return Results.Failure (Errors.Invalid_Text);
         end if;

         Model.Total := Model.Total + 1;
         Model.Records (Model.Total) :=
           (Code => Unicode_Data_Importer.Code (Imported, Index),
            Category => Category,
            CCC => Unicode_Data_Importer.Canonical_Combining_Class (Imported, Index),
            Decomposition_Length => 0,
            Decomposition => [others => 0]);
      end loop;

      return Results.Success;
   end Compile_Records;

   function Compile_Records_With_Decomposition
     (Source   : not null access constant String;
      Imported : Unicode_Data_Importer.Unicode_Data_File;
      Model    : out Unicode_Record_Model) return Results.Status
   is
      Status : Results.Status;
   begin
      Status := Compile_Records (Source, Imported, Model);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      for Index in 1 .. Model.Total loop
         Status :=
           Parse_Decomposition
             (Source.all,
              Unicode_Data_Importer.Decomposition_Span (Imported, Index),
              Model.Records (Index).Decomposition,
              Model.Records (Index).Decomposition_Length);
         if not Results.Is_Success (Status) then
            Model := Empty_Model;
            return Status;
         end if;
      end loop;

      return Results.Success;
   end Compile_Records_With_Decomposition;

   function Record_Count (Model : Unicode_Record_Model) return Natural is
   begin
      return Model.Total;
   end Record_Count;

   function Code
     (Model : Unicode_Record_Model;
      Index : Positive) return Code_Point
   is
   begin
      if Index > Model.Total then
         return 0;
      end if;

      return Model.Records (Index).Code;
   end Code;

   function Category
     (Model : Unicode_Record_Model;
      Index : Positive) return Shaping.Unicode.General_Category_Kind
   is
   begin
      if Index > Model.Total then
         return Shaping.Unicode.Other_Category;
      end if;

      return Model.Records (Index).Category;
   end Category;

   function Canonical_Combining_Class
     (Model : Unicode_Record_Model;
      Index : Positive) return Natural
   is
   begin
      if Index > Model.Total then
         return 0;
      end if;

      return Model.Records (Index).CCC;
   end Canonical_Combining_Class;

   function Category_Of
     (Model : Unicode_Record_Model;
      Value : Code_Point) return Shaping.Unicode.General_Category_Kind
   is
      Scalar : constant Interfaces.Unsigned_32 := Interfaces.Unsigned_32 (Value);
   begin
      for Index in 1 .. Model.Total loop
         if Scalar = Interfaces.Unsigned_32 (Model.Records (Index).Code) then
            return Model.Records (Index).Category;
         end if;
      end loop;

      return Shaping.Unicode.Other_Category;
   end Category_Of;

   function Canonical_Combining_Class_Of
     (Model : Unicode_Record_Model;
      Value : Code_Point) return Natural
   is
      Scalar : constant Interfaces.Unsigned_32 := Interfaces.Unsigned_32 (Value);
   begin
      for Index in 1 .. Model.Total loop
         if Scalar = Interfaces.Unsigned_32 (Model.Records (Index).Code) then
            return Model.Records (Index).CCC;
         end if;
      end loop;

      return 0;
   end Canonical_Combining_Class_Of;

   function Decomposition_Length
     (Model : Unicode_Record_Model;
      Index : Positive) return Natural
   is
   begin
      if Index > Model.Total then
         return 0;
      end if;

      return Model.Records (Index).Decomposition_Length;
   end Decomposition_Length;

   function Decomposition_Code
     (Model : Unicode_Record_Model;
      Index : Positive;
      Item  : Positive) return Code_Point
   is
   begin
      if Index > Model.Total
        or else Item > Model.Records (Index).Decomposition_Length
      then
         return 0;
      end if;

      return Model.Records (Index).Decomposition (Item);
   end Decomposition_Code;
end Shaping.Internal.Unicode_Data_Generation;
