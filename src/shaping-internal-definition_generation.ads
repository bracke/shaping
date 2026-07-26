with Shaping.Internal.Definition_Semantics;
with Shaping.Results;

package Shaping.Internal.Definition_Generation
  with Pure
is
   Max_Generated_Units : constant Positive :=
     Definition_Semantics.Max_Units;

   subtype Source_Span is Definition_Semantics.Source_Span;

   type Generation_Model is private;

   --  Lower validated semantic units into deterministic generation order.
   --  @param Source Source text backing all semantic spans.
   --  @param Units Semantic units to lower.
   --  @param Model Generation model returned on success.
   --  @return Success unless graph validation or lowering fails.
   function Lower
     (Source : not null access constant String;
      Units  : Definition_Semantics.Semantic_Unit_Array;
      Model  : out Generation_Model) return Results.Status;

   --  Return the number of generated unit plans.
   --  @param Model Generation model to inspect.
   --  @return Unit plan count.
   function Unit_Count (Model : Generation_Model) return Natural;

   --  Return a generated unit's source name span.
   --  @param Model Generation model to inspect.
   --  @param Index One-based generation-order index.
   --  @return Unit name span, or zero span when Index is invalid.
   function Unit_Name_Span
     (Model : Generation_Model;
      Index : Positive) return Source_Span;

   --  Return the number of stable IDs in a generated unit.
   --  @param Model Generation model to inspect.
   --  @param Index One-based generation-order index.
   --  @return Stable-ID count, or zero when Index is invalid.
   function Stable_ID_Count
     (Model : Generation_Model;
      Index : Positive) return Natural;

   --  Return the number of categories in a generated unit.
   --  @param Model Generation model to inspect.
   --  @param Index One-based generation-order index.
   --  @return Category count, or zero when Index is invalid.
   function Category_Count
     (Model : Generation_Model;
      Index : Positive) return Natural;

   --  Return the number of numeric ranges in a generated unit.
   --  @param Model Generation model to inspect.
   --  @param Index One-based generation-order index.
   --  @return Numeric range count, or zero when Index is invalid.
   function Range_Count
     (Model : Generation_Model;
      Index : Positive) return Natural;

private
   type Unit_Plan is record
      Name : Source_Span := (First => 0, Last => 0);
      Stable_ID_Total : Natural := 0;
      Category_Total : Natural := 0;
      Range_Total : Natural := 0;
   end record;

   type Unit_Plan_Array is array (Positive range 1 .. Max_Generated_Units)
     of Unit_Plan;

   type Generation_Model is record
      Units : Unit_Plan_Array :=
        [others => (Name => (First => 0, Last => 0),
                    Stable_ID_Total => 0,
                    Category_Total => 0,
                    Range_Total => 0)];
      Unit_Total : Natural := 0;
   end record;
end Shaping.Internal.Definition_Generation;
