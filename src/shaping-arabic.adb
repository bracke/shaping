with Shaping.Errors;
with Shaping.OpenType_Engine; use Shaping.OpenType_Engine;
with Shaping.Joining;

package body Shaping.Arabic is
   use type Joining.Joining_Type, Joining.Joining_Group;
   use type Mask_Type;

   Global_Mask : constant Mask_Type := 1;
   Isol_Mask : constant Mask_Type := 2;
   Fina_Mask : constant Mask_Type := 4;
   Medi_Mask : constant Mask_Type := 8;
   Init_Mask : constant Mask_Type := 16;
   Fin2_Mask : constant Mask_Type := 32;
   Fin3_Mask : constant Mask_Type := 64;
   Med2_Mask : constant Mask_Type := 128;

   function Script_Tag (Text : Code_Point_Array) return String is
   begin
      for C of Text loop
         case C is
            when 16#700# .. 16#74F# | 16#860# .. 16#86F# => return "syrc";
            when 16#7C0# .. 16#7FF# => return "nko ";
            when 16#840# .. 16#85F# => return "mand";
            when 16#600# .. 16#6FF# | 16#750# .. 16#77F# | 16#870# .. 16#8FF# => return "arab";
            when others => null;
         end case;
      end loop;
      return "arab";
   end Script_Tag;

   --  HarfBuzz's joining state machine. A column is a joining type, Alaph
   --  or Dalath and Rish; Causing counts as Dual and Transparent is skipped.
   type Form is (None, Isol, Fina, Fin2, Fin3, Medi, Med2, Init);
   type Column is (On_U, On_L, On_R, On_D, On_Alaph, On_Dalath_Rish);
   type State is range 0 .. 6;
   type Transition is record
      Previous, Current : Form;
      Next : State;
   end record;
   Machine : constant array (State, Column) of Transition :=
     [0 => [(None, None, 0), (None, Isol, 2), (None, Isol, 1), (None, Isol, 2), (None, Isol, 1), (None, Isol, 6)],
      1 => [(None, None, 0), (None, Isol, 2), (None, Isol, 1), (None, Isol, 2), (None, Fin2, 5), (None, Isol, 6)],
      2 => [(None, None, 0), (None, Isol, 2), (Init, Fina, 1), (Init, Fina, 3), (Init, Fina, 4), (Init, Fina, 6)],
      3 => [(None, None, 0), (None, Isol, 2), (Medi, Fina, 1), (Medi, Fina, 3), (Medi, Fina, 4), (Medi, Fina, 6)],
      4 => [(None, None, 0), (None, Isol, 2), (Med2, Isol, 1), (Med2, Isol, 2), (Med2, Fin2, 5), (Med2, Isol, 6)],
      5 => [(None, None, 0), (None, Isol, 2), (Isol, Isol, 1), (Isol, Isol, 2), (Isol, Fin2, 5), (Isol, Isol, 6)],
      6 => [(None, None, 0), (None, Isol, 2), (None, Isol, 1), (None, Isol, 2), (None, Fin3, 5), (None, Isol, 6)]];

   Masks : constant array (Form) of Mask_Type :=
     [None => 0, Isol => Isol_Mask, Fina => Fina_Mask, Fin2 => Fin2_Mask, Fin3 => Fin3_Mask, Medi => Medi_Mask,
      Med2 => Med2_Mask, Init => Init_Mask];

   function Shape
     (Font   : Fonts.Font;
      Text   : Code_Point_Array;
      Output : out Shaped_Glyph_Array;
      Count  : out Natural) return Results.Status
   is
      Budget : aliased Counter;
      L : Layout;
      R : Run;
      Previous : Natural := 0;  --  The last letter that is not transparent.
      Current : State := 0;

      function Glyph_Of (Value : Code_Point) return Natural;
      function Glyph_Of (Value : Code_Point) return Natural is
         Glyph : Glyph_ID;
         use type Fonts.Mapping_Status;
      begin
         if Fonts.Map_Nominal_Glyph (Font, Value, Glyph) = Fonts.Mapped and then Glyph < 65_536 then
            return Natural (Glyph);
         end if;
         return 0;
      end Glyph_Of;
   begin
      Count := 0;
      Output := [others => (others => <>)];
      if Text'Length > Max_Text then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;
      L.Budget := Budget'Unchecked_Access;
      Open (L, Font, Script_Tag (Text));
      for I in Text'Range loop
         R.Length := R.Length + 1;
         R.Items (R.Length) :=
           (Code => Text (I), Glyph => Glyph_Of (Text (I)), Cluster => I - Text'First + 1, Mask => Global_Mask,
            others => <>);
      end loop;
      for I in 1 .. R.Length loop
         declare
            Kind : constant Joining.Joining_Type := Joining.Type_Of (R.Items (I).Code);
            Group : constant Joining.Joining_Group := Joining.Group_Of (R.Items (I).Code);
            Col : constant Column :=
              (if Group = Joining.Alaph then On_Alaph
               elsif Group = Joining.Dalath_Rish then On_Dalath_Rish
               else (case Kind is
                        when Joining.Non_Joining | Joining.Transparent => On_U,
                        when Joining.Left => On_L,
                        when Joining.Right => On_R,
                        when Joining.Dual | Joining.Causing => On_D));
         begin
            if Kind /= Joining.Transparent then
               declare
                  Step : constant Transition := Machine (Current, Col);
               begin
                  if Step.Previous /= None and then Previous /= 0 then
                     R.Items (Previous).Mask := Global_Mask or Masks (Step.Previous);
                  end if;
                  R.Items (I).Mask := Global_Mask or Masks (Step.Current);
                  Previous := I;
                  Current := Step.Next;
               end;
            end if;
         end;
      end loop;
      Apply_Stage (L, R, [("ccmp", Global_Mask), ("locl", Global_Mask)]);
      Apply_Stage (L, R, [1 => ("isol", Isol_Mask)]);
      Apply_Stage (L, R, [1 => ("fina", Fina_Mask)]);
      Apply_Stage (L, R, [1 => ("fin2", Fin2_Mask)]);
      Apply_Stage (L, R, [1 => ("fin3", Fin3_Mask)]);
      Apply_Stage (L, R, [1 => ("medi", Medi_Mask)]);
      Apply_Stage (L, R, [1 => ("med2", Med2_Mask)]);
      Apply_Stage (L, R, [1 => ("init", Init_Mask)]);
      Apply_Stage (L, R, [1 => ("rlig", Global_Mask)]);
      Apply_Stage (L, R, [("calt", Global_Mask), ("rclt", Global_Mask), ("liga", Global_Mask),
                          ("clig", Global_Mask), ("mset", Global_Mask)]);
      if R.Length > Output'Length then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;
      for K in 1 .. R.Length loop
         Output (Output'First + K - 1) := (Glyph_ID (R.Items (K).Glyph), R.Items (K).Cluster,
                                           (R.Items (K).Lig_Id, R.Items (K).Lig_Comps, R.Items (K).Lig_Comp));
      end loop;
      Count := R.Length;
      return Results.Success;
   exception
      when Malformed =>
         Count := 0;
         return Results.Failure (Errors.Malformed_Font);
      when Exhausted =>
         Count := 0;
         return Results.Failure (Errors.Resource_Limit_Exceeded);
      when Too_Long =>
         Count := 0;
         return Results.Failure (Errors.Capacity_Exceeded);
   end Shape;

end Shaping.Arabic;
