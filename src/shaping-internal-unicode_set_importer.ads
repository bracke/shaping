with Shaping.Results;

package Shaping.Internal.Unicode_Set_Importer
  with SPARK_Mode
is
   Max_Ranges : constant Positive := 512;

   type Code_Point_Set_File is private;

   --  Import UCD code point set files such as CompositionExclusions.txt.
   --  @param Source Source text containing scalar or range lines.
   --  @param Model Imported set model returned on success.
   --  @return Success unless input is malformed, overlapping, or exceeds capacity.
   function Import
     (Source : not null access constant String;
      Model  : out Code_Point_Set_File) return Results.Status
      with SPARK_Mode => Off;

   procedure Import_Checked
     (Source : not null access constant String;
      Model  : out Code_Point_Set_File;
      Status : out Results.Status);

   --  Return the number of imported set ranges.
   --  @param Model Imported set model to inspect.
   --  @return Imported range count.
   function Range_Count (Model : Code_Point_Set_File) return Natural;

   --  Return the first scalar in one imported range.
   --  @param Model Imported set model to inspect.
   --  @param Index One-based range index.
   --  @return First scalar, or zero when Index is invalid.
   function First_Code
     (Model : Code_Point_Set_File;
      Index : Positive) return Code_Point;

   --  Return the last scalar in one imported range.
   --  @param Model Imported set model to inspect.
   --  @param Index One-based range index.
   --  @return Last scalar, or zero when Index is invalid.
   function Last_Code
     (Model : Code_Point_Set_File;
      Index : Positive) return Code_Point;

   --  Return True when the imported set contains a scalar.
   --  @param Model Imported set model to inspect.
   --  @param Value Unicode scalar value to look up.
   --  @return True when Value is covered by an imported range.
   function Contains
     (Model : Code_Point_Set_File;
      Value : Code_Point) return Boolean;

private
   type Code_Point_Range is record
      First : Code_Point := 0;
      Last : Code_Point := 0;
   end record;

   type Code_Point_Range_Array is array (Positive range 1 .. Max_Ranges)
     of Code_Point_Range;

   type Code_Point_Set_File is record
      Ranges : Code_Point_Range_Array := [others => <>];
      Total : Natural range 0 .. Max_Ranges := 0;
   end record;
end Shaping.Internal.Unicode_Set_Importer;
