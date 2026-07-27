with Shaping.Errors;

package body Shaping.Features is
   use type Tags.Feature_Tag;

   subtype Boundary_Index is Natural range 0 .. Max_Features * 2;

   type Boundary_Array is array (Positive range 1 .. Max_Features * 2) of Cluster_ID;

   function Tag_Less
     (Left  : Tags.Feature_Tag;
      Right : Tags.Feature_Tag) return Boolean;

   procedure Add_Boundary
     (Boundaries : in out Boundary_Array;
      Count      : in out Boundary_Index;
      Value      : Cluster_ID);

   function Covered_Value
     (Set        : Feature_Set;
      Tag        : Tags.Feature_Tag;
      Cluster    : Cluster_ID;
      Value      : out Feature_Value;
      Last_Cover : out Cluster_ID) return Boolean;

   function Parse_Feature_Value
     (Text  : String;
      First : Positive;
      Last  : Natural;
      Value : out Feature_Value) return Boolean;

   function Tag_Less
     (Left  : Tags.Feature_Tag;
      Right : Tags.Feature_Tag) return Boolean
   is
   begin
      for Index in Left'Range loop
         if Left (Index) /= Right (Index) then
            return Left (Index) < Right (Index);
         end if;
      end loop;

      return False;
   end Tag_Less;

   procedure Add_Boundary
     (Boundaries : in out Boundary_Array;
      Count      : in out Boundary_Index;
      Value      : Cluster_ID)
   is
      Insert_At : Positive := 1;
   begin
      while Insert_At <= Count loop
         if Boundaries (Insert_At) = Value then
            return;
         elsif Value < Boundaries (Insert_At) then
            exit;
         end if;

         Insert_At := Insert_At + 1;
      end loop;

      if Count = Boundary_Index'Last then
         return;
      end if;

      if Insert_At <= Count then
         for Index in reverse Insert_At .. Count loop
            Boundaries (Index + 1) := Boundaries (Index);
         end loop;
      end if;

      Count := Count + 1;
      Boundaries (Insert_At) := Value;
   end Add_Boundary;

   function Covered_Value
     (Set        : Feature_Set;
      Tag        : Tags.Feature_Tag;
      Cluster    : Cluster_ID;
      Value      : out Feature_Value;
      Last_Cover : out Cluster_ID) return Boolean
   is
      Found : Boolean := False;
   begin
      Value := 0;
      Last_Cover := Cluster;
      for Index in 1 .. Set.Total loop
         if Set.Entries (Index).Tag = Tag
           and then Set.Entries (Index).First_Cluster <= Cluster
           and then Set.Entries (Index).Last_Cluster >= Cluster
         then
            Found := True;
            Value := Set.Entries (Index).Value;
            Last_Cover := Set.Entries (Index).Last_Cluster;
         end if;
      end loop;

      return Found;
   end Covered_Value;

   function Parse_Feature_Value
     (Text  : String;
      First : Positive;
      Last  : Natural;
      Value : out Feature_Value) return Boolean
   is
      Negative : Boolean := False;
      Cursor : Positive := First;
      Magnitude : Natural := 0;
      Limit : constant Natural := Natural (Integer'Last);
      Digit : Natural;
   begin
      Value := 0;
      if Last < First then
         return False;
      end if;

      if Text (Cursor) = '-' then
         Negative := True;
         if Cursor = Last then
            return False;
         end if;

         Cursor := Cursor + 1;
      elsif Text (Cursor) = '+' then
         if Cursor = Last then
            return False;
         end if;

         Cursor := Cursor + 1;
      end if;

      for Index in Cursor .. Last loop
         if Text (Index) not in '0' .. '9' then
            return False;
         end if;

         Digit := Character'Pos (Text (Index)) - Character'Pos ('0');
         if Magnitude > (Limit - Digit) / 10 then
            return False;
         end if;

         Magnitude := Magnitude * 10 + Digit;
      end loop;

      if Negative then
         Value := Feature_Value (-Integer (Magnitude));
      else
         Value := Feature_Value (Magnitude);
      end if;
      return True;
   end Parse_Feature_Value;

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

   function Normalize
     (Set    : Feature_Set;
      Result : out Feature_Set) return Results.Status
   is
      Boundaries : Boundary_Array := [others => 0];
      Boundary_Count : Boundary_Index := 0;
      Tags_To_Visit : Feature_Entry_Array := [others => <>];
      Tag_Count : Natural range 0 .. Max_Features := 0;
      Candidate : Feature_Entry;
      Has_Candidate : Boolean;
      Candidate_Value : Feature_Value;
      Candidate_Last : Cluster_ID;
      Next_Start : Cluster_ID;
      Status : Results.Status;
      Next_Result : Feature_Set;
   begin
      Result := Empty;

      for Index in 1 .. Set.Total loop
         Add_Boundary (Boundaries, Boundary_Count, Set.Entries (Index).First_Cluster);
         if Set.Entries (Index).Last_Cluster < Cluster_ID'Last then
            Add_Boundary (Boundaries, Boundary_Count, Set.Entries (Index).Last_Cluster + 1);
         end if;

         Has_Candidate := False;
         for Tag_Index in 1 .. Tag_Count loop
            if Tags_To_Visit (Tag_Index).Tag = Set.Entries (Index).Tag then
               Has_Candidate := True;
            end if;
         end loop;

         if not Has_Candidate then
            Tag_Count := Tag_Count + 1;
            Tags_To_Visit (Tag_Count).Tag := Set.Entries (Index).Tag;
         end if;
      end loop;

      for Left in 1 .. Tag_Count loop
         for Right in Left + 1 .. Tag_Count loop
            if Tag_Less (Tags_To_Visit (Right).Tag, Tags_To_Visit (Left).Tag) then
               Candidate := Tags_To_Visit (Left);
               Tags_To_Visit (Left) := Tags_To_Visit (Right);
               Tags_To_Visit (Right) := Candidate;
            end if;
         end loop;
      end loop;

      for Tag_Index in 1 .. Tag_Count loop
         for Boundary_Pos in 1 .. Boundary_Count loop
            Has_Candidate :=
              Covered_Value
                (Set => Set,
                 Tag => Tags_To_Visit (Tag_Index).Tag,
                 Cluster => Boundaries (Boundary_Pos),
                 Value => Candidate_Value,
                 Last_Cover => Candidate_Last);
            if Has_Candidate then
               if Boundary_Pos < Boundary_Count then
                  Next_Start := Boundaries (Boundary_Pos + 1) - 1;
                  if Candidate_Last > Next_Start then
                     Candidate_Last := Next_Start;
                  end if;
               end if;

               if Result.Total > 0
                 and then Result.Entries (Result.Total).Tag = Tags_To_Visit (Tag_Index).Tag
                 and then Result.Entries (Result.Total).Value = Candidate_Value
                 and then Result.Entries (Result.Total).Last_Cluster < Cluster_ID'Last
                 and then Result.Entries (Result.Total).Last_Cluster + 1 = Boundaries (Boundary_Pos)
               then
                  Result.Entries (Result.Total).Last_Cluster := Candidate_Last;
               else
                  Status :=
                    Include_Range
                      (Set => Result,
                       Tag => Tags_To_Visit (Tag_Index).Tag,
                       Value => Candidate_Value,
                       First_Cluster => Boundaries (Boundary_Pos),
                       Last_Cluster => Candidate_Last,
                       Result => Next_Result);
                  if not Results.Is_Success (Status) then
                     Result := Empty;
                     return Status;
                  end if;

                  Result := Next_Result;
               end if;
            end if;
         end loop;
      end loop;

      return Results.Success;
   end Normalize;

   function Protect_Mandatory
     (Set    : Feature_Set;
      Result : out Feature_Set) return Results.Status
   is
      Filtered : Feature_Set := Empty;
      Next_Set : Feature_Set;
      Status : Results.Status;
   begin
      Result := Empty;
      for Index in 1 .. Set.Total loop
         if Set.Entries (Index).Tag /= Tags.Feature_Rlig then
            Status :=
              Include_Range
                (Set => Filtered,
                 Tag => Set.Entries (Index).Tag,
                 Value => Set.Entries (Index).Value,
                 First_Cluster => Set.Entries (Index).First_Cluster,
                 Last_Cluster => Set.Entries (Index).Last_Cluster,
                 Result => Next_Set);
            if not Results.Is_Success (Status) then
               Result := Empty;
               return Status;
            end if;

            Filtered := Next_Set;
         end if;
      end loop;

      Status :=
        Include
          (Set => Filtered,
           Tag => Tags.Feature_Rlig,
           Value => 1,
           Result => Next_Set);
      if not Results.Is_Success (Status) then
         Result := Empty;
         return Status;
      end if;

      return Normalize (Next_Set, Result);
   end Protect_Mandatory;

   function Is_Normalized (Set : Feature_Set) return Boolean is
      Normalized : Feature_Set;
      Status : constant Results.Status := Normalize (Set, Normalized);
   begin
      if not Results.Is_Success (Status)
        or else Set.Total /= Normalized.Total
      then
         return False;
      end if;

      for Index in 1 .. Set.Total loop
         if Set.Entries (Index) /= Normalized.Entries (Index) then
            return False;
         end if;
      end loop;

      return True;
   end Is_Normalized;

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

      if Text'Length >= 6 and then Text (Text'First + 4) = '=' then
         if not Tags.Try_Parse (Text (Text'First .. Text'First + 3), Raw_Tag) then
            return Results.Failure (Errors.Invalid_Argument);
         end if;

         if not Parse_Feature_Value (Text, Text'First + 5, Text'Last, Value) then
            return Results.Failure (Errors.Invalid_Argument);
         end if;

         Tag := Tags.Feature_Tag (Raw_Tag);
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
         if Equals /= Close_Bracket + 1 then
            return Results.Failure (Errors.Invalid_Argument);
         end if;

         if not Parse_Feature_Value (Text, Equals + 1, Text'Last, Value) then
            return Results.Failure (Errors.Invalid_Argument);
         end if;
      elsif Close_Bracket /= Text'Last or else Equals /= 0 then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Tag := Tags.Feature_Tag (Raw_Tag);
      return Results.Success;
   end Parse_Range;
end Shaping.Features;
