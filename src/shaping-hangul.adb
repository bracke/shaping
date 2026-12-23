with Shaping.Complex;
with Shaping.Errors;
with Shaping.OpenType_Engine; use Shaping.OpenType_Engine;

package body Shaping.Hangul is
   use type Complex.Hangul_Category;
   use type Mask_Type;

   Global_Mask : constant Mask_Type := 1;
   L_Mask : constant Mask_Type := 2;
   V_Mask : constant Mask_Type := 4;
   T_Mask : constant Mask_Type := 8;

   S_Base : constant := 16#AC00#;
   L_Base : constant := 16#1100#;
   V_Base : constant := 16#1161#;
   T_Base : constant := 16#11A7#;
   T_Count : constant := 28;
   N_Count : constant := 21 * T_Count;

   function Is_L (C : Code_Point) return Boolean is (Complex.Hangul_Class (C) = Complex.Hangul_L);
   function Is_V (C : Code_Point) return Boolean is (Complex.Hangul_Class (C) = Complex.Hangul_V);
   function Is_T (C : Code_Point) return Boolean is (Complex.Hangul_Class (C) = Complex.Hangul_T);
   function Is_S (C : Code_Point) return Boolean is
     (Complex.Hangul_Class (C) in Complex.Hangul_LV | Complex.Hangul_LVT);

   --  The modern jamo that compose with one another into a syllable.
   function Combining_L (C : Code_Point) return Boolean is (C in 16#1100# .. 16#1112#);
   function Combining_V (C : Code_Point) return Boolean is (C in 16#1161# .. 16#1175#);
   function Combining_T (C : Code_Point) return Boolean is (C in 16#11A8# .. 16#11C2#);

   function Is_Hangul (Value : Code_Point) return Boolean is (Complex.Hangul_Class (Value) /= Complex.Not_Hangul);

   function Is_Tone_Mark (C : Code_Point) return Boolean is (C in 16#302E# | 16#302F#);
   Dotted_Circle : constant := 16#25CC#;

   function Shape
     (Font   : Fonts.Font;
      Text   : Code_Point_Array;
      Output : out Indic.Shaped_Glyph_Array;
      Count  : out Natural) return Results.Status
   is
      Budget : aliased Counter;
      L : Layout;
      R : Run;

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

      function Has_Glyph (Value : Code_Point) return Boolean is (Glyph_Of (Value) /= 0);

      procedure Emit (Value : Code_Point; Cluster : Positive; Mask : Mask_Type);
      procedure Emit (Value : Code_Point; Cluster : Positive; Mask : Mask_Type) is
      begin
         if R.Length = Max_Items then
            raise Too_Long;
         end if;
         R.Length := R.Length + 1;
         R.Items (R.Length) :=
           (Code => Value, Glyph => Glyph_Of (Value), Cluster => Cluster, Mask => Global_Mask or Mask, others => <>);
      end Emit;

      --  Whether the font draws Value with no advance; a font without
      --  horizontal metrics does not.
      function Zero_Width (Value : Code_Point) return Boolean;
      function Zero_Width (Value : Code_Point) return Boolean is
         Advance : Design_Units;
      begin
         return Has_Glyph (Value)
           and then Results.Is_Success (Fonts.Horizontal_Advance (Font, Glyph_ID (Glyph_Of (Value)), Advance))
           and then Advance = 0;
      end Zero_Width;

      I : Natural := Text'First;
      --  The items of the syllable last emitted, or Start 0 when the last
      --  item is no syllable's.
      Start, Finish : Natural := 0;
   begin
      Count := 0;
      Output := [others => (others => <>)];
      if Text'Length > Max_Text then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;
      L.Budget := Budget'Unchecked_Access;
      Open (L, Font, "hang");
      while I <= Text'Last loop
         declare
            C : constant Code_Point := Text (I);
            Cluster : constant Positive := I - Text'First + 1;
            --  The scalar K after C, or 0 past the end.
            function Next (K : Positive) return Code_Point is (if I + K <= Text'Last then Text (I + K) else 0);
            Before : constant Natural := R.Length;
         begin
            if Is_Tone_Mark (C) then
               declare
                  --  A combining mark: in the cluster of what it follows.
                  Join : constant Positive := (if R.Length > 0 then R.Items (R.Length).Cluster else Cluster);
               begin
                  if Start /= 0 and then Finish = R.Length then
                     --  After a syllable: written before it unless it has
                     --  no advance.
                     Emit (C, Join, 0);
                     if not Zero_Width (C) then
                        declare
                           Tone : constant Item := R.Items (R.Length);
                        begin
                           R.Items (Start + 1 .. R.Length) := R.Items (Start .. R.Length - 1);
                           R.Items (Start) := Tone;
                        end;
                     end if;
                  elsif Has_Glyph (Dotted_Circle) and then Zero_Width (C) then
                     Emit (Dotted_Circle, Join, 0);
                     Emit (C, Join, 0);
                  elsif Has_Glyph (Dotted_Circle) then
                     Emit (C, Join, 0);
                     Emit (Dotted_Circle, Join, 0);
                  else
                     Emit (C, Join, 0);
                  end if;
               end;
               I := I + 1;
               Start := 0;
            elsif Is_L (C) and then Is_V (Next (1)) then
               declare
                  V : constant Code_Point := Next (1);
                  T : constant Code_Point := (if Is_T (Next (2)) then Next (2) else 0);
                  Length : constant Positive := (if T = 0 then 2 else 3);
               begin
                  if Combining_L (C) and then Combining_V (V) and then (T = 0 or else Combining_T (T))
                    and then Has_Glyph (S_Base + (C - L_Base) * N_Count + (V - V_Base) * T_Count
                                        + (if T = 0 then 0 else T - T_Base))
                  then
                     Emit (S_Base + (C - L_Base) * N_Count + (V - V_Base) * T_Count + (if T = 0 then 0 else T - T_Base),
                           Cluster, 0);
                  else
                     --  Old Hangul, or a syllable the font has no glyph for:
                     --  the font's jamo features form it.
                     Emit (C, Cluster, L_Mask);
                     Emit (V, Cluster, V_Mask);
                     if T /= 0 then
                        Emit (T, Cluster, T_Mask);
                     end if;
                  end if;
                  I := I + Length;
                  Start := Before + 1;
                  Finish := R.Length;
               end;
            elsif Is_S (C) then
               declare
                  Index : constant Code_Point := C - S_Base;
                  Lead : constant Code_Point := L_Base + Index / N_Count;
                  Vowel : constant Code_Point := V_Base + Index mod N_Count / T_Count;
                  Trail_Index : constant Code_Point := Index mod T_Count;
                  Following_T : constant Boolean := Trail_Index = 0 and then Is_T (Next (1));
                  --  Whether what is emitted is a syllable a tone mark can follow.
                  Syllable : Boolean := True;
               begin
                  if Following_T and then Combining_T (Next (1)) and then Has_Glyph (C + (Next (1) - T_Base)) then
                     Emit (C + (Next (1) - T_Base), Cluster, 0);
                     I := I + 2;
                  elsif (not Has_Glyph (C) or else Following_T)
                    and then Has_Glyph (Lead) and then Has_Glyph (Vowel)
                    and then (Trail_Index = 0 or else Has_Glyph (T_Base + Trail_Index))
                  then
                     Emit (Lead, Cluster, L_Mask);
                     Emit (Vowel, Cluster, V_Mask);
                     if Trail_Index /= 0 then
                        Emit (T_Base + Trail_Index, Cluster, T_Mask);
                     elsif Following_T then
                        --  The trailing jamo the syllable could not take
                        --  joins it.
                        Emit (Next (1), Cluster, T_Mask);
                        I := I + 1;
                     end if;
                     I := I + 1;
                  elsif not Has_Glyph (C) and then Trail_Index /= 0 and then Has_Glyph (C - Trail_Index)
                    and then Has_Glyph (T_Base + Trail_Index)
                  then
                     --  An LVT the font lacks, whose jamo it lacks too, is
                     --  its canonical pair, the LV and the trailing jamo, as
                     --  normalization leaves it; the jamo is no syllable's.
                     Emit (C - Trail_Index, Cluster, 0);
                     Emit (T_Base + Trail_Index, Cluster, 0);
                     I := I + 1;
                     Syllable := False;
                  else
                     --  Left as it is: a syllable only when the font draws it.
                     Emit (C, Cluster, 0);
                     I := I + 1;
                     Syllable := Has_Glyph (C);
                  end if;
                  Start := (if Syllable then Before + 1 else 0);
                  Finish := R.Length;
               end;
            else
               Emit (C, Cluster, 0);
               I := I + 1;
               Start := 0;
            end if;
         end;
      end loop;
      Apply_Stage (L, R, [("ljmo", L_Mask), ("vjmo", V_Mask), ("tjmo", T_Mask), ("ccmp", Global_Mask),
                          ("locl", Global_Mask), ("rlig", Global_Mask), ("calt", Global_Mask),
                          ("clig", Global_Mask), ("liga", Global_Mask), ("rclt", Global_Mask)]);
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

end Shaping.Hangul;
