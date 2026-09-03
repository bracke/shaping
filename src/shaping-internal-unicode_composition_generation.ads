with Shaping.Internal.Unicode_Data_Generation;
with Shaping.Internal.Unicode_Set_Importer;
with Shaping.Results;

package Shaping.Internal.Unicode_Composition_Generation
  with SPARK_Mode
is
   Max_Compositions : constant Positive :=
     Unicode_Data_Generation.Max_Compiled_Records;

   type Composition_Model is private;

   --  Compile canonical composition pairs from decomposition data and exclusions.
   --  @param Records Typed UnicodeData model containing canonical decompositions.
   --  @param Exclusions Imported composition-exclusion set.
   --  @param Model Canonical composition model returned on success.
   --  @return Success unless output capacity is exceeded.
   function Compile_Compositions
     (Records    : Unicode_Data_Generation.Unicode_Record_Model;
      Exclusions : Unicode_Set_Importer.Code_Point_Set_File;
      Model      : out Composition_Model) return Results.Status
      with SPARK_Mode => Off;

   procedure Compile_Compositions_Checked
     (Records    : Unicode_Data_Generation.Unicode_Record_Model;
      Exclusions : Unicode_Set_Importer.Code_Point_Set_File;
      Model      : out Composition_Model;
      Status     : out Results.Status);

   --  Return the number of compiled composition pairs.
   --  @param Model Composition model to inspect.
   --  @return Composition pair count.
   function Composition_Count (Model : Composition_Model) return Natural;

   --  Return the first scalar in one composition pair.
   --  @param Model Composition model to inspect.
   --  @param Index One-based composition index.
   --  @return First scalar, or zero when Index is invalid.
   function First_Code
     (Model : Composition_Model;
      Index : Positive) return Code_Point;

   --  Return the second scalar in one composition pair.
   --  @param Model Composition model to inspect.
   --  @param Index One-based composition index.
   --  @return Second scalar, or zero when Index is invalid.
   function Second_Code
     (Model : Composition_Model;
      Index : Positive) return Code_Point;

   --  Return the composed scalar for one composition pair.
   --  @param Model Composition model to inspect.
   --  @param Index One-based composition index.
   --  @return Composed scalar, or zero when Index is invalid.
   function Composed_Code
     (Model : Composition_Model;
      Index : Positive) return Code_Point;

   --  Look up a canonical composition pair.
   --  @param Model Composition model to inspect.
   --  @param First First scalar.
   --  @param Second Second scalar.
   --  @param Composed Composed scalar returned on success.
   --  @return True when the pair composes.
   function Compose
     (Model    : Composition_Model;
      First    : Code_Point;
      Second   : Code_Point;
      Composed : out Code_Point) return Boolean
      with SPARK_Mode => Off;

   procedure Compose_Checked
     (Model    : Composition_Model;
      First    : Code_Point;
      Second   : Code_Point;
      Composed : out Code_Point;
      Found    : out Boolean);

private
   type Composition_Record is record
      First : Code_Point := 0;
      Second : Code_Point := 0;
      Composed : Code_Point := 0;
   end record;

   type Composition_Array is array (Positive range 1 .. Max_Compositions)
     of Composition_Record;

   type Composition_Model is record
      Records : Composition_Array := [others => <>];
      Total : Natural range 0 .. Max_Compositions := 0;
   end record;
end Shaping.Internal.Unicode_Composition_Generation;
