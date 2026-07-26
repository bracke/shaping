with Shaping.Errors;

package body Shaping.Internal.Operation_Budgets is
   function Create (Maximum : Operation_Count) return Operation_Budget is
   begin
      return (Limit => Maximum, Used => 0);
   end Create;

   function Consumed (Budget : Operation_Budget) return Operation_Count is
   begin
      return Budget.Used;
   end Consumed;

   function Consume (Budget : in out Operation_Budget) return Results.Status is
   begin
      if Budget.Used >= Budget.Limit then
         return Results.Failure (Errors.Resource_Limit_Exceeded);
      end if;

      Budget.Used := Budget.Used + 1;
      return Results.Success;
   end Consume;

   function Maximum (Budget : Operation_Budget) return Operation_Count is
   begin
      return Budget.Limit;
   end Maximum;
end Shaping.Internal.Operation_Budgets;
