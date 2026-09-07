with Shaping.Results;

package Shaping.Internal.Subset_Graphs
  with SPARK_Mode
is
   Max_Subset_Graph_Nodes : constant Positive := 512;
   Max_Subset_Graph_Edges : constant Positive := 1_024;

   type Node_Kind is
     (Unicode_Node,
      Glyph_Node,
      Layout_Node,
      Color_Node,
      Variation_Node,
      Metadata_Node,
      Table_Node);

   type Node_ID is new Natural;

   type Graph_Node is record
      Kind : Node_Kind := Glyph_Node;
      Identifier : Node_ID := 0;
   end record;

   type Graph_Edge_Info is record
      From : Graph_Node := (Kind => Glyph_Node, Identifier => 0);
      To : Graph_Node := (Kind => Glyph_Node, Identifier => 0);
   end record;

   type Subset_Graph is private;

   --  Remove all nodes, roots, edges, and reachability state from a graph.
   --  @param Graph Graph to reset.
   procedure Clear (Graph : out Subset_Graph);

   --  Add a direct retention root node to a graph.
   --  @param Graph Graph to update.
   --  @param Node Root node to retain.
   --  @param Added True when the graph did not already contain the root.
   --  @param Status Success or capacity failure.
   procedure Include_Root
     (Graph  : in out Subset_Graph;
      Node   : Graph_Node;
      Added  : out Boolean;
      Status : out Results.Status);

   --  Add one directed dependency edge, inserting endpoint nodes as needed.
   --  @param Graph Graph to update.
   --  @param From Source dependency node.
   --  @param To Target dependency node.
   --  @param Added True when a new edge was inserted.
   --  @param Status Success or capacity failure.
   procedure Include_Edge
     (Graph  : in out Subset_Graph;
      From   : Graph_Node;
      To     : Graph_Node;
      Added  : out Boolean;
      Status : out Results.Status);

   --  Compute deterministic reachability from all direct roots.
   --  @param Graph Graph to update.
   --  @param Rounds Number of closure rounds required to reach a fixed point.
   --  @param Status Success or resource-limit failure.
   procedure Compute_Closure
     (Graph  : in out Subset_Graph;
      Rounds : out Natural;
      Status : out Results.Status);

   --  Return the number of nodes currently stored in the graph.
   --  @param Graph Graph to inspect.
   --  @return Stored node count.
   function Node_Count (Graph : Subset_Graph) return Natural;

   --  Return the number of edges currently stored in the graph.
   --  @param Graph Graph to inspect.
   --  @return Stored edge count.
   function Edge_Count (Graph : Subset_Graph) return Natural;

   --  Return one stored graph node by one-based index.
   --  @param Graph Graph to inspect.
   --  @param Index One-based node index.
   --  @return Stored graph node, or the default glyph node when out of range.
   function Node_At
     (Graph : Subset_Graph;
      Index : Positive) return Graph_Node;

   --  Return one stored graph edge by one-based index.
   --  @param Graph Graph to inspect.
   --  @param Index One-based edge index.
   --  @return Stored graph edge, or default glyph-to-glyph edge when out of range.
   function Edge_At
     (Graph : Subset_Graph;
      Index : Positive) return Graph_Edge_Info;

   --  Return True when a node is reachable from a direct root after closure.
   --  @param Graph Graph to inspect.
   --  @param Node Node to classify.
   --  @return True when Node exists and is reachable.
   function Is_Reachable
     (Graph : Subset_Graph;
      Node  : Graph_Node) return Boolean;

private
   subtype Node_Index is Positive range 1 .. Max_Subset_Graph_Nodes;
   subtype Edge_Index is Positive range 1 .. Max_Subset_Graph_Edges;

   type Node_Array is array (Node_Index) of Graph_Node;
   type Boolean_Node_Array is array (Node_Index) of Boolean;

   type Graph_Edge is record
      From : Natural range 0 .. Max_Subset_Graph_Nodes := 0;
      To : Natural range 0 .. Max_Subset_Graph_Nodes := 0;
   end record;

   type Edge_Array is array (Edge_Index) of Graph_Edge;

   type Subset_Graph is record
      Nodes : Node_Array := [others => <>];
      Roots : Boolean_Node_Array := [others => False];
      Reachable : Boolean_Node_Array := [others => False];
      Node_Total : Natural range 0 .. Max_Subset_Graph_Nodes := 0;
      Edges : Edge_Array := [others => <>];
      Edge_Total : Natural range 0 .. Max_Subset_Graph_Edges := 0;
   end record;
end Shaping.Internal.Subset_Graphs;
