with Shaping.Errors;

package body Shaping.Features
  with SPARK_Mode
is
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

   procedure Covered_Value_Checked
     (Set        : Feature_Set;
      Tag        : Tags.Feature_Tag;
      Cluster    : Cluster_ID;
      Value      : out Feature_Value;
      Last_Cover : out Cluster_ID;
      Found      : out Boolean);

   procedure Parse_Feature_Value_Checked
     (Text    : String;
      First   : Positive;
      Last    : Natural;
      Value   : out Feature_Value;
      Success : out Boolean);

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

   procedure Covered_Value_Checked
     (Set        : Feature_Set;
      Tag        : Tags.Feature_Tag;
      Cluster    : Cluster_ID;
      Value      : out Feature_Value;
      Last_Cover : out Cluster_ID;
      Found      : out Boolean)
   is
   begin
      Value := 0;
      Last_Cover := Cluster;
      Found := False;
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
   end Covered_Value_Checked;

   procedure Parse_Feature_Value_Checked
     (Text    : String;
      First   : Positive;
      Last    : Natural;
      Value   : out Feature_Value;
      Success : out Boolean)
   is
      Negative : Boolean := False;
      Cursor : Positive := First;
      Magnitude : Natural := 0;
      Limit : constant Natural := Natural (Integer'Last);
      Digit : Natural;
   begin
      Value := 0;
      if Last < First then
         Success := False;
         return;
      end if;

      if Text (Cursor) = '-' then
         Negative := True;
         if Cursor = Last then
            Success := False;
            return;
         end if;

         Cursor := Cursor + 1;
      elsif Text (Cursor) = '+' then
         if Cursor = Last then
            Success := False;
            return;
         end if;

         Cursor := Cursor + 1;
      end if;

      for Index in Cursor .. Last loop
         if Text (Index) not in '0' .. '9' then
            Success := False;
            return;
         end if;

         Digit := Character'Pos (Text (Index)) - Character'Pos ('0');
         if Magnitude > (Limit - Digit) / 10 then
            Success := False;
            return;
         end if;

         Magnitude := Magnitude * 10 + Digit;
      end loop;

      if Negative then
         Value := Feature_Value (-Integer (Magnitude));
      else
         Value := Feature_Value (Magnitude);
      end if;
      Success := True;
   end Parse_Feature_Value_Checked;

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
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Checked (Set, Tag, Value, Result, Status);
      return Status;
   end Include;

   procedure Include_Checked
     (Set    : Feature_Set;
      Tag    : Tags.Feature_Tag;
      Value  : Feature_Value;
      Result : out Feature_Set;
      Status : out Results.Status)
   is
   begin
      Include_Range_Checked
        (Set => Set,
         Tag => Tag,
         Value => Value,
         First_Cluster => Whole_Run_First,
         Last_Cluster => Whole_Run_Last,
         Result => Result,
         Status => Status);
   end Include_Checked;

   function Include_Range
     (Set           : Feature_Set;
      Tag           : Tags.Feature_Tag;
      Value         : Feature_Value;
      First_Cluster : Cluster_ID;
      Last_Cluster  : Cluster_ID;
      Result        : out Feature_Set) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Range_Checked
        (Set, Tag, Value, First_Cluster, Last_Cluster, Result, Status);
      return Status;
   end Include_Range;

   procedure Include_Range_Checked
     (Set           : Feature_Set;
      Tag           : Tags.Feature_Tag;
      Value         : Feature_Value;
      First_Cluster : Cluster_ID;
      Last_Cluster  : Cluster_ID;
      Result        : out Feature_Set;
      Status        : out Results.Status)
   is
   begin
      Result := Set;
      if First_Cluster > Last_Cluster then
         Result := Empty;
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      for Index in 1 .. Set.Total loop
         if Result.Entries (Index).Tag = Tag
           and then Result.Entries (Index).First_Cluster = First_Cluster
           and then Result.Entries (Index).Last_Cluster = Last_Cluster
         then
            Result.Entries (Index).Value := Value;
            Status := Results.Success;
            return;
         end if;
      end loop;

      if Set.Total = Max_Features then
         Result := Empty;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Result.Total := Set.Total + 1;
      Result.Entries (Result.Total) :=
        (Tag => Tag,
         Value => Value,
         First_Cluster => First_Cluster,
         Last_Cluster => Last_Cluster);
      Status := Results.Success;
   end Include_Range_Checked;

   function Normalize
     (Set    : Feature_Set;
      Result : out Feature_Set) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Normalize_Checked (Set, Result, Status);
      return Status;
   end Normalize;

   procedure Normalize_Checked
     (Set    : Feature_Set;
      Result : out Feature_Set;
      Status : out Results.Status)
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
            Covered_Value_Checked
                (Set => Set,
                 Tag => Tags_To_Visit (Tag_Index).Tag,
                 Cluster => Boundaries (Boundary_Pos),
                 Value => Candidate_Value,
                 Last_Cover => Candidate_Last,
                 Found => Has_Candidate);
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
                  Include_Range_Checked
                      (Set => Result,
                       Tag => Tags_To_Visit (Tag_Index).Tag,
                       Value => Candidate_Value,
                       First_Cluster => Boundaries (Boundary_Pos),
                       Last_Cluster => Candidate_Last,
                       Result => Next_Result,
                       Status => Status);
                  if not Results.Is_Success (Status) then
                     Result := Empty;
                     return;
                  end if;

                  Result := Next_Result;
               end if;
            end if;
         end loop;
      end loop;

      Status := Results.Success;
   end Normalize_Checked;

   function Protect_Mandatory
     (Set    : Feature_Set;
      Result : out Feature_Set) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Protect_Mandatory_Checked (Set, Result, Status);
      return Status;
   end Protect_Mandatory;

   procedure Protect_Mandatory_Checked
     (Set    : Feature_Set;
      Result : out Feature_Set;
      Status : out Results.Status)
   is
      Filtered : Feature_Set := Empty;
      Next_Set : Feature_Set;
   begin
      for Index in 1 .. Set.Total loop
         if Set.Entries (Index).Tag /= Tags.Feature_Rlig then
            Include_Range_Checked
                (Set => Filtered,
                 Tag => Set.Entries (Index).Tag,
                 Value => Set.Entries (Index).Value,
                 First_Cluster => Set.Entries (Index).First_Cluster,
                 Last_Cluster => Set.Entries (Index).Last_Cluster,
                 Result => Next_Set,
                 Status => Status);
            if not Results.Is_Success (Status) then
               Result := Empty;
               return;
            end if;

            Filtered := Next_Set;
         end if;
      end loop;

      Include_Checked
          (Set => Filtered,
           Tag => Tags.Feature_Rlig,
           Value => 1,
           Result => Next_Set,
           Status => Status);
      if not Results.Is_Success (Status) then
         Result := Empty;
         return;
      end if;

      Normalize_Checked (Next_Set, Result, Status);
   end Protect_Mandatory_Checked;

   function Is_Normalized (Set : Feature_Set) return Boolean
     with SPARK_Mode => Off
   is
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
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Parse_Checked (Text, Tag, Value, Status);
      return Status;
   end Parse;

   procedure Parse_Checked
     (Text   : String;
      Tag    : out Tags.Feature_Tag;
      Value  : out Feature_Value;
      Status : out Results.Status)
   is
      Raw_Tag : Tags.Tag_Value;
      Parsed : Boolean;
   begin
      Tag := Tags.Feature_Liga;
      Value := 0;

      if Text'Length = 5 and then Text (Text'First) in '+' | '-' then
         Tags.Parse (Text (Text'First + 1 .. Text'Last), Raw_Tag, Parsed);
         if not Parsed then
            Status := Results.Failure (Errors.Invalid_Argument);
            return;
         end if;

         Tag := Tags.Feature_Tag (Raw_Tag);
         Value := (if Text (Text'First) = '+' then 1 else 0);
         Status := Results.Success;
         return;
      end if;

      if Text'Length >= 6 and then Text (Text'First + 4) = '=' then
         Tags.Parse (Text (Text'First .. Text'First + 3), Raw_Tag, Parsed);
         if not Parsed then
            Status := Results.Failure (Errors.Invalid_Argument);
            return;
         end if;

         Parse_Feature_Value_Checked
           (Text, Text'First + 5, Text'Last, Value, Parsed);
         if not Parsed then
            Status := Results.Failure (Errors.Invalid_Argument);
            return;
         end if;

         Tag := Tags.Feature_Tag (Raw_Tag);
         Status := Results.Success;
         return;
      end if;

      Status := Results.Failure (Errors.Invalid_Argument);
   end Parse_Checked;

   function Parse_Range
     (Text          : String;
      Tag           : out Tags.Feature_Tag;
      Value         : out Feature_Value;
      First_Cluster : out Cluster_ID;
      Last_Cluster  : out Cluster_ID) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Parse_Range_Checked
        (Text, Tag, Value, First_Cluster, Last_Cluster, Status);
      return Status;
   end Parse_Range;

   procedure Parse_Range_Checked
     (Text          : String;
      Tag           : out Tags.Feature_Tag;
      Value         : out Feature_Value;
      First_Cluster : out Cluster_ID;
      Last_Cluster  : out Cluster_ID;
      Status        : out Results.Status)
   is
      Raw_Tag : Tags.Tag_Value;
      Parsed : Boolean;
      Tag_First : Positive;
      Open_Bracket : Natural;
      Colon : Natural := 0;
      Close_Bracket : Natural := 0;
      Equals : Natural := 0;

      procedure Parse_Cluster
        (First : Positive;
         Last  : Natural;
         Value : out Cluster_ID;
         Success : out Boolean);

      procedure Parse_Cluster
        (First : Positive;
         Last  : Natural;
         Value : out Cluster_ID;
         Success : out Boolean)
      is
      begin
         Value := 0;
         if Last < First then
            Success := False;
            return;
         end if;

         for Index in First .. Last loop
            if Text (Index) not in '0' .. '9' then
               Success := False;
               return;
            end if;

            if Value > (Cluster_ID'Last - 9) / 10 then
               Success := False;
               return;
            end if;

            Value :=
              Value * 10
              + Cluster_ID (Character'Pos (Text (Index)) - Character'Pos ('0'));
         end loop;

         Success := True;
      end Parse_Cluster;
   begin
      Tag := Tags.Feature_Liga;
      Value := 0;
      First_Cluster := 0;
      Last_Cluster := 0;

      if Text'Length < 9 then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      if Text (Text'First) in '+' | '-' then
         Tag_First := Text'First + 1;
         Value := (if Text (Text'First) = '+' then 1 else 0);
      else
         Tag_First := Text'First;
      end if;

      if Tag_First + 3 > Text'Last then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      Tags.Parse (Text (Tag_First .. Tag_First + 3), Raw_Tag, Parsed);
      if not Parsed then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      Open_Bracket := Tag_First + 4;
      if Open_Bracket > Text'Last or else Text (Open_Bracket) /= '[' then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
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
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      Parse_Cluster (Open_Bracket + 1, Colon - 1, First_Cluster, Parsed);
      if not Parsed then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      Parse_Cluster (Colon + 1, Close_Bracket - 1, Last_Cluster, Parsed);
      if not Parsed or else First_Cluster > Last_Cluster then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      if Text (Text'First) not in '+' | '-' then
         if Equals /= Close_Bracket + 1 then
            Status := Results.Failure (Errors.Invalid_Argument);
            return;
         end if;

         Parse_Feature_Value_Checked (Text, Equals + 1, Text'Last, Value, Parsed);
         if not Parsed then
            Status := Results.Failure (Errors.Invalid_Argument);
            return;
         end if;
      elsif Close_Bracket /= Text'Last or else Equals /= 0 then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      Tag := Tags.Feature_Tag (Raw_Tag);
      Status := Results.Success;
   end Parse_Range_Checked;
end Shaping.Features;
