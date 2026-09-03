with Shaping.Internal.Unicode_Data_Importer;
with Shaping.Results;
with Shaping.Unicode;

package Shaping.Internal.Unicode_Data_Generation
  with SPARK_Mode
is
   Max_Compiled_Records : constant Positive :=
     Unicode_Data_Importer.Max_Records;
   Max_Decomposition_Length : constant Positive := 4;

   type Unicode_Record_Model is private;

   --  Compile imported UnicodeData records into typed generation data.
   --  @param Source Source text used to import UnicodeData.txt records.
   --  @param Imported Imported UnicodeData source model.
   --  @param Model Typed UnicodeData generation model returned on success.
   --  @return Success unless a general-category abbreviation is unknown.
   function Compile_Records
     (Source   : not null access constant String;
      Imported : Unicode_Data_Importer.Unicode_Data_File;
      Model    : out Unicode_Record_Model) return Results.Status
      with SPARK_Mode => Off;

   procedure Compile_Records_Checked
     (Source   : not null access constant String;
      Imported : Unicode_Data_Importer.Unicode_Data_File;
      Model    : out Unicode_Record_Model;
      Status   : out Results.Status);

   --  Compile imported UnicodeData records and canonical decomposition mappings.
   --  @param Source Source text used to import UnicodeData.txt records.
   --  @param Imported Imported UnicodeData source model.
   --  @param Model Typed UnicodeData generation model returned on success.
   --  @return Success unless a category or decomposition mapping is invalid.
   function Compile_Records_With_Decomposition
     (Source   : not null access constant String;
      Imported : Unicode_Data_Importer.Unicode_Data_File;
      Model    : out Unicode_Record_Model) return Results.Status
      with SPARK_Mode => Off;

   procedure Compile_Records_With_Decomposition_Checked
     (Source   : not null access constant String;
      Imported : Unicode_Data_Importer.Unicode_Data_File;
      Model    : out Unicode_Record_Model;
      Status   : out Results.Status);

   --  Return the number of compiled Unicode records.
   --  @param Model Typed UnicodeData model to inspect.
   --  @return Compiled record count.
   function Record_Count (Model : Unicode_Record_Model) return Natural;

   --  Return the scalar for one compiled Unicode record.
   --  @param Model Typed UnicodeData model to inspect.
   --  @param Index One-based record index.
   --  @return Scalar value, or zero when Index is invalid.
   function Code
     (Model : Unicode_Record_Model;
      Index : Positive) return Code_Point;

   --  Return the general category for one compiled Unicode record.
   --  @param Model Typed UnicodeData model to inspect.
   --  @param Index One-based record index.
   --  @return General category, or Other_Category when Index is invalid.
   function Category
     (Model : Unicode_Record_Model;
      Index : Positive) return Shaping.Unicode.General_Category_Kind;

   --  Return the canonical combining class for one compiled Unicode record.
   --  @param Model Typed UnicodeData model to inspect.
   --  @param Index One-based record index.
   --  @return Canonical combining class, or zero when Index is invalid.
   function Canonical_Combining_Class
     (Model : Unicode_Record_Model;
      Index : Positive) return Natural;

   --  Look up the general category assigned to one scalar.
   --  @param Model Typed UnicodeData model to inspect.
   --  @param Value Unicode scalar value to look up.
   --  @return General category, or Other_Category when no record matches.
   function Category_Of
     (Model : Unicode_Record_Model;
      Value : Code_Point) return Shaping.Unicode.General_Category_Kind;

   --  Look up the canonical combining class assigned to one scalar.
   --  @param Model Typed UnicodeData model to inspect.
   --  @param Value Unicode scalar value to look up.
   --  @return Canonical combining class, or zero when no record matches.
   function Canonical_Combining_Class_Of
     (Model : Unicode_Record_Model;
      Value : Code_Point) return Natural;

   --  Return the canonical decomposition mapping length for one record.
   --  @param Model Typed UnicodeData model to inspect.
   --  @param Index One-based record index.
   --  @return Mapping length, or zero when no mapping or Index is invalid.
   function Decomposition_Length
     (Model : Unicode_Record_Model;
      Index : Positive) return Natural;

   --  Return one scalar from a record's canonical decomposition mapping.
   --  @param Model Typed UnicodeData model to inspect.
   --  @param Index One-based record index.
   --  @param Item One-based decomposition item index.
   --  @return Decomposition scalar, or zero when either index is invalid.
   function Decomposition_Code
     (Model : Unicode_Record_Model;
      Index : Positive;
      Item  : Positive) return Code_Point;

private
   type Unicode_Record is record
      Code : Code_Point := 0;
      Category : Shaping.Unicode.General_Category_Kind :=
        Shaping.Unicode.Other_Category;
      CCC : Natural range 0 .. 255 := 0;
      Decomposition_Length : Natural range 0 .. Max_Decomposition_Length := 0;
      Decomposition : Code_Point_Array (1 .. Max_Decomposition_Length) :=
        [others => 0];
   end record;

   type Unicode_Record_Array is array (Positive range 1 .. Max_Compiled_Records)
     of Unicode_Record;

   type Unicode_Record_Model is record
      Records : Unicode_Record_Array := [others => <>];
      Total : Natural range 0 .. Max_Compiled_Records := 0;
   end record;
end Shaping.Internal.Unicode_Data_Generation;
