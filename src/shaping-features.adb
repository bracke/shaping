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

   function Parse_Range
     (Text          : String;
      Tag           : out Tags.Feature_Tag;
      Value         : out Feature_Value;
      First_Cluster : out Cluster_ID;
      Last_Cluster  : out Cluster_ID) return Results.Status
   is
      Raw_Tag : Tags.Tag_Value;
      Tag_First : Positive;
      Open_Bracket : Natural := 0;
      Colon : Natural := 0;
      Close_Bracket : Natural := 0;
      Equals : Natural := 0;

      function Parse_Cluster
        (First : Positive;
         Last  : Natural;
         Value : out Cluster_ID) return Boolean;

      function Parse_Cluster
        (First : Positive;
         Last  : Natural;
         Value : out Cluster_ID) return Boolean
      is
      begin
         Value := 0;
         if Last < First then
            return False;
         end if;

         for Index in First .. Last loop
            if Text (Index) not in '0' .. '9' then
               return False;
            end if;

            if Value > (Cluster_ID'Last - 9) / 10 then
               return False;
            end if;

            Value :=
              Value * 10
              + Cluster_ID (Character'Pos (Text (Index)) - Character'Pos ('0'));
         end loop;

         return True;
      end Parse_Cluster;
   begin
      Tag := Tags.Feature_Liga;
      Value := 0;
      First_Cluster := 0;
      Last_Cluster := 0;

      if Text'Length < 9 then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      if Text (Text'First) in '+' | '-' then
         Tag_First := Text'First + 1;
         Value := (if Text (Text'First) = '+' then 1 else 0);
      else
         Tag_First := Text'First;
      end if;

      if Tag_First + 3 > Text'Last
        or else not Tags.Try_Parse (Text (Tag_First .. Tag_First + 3), Raw_Tag)
      then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Open_Bracket := Tag_First + 4;
      if Open_Bracket > Text'Last or else Text (Open_Bracket) /= '[' then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      for Index in Open_Bracket + 1 .. Text'Last loop
         if Text (Index) = ':' and then Colon = 0 then
            Colon := Index;
         elsif Text (Index) = ']' and then Close_Bracket = 0 then
            Close_Bracket := Index;
         elsif Text (Index) = '=' and then Equals = 0 then
            Equals := Index;
         end if;
      end loop;

      if Colon = 0
        or else Close_Bracket = 0
        or else Colon > Close_Bracket
      then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      if not Parse_Cluster (Open_Bracket + 1, Colon - 1, First_Cluster)
        or else not Parse_Cluster (Colon + 1, Close_Bracket - 1, Last_Cluster)
        or else First_Cluster > Last_Cluster
      then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      if Text (Text'First) not in '+' | '-' then
         if Equals /= Close_Bracket + 1
           or else Equals /= Text'Last - 1
           or else Text (Text'Last) not in '0' .. '9'
         then
            return Results.Failure (Errors.Invalid_Argument);
         end if;

         Value := Feature_Value (Character'Pos (Text (Text'Last)) - Character'Pos ('0'));
      elsif Close_Bracket /= Text'Last or else Equals /= 0 then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Tag := Tags.Feature_Tag (Raw_Tag);
      return Results.Success;
   end Parse_Range;
end Shaping.Features;
