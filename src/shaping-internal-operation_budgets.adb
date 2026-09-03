with Shaping.Errors;

package body Shaping.Internal.Operation_Budgets
  with SPARK_Mode
is
   function Create (Maximum : Operation_Count) return Operation_Budget is
   begin
      return (Limit => Maximum, Used => 0);
   end Create;

   function Consumed (Budget : Operation_Budget) return Operation_Count is
   begin
      return Budget.Used;
   end Consumed;

   function Consume (Budget : in out Operation_Budget) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Consume_Checked (Budget, Status);
      return Status;
   end Consume;

   procedure Consume_Checked
     (Budget : in out Operation_Budget;
      Status : out Results.Status) is
   begin
      if Budget.Used >= Budget.Limit then
         Status := Results.Failure (Errors.Resource_Limit_Exceeded);
         return;
      end if;

      Budget.Used := Budget.Used + 1;
      Status := Results.Success;
   end Consume_Checked;

   function Maximum (Budget : Operation_Budget) return Operation_Count is
   begin
      return Budget.Limit;
   end Maximum;
end Shaping.Internal.Operation_Budgets;
