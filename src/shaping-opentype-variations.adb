with Shaping.Errors;

package body Shaping.OpenType.Variations is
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
   is
      Clamped : Design_Coordinate;
      Numerator : Integer;
      Denominator : Integer;
      Scaled : Integer;
   begin
      Normalized := 0;

      if not Results.Is_Success (Validate_Axis (Axis)) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Clamped := Clamp (Axis, Coordinate);
      if Clamped = Axis.Default then
         return Results.Success;
      elsif Clamped < Axis.Default then
         Numerator := Integer (Clamped - Axis.Default);
         Denominator := Integer (Axis.Default - Axis.Minimum);
      else
         Numerator := Integer (Clamped - Axis.Default);
         Denominator := Integer (Axis.Maximum - Axis.Default);
      end if;

      if Denominator = 0 then
         return Results.Success;
      end if;

      Scaled := (Numerator * 16#4000#) / Denominator;
      if Scaled < Integer (Normalized_Coordinate'First) then
         Normalized := Normalized_Coordinate'First;
      elsif Scaled > Integer (Normalized_Coordinate'Last) then
         Normalized := Normalized_Coordinate'Last;
      else
         Normalized := Normalized_Coordinate (Scaled);
      end if;

      return Results.Success;
   end Normalize;
end Shaping.OpenType.Variations;
