with Ada.Command_Line;
with Shaping.Faces;
with Shaping.OpenType.Color;
with Shaping.Results;

procedure Color_Inspection is
   use type Shaping.OpenType.Color.Palette_Color;

   Font_Data : aliased Shaping.Byte_Array :=
     [16#00#, 16#01#, 16#00#, 16#00#,
      16#00#, 16#01#, 16#00#, 16#00#,
      16#00#, 16#00#, 16#00#, 16#00#,
      16#43#, 16#50#, 16#41#, 16#4C#,
      16#63#, 16#43#, 16#21#, 16#98#,
      16#00#, 16#00#, 16#00#, 16#1C#,
      16#00#, 16#00#, 16#00#, 16#18#,
      16#00#, 16#00#, 16#00#, 16#02#,
      16#00#, 16#01#, 16#00#, 16#02#,
      16#00#, 16#00#, 16#00#, 16#10#,
      16#00#, 16#00#, 16#00#, 16#00#,
      16#30#, 16#20#, 16#10#, 16#40#,
      16#33#, 16#22#, 16#11#, 16#44#];

   Face : Shaping.Faces.Face;
   Status : Shaping.Results.Status;
   Palette_Count : Natural;
   Entry_Count : Natural;
   Color : Shaping.OpenType.Color.Palette_Color;
begin
   Status := Shaping.Faces.From_Owned_Bytes (Font_Data'Unchecked_Access, Face);
   if not Shaping.Results.Is_Success (Status) then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
      return;
   end if;

   Status := Shaping.Faces.CPAL_Palette_Count (Face, 0, Palette_Count);
   if not Shaping.Results.Is_Success (Status) or else Palette_Count /= 1 then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
      return;
   end if;

   Status := Shaping.Faces.CPAL_Entry_Count (Face, 0, Entry_Count);
   if not Shaping.Results.Is_Success (Status) or else Entry_Count /= 2 then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
      return;
   end if;

   Status := Shaping.Faces.CPAL_Color (Face, 0, 1, 2, Color);
   if not Shaping.Results.Is_Success (Status)
     or else Color /= (Red => 16#11#, Green => 16#22#, Blue => 16#33#, Alpha => 16#44#)
   then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
      return;
   end if;

   Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Success);
end Color_Inspection;
