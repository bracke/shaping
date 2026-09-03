with Shaping.Errors;

package body Shaping.Internal.Unicode_Composition_Generation
  with SPARK_Mode
is
   function Empty_Model return Composition_Model;

   function Empty_Model return Composition_Model is
   begin
      return (Records => [others => <>], Total => 0);
   end Empty_Model;

   function Compile_Compositions
     (Records    : Unicode_Data_Generation.Unicode_Record_Model;
      Exclusions : Unicode_Set_Importer.Code_Point_Set_File;
      Model      : out Composition_Model) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Compile_Compositions_Checked (Records, Exclusions, Model, Status);
      return Status;
   end Compile_Compositions;

   procedure Compile_Compositions_Checked
     (Records    : Unicode_Data_Generation.Unicode_Record_Model;
      Exclusions : Unicode_Set_Importer.Code_Point_Set_File;
      Model      : out Composition_Model;
      Status     : out Results.Status)
   is
      Length : Natural;
      Composed : Code_Point;
   begin
      Model := Empty_Model;

      for Index in 1 .. Unicode_Data_Generation.Record_Count (Records) loop
         Composed := Unicode_Data_Generation.Code (Records, Index);
         Length := Unicode_Data_Generation.Decomposition_Length (Records, Index);

         if Length = 2
           and then not Unicode_Set_Importer.Contains (Exclusions, Composed)
         then
            if Model.Total = Max_Compositions then
               Model := Empty_Model;
               Status := Results.Failure (Errors.Capacity_Exceeded);
               return;
            end if;

            Model.Total := Model.Total + 1;
            Model.Records (Model.Total) :=
              (First => Unicode_Data_Generation.Decomposition_Code (Records, Index, 1),
               Second => Unicode_Data_Generation.Decomposition_Code (Records, Index, 2),
               Composed => Composed);
         end if;
      end loop;

      Status := Results.Success;
   end Compile_Compositions_Checked;

   function Composition_Count (Model : Composition_Model) return Natural is
   begin
      return Model.Total;
   end Composition_Count;

   function First_Code
     (Model : Composition_Model;
      Index : Positive) return Code_Point
   is
   begin
      if Index > Model.Total then
         return 0;
      end if;

      return Model.Records (Index).First;
   end First_Code;

   function Second_Code
     (Model : Composition_Model;
      Index : Positive) return Code_Point
   is
   begin
      if Index > Model.Total then
         return 0;
      end if;

      return Model.Records (Index).Second;
   end Second_Code;

   function Composed_Code
     (Model : Composition_Model;
      Index : Positive) return Code_Point
   is
   begin
      if Index > Model.Total then
         return 0;
      end if;

      return Model.Records (Index).Composed;
   end Composed_Code;

   function Compose
     (Model    : Composition_Model;
      First    : Code_Point;
      Second   : Code_Point;
      Composed : out Code_Point) return Boolean
      with SPARK_Mode => Off
   is
      Found : Boolean;
   begin
      Compose_Checked (Model, First, Second, Composed, Found);
      return Found;
   end Compose;

   procedure Compose_Checked
     (Model    : Composition_Model;
      First    : Code_Point;
      Second   : Code_Point;
      Composed : out Code_Point;
      Found    : out Boolean)
   is
   begin
      Composed := 0;
      Found := False;

      for Index in 1 .. Model.Total loop
         if Model.Records (Index).First = First
           and then Model.Records (Index).Second = Second
         then
            Composed := Model.Records (Index).Composed;
            Found := True;
            return;
         end if;
      end loop;
   end Compose_Checked;
end Shaping.Internal.Unicode_Composition_Generation;
