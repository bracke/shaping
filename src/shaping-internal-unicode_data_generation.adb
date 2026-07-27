with Interfaces;
with Shaping.Errors;

package body Shaping.Internal.Unicode_Data_Generation is
   function Empty_Model return Unicode_Record_Model;

   function Span_Equals
     (Source : String;
      Span   : Unicode_Data_Importer.Source_Span;
      Text   : String) return Boolean;

   function Resolve_Category
     (Source   : String;
      Span     : Unicode_Data_Importer.Source_Span;
      Category : out Shaping.Unicode.General_Category_Kind) return Boolean;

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
            CCC => Unicode_Data_Importer.Canonical_Combining_Class (Imported, Index));
      end loop;

      return Results.Success;
   end Compile_Records;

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
      use type Interfaces.Unsigned_32;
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
      use type Interfaces.Unsigned_32;
      Scalar : constant Interfaces.Unsigned_32 := Interfaces.Unsigned_32 (Value);
   begin
      for Index in 1 .. Model.Total loop
         if Scalar = Interfaces.Unsigned_32 (Model.Records (Index).Code) then
            return Model.Records (Index).CCC;
         end if;
      end loop;

      return 0;
   end Canonical_Combining_Class_Of;
end Shaping.Internal.Unicode_Data_Generation;
