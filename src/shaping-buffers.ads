package Shaping.Buffers
  with Pure
is
   type Cluster_Level is
     (Monotone_Graphemes, Monotone_Characters, Independent_Characters);

   type Shape_Workspace is limited private;

   --  Reset a workspace for reuse after success or failure.
   --  @param Workspace Workspace to reset.
   procedure Reset (Workspace : in out Shape_Workspace);

private
   type Shape_Workspace is limited null record;
end Shaping.Buffers;
