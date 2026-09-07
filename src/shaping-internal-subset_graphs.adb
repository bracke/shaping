with Shaping.Errors;

package body Shaping.Internal.Subset_Graphs
  with SPARK_Mode
is
   function Find_Node
     (Graph : Subset_Graph;
      Node  : Graph_Node) return Natural;

   function Find_Edge
     (Graph : Subset_Graph;
      From  : Natural;
      To    : Natural) return Natural;

   procedure Ensure_Node
     (Graph  : in out Subset_Graph;
      Node   : Graph_Node;
      Index  : out Natural;
      Status : out Results.Status);

   function Find_Node
     (Graph : Subset_Graph;
      Node  : Graph_Node) return Natural
   is
   begin
      for Index in 1 .. Graph.Node_Total loop
         if Graph.Nodes (Index) = Node then
            return Index;
         end if;
      end loop;

      return 0;
   end Find_Node;

   function Find_Edge
     (Graph : Subset_Graph;
      From  : Natural;
      To    : Natural) return Natural
   is
   begin
      for Index in 1 .. Graph.Edge_Total loop
         if Graph.Edges (Index).From = From and then Graph.Edges (Index).To = To then
            return Index;
         end if;
      end loop;

      return 0;
   end Find_Edge;

   procedure Ensure_Node
     (Graph  : in out Subset_Graph;
      Node   : Graph_Node;
      Index  : out Natural;
      Status : out Results.Status)
   is
   begin
      Index := Find_Node (Graph, Node);
      if Index /= 0 then
         Status := Results.Success;
         return;
      end if;

      if Graph.Node_Total = Max_Subset_Graph_Nodes then
         Index := 0;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Graph.Node_Total := Graph.Node_Total + 1;
      Index := Graph.Node_Total;
      Graph.Nodes (Index) := Node;
      Graph.Roots (Index) := False;
      Graph.Reachable (Index) := False;
      Status := Results.Success;
   end Ensure_Node;

   procedure Clear (Graph : out Subset_Graph) is
   begin
      Graph := (Nodes => [others => <>],
                Roots => [others => False],
                Reachable => [others => False],
                Node_Total => 0,
                Edges => [others => <>],
                Edge_Total => 0);
   end Clear;

   procedure Include_Root
     (Graph  : in out Subset_Graph;
      Node   : Graph_Node;
      Added  : out Boolean;
      Status : out Results.Status)
   is
      Index : Natural;
   begin
      Index := Find_Node (Graph, Node);
      if Index = 0 then
         Ensure_Node (Graph, Node, Index, Status);
      else
         Status := Results.Success;
      end if;

      if not Results.Is_Success (Status) then
         Added := False;
         return;
      end if;

      Added := not Graph.Roots (Index);
      Graph.Roots (Index) := True;
   end Include_Root;

   procedure Include_Edge
     (Graph  : in out Subset_Graph;
      From   : Graph_Node;
      To     : Graph_Node;
      Added  : out Boolean;
      Status : out Results.Status)
   is
      From_Index : Natural;
      To_Index : Natural;
   begin
      Ensure_Node (Graph, From, From_Index, Status);
      if not Results.Is_Success (Status) then
         Added := False;
         return;
      end if;

      Ensure_Node (Graph, To, To_Index, Status);
      if not Results.Is_Success (Status) then
         Added := False;
         return;
      end if;

      if Find_Edge (Graph, From_Index, To_Index) /= 0 then
         Added := False;
         Status := Results.Success;
         return;
      end if;

      if Graph.Edge_Total = Max_Subset_Graph_Edges then
         Added := False;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Graph.Edge_Total := Graph.Edge_Total + 1;
      Graph.Edges (Graph.Edge_Total) := (From => From_Index, To => To_Index);
      Added := True;
      Status := Results.Success;
   end Include_Edge;

   procedure Compute_Closure
     (Graph  : in out Subset_Graph;
      Rounds : out Natural;
      Status : out Results.Status)
   is
      Changed : Boolean;
   begin
      Rounds := 0;
      for Index in 1 .. Graph.Node_Total loop
         Graph.Reachable (Index) := Graph.Roots (Index);
      end loop;

      loop
         Changed := False;

         for Index in 1 .. Graph.Edge_Total loop
            if Graph.Reachable (Graph.Edges (Index).From)
              and then not Graph.Reachable (Graph.Edges (Index).To)
            then
               Graph.Reachable (Graph.Edges (Index).To) := True;
               Changed := True;
            end if;
         end loop;

         exit when not Changed;

         if Rounds = Max_Subset_Graph_Nodes then
            Status := Results.Failure (Errors.Resource_Limit_Exceeded);
            return;
         end if;

         Rounds := Rounds + 1;
      end loop;

      Status := Results.Success;
   end Compute_Closure;

   function Node_Count (Graph : Subset_Graph) return Natural is
   begin
      return Graph.Node_Total;
   end Node_Count;

   function Edge_Count (Graph : Subset_Graph) return Natural is
   begin
      return Graph.Edge_Total;
   end Edge_Count;

   function Node_At
     (Graph : Subset_Graph;
      Index : Positive) return Graph_Node
   is
   begin
      if Index > Graph.Node_Total then
         return (Kind => Glyph_Node, Identifier => 0);
      end if;

      return Graph.Nodes (Index);
   end Node_At;

   function Edge_At
     (Graph : Subset_Graph;
      Index : Positive) return Graph_Edge_Info
   is
      Default : constant Graph_Node := (Kind => Glyph_Node, Identifier => 0);
   begin
      if Index > Graph.Edge_Total then
         return (From => Default, To => Default);
      end if;

      return
        (From => Graph.Nodes (Graph.Edges (Index).From),
         To => Graph.Nodes (Graph.Edges (Index).To));
   end Edge_At;

   function Is_Reachable
     (Graph : Subset_Graph;
      Node  : Graph_Node) return Boolean
   is
      Index : constant Natural := Find_Node (Graph, Node);
   begin
      return Index /= 0 and then Graph.Reachable (Index);
   end Is_Reachable;
end Shaping.Internal.Subset_Graphs;
