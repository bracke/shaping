with Interfaces;
with Shaping.Errors;

package body Shaping.Internal.Unicode_Data_Generation
  with SPARK_Mode
is
   use type Interfaces.Unsigned_32;

   function Empty_Model return Unicode_Record_Model;

   function Span_Equals
     (Source : String;
      Span   : Unicode_Data_Importer.Source_Span;
      Text   : String) return Boolean;

   procedure Resolve_Category_Checked
     (Source   : String;
      Span     : Unicode_Data_Importer.Source_Span;
      Category : out Shaping.Unicode.General_Category_Kind;
      Valid    : out Boolean);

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

   procedure Parse_Decomposition_Checked
     (Source  : String;
      Span    : Unicode_Data_Importer.Source_Span;
      Mapping : out Code_Point_Array;
      Length  : out Natural;
      Status  : out Results.Status);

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

   procedure Resolve_Category_Checked
     (Source   : String;
      Span     : Unicode_Data_Importer.Source_Span;
      Category : out Shaping.Unicode.General_Category_Kind;
      Valid    : out Boolean)
   is
   begin
      Category := Shaping.Unicode.Other_Category;
      Valid := True;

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
         Valid := False;
      end if;
   end Resolve_Category_Checked;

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

   procedure Parse_Decomposition_Checked
     (Source  : String;
      Span    : Unicode_Data_Importer.Source_Span;
      Mapping : out Code_Point_Array;
      Length  : out Natural;
      Status  : out Results.Status)
   is
      First : Natural := Natural (Span.First);
      Last : constant Natural := Natural (Span.Last);
      Item_First : Natural;
      Value : Interfaces.Unsigned_32;
   begin
      Mapping := [Mapping'Range => 0];
      Length := 0;

      if First = 0 or else Last < First then
         Status := Results.Success;
         return;
      end if;

      if Source (First) = '<' then
         Status := Results.Failure (Errors.Invalid_Text);
         return;
      end if;

      while First <= Last loop
         Item_First := First;
         while First <= Last and then Source (First) /= ' ' loop
            First := First + 1;
         end loop;

         if Length = Mapping'Length then
            Mapping := [Mapping'Range => 0];
            Length := 0;
            Status := Results.Failure (Errors.Capacity_Exceeded);
            return;
         end if;

         Parse_Code_Checked (Source, Item_First, First - 1, Value, Status);
         if not Results.Is_Success (Status) then
            Mapping := [Mapping'Range => 0];
            Length := 0;
            return;
         end if;

         Length := Length + 1;
         Mapping (Mapping'First + Length - 1) := Code_Point (Value);

         while First <= Last and then Source (First) = ' ' loop
            First := First + 1;
         end loop;
      end loop;

      Status := Results.Success;
   end Parse_Decomposition_Checked;

   function Compile_Records
     (Source   : not null access constant String;
      Imported : Unicode_Data_Importer.Unicode_Data_File;
      Model    : out Unicode_Record_Model) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Compile_Records_Checked (Source, Imported, Model, Status);
      return Status;
   end Compile_Records;

   procedure Compile_Records_Checked
     (Source   : not null access constant String;
      Imported : Unicode_Data_Importer.Unicode_Data_File;
      Model    : out Unicode_Record_Model;
      Status   : out Results.Status)
   is
      Category : Shaping.Unicode.General_Category_Kind;
      Valid : Boolean;
   begin
      Model := Empty_Model;

      for Index in 1 .. Unicode_Data_Importer.Record_Count (Imported) loop
         Resolve_Category_Checked
           (Source.all,
            Unicode_Data_Importer.General_Category_Span (Imported, Index),
            Category,
            Valid);
         if not Valid then
            Model := Empty_Model;
            Status := Results.Failure (Errors.Invalid_Text);
            return;
         end if;

         Model.Total := Model.Total + 1;
         Model.Records (Model.Total) :=
           (Code => Unicode_Data_Importer.Code (Imported, Index),
            Category => Category,
            CCC => Unicode_Data_Importer.Canonical_Combining_Class (Imported, Index),
            Decomposition_Length => 0,
            Decomposition => [others => 0]);
      end loop;

      Status := Results.Success;
   end Compile_Records_Checked;

   function Compile_Records_With_Decomposition
     (Source   : not null access constant String;
      Imported : Unicode_Data_Importer.Unicode_Data_File;
      Model    : out Unicode_Record_Model) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Compile_Records_With_Decomposition_Checked (Source, Imported, Model, Status);
      return Status;
   end Compile_Records_With_Decomposition;

   procedure Compile_Records_With_Decomposition_Checked
     (Source   : not null access constant String;
      Imported : Unicode_Data_Importer.Unicode_Data_File;
      Model    : out Unicode_Record_Model;
      Status   : out Results.Status)
   is
   begin
      Compile_Records_Checked (Source, Imported, Model, Status);
      if not Results.Is_Success (Status) then
         return;
      end if;

      for Index in 1 .. Model.Total loop
         Parse_Decomposition_Checked
           (Source.all,
            Unicode_Data_Importer.Decomposition_Span (Imported, Index),
            Model.Records (Index).Decomposition,
            Model.Records (Index).Decomposition_Length,
            Status);
         if not Results.Is_Success (Status) then
            Model := Empty_Model;
            return;
         end if;
      end loop;

      Status := Results.Success;
   end Compile_Records_With_Decomposition_Checked;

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
