with Ada.Command_Line;
with Shaping.Faces;
with Shaping.OpenType.Variations;
with Shaping.Results;
with Shaping.Tags;

procedure Variation_Inspection is
   use type Shaping.OpenType.Variations.Design_Coordinate;
   use type Shaping.Tags.Axis_Tag;

   Font_Data : aliased Shaping.Byte_Array :=
     [16#00#, 16#01#, 16#00#, 16#00#,
      16#00#, 16#01#, 16#00#, 16#00#,
      16#00#, 16#00#, 16#00#, 16#00#,
      16#66#, 16#76#, 16#61#, 16#72#,
      16#7C#, 16#F1#, 16#69#, 16#8A#,
      16#00#, 16#00#, 16#00#, 16#1C#,
      16#00#, 16#00#, 16#00#, 16#24#,
      16#00#, 16#01#, 16#00#, 16#00#,
      16#00#, 16#10#, 16#00#, 16#02#,
      16#00#, 16#01#, 16#00#, 16#14#,
      16#00#, 16#00#, 16#00#, 16#00#,
      16#77#, 16#67#, 16#68#, 16#74#,
      16#00#, 16#64#, 16#00#, 16#00#,
      16#01#, 16#90#, 16#00#, 16#00#,
      16#03#, 16#84#, 16#00#, 16#00#,
      16#00#, 16#00#, 16#01#, 16#00#];

   Face : Shaping.Faces.Face;
   Status : Shaping.Results.Status;
   Axis_Count : Natural;
   Axis : Shaping.OpenType.Variations.Axis_Record;
begin
   Status := Shaping.Faces.From_Owned_Bytes (Font_Data'Unchecked_Access, Face);
   if not Shaping.Results.Is_Success (Status) then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
      return;
   end if;

   Status := Shaping.Faces.Fvar_Axis_Count (Face, 0, Axis_Count);
   if not Shaping.Results.Is_Success (Status) or else Axis_Count /= 1 then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
      return;
   end if;

   Status := Shaping.Faces.Fvar_Axis (Face, 0, 1, Axis);
   if not Shaping.Results.Is_Success (Status)
     or else Axis.Tag /= Shaping.Tags.Axis_Tag (Shaping.Tags.Make ('w', 'g', 'h', 't'))
     or else Axis.Minimum /= 100
     or else Axis.Default /= 400
     or else Axis.Maximum /= 900
   then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
      return;
   end if;

   Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Success);
end Variation_Inspection;
