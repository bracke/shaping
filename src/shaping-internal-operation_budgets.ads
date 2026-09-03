with Shaping.Results;

package Shaping.Internal.Operation_Budgets
  with Pure, SPARK_Mode
is
   type Operation_Budget is private;

   --  Create an operation budget with a fixed maximum.
   --  @param Maximum Maximum operation count.
   --  @return New operation budget.
   function Create (Maximum : Operation_Count) return Operation_Budget;

   --  Return the number of operations already consumed.
   --  @param Budget Budget to inspect.
   --  @return Consumed operation count.
   function Consumed (Budget : Operation_Budget) return Operation_Count;

   --  Consume one operation when capacity remains.
   --  @param Budget Budget to update.
   --  @return Success or resource-limit failure.
   function Consume (Budget : in out Operation_Budget) return Results.Status
      with SPARK_Mode => Off;

   --  Checked procedure form of Consume for SPARK flow analysis.
   --  @param Budget Budget to update.
   --  @param Status Success or resource-limit failure.
   procedure Consume_Checked
     (Budget : in out Operation_Budget;
      Status : out Results.Status);

   --  Return the maximum operation count.
   --  @param Budget Budget to inspect.
   --  @return Maximum operation count.
   function Maximum (Budget : Operation_Budget) return Operation_Count;

private
   type Operation_Budget is record
      Limit : Operation_Count := 0;
      Used : Operation_Count := 0;
   end record;
end Shaping.Internal.Operation_Budgets;
