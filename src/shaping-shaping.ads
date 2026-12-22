with Shaping.Buffers;
with Shaping.Features;
with Shaping.Fonts;
with Shaping.Results;
with Shaping.Shape_Results;
with Shaping.Text;
with Shaping.Tracing;

package Shaping.Shaping
is
   type Resource_Limit_Profile is
     (Desktop_Defaults, Server_Defaults, Bounded_Defaults);

   type Invalid_Text_Policy is
     (Reject_Invalid_Text, Replace_Malformed_Text);

   type Default_Ignorable_Policy is
     (Preserve_Default_Ignorables, Drop_Default_Ignorables);

   type Dotted_Circle_Policy is
     (Preserve_Broken_Clusters, Insert_Dotted_Circle_For_Broken_Clusters);

   type Mandatory_Feature_Policy is
     (Protect_Mandatory_Features, Allow_Mandatory_Feature_Overrides);

   type Cancellation_Source is limited private;

   type Cancellation_Source_Access is access constant Cancellation_Source
     with Storage_Size => 0;

   type Shape_Options is private;

   --  Return the operation budget associated with a resource-limit profile.
   --  @param Profile Resource-limit profile to inspect.
   --  @return Profile operation limit.
   function Resource_Profile_Operation_Limit
     (Profile : Resource_Limit_Profile) return Operation_Count
      with SPARK_Mode;

   --  Return the glyph-output budget associated with a resource-limit profile.
   --  @param Profile Resource-limit profile to inspect.
   --  @return Profile glyph-output limit.
   function Resource_Profile_Glyph_Output_Limit
     (Profile : Resource_Limit_Profile) return Natural
      with SPARK_Mode;

   --  Return default shaping options.
   --  @return Default options.
   function Defaults return Shape_Options;

   --  Return options with a different cluster level.
   --  @param Options Options to copy.
   --  @param Level Cluster level.
   --  @return Updated options.
   function With_Cluster_Level
     (Options : Shape_Options;
      Level   : Buffers.Cluster_Level) return Shape_Options;

   --  Return options with a different operation budget.
   --  @param Options Options to copy.
   --  @param Maximum_Operations Maximum operation count.
   --  @return Updated options.
   function With_Operation_Limit
     (Options            : Shape_Options;
      Maximum_Operations : Operation_Count) return Shape_Options;

   --  Return options with a named bounded resource-limit profile.
   --  @param Options Options to copy.
   --  @param Profile Resource-limit profile to apply.
   --  @return Updated options.
   function With_Resource_Limit_Profile
     (Options : Shape_Options;
      Profile : Resource_Limit_Profile) return Shape_Options;

   --  Return the effective operation limit.
   --  @param Options Options to inspect.
   --  @return Effective operation limit.
   function Operation_Limit (Options : Shape_Options) return Operation_Count;

   --  Return options with a different glyph-output limit.
   --  @param Options Options to copy.
   --  @param Maximum_Glyphs Maximum glyphs permitted in a shaped result.
   --  @return Updated options.
   function With_Glyph_Output_Limit
     (Options        : Shape_Options;
      Maximum_Glyphs : Natural) return Shape_Options;

   --  Return the effective glyph-output limit.
   --  @param Options Options to inspect.
   --  @return Effective glyph-output limit.
   function Glyph_Output_Limit (Options : Shape_Options) return Natural;

   --  Return options with a different trace level.
   --  @param Options Options to copy.
   --  @param Level Trace level to use.
   --  @return Updated options.
   function With_Trace_Level
     (Options : Shape_Options;
      Level   : Tracing.Trace_Level) return Shape_Options;

   --  Return options with a different compatibility profile.
   --  @param Options Options to copy.
   --  @param Profile Compatibility profile to use.
   --  @return Updated options.
   function With_Compatibility_Profile
     (Options : Shape_Options;
      Profile : Standard.Shaping.Compatibility_Profile) return Shape_Options;

   --  Return options with a different invalid-text policy.
   --  @param Options Options to copy.
   --  @param Policy Invalid-text policy to apply.
   --  @return Updated options.
   function With_Invalid_Text_Policy
     (Options : Shape_Options;
      Policy  : Invalid_Text_Policy) return Shape_Options;

   --  Return the effective invalid-text policy.
   --  @param Options Options to inspect.
   --  @return Effective invalid-text policy.
   function Invalid_Text_Handling (Options : Shape_Options) return Invalid_Text_Policy;

   --  Return options with a different default-ignorable policy.
   --  @param Options Options to copy.
   --  @param Policy Default-ignorable policy to apply.
   --  @return Updated options.
   function With_Default_Ignorable_Policy
     (Options : Shape_Options;
      Policy  : Default_Ignorable_Policy) return Shape_Options;

   --  Return the effective default-ignorable policy.
   --  @param Options Options to inspect.
   --  @return Effective default-ignorable policy.
   function Default_Ignorable_Handling
     (Options : Shape_Options) return Default_Ignorable_Policy;

   --  Return options with a different dotted-circle insertion policy.
   --  @param Options Options to copy.
   --  @param Policy Dotted-circle policy to apply.
   --  @return Updated options.
   function With_Dotted_Circle_Policy
     (Options : Shape_Options;
      Policy  : Dotted_Circle_Policy) return Shape_Options;

   --  Return the effective dotted-circle insertion policy.
   --  @param Options Options to inspect.
   --  @return Effective dotted-circle policy.
   function Dotted_Circle_Handling (Options : Shape_Options) return Dotted_Circle_Policy;

   --  Return options with a different mandatory-feature policy.
   --  @param Options Options to copy.
   --  @param Policy Mandatory-feature policy to apply.
   --  @return Updated options.
   function With_Mandatory_Feature_Policy
     (Options : Shape_Options;
      Policy  : Mandatory_Feature_Policy) return Shape_Options;

   --  Return the effective mandatory-feature policy.
   --  @param Options Options to inspect.
   --  @return Effective mandatory-feature policy.
   function Mandatory_Feature_Handling
     (Options : Shape_Options) return Mandatory_Feature_Policy;

   --  Return the canonical locale-neutral image for a resource-limit profile.
   --  @param Profile Resource-limit profile to image.
   --  @return Stable resource-limit profile name.
   function Image (Profile : Resource_Limit_Profile) return String;

   --  Return the canonical locale-neutral image for an invalid-text policy.
   --  @param Policy Invalid-text policy to image.
   --  @return Stable invalid-text policy name.
   function Image (Policy : Invalid_Text_Policy) return String;

   --  Return the canonical locale-neutral image for a default-ignorable policy.
   --  @param Policy Default-ignorable policy to image.
   --  @return Stable default-ignorable policy name.
   function Image (Policy : Default_Ignorable_Policy) return String;

   --  Return the canonical locale-neutral image for a dotted-circle policy.
   --  @param Policy Dotted-circle policy to image.
   --  @return Stable dotted-circle policy name.
   function Image (Policy : Dotted_Circle_Policy) return String;

   --  Return the canonical locale-neutral image for a mandatory-feature policy.
   --  @param Policy Mandatory-feature policy to image.
   --  @return Stable mandatory-feature policy name.
   function Image (Policy : Mandatory_Feature_Policy) return String;

   --  Mark a caller-owned cancellation source as cancelled.
   --  @param Source Cancellation source to update.
   procedure Cancel (Source : out Cancellation_Source)
      with SPARK_Mode;

   --  Reset a caller-owned cancellation source for reuse.
   --  @param Source Cancellation source to update.
   procedure Reset (Source : out Cancellation_Source)
      with SPARK_Mode;

   --  Return whether a cancellation source is cancelled.
   --  @param Source Cancellation source to inspect.
   --  @return True when cancelled.
   function Is_Cancelled (Source : Cancellation_Source) return Boolean
      with SPARK_Mode;

   --  Return options with a caller-owned cancellation source.
   --  @param Options Options to copy.
   --  @param Source Cancellation source. Source must outlive Options.
   --  @return Updated options.
   function With_Cancellation_Source
     (Options : Shape_Options;
      Source  : not null Cancellation_Source_Access) return Shape_Options;

   --  Shape one resolved text run using owned result storage.
   --  @param Font Immutable font configuration.
   --  @param Input_Text Text view to shape.
   --  @param Properties Explicit segment properties.
   --  @param Active_Features Explicit feature set.
   --  @param Options Shaping options.
   --  @return Immutable shape result.
   function Shape
     (Font       : Fonts.Font;
      Input_Text : Text.Text_View;
      Properties : Shape_Results.Segment_Properties;
      Active_Features : Features.Feature_Set;
      Options    : Shape_Options := Defaults) return Shape_Results.Shape_Result
      with SPARK_Mode => Off;

   --  Shape one resolved text run into caller-owned glyph storage.
   --  @param Font Immutable font configuration.
   --  @param Input_Text Text view to shape.
   --  @param Properties Explicit segment properties.
   --  @param Active_Features Explicit feature set.
   --  @param Options Shaping options.
   --  @param Workspace Caller-owned workspace.
   --  @param Output Caller-owned glyph output storage.
   --  @param Count Number of glyphs written on success.
   --  @return Success or structured failure.
   --  @param Compute_Advances Set False for substitution only when the caller
   --  measures glyphs separately. Both output advances are then zero.
   function Shape_Bounded
     (Font       : Fonts.Font;
      Input_Text : Text.Text_View;
      Properties : Shape_Results.Segment_Properties;
      Active_Features : Features.Feature_Set;
      Options    : Shape_Options;
      Workspace  : in out Buffers.Shape_Workspace;
      Output     : in out Shape_Results.Glyph_Array;
      Count      : out Natural;
      Compute_Advances : Boolean := True) return Results.Status
      with SPARK_Mode => Off;

private
   type Cancellation_Source is limited record
      Cancelled : Boolean := False;
   end record;

   type Shape_Options is record
      Cluster_Mode : Buffers.Cluster_Level := Buffers.Monotone_Graphemes;
      Maximum_Operations : Operation_Count := 4_096;
      Maximum_Output_Glyphs : Natural := Shape_Results.Max_Result_Glyphs;
      Cancellation : Cancellation_Source_Access := null;
      Trace_Mode : Tracing.Trace_Level := Tracing.None;
      Profile : Standard.Shaping.Compatibility_Profile := Standard.Shaping.Portable;
      Invalid_Policy : Invalid_Text_Policy := Reject_Invalid_Text;
      Default_Ignorable_Mode : Default_Ignorable_Policy := Preserve_Default_Ignorables;
      Dotted_Circle_Mode : Dotted_Circle_Policy := Preserve_Broken_Clusters;
      Mandatory_Feature_Mode : Mandatory_Feature_Policy := Protect_Mandatory_Features;
   end record;
end Shaping.Shaping;
