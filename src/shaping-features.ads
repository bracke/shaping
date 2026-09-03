with Shaping.Results;
with Shaping.Tags;

package Shaping.Features
  with Pure, SPARK_Mode
is
   Max_Features : constant Positive := 32;

   type Feature_Value is new Integer;

   type Feature_Set is private;

   Whole_Run_First : constant Cluster_ID := 0;
   Whole_Run_Last : constant Cluster_ID := Cluster_ID'Last;

   --  Return an empty feature set.
   --  @return Empty feature set.
   function Empty return Feature_Set;

   --  Return the number of feature entries.
   --  @param Set Feature set to inspect.
   --  @return Feature entry count.
   function Count (Set : Feature_Set) return Natural;

   --  Add or replace one whole-run feature value.
   --  @param Set Feature set to update.
   --  @param Tag Feature tag.
   --  @param Value Feature value.
   --  @param Result Updated set on success.
   --  @return Success or capacity failure.
   function Include
     (Set    : Feature_Set;
      Tag    : Tags.Feature_Tag;
      Value  : Feature_Value;
      Result : out Feature_Set) return Results.Status
     with SPARK_Mode => Off;

   --  Add or replace one whole-run feature value through a SPARK-compatible
   --  procedure profile.
   --  @param Set Feature set to update.
   --  @param Tag Feature tag.
   --  @param Value Feature value.
   --  @param Result Updated set on success.
   --  @param Status Success or capacity failure.
   procedure Include_Checked
     (Set    : Feature_Set;
      Tag    : Tags.Feature_Tag;
      Value  : Feature_Value;
      Result : out Feature_Set;
      Status : out Results.Status);

   --  Add or replace one ranged feature value.
   --  @param Set Feature set to update.
   --  @param Tag Feature tag.
   --  @param Value Feature value.
   --  @param First_Cluster First cluster covered by the feature.
   --  @param Last_Cluster Last cluster covered by the feature.
   --  @param Result Updated set on success.
   --  @return Success or structured invalid-range/capacity failure.
   function Include_Range
     (Set           : Feature_Set;
      Tag           : Tags.Feature_Tag;
      Value         : Feature_Value;
      First_Cluster : Cluster_ID;
      Last_Cluster  : Cluster_ID;
      Result        : out Feature_Set) return Results.Status
     with SPARK_Mode => Off;

   --  Add or replace one ranged feature value through a SPARK-compatible
   --  procedure profile.
   --  @param Set Feature set to update.
   --  @param Tag Feature tag.
   --  @param Value Feature value.
   --  @param First_Cluster First cluster covered by the feature.
   --  @param Last_Cluster Last cluster covered by the feature.
   --  @param Result Updated set on success.
   --  @param Status Success or structured invalid-range/capacity failure.
   procedure Include_Range_Checked
     (Set           : Feature_Set;
      Tag           : Tags.Feature_Tag;
      Value         : Feature_Value;
      First_Cluster : Cluster_ID;
      Last_Cluster  : Cluster_ID;
      Result        : out Feature_Set;
      Status        : out Results.Status);

   --  Normalize a feature set into deterministic non-overlapping ranges.
   --  @param Set Feature set to normalize.
   --  @param Result Normalized feature set on success.
   --  @return Success or capacity failure.
   function Normalize
     (Set    : Feature_Set;
      Result : out Feature_Set) return Results.Status
     with SPARK_Mode => Off;

   procedure Normalize_Checked
     (Set    : Feature_Set;
      Result : out Feature_Set;
      Status : out Results.Status);

   --  Return a normalized feature set with mandatory shaping features protected.
   --  @param Set Feature set to protect.
   --  @param Result Protected and normalized feature set on success.
   --  @return Success or capacity failure.
   function Protect_Mandatory
     (Set    : Feature_Set;
      Result : out Feature_Set) return Results.Status
     with SPARK_Mode => Off;

   procedure Protect_Mandatory_Checked
     (Set    : Feature_Set;
      Result : out Feature_Set;
      Status : out Results.Status);

   --  Return whether a feature set is already in canonical order and range form.
   --  @param Set Feature set to inspect.
   --  @return True when the feature set is normalized.
   function Is_Normalized (Set : Feature_Set) return Boolean
     with SPARK_Mode => Off;

   --  Return the feature tag at a one-based index.
   --  @param Set Feature set to inspect.
   --  @param Index One-based feature index.
   --  @return Feature tag, or liga when out of range.
   function Tag_At
     (Set   : Feature_Set;
      Index : Positive) return Tags.Feature_Tag;

   --  Return the feature value at a one-based index.
   --  @param Set Feature set to inspect.
   --  @param Index One-based feature index.
   --  @return Feature value, or zero when out of range.
   function Value_At
     (Set   : Feature_Set;
      Index : Positive) return Feature_Value;

   --  Return the first cluster covered by a feature entry.
   --  @param Set Feature set to inspect.
   --  @param Index One-based feature index.
   --  @return First cluster, or zero when out of range.
   function First_Cluster_At
     (Set   : Feature_Set;
      Index : Positive) return Cluster_ID;

   --  Return the last cluster covered by a feature entry.
   --  @param Set Feature set to inspect.
   --  @param Index One-based feature index.
   --  @return Last cluster, or zero when out of range.
   function Last_Cluster_At
     (Set   : Feature_Set;
      Index : Positive) return Cluster_ID;

   --  Parse a strict feature string of the form tag=value, +tag, or -tag.
   --  @param Text Feature text.
   --  @param Tag Parsed feature tag.
   --  @param Value Parsed feature value.
   --  @return Success or invalid-argument failure.
   function Parse
     (Text  : String;
      Tag   : out Tags.Feature_Tag;
      Value : out Feature_Value) return Results.Status
     with SPARK_Mode => Off;

   --  Parse a strict feature string through a SPARK-compatible procedure profile.
   --  @param Text Feature text.
   --  @param Tag Parsed feature tag.
   --  @param Value Parsed feature value.
   --  @param Status Success or invalid-argument failure.
   procedure Parse_Checked
     (Text   : String;
      Tag    : out Tags.Feature_Tag;
      Value  : out Feature_Value;
      Status : out Results.Status);

   --  Parse a strict ranged feature string.
   --  @param Text Feature text in tag[first:last]=value, +tag[first:last], or -tag[first:last] form.
   --  @param Tag Parsed feature tag.
   --  @param Value Parsed feature value.
   --  @param First_Cluster Parsed first cluster.
   --  @param Last_Cluster Parsed last cluster.
   --  @return Success or invalid-argument failure.
   function Parse_Range
     (Text          : String;
      Tag           : out Tags.Feature_Tag;
      Value         : out Feature_Value;
      First_Cluster : out Cluster_ID;
      Last_Cluster  : out Cluster_ID) return Results.Status
     with SPARK_Mode => Off;

   --  Parse a strict ranged feature string through a SPARK-compatible procedure profile.
   --  @param Text Feature text in tag[first:last]=value, +tag[first:last], or -tag[first:last] form.
   --  @param Tag Parsed feature tag.
   --  @param Value Parsed feature value.
   --  @param First_Cluster Parsed first cluster.
   --  @param Last_Cluster Parsed last cluster.
   --  @param Status Success or invalid-argument failure.
   procedure Parse_Range_Checked
     (Text          : String;
      Tag           : out Tags.Feature_Tag;
      Value         : out Feature_Value;
      First_Cluster : out Cluster_ID;
      Last_Cluster  : out Cluster_ID;
      Status        : out Results.Status);

private
   type Feature_Entry is record
      Tag : Tags.Feature_Tag := Tags.Feature_Liga;
      Value : Feature_Value := 0;
      First_Cluster : Cluster_ID := Whole_Run_First;
      Last_Cluster : Cluster_ID := Whole_Run_Last;
   end record;

   type Feature_Entry_Array is array (Positive range 1 .. Max_Features) of Feature_Entry;

   type Feature_Set is record
      Total : Natural range 0 .. Max_Features := 0;
      Entries : Feature_Entry_Array := [others => <>];
   end record;
end Shaping.Features;
