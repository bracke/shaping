with Interfaces;
with Shaping.Errors;

package body Shaping.Internal.Unicode_Property_Generation
  with SPARK_Mode
is
   function Empty_Model return Script_Range_Model;

   function Span_Equals
     (Source : String;
      Span   : Unicode_Property_Importer.Source_Span;
      Text   : String) return Boolean;

   procedure Resolve_Script_Checked
     (Source : String;
      Span   : Unicode_Property_Importer.Source_Span;
      Script : out Shaping.Unicode.Script_Property;
      Valid  : out Boolean);

   function Empty_Model return Script_Range_Model is
   begin
      return (Ranges => [others => <>], Total => 0);
   end Empty_Model;

   function Span_Equals
     (Source : String;
      Span   : Unicode_Property_Importer.Source_Span;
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

   procedure Resolve_Script_Checked
     (Source : String;
      Span   : Unicode_Property_Importer.Source_Span;
      Script : out Shaping.Unicode.Script_Property;
      Valid  : out Boolean)
   is
   begin
      Script := Shaping.Unicode.Unknown_Script_Property;
      Valid := True;

      if Span_Equals (Source, Span, "Unknown") then
         Script := Shaping.Unicode.Unknown_Script_Property;
      elsif Span_Equals (Source, Span, "Common") then
         Script := Shaping.Unicode.Common;
      elsif Span_Equals (Source, Span, "Inherited") then
         Script := Shaping.Unicode.Inherited;
      elsif Span_Equals (Source, Span, "Latin") then
         Script := Shaping.Unicode.Latin;
      elsif Span_Equals (Source, Span, "Greek") then
         Script := Shaping.Unicode.Greek;
      elsif Span_Equals (Source, Span, "Cyrillic") then
         Script := Shaping.Unicode.Cyrillic;
      elsif Span_Equals (Source, Span, "Hebrew") then
         Script := Shaping.Unicode.Hebrew;
      elsif Span_Equals (Source, Span, "Arabic") then
         Script := Shaping.Unicode.Arabic;
      elsif Span_Equals (Source, Span, "Devanagari") then
         Script := Shaping.Unicode.Devanagari;
      elsif Span_Equals (Source, Span, "Bengali") then
         Script := Shaping.Unicode.Bengali;
      elsif Span_Equals (Source, Span, "Thai") then
         Script := Shaping.Unicode.Thai;
      elsif Span_Equals (Source, Span, "Lao") then
         Script := Shaping.Unicode.Lao;
      elsif Span_Equals (Source, Span, "Tibetan") then
         Script := Shaping.Unicode.Tibetan;
      elsif Span_Equals (Source, Span, "Hangul") then
         Script := Shaping.Unicode.Hangul;
      else
         Valid := False;
      end if;
   end Resolve_Script_Checked;

   function Compile_Script_Ranges
     (Source   : not null access constant String;
      Imported : Unicode_Property_Importer.Property_Range_File;
      Model    : out Script_Range_Model) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Compile_Script_Ranges_Checked (Source, Imported, Model, Status);
      return Status;
   end Compile_Script_Ranges;

   procedure Compile_Script_Ranges_Checked
     (Source   : not null access constant String;
      Imported : Unicode_Property_Importer.Property_Range_File;
      Model    : out Script_Range_Model;
      Status   : out Results.Status)
   is
      Script : Shaping.Unicode.Script_Property;
      Valid : Boolean;
   begin
      Model := Empty_Model;

      for Index in 1 .. Unicode_Property_Importer.Range_Count (Imported) loop
         Resolve_Script_Checked
           (Source.all,
            Unicode_Property_Importer.Property_Name_Span (Imported, Index),
            Script,
            Valid);
         if not Valid then
            Model := Empty_Model;
            Status := Results.Failure (Errors.Invalid_Text);
            return;
         end if;

         Model.Total := Model.Total + 1;
         Model.Ranges (Model.Total) :=
           (First => Unicode_Property_Importer.First_Code (Imported, Index),
            Last => Unicode_Property_Importer.Last_Code (Imported, Index),
            Script => Script);
      end loop;

      Status := Results.Success;
   end Compile_Script_Ranges_Checked;

   function Script_Range_Count (Model : Script_Range_Model) return Natural is
   begin
      return Model.Total;
   end Script_Range_Count;

   function Script_First_Code
     (Model : Script_Range_Model;
      Index : Positive) return Code_Point
   is
   begin
      if Index > Model.Total then
         return 0;
      end if;

      return Model.Ranges (Index).First;
   end Script_First_Code;

   function Script_Last_Code
     (Model : Script_Range_Model;
      Index : Positive) return Code_Point
   is
   begin
      if Index > Model.Total then
         return 0;
      end if;

      return Model.Ranges (Index).Last;
   end Script_Last_Code;

   function Range_Script
     (Model : Script_Range_Model;
      Index : Positive) return Shaping.Unicode.Script_Property
   is
   begin
      if Index > Model.Total then
         return Shaping.Unicode.Unknown_Script_Property;
      end if;

      return Model.Ranges (Index).Script;
   end Range_Script;

   function Script_For_Code
     (Model : Script_Range_Model;
      Value : Code_Point) return Shaping.Unicode.Script_Property
   is
      use type Interfaces.Unsigned_32;
      Scalar : constant Interfaces.Unsigned_32 := Interfaces.Unsigned_32 (Value);
   begin
      for Index in 1 .. Model.Total loop
         if Scalar >= Interfaces.Unsigned_32 (Model.Ranges (Index).First)
           and then Scalar <= Interfaces.Unsigned_32 (Model.Ranges (Index).Last)
         then
            return Model.Ranges (Index).Script;
         end if;
      end loop;

      return Shaping.Unicode.Unknown_Script_Property;
   end Script_For_Code;
end Shaping.Internal.Unicode_Property_Generation;
