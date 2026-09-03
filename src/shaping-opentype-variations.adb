with Shaping.Errors;

package body Shaping.OpenType.Variations
  with SPARK_Mode
is
   subtype Wide_Coordinate is Long_Long_Integer;

   function Empty_Region return Variation_Region is
     ((Axis_Tag => [others => 0],
       Start_Coordinate => 0,
       Peak_Coordinate => 0,
       End_Coordinate => 0,
       Adjustment_Delta => 0));

   function Empty_Point return Axis_Map_Point is
     ((From_Coordinate => 0,
       To_Coordinate => 0));

   function Empty_Delta_Set_Index return Delta_Set_Index is
     ((Outer_Index => 0,
       Inner_Index => 0));

   function Empty_Feature_Variation_Condition return Feature_Variation_Condition is
     ((Axis_Tag => [others => 0],
       Minimum => Normalized_Coordinate'First,
       Maximum => Normalized_Coordinate'Last));

   procedure Region_Scalar_Checked
     (Region     : Variation_Region;
      Coordinate : Normalized_Coordinate;
      Scalar     : out Natural;
      Status     : out Results.Status);

   function Validate_Axis (Axis : Axis_Record) return Results.Status is
   begin
      if Axis.Minimum > Axis.Default or else Axis.Default > Axis.Maximum then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      return Results.Success;
   end Validate_Axis;

   function Clamp
     (Axis       : Axis_Record;
      Coordinate : Design_Coordinate) return Design_Coordinate
   is
   begin
      if Coordinate < Axis.Minimum then
         return Axis.Minimum;
      elsif Coordinate > Axis.Maximum then
         return Axis.Maximum;
      end if;

      return Coordinate;
   end Clamp;

   function Normalize
     (Axis       : Axis_Record;
      Coordinate : Design_Coordinate;
      Normalized : out Normalized_Coordinate) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Normalize_Checked
        (Axis       => Axis,
         Coordinate => Coordinate,
         Normalized => Normalized,
         Status     => Status);
      return Status;
   end Normalize;

   procedure Normalize_Checked
     (Axis       : Axis_Record;
      Coordinate : Design_Coordinate;
      Normalized : out Normalized_Coordinate;
      Status     : out Results.Status)
   is
      Clamped : Design_Coordinate;
      Numerator : Wide_Coordinate;
      Denominator : Wide_Coordinate;
      Scaled : Wide_Coordinate;
   begin
      Normalized := 0;

      if not Results.Is_Success (Validate_Axis (Axis)) then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      Clamped := Clamp (Axis, Coordinate);
      if Clamped = Axis.Default then
         Status := Results.Success;
         return;
      elsif Clamped < Axis.Default then
         Numerator := Wide_Coordinate (Clamped) - Wide_Coordinate (Axis.Default);
         Denominator := Wide_Coordinate (Axis.Default) - Wide_Coordinate (Axis.Minimum);
      else
         Numerator := Wide_Coordinate (Clamped) - Wide_Coordinate (Axis.Default);
         Denominator := Wide_Coordinate (Axis.Maximum) - Wide_Coordinate (Axis.Default);
      end if;

      if Denominator = 0 then
         Status := Results.Success;
         return;
      end if;

      Scaled := (Numerator * 16#4000#) / Denominator;
      if Scaled < Wide_Coordinate (Normalized_Coordinate'First) then
         Normalized := Normalized_Coordinate'First;
      elsif Scaled > Wide_Coordinate (Normalized_Coordinate'Last) then
         Normalized := Normalized_Coordinate'Last;
      else
         Normalized := Normalized_Coordinate (Scaled);
      end if;

      Status := Results.Success;
   end Normalize_Checked;

   function Validate_Region (Region : Variation_Region) return Results.Status is
   begin
      if Region.Start_Coordinate > Region.Peak_Coordinate
        or else Region.Peak_Coordinate > Region.End_Coordinate
        or else Region.Start_Coordinate = Region.End_Coordinate
        or else Region.Peak_Coordinate = 0
      then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      return Results.Success;
   end Validate_Region;

   function Empty_Store return Variation_Store is
   begin
      return (Regions => [others => Empty_Region], Total => 0);
   end Empty_Store;

   function Region_Count (Store : Variation_Store) return Natural is
   begin
      return Store.Total;
   end Region_Count;

   function Region_At
     (Store : Variation_Store;
      Index : Positive) return Variation_Region
   is
   begin
      if Index > Store.Total then
         return Empty_Region;
      end if;

      return Store.Regions (Index);
   end Region_At;

   function Include_Region
     (Store  : Variation_Store;
      Region : Variation_Region;
      Result : out Variation_Store) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Region_Checked
        (Store => Store,
         Region => Region,
         Result => Result,
         Status => Status);
      return Status;
   end Include_Region;

   procedure Include_Region_Checked
     (Store  : Variation_Store;
      Region : Variation_Region;
      Result : out Variation_Store;
      Status : out Results.Status)
   is
   begin
      Result := Store;
      Status := Validate_Region (Region);
      if not Results.Is_Success (Status) then
         Result := Empty_Store;
         return;
      end if;

      if Store.Total = Max_Variation_Regions then
         Result := Empty_Store;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Result.Total := Store.Total + 1;
      Result.Regions (Result.Total) := Region;
      Status := Results.Success;
   end Include_Region_Checked;

   procedure Region_Scalar_Checked
     (Region     : Variation_Region;
      Coordinate : Normalized_Coordinate;
      Scalar     : out Natural;
      Status     : out Results.Status)
   is
      Numerator : Wide_Coordinate;
      Denominator : Wide_Coordinate;
      Scaled : Wide_Coordinate;
   begin
      Scalar := 0;
      Status := Validate_Region (Region);
      if not Results.Is_Success (Status) then
         return;
      end if;

      if Coordinate < Region.Start_Coordinate
        or else Coordinate > Region.End_Coordinate
        or else Coordinate = 0
      then
         Status := Results.Success;
         return;
      elsif Coordinate = Region.Peak_Coordinate then
         Scalar := 16#4000#;
         Status := Results.Success;
         return;
      elsif Coordinate < Region.Peak_Coordinate then
         Numerator := Wide_Coordinate (Coordinate) - Wide_Coordinate (Region.Start_Coordinate);
         Denominator := Wide_Coordinate (Region.Peak_Coordinate) - Wide_Coordinate (Region.Start_Coordinate);
      else
         Numerator := Wide_Coordinate (Region.End_Coordinate) - Wide_Coordinate (Coordinate);
         Denominator := Wide_Coordinate (Region.End_Coordinate) - Wide_Coordinate (Region.Peak_Coordinate);
      end if;

      if Denominator <= 0 then
         Status := Results.Failure (Errors.Invalid_Argument);
         return;
      end if;

      Scaled := (Numerator * 16#4000#) / Denominator;
      if Scaled < 0 or else Scaled > 16#4000# then
         Status := Results.Failure (Errors.Arithmetic_Overflow);
         return;
      end if;

      Scalar := Natural (Scaled);
      Status := Results.Success;
   end Region_Scalar_Checked;

   function Evaluate_Adjustment
     (Store      : Variation_Store;
      Axis_Tag   : Tags.Axis_Tag;
      Coordinate : Normalized_Coordinate;
      Adjustment : out Design_Units) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Evaluate_Adjustment_Checked
        (Store => Store,
         Axis_Tag => Axis_Tag,
         Coordinate => Coordinate,
         Adjustment => Adjustment,
         Status => Status);
      return Status;
   end Evaluate_Adjustment;

   procedure Evaluate_Adjustment_Checked
     (Store      : Variation_Store;
      Axis_Tag   : Tags.Axis_Tag;
      Coordinate : Normalized_Coordinate;
      Adjustment : out Design_Units;
      Status     : out Results.Status)
   is
      use type Tags.Axis_Tag;

      Scalar : Natural;
      Term : Wide_Coordinate;
      Sum : Wide_Coordinate := 0;
   begin
      Adjustment := 0;
      for Index in 1 .. Store.Total loop
         if Store.Regions (Index).Axis_Tag = Axis_Tag then
            Region_Scalar_Checked
              (Region => Store.Regions (Index),
               Coordinate => Coordinate,
               Scalar => Scalar,
               Status => Status);
            if not Results.Is_Success (Status) then
               return;
            end if;

            Term :=
              (Wide_Coordinate (Store.Regions (Index).Adjustment_Delta)
               * Wide_Coordinate (Scalar))
              / 16#4000#;
            Sum := Sum + Term;
            if Sum < Wide_Coordinate (Design_Units'First)
              or else Sum > Wide_Coordinate (Design_Units'Last)
            then
               Adjustment := 0;
               Status := Results.Failure (Errors.Arithmetic_Overflow);
               return;
            end if;
         end if;
      end loop;

      Adjustment := Design_Units (Sum);
      Status := Results.Success;
   end Evaluate_Adjustment_Checked;

   function Empty_Axis_Map return Axis_Map is
   begin
      return (Points => [others => Empty_Point], Total => 0);
   end Empty_Axis_Map;

   function Axis_Map_Point_Count (Map : Axis_Map) return Natural is
   begin
      return Map.Total;
   end Axis_Map_Point_Count;

   function Axis_Map_Point_At
     (Map   : Axis_Map;
      Index : Positive) return Axis_Map_Point
   is
   begin
      if Index > Map.Total then
         return Empty_Point;
      end if;

      return Map.Points (Index);
   end Axis_Map_Point_At;

   function Include_Axis_Map_Point
     (Map    : Axis_Map;
      Point  : Axis_Map_Point;
      Result : out Axis_Map) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Axis_Map_Point_Checked
        (Map => Map,
         Point => Point,
         Result => Result,
         Status => Status);
      return Status;
   end Include_Axis_Map_Point;

   procedure Include_Axis_Map_Point_Checked
     (Map    : Axis_Map;
      Point  : Axis_Map_Point;
      Result : out Axis_Map;
      Status : out Results.Status)
   is
   begin
      Result := Map;
      if Map.Total = Max_Axis_Map_Points then
         Result := Empty_Axis_Map;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Result.Total := Map.Total + 1;
      Result.Points (Result.Total) := Point;
      Status := Results.Success;
   end Include_Axis_Map_Point_Checked;

   function Validate_Axis_Map (Map : Axis_Map) return Results.Status is
   begin
      if Map.Total = 1 then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      for Index in 2 .. Map.Total loop
         if Map.Points (Index - 1).From_Coordinate >= Map.Points (Index).From_Coordinate
           or else Map.Points (Index - 1).To_Coordinate > Map.Points (Index).To_Coordinate
         then
            return Results.Failure (Errors.Invalid_Argument);
         end if;
      end loop;

      return Results.Success;
   end Validate_Axis_Map;

   function Map_Coordinate
     (Map        : Axis_Map;
      Coordinate : Normalized_Coordinate;
      Mapped     : out Normalized_Coordinate) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Map_Coordinate_Checked
        (Map => Map,
         Coordinate => Coordinate,
         Mapped => Mapped,
         Status => Status);
      return Status;
   end Map_Coordinate;

   procedure Map_Coordinate_Checked
     (Map        : Axis_Map;
      Coordinate : Normalized_Coordinate;
      Mapped     : out Normalized_Coordinate;
      Status     : out Results.Status)
   is
      From_First : Wide_Coordinate;
      From_Last : Wide_Coordinate;
      To_First : Wide_Coordinate;
      To_Last : Wide_Coordinate;
      Scaled : Wide_Coordinate;
   begin
      Mapped := Coordinate;
      if Map.Total = 0 then
         Status := Results.Success;
         return;
      end if;

      Status := Validate_Axis_Map (Map);
      if not Results.Is_Success (Status) then
         return;
      end if;

      if Coordinate <= Map.Points (1).From_Coordinate then
         Mapped := Map.Points (1).To_Coordinate;
         Status := Results.Success;
         return;
      elsif Coordinate >= Map.Points (Map.Total).From_Coordinate then
         Mapped := Map.Points (Map.Total).To_Coordinate;
         Status := Results.Success;
         return;
      end if;

      for Index in 2 .. Map.Total loop
         if Coordinate <= Map.Points (Index).From_Coordinate then
            From_First := Wide_Coordinate (Map.Points (Index - 1).From_Coordinate);
            From_Last := Wide_Coordinate (Map.Points (Index).From_Coordinate);
            To_First := Wide_Coordinate (Map.Points (Index - 1).To_Coordinate);
            To_Last := Wide_Coordinate (Map.Points (Index).To_Coordinate);
            Scaled :=
              To_First
              + ((Wide_Coordinate (Coordinate) - From_First)
                 * (To_Last - To_First))
                / (From_Last - From_First);
            if Scaled < Wide_Coordinate (Normalized_Coordinate'First)
              or else Scaled > Wide_Coordinate (Normalized_Coordinate'Last)
            then
               Mapped := 0;
               Status := Results.Failure (Errors.Arithmetic_Overflow);
               return;
            end if;

            Mapped := Normalized_Coordinate (Scaled);
            Status := Results.Success;
            return;
         end if;
      end loop;

      Status := Results.Success;
   end Map_Coordinate_Checked;

   function Empty_Delta_Set_Index_Map return Delta_Set_Index_Map is
   begin
      return (Entries => [others => Empty_Delta_Set_Index], Total => 0);
   end Empty_Delta_Set_Index_Map;

   function Delta_Set_Index_Count (Map : Delta_Set_Index_Map) return Natural is
   begin
      return Map.Total;
   end Delta_Set_Index_Count;

   function Delta_Set_Index_At
     (Map   : Delta_Set_Index_Map;
      Index : Positive) return Delta_Set_Index
   is
   begin
      if Index > Map.Total then
         return Empty_Delta_Set_Index;
      end if;

      return Map.Entries (Index);
   end Delta_Set_Index_At;

   function Include_Delta_Set_Index
     (Map    : Delta_Set_Index_Map;
      Value  : Delta_Set_Index;
      Result : out Delta_Set_Index_Map) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Delta_Set_Index_Checked
        (Map => Map,
         Value => Value,
         Result => Result,
         Status => Status);
      return Status;
   end Include_Delta_Set_Index;

   procedure Include_Delta_Set_Index_Checked
     (Map    : Delta_Set_Index_Map;
      Value  : Delta_Set_Index;
      Result : out Delta_Set_Index_Map;
      Status : out Results.Status)
   is
   begin
      Result := Map;
      if Map.Total = Max_Delta_Set_Index_Map_Entries then
         Result := Empty_Delta_Set_Index_Map;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Result.Total := Map.Total + 1;
      Result.Entries (Result.Total) := Value;
      Status := Results.Success;
   end Include_Delta_Set_Index_Checked;

   function Validate_Feature_Variation_Condition
     (Condition : Feature_Variation_Condition) return Results.Status
   is
   begin
      if Condition.Minimum > Condition.Maximum then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      return Results.Success;
   end Validate_Feature_Variation_Condition;

   function Empty_Feature_Variation_Condition_Set return Feature_Variation_Condition_Set is
   begin
      return (Conditions => [others => Empty_Feature_Variation_Condition], Total => 0);
   end Empty_Feature_Variation_Condition_Set;

   function Feature_Variation_Condition_Count
     (Conditions : Feature_Variation_Condition_Set) return Natural
   is
   begin
      return Conditions.Total;
   end Feature_Variation_Condition_Count;

   function Feature_Variation_Condition_At
     (Conditions : Feature_Variation_Condition_Set;
      Index      : Positive) return Feature_Variation_Condition
   is
   begin
      if Index > Conditions.Total then
         return Empty_Feature_Variation_Condition;
      end if;

      return Conditions.Conditions (Index);
   end Feature_Variation_Condition_At;

   function Include_Feature_Variation_Condition
     (Conditions : Feature_Variation_Condition_Set;
      Condition  : Feature_Variation_Condition;
      Result     : out Feature_Variation_Condition_Set) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Feature_Variation_Condition_Checked
        (Conditions => Conditions,
         Condition => Condition,
         Result => Result,
         Status => Status);
      return Status;
   end Include_Feature_Variation_Condition;

   procedure Include_Feature_Variation_Condition_Checked
     (Conditions : Feature_Variation_Condition_Set;
      Condition  : Feature_Variation_Condition;
      Result     : out Feature_Variation_Condition_Set;
      Status     : out Results.Status)
   is
   begin
      Result := Conditions;
      Status := Validate_Feature_Variation_Condition (Condition);
      if not Results.Is_Success (Status) then
         Result := Empty_Feature_Variation_Condition_Set;
         return;
      end if;

      if Conditions.Total = Max_Feature_Variation_Conditions then
         Result := Empty_Feature_Variation_Condition_Set;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Result.Total := Conditions.Total + 1;
      Result.Conditions (Result.Total) := Condition;
      Status := Results.Success;
   end Include_Feature_Variation_Condition_Checked;

   function Matches_Feature_Variation_Condition
     (Condition  : Feature_Variation_Condition;
      Axis_Tag   : Tags.Axis_Tag;
      Coordinate : Normalized_Coordinate) return Boolean
   is
      use type Tags.Axis_Tag;
   begin
      return
        Condition.Axis_Tag = Axis_Tag
        and then Coordinate >= Condition.Minimum
        and then Coordinate <= Condition.Maximum;
   end Matches_Feature_Variation_Condition;
end Shaping.OpenType.Variations;
