with Shaping.Internal.Definition_Parser;
with Shaping.Internal.Definition_Semantics;
with Shaping.Results;

package Shaping.Internal.Definition_Sets
  with Pure
is
   Max_Units : constant Positive := Definition_Semantics.Max_Units;

   subtype Source_Span is Definition_Parser.Source_Span;

   type Source_Text_Access is access constant String
     with Storage_Size => 0;

   type Source_Unit_Input is record
      Source : Source_Text_Access := null;
      Unit_Name : Source_Span := (First => 0, Last => 0);
   end record;

   type Source_Unit_Input_Array is array (Positive range <>) of Source_Unit_Input;

   type Definition_Set is private;

   --  Build a validated Shaping-DSL definition set from bounded source inputs.
   --  @param Inputs Source units with explicit unit-name spans.
   --  @param Set Validated definition set returned on success.
   --  @return Success unless parsing, semantic validation, or graph validation fails.
   function Build
     (Inputs : Source_Unit_Input_Array;
      Set    : out Definition_Set) return Results.Status;

   --  Return the number of semantic units stored in a definition set.
   --  @param Set Definition set to inspect.
   --  @return Unit count.
   function Unit_Count (Set : Definition_Set) return Natural;

   --  Return one validated semantic unit.
   --  @param Set Definition set to inspect.
   --  @param Index One-based unit index.
   --  @return Semantic unit, or an empty semantic unit when Index is invalid.
   function Unit
     (Set   : Definition_Set;
      Index : Positive) return Definition_Semantics.Semantic_Unit;

private
   type Source_Array is array (Positive range 1 .. Max_Units) of Source_Text_Access;

   type Unit_Array is array (Positive range 1 .. Max_Units)
     of Definition_Semantics.Semantic_Unit;

   type Definition_Set is record
      Sources : Source_Array := [others => null];
      Units : Unit_Array := [others => <>];
      Unit_Total : Natural := 0;
   end record;
end Shaping.Internal.Definition_Sets;
