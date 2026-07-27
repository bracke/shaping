with Ada.Strings.Fixed;
with Shaping.Errors;
with Shaping.Glyphs;

package body Shaping.Compatibility is
   use type Errors.Error_Code;
   use type Glyphs.Glyph_Flags;

   function Contains
     (Source : String;
      Needle : String) return Boolean;

   function Count_Entries (Source : String) return Natural;

   function Material_Position_Difference
     (Expected : Glyphs.Positioned_Glyph;
      Actual   : Glyphs.Positioned_Glyph) return Boolean;

   function Contains
     (Source : String;
      Needle : String) return Boolean
   is
   begin
      return Ada.Strings.Fixed.Index (Source, Needle) /= 0;
   end Contains;

   function Count_Entries (Source : String) return Natural is
      Cursor : Natural := Source'First;
      Count : Natural := 0;
      Found : Natural;
      Needle : constant String := """stable_difference_id""";
   begin
      while Cursor <= Source'Last loop
         Found := Ada.Strings.Fixed.Index (Source (Cursor .. Source'Last), Needle);
         exit when Found = 0;
         Count := Count + 1;
         Cursor := Found + Needle'Length;
      end loop;

      return Count;
   end Count_Entries;

   function Material_Position_Difference
     (Expected : Glyphs.Positioned_Glyph;
      Actual   : Glyphs.Positioned_Glyph) return Boolean
   is
   begin
      return Expected.X_Advance /= Actual.X_Advance
        or else Expected.Y_Advance /= Actual.Y_Advance
        or else Expected.X_Offset /= Actual.X_Offset
        or else Expected.Y_Offset /= Actual.Y_Offset;
   end Material_Position_Difference;

   function Compare
     (Expected : Shape_Results.Shape_Result;
      Actual   : Shape_Results.Shape_Result) return Comparison
   is
      Expected_Glyph : Glyphs.Positioned_Glyph;
      Actual_Glyph : Glyphs.Positioned_Glyph;
   begin
      if Results.Code (Shape_Results.Status (Expected))
        /= Results.Code (Shape_Results.Status (Actual))
      then
         return (Stored_Kind => Result_Status_Difference, Stored_Index => 0);
      end if;

      if Shape_Results.Glyph_Count (Expected) /= Shape_Results.Glyph_Count (Actual) then
         return (Stored_Kind => Glyph_Count_Difference, Stored_Index => 0);
      end if;

      for Index in 1 .. Shape_Results.Glyph_Count (Expected) loop
         Expected_Glyph := Shape_Results.Glyph_At (Expected, Index);
         Actual_Glyph := Shape_Results.Glyph_At (Actual, Index);

         if Expected_Glyph.ID /= Actual_Glyph.ID then
            return (Stored_Kind => Glyph_ID_Difference, Stored_Index => Index);
         elsif Expected_Glyph.Cluster /= Actual_Glyph.Cluster then
            return (Stored_Kind => Cluster_Difference, Stored_Index => Index);
         elsif Material_Position_Difference (Expected_Glyph, Actual_Glyph) then
            return (Stored_Kind => Position_Difference, Stored_Index => Index);
         elsif Expected_Glyph.Flags /= Actual_Glyph.Flags then
            return (Stored_Kind => Flag_Difference, Stored_Index => Index);
         end if;
      end loop;

      return (Stored_Kind => Equivalent, Stored_Index => 0);
   end Compare;

   function Kind (Item : Comparison) return Difference_Kind is
   begin
      return Item.Stored_Kind;
   end Kind;

   function Glyph_Index (Item : Comparison) return Natural is
   begin
      return Item.Stored_Index;
   end Glyph_Index;

   function Is_Equivalent (Item : Comparison) return Boolean is
   begin
      return Item.Stored_Kind = Equivalent;
   end Is_Equivalent;

   function Validate_Expected_Differences
     (Source           : not null access constant String;
      Difference_Count : out Natural) return Results.Status
   is
   begin
      Difference_Count := 0;
      if not Contains (Source.all, """schema_version"": 1")
        or else not Contains (Source.all, """harfbuzz_version"": ""14.2.1""")
        or else not Contains (Source.all, """approved_differences""")
      then
         return Results.Failure (Errors.Invalid_Text);
      end if;

      if Contains (Source.all, """approval_state"": ""Unclassified""")
        or else Contains (Source.all, """approval_state"": ""Expired""")
        or else Contains (Source.all, """classification"": ""Unclassified""")
        or else Contains (Source.all, """classification"": ""Material-Unapproved""")
      then
         return Results.Failure (Errors.Invalid_Text);
      end if;

      Difference_Count := Count_Entries (Source.all);
      return Results.Success;
   end Validate_Expected_Differences;
end Shaping.Compatibility;
