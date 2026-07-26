with Ada.Command_Line;
with Shaping.Diagnostics;
with Shaping.Errors;
with Shaping.Faces;
with Shaping.Features;
with Shaping.Results;
with Shaping.Tags;

procedure Shaping_Tool is
   use type Shaping.Errors.Error_Code;

   function Smoke_Check return Boolean;

   function Selected_Command return String;

   Font_Data : aliased constant Shaping.Byte_Array :=
     [1  => 16#00#, 2  => 16#01#, 3  => 16#00#, 4  => 16#00#,
      5  => 16#00#, 6  => 16#01#, 7  => 16#00#, 8  => 16#00#,
      9  => 16#00#, 10 => 16#00#, 11 => 16#00#, 12 => 16#00#,
      13 => 16#68#, 14 => 16#65#, 15 => 16#61#, 16 => 16#64#,
      17 => 16#00#, 18 => 16#00#, 19 => 16#00#, 20 => 16#00#,
      21 => 16#00#, 22 => 16#00#, 23 => 16#00#, 24 => 16#1C#,
      25 => 16#00#, 26 => 16#00#, 27 => 16#00#, 28 => 16#04#,
      29 => 16#12#, 30 => 16#34#, 31 => 16#56#, 32 => 16#78#];
   Status : constant Boolean :=
     Shaping.Errors.Is_Success (Shaping.Errors.Ok);
   Features : constant Shaping.Features.Feature_Set := Shaping.Features.Empty;
   Diagnostic : constant Shaping.Diagnostics.Diagnostic :=
     Shaping.Diagnostics.Create
       (ID => 1,
        Level => Shaping.Errors.Information,
        Area => Shaping.Diagnostics.Core,
        Code => Shaping.Errors.Ok);
   Tag : constant Shaping.Tags.Tag_Value :=
     Shaping.Tags.Make ('G', 'S', 'U', 'B');
   Face : Shaping.Faces.Face;
   Face_Status : constant Shaping.Results.Status :=
     Shaping.Faces.From_Owned_Bytes (Font_Data'Unchecked_Access, Face);

   pragma Unreferenced (Features, Diagnostic, Tag);

   function Smoke_Check return Boolean is
   begin
      return Shaping.Results.Is_Success (Face_Status)
        and then Shaping.Faces.Is_Valid (Face)
        and then Shaping.Faces.Face_Count (Face) = 1
        and then Shaping.Faces.First_Table_Count (Face) = 1;
   end Smoke_Check;

   function Selected_Command return String is
   begin
      if Ada.Command_Line.Argument_Count = 0 then
         return "smoke";
      end if;

      return Ada.Command_Line.Argument (1);
   end Selected_Command;

begin
   if not Shaping.Results.Is_Success (Face_Status)
     or else not Shaping.Faces.Is_Valid (Face)
     or else Shaping.Faces.Face_Count (Face) /= 1
     or else Shaping.Faces.First_Table_Count (Face) /= 1
   then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
      return;
   end if;

   if Selected_Command = "smoke"
     or else Selected_Command = "release-check"
   then
      Ada.Command_Line.Set_Exit_Status
        (if Status and then Smoke_Check
         then Ada.Command_Line.Success
         else Ada.Command_Line.Failure);
   else
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   end if;
end Shaping_Tool;
