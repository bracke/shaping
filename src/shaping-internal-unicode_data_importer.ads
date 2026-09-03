with Shaping.Internal.Definition_Lexer;
with Shaping.Results;

package Shaping.Internal.Unicode_Data_Importer
  with SPARK_Mode
is
   Max_Records : constant Positive := 512;

   subtype Source_Span is Definition_Lexer.Source_Span;

   type Unicode_Data_File is private;

   --  Import UnicodeData.txt records into a bounded source model.
   --  @param Source Source text containing UnicodeData.txt rows.
   --  @param Model Imported UnicodeData model returned on success.
   --  @return Success unless input is malformed, duplicated, unsorted, or exceeds capacity.
   function Import
     (Source : not null access constant String;
      Model  : out Unicode_Data_File) return Results.Status
      with SPARK_Mode => Off;

   procedure Import_Checked
     (Source : not null access constant String;
      Model  : out Unicode_Data_File;
      Status : out Results.Status);

   --  Return the number of imported UnicodeData records.
   --  @param Model Imported UnicodeData model to inspect.
   --  @return Imported record count.
   function Record_Count (Model : Unicode_Data_File) return Natural;

   --  Return the scalar value for one imported record.
   --  @param Model Imported UnicodeData model to inspect.
   --  @param Index One-based record index.
   --  @return Scalar value, or zero when Index is invalid.
   function Code
     (Model : Unicode_Data_File;
      Index : Positive) return Code_Point;

   --  Return the general-category field span for one imported record.
   --  @param Model Imported UnicodeData model to inspect.
   --  @param Index One-based record index.
   --  @return Field span, or zero span when Index is invalid.
   function General_Category_Span
     (Model : Unicode_Data_File;
      Index : Positive) return Source_Span;

   --  Return the canonical combining class for one imported record.
   --  @param Model Imported UnicodeData model to inspect.
   --  @param Index One-based record index.
   --  @return Canonical combining class, or zero when Index is invalid.
   function Canonical_Combining_Class
     (Model : Unicode_Data_File;
      Index : Positive) return Natural;

   --  Return the decomposition-mapping field span for one imported record.
   --  @param Model Imported UnicodeData model to inspect.
   --  @param Index One-based record index.
   --  @return Field span, or zero span when Index is invalid or empty.
   function Decomposition_Span
     (Model : Unicode_Data_File;
      Index : Positive) return Source_Span;

private
   type Unicode_Data_Record is record
      Code : Code_Point := 0;
      Category : Source_Span := (First => 0, Last => 0);
      CCC : Natural := 0;
      Decomposition : Source_Span := (First => 0, Last => 0);
   end record;

   type Unicode_Data_Record_Array is array (Positive range 1 .. Max_Records)
     of Unicode_Data_Record;

   type Unicode_Data_File is record
      Records : Unicode_Data_Record_Array := [others => <>];
      Total : Natural range 0 .. Max_Records := 0;
   end record;
end Shaping.Internal.Unicode_Data_Importer;
