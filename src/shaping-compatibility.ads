with Shaping.Results;
with Shaping.Shape_Results;

package Shaping.Compatibility
  with SPARK_Mode
is
   type Difference_Kind is
     (Equivalent,
      Result_Status_Difference,
      Glyph_Count_Difference,
      Glyph_ID_Difference,
      Cluster_Difference,
      Position_Difference,
      Flag_Difference);

   type Comparison is private;

   --  Compare two shape results using material V1 compatibility fields.
   --  @param Expected Expected reference result.
   --  @param Actual Actual shaping result.
   --  @return Comparison summary with first material difference.
   function Compare
     (Expected : Shape_Results.Shape_Result;
      Actual   : Shape_Results.Shape_Result) return Comparison
      with SPARK_Mode => Off;

   --  Return the material difference kind.
   --  @param Item Comparison result.
   --  @return Difference kind.
   function Kind (Item : Comparison) return Difference_Kind;

   --  Return the canonical locale-neutral image for a material difference kind.
   --  @param Kind Difference kind to image.
   --  @return Stable difference-kind name.
   function Image (Kind : Difference_Kind) return String;

   --  Return the first differing glyph index.
   --  @param Item Comparison result.
   --  @return One-based glyph index, or zero when not glyph-specific.
   function Glyph_Index (Item : Comparison) return Natural;

   --  Return whether the compared results are equivalent.
   --  @param Item Comparison result.
   --  @return True when no material difference was found.
   function Is_Equivalent (Item : Comparison) return Boolean;

   --  Validate a canonical expected-difference registry document.
   --  @param Source Registry source text.
   --  @param Difference_Count Number of registry entries found on success.
   --  @return Success unless required schema, version, or approval rules fail.
   function Validate_Expected_Differences
     (Source           : not null access constant String;
      Difference_Count : out Natural) return Results.Status
      with SPARK_Mode => Off;

   procedure Validate_Expected_Differences_Checked
     (Source           : not null access constant String;
      Difference_Count : out Natural;
      Status           : out Results.Status);

private
   type Comparison is record
      Stored_Kind : Difference_Kind := Equivalent;
      Stored_Index : Natural := 0;
   end record;
end Shaping.Compatibility;
