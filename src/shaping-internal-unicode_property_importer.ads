with Shaping.Internal.Definition_Lexer;
with Shaping.Results;

package Shaping.Internal.Unicode_Property_Importer
  with SPARK_Mode
is
   Max_Ranges : constant Positive := 512;

   subtype Source_Span is Definition_Lexer.Source_Span;

   type Property_Range_File is private;

   --  Import UCD property ranges such as Scripts.txt into a bounded model.
   --  @param Source Source text containing UCD range lines.
   --  @param Model Imported property range model returned on success.
   --  @return Success unless input is malformed, overlapping, or exceeds capacity.
   function Import
     (Source : not null access constant String;
      Model  : out Property_Range_File) return Results.Status
      with SPARK_Mode => Off;

   procedure Import_Checked
     (Source : not null access constant String;
      Model  : out Property_Range_File;
      Status : out Results.Status);

   --  Return the number of imported property ranges.
   --  @param Model Imported property range model to inspect.
   --  @return Imported range count.
   function Range_Count (Model : Property_Range_File) return Natural;

   --  Return the first scalar in one imported range.
   --  @param Model Imported property range model to inspect.
   --  @param Index One-based range index.
   --  @return First scalar, or zero when Index is invalid.
   function First_Code
     (Model : Property_Range_File;
      Index : Positive) return Code_Point;

   --  Return the last scalar in one imported range.
   --  @param Model Imported property range model to inspect.
   --  @param Index One-based range index.
   --  @return Last scalar, or zero when Index is invalid.
   function Last_Code
     (Model : Property_Range_File;
      Index : Positive) return Code_Point;

   --  Return the source span naming one imported property value.
   --  @param Model Imported property range model to inspect.
   --  @param Index One-based range index.
   --  @return Property name span, or zero span when Index is invalid.
   function Property_Name_Span
     (Model : Property_Range_File;
      Index : Positive) return Source_Span;

private
   type Property_Range is record
      First : Code_Point := 0;
      Last : Code_Point := 0;
      Name : Source_Span := (First => 0, Last => 0);
   end record;

   type Property_Range_Array is array (Positive range 1 .. Max_Ranges)
     of Property_Range;

   type Property_Range_File is record
      Ranges : Property_Range_Array := [others => <>];
      Total : Natural range 0 .. Max_Ranges := 0;
   end record;
end Shaping.Internal.Unicode_Property_Importer;
