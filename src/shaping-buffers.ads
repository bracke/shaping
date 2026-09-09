package Shaping.Buffers
  with Pure, SPARK_Mode
is
   type Cluster_Level is
     (Monotone_Graphemes, Monotone_Characters, Independent_Characters);

   type Shape_Workspace is limited private;

   --  Return the number of buffer mutations recorded since the last reset.
   --  @param Workspace Workspace to inspect.
   --  @return Mutation operation count.
   function Mutation_Count (Workspace : Shape_Workspace) return Operation_Count;

   --  Return the canonical locale-neutral image for a cluster level.
   --  @param Level Cluster level to image.
   --  @return Stable cluster-level name.
   function Image (Level : Cluster_Level) return String;

   --  Record one successful bounded buffer mutation.
   --  @param Workspace Workspace to update.
   procedure Record_Mutation (Workspace : in out Shape_Workspace);

   --  Reset a workspace for reuse after success or failure.
   --  @param Workspace Workspace to reset.
   procedure Reset (Workspace : out Shape_Workspace);

private
   type Shape_Workspace is limited record
      Mutations : Operation_Count := 0;
   end record;
end Shaping.Buffers;
