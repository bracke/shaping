with Shaping.Errors;
with Shaping.OpenType_Engine; use Shaping.OpenType_Engine;
with Shaping.Unicode;

package body Shaping.Arabic is
   use type Unicode.Joining_Type_Kind;
   use type Mask_Type;

   Global_Mask : constant Mask_Type := 1;
   Isol_Mask : constant Mask_Type := 2;
   Fina_Mask : constant Mask_Type := 4;
   Medi_Mask : constant Mask_Type := 8;
   Init_Mask : constant Mask_Type := 16;

   function Shape
     (Font   : Fonts.Font;
      Text   : Code_Point_Array;
      Output : out Shaped_Glyph_Array;
      Count  : out Natural) return Results.Status
   is
      Budget : aliased Counter;
      L : Layout;
      R : Run;
      --  The last letter that is not transparent, and whether it joins the
      --  letter after it.
      Previous : Natural := 0;
      Joins_Next : Boolean := False;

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

      function Form_Mask (Joins_Before, Joins_After : Boolean) return Mask_Type is
        (if Joins_Before and then Joins_After then Medi_Mask
         elsif Joins_Before then Fina_Mask
         elsif Joins_After then Init_Mask
         else Isol_Mask);
   begin
      Count := 0;
      Output := [others => (others => <>)];
      if Text'Length > Max_Text then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;
      L.Budget := Budget'Unchecked_Access;
      Open (L, Font, "arab");
      for I in Text'Range loop
         R.Length := R.Length + 1;
         R.Items (R.Length) :=
           (Code => Text (I), Glyph => Glyph_Of (Text (I)), Cluster => I - Text'First + 1, Mask => Global_Mask,
            others => <>);
      end loop;
      --  Joining forms. A letter joins the one before it when that joins
      --  forward and it joins backward; transparent marks between them are
      --  skipped and keep only the global mask.
      for I in 1 .. R.Length loop
         declare
            Kind : constant Unicode.Joining_Type_Kind := Unicode.Joining_Type_Of (R.Items (I).Code);
            Backward : constant Boolean := Kind in Unicode.Right_Joining | Unicode.Dual_Joining | Unicode.Join_Causing;
            Forward : constant Boolean := Kind in Unicode.Left_Joining | Unicode.Dual_Joining | Unicode.Join_Causing;
            Joined : constant Boolean := Previous /= 0 and then Joins_Next and then Backward;
         begin
            if Kind /= Unicode.Transparent_Joining then
               if Joined then
                  --  The letter before now joins forward too.
                  R.Items (Previous).Mask := Global_Mask or
                    (if R.Items (Previous).Mask = (Global_Mask or Fina_Mask) then Medi_Mask
                     elsif R.Items (Previous).Mask = (Global_Mask or Isol_Mask) then Init_Mask
                     else R.Items (Previous).Mask);
               end if;
               if Kind /= Unicode.Join_Causing and then Kind /= Unicode.Non_Joining then
                  R.Items (I).Mask := Global_Mask or Form_Mask (Joined, False);
               end if;
               Previous := I;
               Joins_Next := Forward;
            end if;
         end;
      end loop;
      Apply_Stage (L, R, [("ccmp", Global_Mask), ("locl", Global_Mask)]);
      Apply_Stage (L, R, [1 => ("isol", Isol_Mask)]);
      Apply_Stage (L, R, [1 => ("fina", Fina_Mask)]);
      Apply_Stage (L, R, [1 => ("medi", Medi_Mask)]);
      Apply_Stage (L, R, [1 => ("init", Init_Mask)]);
      Apply_Stage (L, R, [1 => ("rlig", Global_Mask)]);
      Apply_Stage (L, R, [("calt", Global_Mask), ("rclt", Global_Mask), ("liga", Global_Mask),
                          ("clig", Global_Mask), ("mset", Global_Mask)]);
      if R.Length > Output'Length then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;
      for K in 1 .. R.Length loop
         Output (Output'First + K - 1) := (Glyph_ID (R.Items (K).Glyph), R.Items (K).Cluster);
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
