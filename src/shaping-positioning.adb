with Shaping.Errors;
with Shaping.OpenType_Engine; use Shaping.OpenType_Engine;

package body Shaping.Positioning is

   function Position
     (Font             : Fonts.Font;
      Script_Tags      : String;
      Right_To_Left    : Boolean;
      Marks            : Mark_Widths;
      Glyphs           : in out Positioned_Glyph_Array;
      Positioned       : out Boolean) return Results.Status
   is
      Budget : aliased Counter;
      L : Layout;
      R : Run;
   begin
      Positioned := False;
      if Glyphs'Length > Max_Glyphs or else Glyphs'Length > Max_Items then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;
      L.Budget := Budget'Unchecked_Access;
      Open (L, Font, Script_Tags, Positioning => True);
      L.Right_To_Left := Right_To_Left;
      for G of Glyphs loop
         R.Length := R.Length + 1;
         R.Items (R.Length) := (Glyph => (if G.ID < 65_536 then Natural (G.ID) else 0), Mask => All_Masks,
                                Lig_Id => G.Part.Id, Lig_Comps => G.Part.Components,
                                Lig_Comp => G.Part.Component, others => <>);
      end loop;
      Positioned := Has_Script (L);
      Position_Run (L, R, Font, OpenType_Engine.Mark_Widths'Val (Mark_Widths'Pos (Marks)));
      for K in 1 .. R.Length loop
         Glyphs (Glyphs'First + K - 1) :=
           (Glyphs (Glyphs'First + K - 1).ID, Glyphs (Glyphs'First + K - 1).Part, R.Items (K).X_Advance,
            R.Items (K).X_Offset, R.Items (K).Y_Offset);
      end loop;
      return Results.Success;
   exception
      when Malformed =>
         Positioned := False;
         return Results.Failure (Errors.Malformed_Font);
      when Exhausted =>
         Positioned := False;
         return Results.Failure (Errors.Resource_Limit_Exceeded);
      when Too_Long =>
         Positioned := False;
         return Results.Failure (Errors.Capacity_Exceeded);
   end Position;

end Shaping.Positioning;
