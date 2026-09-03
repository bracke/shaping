with Shaping.Errors;

package body Shaping.OpenType.Variations
  with SPARK_Mode
is
   subtype Wide_Coordinate is Long_Long_Integer;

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
end Shaping.OpenType.Variations;
