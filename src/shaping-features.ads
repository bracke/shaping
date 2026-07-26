with Shaping.Results;
with Shaping.Tags;

package Shaping.Features
  with Pure
is
   Max_Features : constant Positive := 32;

   type Feature_Value is new Integer;

   type Feature_Set is private;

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
      Result : out Feature_Set) return Results.Status;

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

   --  Parse a strict feature string of the form tag=value, +tag, or -tag.
   --  @param Text Feature text.
   --  @param Tag Parsed feature tag.
   --  @param Value Parsed feature value.
   --  @return Success or invalid-argument failure.
   function Parse
     (Text  : String;
      Tag   : out Tags.Feature_Tag;
      Value : out Feature_Value) return Results.Status;

private
   type Feature_Entry is record
      Tag : Tags.Feature_Tag := Tags.Feature_Liga;
      Value : Feature_Value := 0;
   end record;

   type Feature_Entry_Array is array (Positive range 1 .. Max_Features) of Feature_Entry;

   type Feature_Set is record
      Total : Natural range 0 .. Max_Features := 0;
      Entries : Feature_Entry_Array := [others => <>];
   end record;
end Shaping.Features;
