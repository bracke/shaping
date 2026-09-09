package body Shaping.Buffers
  with SPARK_Mode
is

   function Mutation_Count (Workspace : Shape_Workspace) return Operation_Count is
   begin
      return Workspace.Mutations;
   end Mutation_Count;

   function Image (Level : Cluster_Level) return String is
   begin
      case Level is
         when Monotone_Graphemes =>
            return "monotone-graphemes";
         when Monotone_Characters =>
            return "monotone-characters";
         when Independent_Characters =>
            return "independent-characters";
      end case;
   end Image;

   procedure Record_Mutation (Workspace : in out Shape_Workspace) is
   begin
      if Workspace.Mutations < Operation_Count'Last then
         Workspace.Mutations := Workspace.Mutations + 1;
      end if;
   end Record_Mutation;

   procedure Reset (Workspace : out Shape_Workspace) is
   begin
      Workspace.Mutations := 0;
   end Reset;

end Shaping.Buffers;
