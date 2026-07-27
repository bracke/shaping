with Shaping.Errors;

package body Shaping.Features is
   use type Tags.Feature_Tag;

   function Empty return Feature_Set is
   begin
      return (Total => 0, Entries => [others => <>]);
   end Empty;

   function Count (Set : Feature_Set) return Natural is
   begin
      return Set.Total;
   end Count;

   function Include
     (Set    : Feature_Set;
      Tag    : Tags.Feature_Tag;
      Value  : Feature_Value;
      Result : out Feature_Set) return Results.Status
   is
   begin
      return
        Include_Range
          (Set => Set,
           Tag => Tag,
           Value => Value,
           First_Cluster => Whole_Run_First,
           Last_Cluster => Whole_Run_Last,
           Result => Result);
   end Include;

   function Include_Range
     (Set           : Feature_Set;
      Tag           : Tags.Feature_Tag;
      Value         : Feature_Value;
      First_Cluster : Cluster_ID;
      Last_Cluster  : Cluster_ID;
      Result        : out Feature_Set) return Results.Status
   is
   begin
      Result := Set;
      if First_Cluster > Last_Cluster then
         Result := Empty;
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      for Index in 1 .. Set.Total loop
         if Result.Entries (Index).Tag = Tag
           and then Result.Entries (Index).First_Cluster = First_Cluster
           and then Result.Entries (Index).Last_Cluster = Last_Cluster
         then
            Result.Entries (Index).Value := Value;
            return Results.Success;
         end if;
      end loop;

      if Set.Total = Max_Features then
         Result := Empty;
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      Result.Total := Set.Total + 1;
      Result.Entries (Result.Total) :=
        (Tag => Tag,
         Value => Value,
         First_Cluster => First_Cluster,
         Last_Cluster => Last_Cluster);
      return Results.Success;
   end Include_Range;

   function Tag_At
     (Set   : Feature_Set;
      Index : Positive) return Tags.Feature_Tag
   is
   begin
      if Index > Set.Total then
         return Tags.Feature_Liga;
      end if;

      return Set.Entries (Index).Tag;
   end Tag_At;

   function Value_At
     (Set   : Feature_Set;
      Index : Positive) return Feature_Value
   is
   begin
      if Index > Set.Total then
         return 0;
      end if;

      return Set.Entries (Index).Value;
   end Value_At;

   function First_Cluster_At
     (Set   : Feature_Set;
      Index : Positive) return Cluster_ID
   is
   begin
      if Index > Set.Total then
         return 0;
      end if;

      return Set.Entries (Index).First_Cluster;
   end First_Cluster_At;

   function Last_Cluster_At
     (Set   : Feature_Set;
      Index : Positive) return Cluster_ID
   is
   begin
      if Index > Set.Total then
         return 0;
      end if;

      return Set.Entries (Index).Last_Cluster;
   end Last_Cluster_At;

   function Parse
     (Text  : String;
      Tag   : out Tags.Feature_Tag;
      Value : out Feature_Value) return Results.Status
   is
      Raw_Tag : Tags.Tag_Value;
   begin
      Tag := Tags.Feature_Liga;
      Value := 0;

      if Text'Length = 5 and then Text (Text'First) in '+' | '-' then
         if not Tags.Try_Parse (Text (Text'First + 1 .. Text'Last), Raw_Tag) then
            return Results.Failure (Errors.Invalid_Argument);
         end if;

         Tag := Tags.Feature_Tag (Raw_Tag);
         Value := (if Text (Text'First) = '+' then 1 else 0);
         return Results.Success;
      end if;

      if Text'Length = 6 and then Text (Text'First + 4) = '=' then
         if not Tags.Try_Parse (Text (Text'First .. Text'First + 3), Raw_Tag) then
            return Results.Failure (Errors.Invalid_Argument);
         end if;

         if Text (Text'Last) not in '0' .. '9' then
            return Results.Failure (Errors.Invalid_Argument);
         end if;

         Tag := Tags.Feature_Tag (Raw_Tag);
         Value := Feature_Value (Character'Pos (Text (Text'Last)) - Character'Pos ('0'));
         return Results.Success;
      end if;

      return Results.Failure (Errors.Invalid_Argument);
   end Parse;
end Shaping.Features;
