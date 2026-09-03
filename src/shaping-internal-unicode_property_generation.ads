with Shaping.Internal.Unicode_Property_Importer;
with Shaping.Results;
with Shaping.Unicode;

package Shaping.Internal.Unicode_Property_Generation
  with SPARK_Mode
is
   Max_Compiled_Ranges : constant Positive :=
     Unicode_Property_Importer.Max_Ranges;

   type Script_Range_Model is private;

   --  Compile imported UCD script ranges into a typed generation model.
   --  @param Source Source text used to import the range file.
   --  @param Imported Imported property range file.
   --  @param Model Typed script range model returned on success.
   --  @return Success unless a property name is unknown.
   function Compile_Script_Ranges
     (Source   : not null access constant String;
      Imported : Unicode_Property_Importer.Property_Range_File;
      Model    : out Script_Range_Model) return Results.Status
      with SPARK_Mode => Off;

   procedure Compile_Script_Ranges_Checked
     (Source   : not null access constant String;
      Imported : Unicode_Property_Importer.Property_Range_File;
      Model    : out Script_Range_Model;
      Status   : out Results.Status);

   --  Return the number of compiled script ranges.
   --  @param Model Script range generation model to inspect.
   --  @return Compiled script range count.
   function Script_Range_Count (Model : Script_Range_Model) return Natural;

   --  Return the first scalar in one compiled script range.
   --  @param Model Script range generation model to inspect.
   --  @param Index One-based range index.
   --  @return First scalar, or zero when Index is invalid.
   function Script_First_Code
     (Model : Script_Range_Model;
      Index : Positive) return Code_Point;

   --  Return the last scalar in one compiled script range.
   --  @param Model Script range generation model to inspect.
   --  @param Index One-based range index.
   --  @return Last scalar, or zero when Index is invalid.
   function Script_Last_Code
     (Model : Script_Range_Model;
      Index : Positive) return Code_Point;

   --  Return the script assigned to one compiled range.
   --  @param Model Script range generation model to inspect.
   --  @param Index One-based range index.
   --  @return Script property, or Unknown_Script_Property when Index is invalid.
   function Range_Script
     (Model : Script_Range_Model;
      Index : Positive) return Shaping.Unicode.Script_Property;

   --  Look up the script assigned to a scalar in the compiled model.
   --  @param Model Script range generation model to inspect.
   --  @param Value Unicode scalar value to look up.
   --  @return Script property, or Unknown_Script_Property when no range matches.
   function Script_For_Code
     (Model : Script_Range_Model;
      Value : Code_Point) return Shaping.Unicode.Script_Property;

private
   type Script_Range is record
      First : Code_Point := 0;
      Last : Code_Point := 0;
      Script : Shaping.Unicode.Script_Property :=
        Shaping.Unicode.Unknown_Script_Property;
   end record;

   type Script_Range_Array is array (Positive range 1 .. Max_Compiled_Ranges)
     of Script_Range;

   type Script_Range_Model is record
      Ranges : Script_Range_Array := [others => <>];
      Total : Natural range 0 .. Max_Compiled_Ranges := 0;
   end record;
end Shaping.Internal.Unicode_Property_Generation;
