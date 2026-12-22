with Ada.Streams;
with CryptoLib.Hashes;
with Interfaces;

with Shaping.Diagnostics;
with Shaping.Errors;
with Shaping.Faces.Fingerprints;
with Shaping.Glyphs;
with Shaping.Scripts;
with Shaping.Tags;
with Shaping.Unicode;
with Shaping.Internal.Glyph_Buffers;
with Shaping.Internal.Operation_Budgets;

package body Shaping.Shaping is
   use type Fonts.Mapping_Status;
   use type Interfaces.Unsigned_64;
   use type Tracing.Trace_Level;
   use type Unicode.General_Category_Kind;

   Max_Input_Scalars : constant Positive := 256;
   Desktop_Operation_Limit : constant Operation_Count := 8_192;
   Server_Operation_Limit : constant Operation_Count := 4_096;
   Bounded_Operation_Limit : constant Operation_Count := 1_024;
   Desktop_Glyph_Limit : constant Natural := Shape_Results.Max_Result_Glyphs;
   Server_Glyph_Limit : constant Natural := Shape_Results.Max_Result_Glyphs;
   Bounded_Glyph_Limit : constant Natural := 128;
   Missing_Glyph_Diagnostic : constant Diagnostics.Diagnostic_ID := 3_001;
   Trace_Shape_Start : constant Tracing.Trace_Event_ID := 4_001;
   Trace_Shape_Resources : constant Tracing.Trace_Event_ID := 4_002;

   function Compute_Plan_Fingerprint
     (Font_Fingerprint : Shape_Results.Fingerprint_Bytes;
      Properties       : Shape_Results.Segment_Properties;
      Active_Features  : Features.Feature_Set;
      Profile          : Standard.Shaping.Compatibility_Profile)
      return Shape_Results.Fingerprint_Bytes;

   function Compute_Text_Fingerprint
     (Input_Text : Text.Text_View;
      Replace_Invalid : Boolean;
      Drop_Default_Ignorable_Items : Boolean;
      Value      : out Shape_Results.Fingerprint_Bytes) return Results.Status;

   procedure Apply_Default_Ignorable_Policy
     (Scalars : in out Code_Point_Array;
      Clusters : in out Cluster_ID_Array;
      Count : in out Natural;
      Drop_Default_Ignorable_Items : Boolean);

   function Should_Drop_Default_Ignorable (Value : Code_Point) return Boolean;

   function Scale_Position
     (Font   : Fonts.Font;
      Value  : Design_Units;
      Scale  : Design_Units;
      Output : out Position_Value) return Results.Status;

   procedure Apply_Default_Ignorable_Policy
     (Scalars : in out Code_Point_Array;
      Clusters : in out Cluster_ID_Array;
      Count : in out Natural;
      Drop_Default_Ignorable_Items : Boolean)
   is
      Written : Natural := 0;
   begin
      if not Drop_Default_Ignorable_Items then
         return;
      end if;

      for Index in 1 .. Count loop
         if not Should_Drop_Default_Ignorable (Scalars (Scalars'First + Index - 1)) then
            Written := Written + 1;
            Scalars (Scalars'First + Written - 1) := Scalars (Scalars'First + Index - 1);
            Clusters (Clusters'First + Written - 1) := Clusters (Clusters'First + Index - 1);
         end if;
      end loop;

      Count := Written;
   end Apply_Default_Ignorable_Policy;

   function Should_Drop_Default_Ignorable (Value : Code_Point) return Boolean is
   begin
      return Unicode.Is_Default_Ignorable (Value)
        and then not Unicode.Is_Variation_Selector (Value)
        and then Value not in 16#200C# .. 16#200D#;
   end Should_Drop_Default_Ignorable;

   function Scale_Position
     (Font   : Fonts.Font;
      Value  : Design_Units;
      Scale  : Design_Units;
      Output : out Position_Value) return Results.Status
   is
      Product : Long_Long_Integer;
      Quotient : Long_Long_Integer;
      Units : Natural;
      Status : Results.Status;
   begin
      Output := 0;

      if Scale = 0 then
         Output := Position_Value (Value);
         return Results.Success;
      end if;

      Status := Fonts.Units_Per_Em (Font, Units);
      if not Results.Is_Success (Status) then
         return Status;
      elsif Units = 0 then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      Product := Long_Long_Integer (Value) * Long_Long_Integer (Scale);
      Quotient := Product / Long_Long_Integer (Units);
      if Quotient < Long_Long_Integer (Position_Value'First)
        or else Quotient > Long_Long_Integer (Position_Value'Last)
      then
         return Results.Failure (Errors.Arithmetic_Overflow);
      end if;

      Output := Position_Value (Quotient);
      return Results.Success;
   end Scale_Position;

   function Compute_Plan_Fingerprint
     (Font_Fingerprint : Shape_Results.Fingerprint_Bytes;
      Properties       : Shape_Results.Segment_Properties;
      Active_Features  : Features.Feature_Set;
      Profile          : Standard.Shaping.Compatibility_Profile)
      return Shape_Results.Fingerprint_Bytes
   is
      Context : CryptoLib.Hashes.SHA256_Context;
      Digest : CryptoLib.Hashes.SHA256_Digest;
      One : Ada.Streams.Stream_Element_Array (1 .. 1);
      Result : Shape_Results.Fingerprint_Bytes := [others => 0];

      procedure Add_Byte (Value : Byte);

      procedure Add_U64 (Value : Interfaces.Unsigned_64);

      procedure Add_Tag (Value : Tags.Feature_Tag);

      procedure Add_Byte (Value : Byte) is
      begin
         One (1) := Ada.Streams.Stream_Element (Value);
         CryptoLib.Hashes.Update (Context, One);
      end Add_Byte;

      procedure Add_U64 (Value : Interfaces.Unsigned_64) is
      begin
         for Shift in reverse 0 .. 7 loop
            Add_Byte
              (Byte
                 (Interfaces.Shift_Right (Value, Shift * 8)
                  and Interfaces.Unsigned_64 (16#FF#)));
         end loop;
      end Add_U64;

      procedure Add_Tag (Value : Tags.Feature_Tag) is
      begin
         for Index in Value'Range loop
            Add_Byte (Value (Index));
         end loop;
      end Add_Tag;
   begin
      CryptoLib.Hashes.Initialize_SHA256 (Context);
      for Index in Font_Fingerprint'Range loop
         Add_Byte (Font_Fingerprint (Index));
      end loop;

      Add_U64 (Interfaces.Unsigned_64 (Direction'Pos (Properties.Text_Direction)));
      Add_U64 (Interfaces.Unsigned_64 (Properties.Script));
      Add_U64 (Interfaces.Unsigned_64 (Properties.Language));
      Add_U64
        (Interfaces.Unsigned_64
           (Standard.Shaping.Compatibility_Profile'Pos (Profile)));
      Add_U64 (Interfaces.Unsigned_64 (Features.Count (Active_Features)));

      for Index in 1 .. Features.Count (Active_Features) loop
         Add_Tag (Features.Tag_At (Active_Features, Index));
         Add_U64 (Interfaces.Unsigned_64 (Features.Value_At (Active_Features, Index)));
         Add_U64 (Interfaces.Unsigned_64 (Features.First_Cluster_At (Active_Features, Index)));
         Add_U64 (Interfaces.Unsigned_64 (Features.Last_Cluster_At (Active_Features, Index)));
      end loop;

      Digest := CryptoLib.Hashes.Finalize (Context);
      for Index in Result'Range loop
         Result (Index) := Byte (Digest (Index));
      end loop;

      return Result;
   end Compute_Plan_Fingerprint;

   function Compute_Text_Fingerprint
     (Input_Text : Text.Text_View;
      Replace_Invalid : Boolean;
      Drop_Default_Ignorable_Items : Boolean;
      Value      : out Shape_Results.Fingerprint_Bytes) return Results.Status
   is
      Context : CryptoLib.Hashes.SHA256_Context;
      Digest : CryptoLib.Hashes.SHA256_Digest;
      One : Ada.Streams.Stream_Element_Array (1 .. 1);
      Scalars : Code_Point_Array (1 .. Max_Input_Scalars);
      Clusters : Cluster_ID_Array (1 .. Max_Input_Scalars);
      Count : Natural;
      Status : Results.Status;

      procedure Add_Byte (Item : Byte);

      procedure Add_U64 (Item : Interfaces.Unsigned_64);

      procedure Add_Byte (Item : Byte) is
      begin
         One (1) := Ada.Streams.Stream_Element (Item);
         CryptoLib.Hashes.Update (Context, One);
      end Add_Byte;

      procedure Add_U64 (Item : Interfaces.Unsigned_64) is
      begin
         for Shift in reverse 0 .. 7 loop
            Add_Byte
              (Byte
                 (Interfaces.Shift_Right (Item, Shift * 8)
                  and Interfaces.Unsigned_64 (16#FF#)));
         end loop;
      end Add_U64;
   begin
      Value := [others => 0];
      if Replace_Invalid then
         Status :=
           Text.Decode_Replacing_Invalid
             (Text => Input_Text,
              Output => Scalars,
              Clusters => Clusters,
              Count => Count);
      else
         Status :=
           Text.Decode
             (Text => Input_Text,
              Output => Scalars,
              Clusters => Clusters,
              Count => Count);
      end if;
      if not Results.Is_Success (Status) then
         return Status;
      end if;
      Apply_Default_Ignorable_Policy
        (Scalars => Scalars,
         Clusters => Clusters,
         Count => Count,
         Drop_Default_Ignorable_Items => Drop_Default_Ignorable_Items);

      CryptoLib.Hashes.Initialize_SHA256 (Context);
      Add_U64 (Interfaces.Unsigned_64 (Count));
      for Index in 1 .. Count loop
         Add_U64 (Interfaces.Unsigned_64 (Scalars (Index)));
         Add_U64 (Interfaces.Unsigned_64 (Clusters (Index)));
      end loop;

      Digest := CryptoLib.Hashes.Finalize (Context);
      for Index in Value'Range loop
         Value (Index) := Byte (Digest (Index));
      end loop;

      return Results.Success;
   end Compute_Text_Fingerprint;

   function Defaults return Shape_Options is
   begin
      return
         (Cluster_Mode => Buffers.Monotone_Graphemes,
         Maximum_Operations => Server_Operation_Limit,
         Maximum_Output_Glyphs => Server_Glyph_Limit,
         Cancellation => null,
         Trace_Mode => Tracing.None,
         Profile => Standard.Shaping.Portable,
         Invalid_Policy => Reject_Invalid_Text,
         Default_Ignorable_Mode => Preserve_Default_Ignorables,
         Dotted_Circle_Mode => Preserve_Broken_Clusters,
         Mandatory_Feature_Mode => Protect_Mandatory_Features);
   end Defaults;

   function Resource_Profile_Operation_Limit
     (Profile : Resource_Limit_Profile) return Operation_Count
      with SPARK_Mode
   is
   begin
      case Profile is
         when Desktop_Defaults =>
            return Desktop_Operation_Limit;
         when Server_Defaults =>
            return Server_Operation_Limit;
         when Bounded_Defaults =>
            return Bounded_Operation_Limit;
      end case;
   end Resource_Profile_Operation_Limit;

   function Resource_Profile_Glyph_Output_Limit
     (Profile : Resource_Limit_Profile) return Natural
      with SPARK_Mode
   is
   begin
      case Profile is
         when Desktop_Defaults =>
            return Desktop_Glyph_Limit;
         when Server_Defaults =>
            return Server_Glyph_Limit;
         when Bounded_Defaults =>
            return Bounded_Glyph_Limit;
      end case;
   end Resource_Profile_Glyph_Output_Limit;

   function With_Cluster_Level
     (Options : Shape_Options;
      Level   : Buffers.Cluster_Level) return Shape_Options
   is
   begin
      return
         (Cluster_Mode => Level,
         Maximum_Operations => Options.Maximum_Operations,
         Maximum_Output_Glyphs => Options.Maximum_Output_Glyphs,
         Cancellation => Options.Cancellation,
         Trace_Mode => Options.Trace_Mode,
         Profile => Options.Profile,
         Invalid_Policy => Options.Invalid_Policy,
         Default_Ignorable_Mode => Options.Default_Ignorable_Mode,
         Dotted_Circle_Mode => Options.Dotted_Circle_Mode,
         Mandatory_Feature_Mode => Options.Mandatory_Feature_Mode);
   end With_Cluster_Level;

   function With_Operation_Limit
     (Options            : Shape_Options;
      Maximum_Operations : Operation_Count) return Shape_Options
   is
   begin
      return
         (Cluster_Mode => Options.Cluster_Mode,
         Maximum_Operations => Maximum_Operations,
         Maximum_Output_Glyphs => Options.Maximum_Output_Glyphs,
         Cancellation => Options.Cancellation,
         Trace_Mode => Options.Trace_Mode,
         Profile => Options.Profile,
         Invalid_Policy => Options.Invalid_Policy,
         Default_Ignorable_Mode => Options.Default_Ignorable_Mode,
         Dotted_Circle_Mode => Options.Dotted_Circle_Mode,
         Mandatory_Feature_Mode => Options.Mandatory_Feature_Mode);
   end With_Operation_Limit;

   function With_Resource_Limit_Profile
     (Options : Shape_Options;
      Profile : Resource_Limit_Profile) return Shape_Options
   is
      Limit : constant Operation_Count :=
        Resource_Profile_Operation_Limit (Profile);
      Glyph_Limit : constant Natural :=
        Resource_Profile_Glyph_Output_Limit (Profile);
   begin
      return
         (Cluster_Mode => Options.Cluster_Mode,
         Maximum_Operations => Limit,
         Maximum_Output_Glyphs => Glyph_Limit,
         Cancellation => Options.Cancellation,
         Trace_Mode => Options.Trace_Mode,
         Profile => Options.Profile,
         Invalid_Policy => Options.Invalid_Policy,
         Default_Ignorable_Mode => Options.Default_Ignorable_Mode,
         Dotted_Circle_Mode => Options.Dotted_Circle_Mode,
         Mandatory_Feature_Mode => Options.Mandatory_Feature_Mode);
   end With_Resource_Limit_Profile;

   function Operation_Limit (Options : Shape_Options) return Operation_Count is
   begin
      return Options.Maximum_Operations;
   end Operation_Limit;

   function With_Glyph_Output_Limit
     (Options        : Shape_Options;
      Maximum_Glyphs : Natural) return Shape_Options
   is
   begin
      return
        (Cluster_Mode => Options.Cluster_Mode,
         Maximum_Operations => Options.Maximum_Operations,
         Maximum_Output_Glyphs => Maximum_Glyphs,
         Cancellation => Options.Cancellation,
         Trace_Mode => Options.Trace_Mode,
         Profile => Options.Profile,
         Invalid_Policy => Options.Invalid_Policy,
         Default_Ignorable_Mode => Options.Default_Ignorable_Mode,
         Dotted_Circle_Mode => Options.Dotted_Circle_Mode,
         Mandatory_Feature_Mode => Options.Mandatory_Feature_Mode);
   end With_Glyph_Output_Limit;

   function Glyph_Output_Limit (Options : Shape_Options) return Natural is
   begin
      return Options.Maximum_Output_Glyphs;
   end Glyph_Output_Limit;

   function With_Trace_Level
     (Options : Shape_Options;
      Level   : Tracing.Trace_Level) return Shape_Options
   is
   begin
      return
        (Cluster_Mode => Options.Cluster_Mode,
         Maximum_Operations => Options.Maximum_Operations,
         Maximum_Output_Glyphs => Options.Maximum_Output_Glyphs,
         Cancellation => Options.Cancellation,
         Trace_Mode => Level,
         Profile => Options.Profile,
         Invalid_Policy => Options.Invalid_Policy,
         Default_Ignorable_Mode => Options.Default_Ignorable_Mode,
         Dotted_Circle_Mode => Options.Dotted_Circle_Mode,
         Mandatory_Feature_Mode => Options.Mandatory_Feature_Mode);
   end With_Trace_Level;

   function With_Compatibility_Profile
     (Options : Shape_Options;
      Profile : Standard.Shaping.Compatibility_Profile) return Shape_Options
   is
   begin
      return
        (Cluster_Mode => Options.Cluster_Mode,
         Maximum_Operations => Options.Maximum_Operations,
         Maximum_Output_Glyphs => Options.Maximum_Output_Glyphs,
         Cancellation => Options.Cancellation,
         Trace_Mode => Options.Trace_Mode,
         Profile => Profile,
         Invalid_Policy => Options.Invalid_Policy,
         Default_Ignorable_Mode => Options.Default_Ignorable_Mode,
         Dotted_Circle_Mode => Options.Dotted_Circle_Mode,
         Mandatory_Feature_Mode => Options.Mandatory_Feature_Mode);
   end With_Compatibility_Profile;

   function With_Invalid_Text_Policy
     (Options : Shape_Options;
      Policy  : Invalid_Text_Policy) return Shape_Options
   is
   begin
      return
        (Cluster_Mode => Options.Cluster_Mode,
         Maximum_Operations => Options.Maximum_Operations,
         Maximum_Output_Glyphs => Options.Maximum_Output_Glyphs,
         Cancellation => Options.Cancellation,
         Trace_Mode => Options.Trace_Mode,
         Profile => Options.Profile,
         Invalid_Policy => Policy,
         Default_Ignorable_Mode => Options.Default_Ignorable_Mode,
         Dotted_Circle_Mode => Options.Dotted_Circle_Mode,
         Mandatory_Feature_Mode => Options.Mandatory_Feature_Mode);
   end With_Invalid_Text_Policy;

   function Invalid_Text_Handling (Options : Shape_Options) return Invalid_Text_Policy is
   begin
      return Options.Invalid_Policy;
   end Invalid_Text_Handling;

   function With_Default_Ignorable_Policy
     (Options : Shape_Options;
      Policy  : Default_Ignorable_Policy) return Shape_Options
   is
   begin
      return
        (Cluster_Mode => Options.Cluster_Mode,
         Maximum_Operations => Options.Maximum_Operations,
         Maximum_Output_Glyphs => Options.Maximum_Output_Glyphs,
         Cancellation => Options.Cancellation,
         Trace_Mode => Options.Trace_Mode,
         Profile => Options.Profile,
         Invalid_Policy => Options.Invalid_Policy,
         Default_Ignorable_Mode => Policy,
         Dotted_Circle_Mode => Options.Dotted_Circle_Mode,
         Mandatory_Feature_Mode => Options.Mandatory_Feature_Mode);
   end With_Default_Ignorable_Policy;

   function Default_Ignorable_Handling
     (Options : Shape_Options) return Default_Ignorable_Policy
   is
   begin
      return Options.Default_Ignorable_Mode;
   end Default_Ignorable_Handling;

   function With_Dotted_Circle_Policy
     (Options : Shape_Options;
      Policy  : Dotted_Circle_Policy) return Shape_Options
   is
   begin
      return
        (Cluster_Mode => Options.Cluster_Mode,
         Maximum_Operations => Options.Maximum_Operations,
         Maximum_Output_Glyphs => Options.Maximum_Output_Glyphs,
         Cancellation => Options.Cancellation,
         Trace_Mode => Options.Trace_Mode,
         Profile => Options.Profile,
         Invalid_Policy => Options.Invalid_Policy,
         Default_Ignorable_Mode => Options.Default_Ignorable_Mode,
         Dotted_Circle_Mode => Policy,
         Mandatory_Feature_Mode => Options.Mandatory_Feature_Mode);
   end With_Dotted_Circle_Policy;

   function Dotted_Circle_Handling (Options : Shape_Options) return Dotted_Circle_Policy is
   begin
      return Options.Dotted_Circle_Mode;
   end Dotted_Circle_Handling;

   function With_Mandatory_Feature_Policy
     (Options : Shape_Options;
      Policy  : Mandatory_Feature_Policy) return Shape_Options
   is
   begin
      return
        (Cluster_Mode => Options.Cluster_Mode,
         Maximum_Operations => Options.Maximum_Operations,
         Maximum_Output_Glyphs => Options.Maximum_Output_Glyphs,
         Cancellation => Options.Cancellation,
         Trace_Mode => Options.Trace_Mode,
         Profile => Options.Profile,
         Invalid_Policy => Options.Invalid_Policy,
         Default_Ignorable_Mode => Options.Default_Ignorable_Mode,
         Dotted_Circle_Mode => Options.Dotted_Circle_Mode,
         Mandatory_Feature_Mode => Policy);
   end With_Mandatory_Feature_Policy;

   function Mandatory_Feature_Handling
     (Options : Shape_Options) return Mandatory_Feature_Policy
   is
   begin
      return Options.Mandatory_Feature_Mode;
   end Mandatory_Feature_Handling;

   function Image (Profile : Resource_Limit_Profile) return String is
   begin
      case Profile is
         when Desktop_Defaults =>
            return "desktop-defaults";
         when Server_Defaults =>
            return "server-defaults";
         when Bounded_Defaults =>
            return "bounded-defaults";
      end case;
   end Image;

   function Image (Policy : Invalid_Text_Policy) return String is
   begin
      case Policy is
         when Reject_Invalid_Text =>
            return "reject-invalid-text";
         when Replace_Malformed_Text =>
            return "replace-malformed-text";
      end case;
   end Image;

   function Image (Policy : Default_Ignorable_Policy) return String is
   begin
      case Policy is
         when Preserve_Default_Ignorables =>
            return "preserve-default-ignorables";
         when Drop_Default_Ignorables =>
            return "drop-default-ignorables";
      end case;
   end Image;

   function Image (Policy : Dotted_Circle_Policy) return String is
   begin
      case Policy is
         when Preserve_Broken_Clusters =>
            return "preserve-broken-clusters";
         when Insert_Dotted_Circle_For_Broken_Clusters =>
            return "insert-dotted-circle-for-broken-clusters";
      end case;
   end Image;

   function Image (Policy : Mandatory_Feature_Policy) return String is
   begin
      case Policy is
         when Protect_Mandatory_Features =>
            return "protect-mandatory-features";
         when Allow_Mandatory_Feature_Overrides =>
            return "allow-mandatory-feature-overrides";
      end case;
   end Image;

   procedure Cancel (Source : out Cancellation_Source)
      with SPARK_Mode
   is
   begin
      Source.Cancelled := True;
   end Cancel;

   procedure Reset (Source : out Cancellation_Source)
      with SPARK_Mode
   is
   begin
      Source.Cancelled := False;
   end Reset;

   function Is_Cancelled (Source : Cancellation_Source) return Boolean
      with SPARK_Mode
   is
   begin
      return Source.Cancelled;
   end Is_Cancelled;

   function With_Cancellation_Source
     (Options : Shape_Options;
      Source  : not null Cancellation_Source_Access) return Shape_Options
   is
   begin
      return
         (Cluster_Mode => Options.Cluster_Mode,
         Maximum_Operations => Options.Maximum_Operations,
         Maximum_Output_Glyphs => Options.Maximum_Output_Glyphs,
         Cancellation => Source,
         Trace_Mode => Options.Trace_Mode,
         Profile => Options.Profile,
         Invalid_Policy => Options.Invalid_Policy,
         Default_Ignorable_Mode => Options.Default_Ignorable_Mode,
         Dotted_Circle_Mode => Options.Dotted_Circle_Mode,
         Mandatory_Feature_Mode => Options.Mandatory_Feature_Mode);
   end With_Cancellation_Source;

   function Shape
     (Font       : Fonts.Font;
      Input_Text : Text.Text_View;
      Properties : Shape_Results.Segment_Properties;
      Active_Features : Features.Feature_Set;
      Options    : Shape_Options := Defaults) return Shape_Results.Shape_Result
   is
      Glyphs : Shape_Results.Glyph_Array (1 .. Shape_Results.Max_Result_Glyphs);
      Workspace : Buffers.Shape_Workspace;
      Count : Natural;
      Status : Results.Status;
      Result : Shape_Results.Shape_Result;
      Trace : Tracing.Trace_Buffer;
      Diagnostic_Buffer : Diagnostics.Diagnostic_Buffer;
      Face_Fingerprint : Faces.Fingerprints.SHA256_Fingerprint;
      Result_Fingerprint : Shape_Results.Fingerprint_Bytes := [others => 0];
      Plan_Fingerprint : Shape_Results.Fingerprint_Bytes := [others => 0];
      Text_Fingerprint : Shape_Results.Fingerprint_Bytes := [others => 0];
      Normalized_Features : Features.Feature_Set;
   begin
      if Options.Mandatory_Feature_Mode = Protect_Mandatory_Features then
         Status :=
           Features.Protect_Mandatory
             (Set => Active_Features,
              Result => Normalized_Features);
      else
         Status :=
           Features.Normalize
             (Set => Active_Features,
              Result => Normalized_Features);
      end if;
      if not Results.Is_Success (Status) then
         return Shape_Results.Failed (Results.Code (Status));
      end if;

      Tracing.Reset (Trace);
      Diagnostics.Reset (Diagnostic_Buffer);
      if Options.Trace_Mode /= Tracing.None then
         Status :=
           Tracing.Append
             (Buffer => Trace,
              Family => Tracing.Operation_Lifecycle,
              ID => Trace_Shape_Start);
         if not Results.Is_Success (Status) then
            return Shape_Results.Failed (Results.Code (Status));
         end if;
      end if;

      Status :=
        Shape_Bounded
          (Font => Font,
           Input_Text => Input_Text,
           Properties => Properties,
           Active_Features => Normalized_Features,
           Options => Options,
           Workspace => Workspace,
           Output => Glyphs,
           Count => Count);
      if not Results.Is_Success (Status) then
         return Shape_Results.Failed (Results.Code (Status));
      end if;

      for Index in 1 .. Count loop
         if Glyphs (Index).Flags.Missing then
            Status :=
              Diagnostics.Append
                (Buffer => Diagnostic_Buffer,
                 Item =>
                   Diagnostics.Create
                     (ID => Missing_Glyph_Diagnostic,
                      Level => Errors.Warning,
                      Area => Diagnostics.Shaping_Run,
                      Code => Errors.Ok));
            if not Results.Is_Success (Status) then
               return Shape_Results.Failed (Results.Code (Status));
            end if;

            exit;
         end if;
      end loop;

      Status :=
        Compute_Text_Fingerprint
          (Input_Text => Input_Text,
           Replace_Invalid => Options.Invalid_Policy = Replace_Malformed_Text,
           Drop_Default_Ignorable_Items => Options.Default_Ignorable_Mode = Drop_Default_Ignorables,
           Value => Text_Fingerprint);
      if not Results.Is_Success (Status) then
         return Shape_Results.Failed (Results.Code (Status));
      end if;

      Status :=
        Faces.Fingerprints.SHA256
          (Item => Fonts.Source_Face (Font),
           Value => Face_Fingerprint);
      if not Results.Is_Success (Status) then
         return Shape_Results.Failed (Results.Code (Status));
      end if;

      for Index in Result_Fingerprint'Range loop
         Result_Fingerprint (Index) := Face_Fingerprint (Index);
      end loop;
      Plan_Fingerprint :=
        Compute_Plan_Fingerprint
          (Font_Fingerprint => Result_Fingerprint,
           Properties => Properties,
           Active_Features => Normalized_Features,
           Profile => Options.Profile);

      if Options.Trace_Mode /= Tracing.None then
         Status :=
           Tracing.Append
             (Buffer => Trace,
              Family => Tracing.Resource_Accounting,
              ID => Trace_Shape_Resources);
         if not Results.Is_Success (Status) then
            return Shape_Results.Failed (Results.Code (Status));
         end if;
      end if;

      Status :=
        Shape_Results.From_Glyphs_And_Trace
          (Properties => Properties,
           Features => Normalized_Features,
           Glyphs => Glyphs,
           Count => Count,
           Operations => Operation_Count (Count),
           Profile => Options.Profile,
           Font_Fingerprint => Result_Fingerprint,
           Plan_Fingerprint => Plan_Fingerprint,
           Text_Fingerprint => Text_Fingerprint,
           Trace => Trace,
           Diagnostics => Diagnostic_Buffer,
           Result => Result);
      if not Results.Is_Success (Status) then
         return Shape_Results.Failed (Results.Code (Status));
      end if;

      return Result;
   end Shape;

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
   is
      Scalars : Code_Point_Array (1 .. Max_Input_Scalars);
      Scalar_Clusters : Cluster_ID_Array (1 .. Max_Input_Scalars);
      Scalar_Count : Natural;
      Effective_Features : Features.Feature_Set;
      Glyph_Buffer : Internal.Glyph_Buffers.Glyph_Buffer;
      Budget : Internal.Operation_Budgets.Operation_Budget :=
        Internal.Operation_Budgets.Create (Options.Maximum_Operations);
      Status : Results.Status;
      Glyph_ID_Value : Glyph_ID;
      Positioned : Glyphs.Positioned_Glyph;
      Is_Missing : Boolean;
      Insert_Dotted_Circle : Boolean := False;
      Required_Glyphs : Natural;
      Scalar_Index : Natural;
      Last_Source_Index : Source_Index;
      Variation_Mapped : Boolean;
      X_Advance : Design_Units;
      Y_Advance : Design_Units;
      X_Position : Position_Value;
      Y_Position : Position_Value;
      use type Tags.Feature_Tag;
      use type Features.Feature_Value;
      Malformed, Exhausted : exception;
      View : Faces.Table_View;
      --  A ligature substitution subtable and the feature that selected its lookup.
      type Ligature_Table is record
         Offset : Natural := 0;
         Feature : Tags.Feature_Tag;
      end record;
      Tables : array (1 .. 64) of Ligature_Table;
      Table_Count, Glyph_Count : Natural := 0;
      Liga : constant Tags.Feature_Tag := Tags.Feature_Liga;
      Clig : constant Tags.Feature_Tag := Tags.Feature_Tag (Tags.Make ('c', 'l', 'i', 'g'));
      Rlig : constant Tags.Feature_Tag := Tags.Feature_Rlig;

      function Read (Offset : Natural) return Natural;
      function Enabled (Feature : Tags.Feature_Tag; Cluster : Cluster_ID) return Boolean;
      procedure Prepare;
      function Coverage (Base : Natural) return Integer;
      procedure Substitute;

      function Read (Offset : Natural) return Natural is
         Value : Natural;
      begin
         if not Results.Is_Success (Internal.Operation_Budgets.Consume (Budget)) then
            raise Exhausted;
         elsif not Results.Is_Success (Faces.Read_U16_BE (View, Table_Offset (Offset), Value)) then
            raise Malformed;
         end if;
         return Value;
      end Read;

      --  Whether a ligature feature applies to a cluster: the last setting
      --  covering it, else on for required ligatures and off for the others.
      function Enabled (Feature : Tags.Feature_Tag; Cluster : Cluster_ID) return Boolean is
      begin
         for I in reverse 1 .. Features.Count (Effective_Features) loop
            if Features.Tag_At (Effective_Features, I) = Feature
              and then Cluster in Features.First_Cluster_At (Effective_Features, I)
                .. Features.Last_Cluster_At (Effective_Features, I)
            then
               return Features.Value_At (Effective_Features, I) > 0;
            end if;
         end loop;
         return Feature = Rlig;
      end Enabled;

      --  The OpenType script tag of the run's script, as two 16-bit halves.
      function Script_Tag return String is
        (case Properties.Script is
            when Scripts.Latin_Script => "latn", when Scripts.Greek_Script => "grek",
            when Scripts.Cyrillic_Script => "cyrl", when Scripts.Arabic_Script => "arab",
            when Scripts.Hebrew_Script => "hebr", when Scripts.Devanagari_Script => "dev2",
            when Scripts.Bengali_Script => "bng2", when Scripts.Gurmukhi_Script => "gur2",
            when Scripts.Gujarati_Script => "gjr2", when Scripts.Oriya_Script => "ory2",
            when Scripts.Tamil_Script => "tml2", when Scripts.Telugu_Script => "tel2",
            when Scripts.Kannada_Script => "knd2", when Scripts.Malayalam_Script => "mlm2",
            when Scripts.Sinhala_Script => "sinh", when Scripts.Thai_Script => "thai",
            when Scripts.Lao_Script => "lao ", when Scripts.Tibetan_Script => "tibt",
            when Scripts.Hangul_Script => "hang", when Scripts.Khmer_Script => "khmr",
            when Scripts.Myanmar_Script => "mym2", when Scripts.Mongolian_Script => "mong",
            when Scripts.Syriac_Script => "syrc", when others => "DFLT");

      --  Resolve the default language system of the run's script once per
      --  run: its script record, else DFLT, else latn. Only unflagged type 4
      --  lookups, also behind Extension lookups, can be applied without mark
      --  filtering or GDEF. The liga, clig and rlig lookups apply together in
      --  lookup list order.
      procedure Prepare is
         Info : Faces.Table_Info;
         Scripts_At, Features_At, Lookups_At, Script, Lang, Feature, Lookup, Index, P : Natural;
         Requested : Boolean := False;
         type Selected_Lookup is record
            Index : Natural := 0;
            Feature : Tags.Feature_Tag;
         end record;
         Selected : array (1 .. 64) of Selected_Lookup;
         Ligature_Features : constant array (1 .. 3) of Tags.Feature_Tag := [Liga, Rlig, Clig];
         Selected_Count : Natural := 0;
         function Tag_At (Offset : Natural; Tag : String) return Boolean is
           (Read (Offset) = Character'Pos (Tag (Tag'First)) * 256 + Character'Pos (Tag (Tag'First + 1))
            and then Read (Offset + 2) = Character'Pos (Tag (Tag'First + 2)) * 256 + Character'Pos (Tag (Tag'Last)));
         function Find_Script (Tag : String) return Natural;
         procedure Select_Lookup (Lookup_Index : Natural; Tag : Tags.Feature_Tag);
         function Find_Script (Tag : String) return Natural is
         begin
            for I in 0 .. Read (Scripts_At) - 1 loop
               if Tag_At (Scripts_At + 2 + 6 * I, Tag) then
                  return Scripts_At + Read (Scripts_At + 2 + 6 * I + 4);
               end if;
            end loop;
            return 0;
         end Find_Script;
         procedure Select_Lookup (Lookup_Index : Natural; Tag : Tags.Feature_Tag) is
            Position : Positive := Selected_Count + 1;
         begin
            for I in 1 .. Selected_Count loop
               if Selected (I).Index = Lookup_Index then
                  return;
               elsif Selected (I).Index > Lookup_Index then
                  Position := Natural'Min (Position, I);
               end if;
            end loop;
            if Selected_Count = Selected'Length then
               raise Exhausted;
            end if;
            Selected (Position + 1 .. Selected_Count + 1) := Selected (Position .. Selected_Count);
            Selected (Position) := (Lookup_Index, Tag);
            Selected_Count := Selected_Count + 1;
         end Select_Lookup;
      begin
         for I in 1 .. Features.Count (Effective_Features) loop
            Requested := Requested or else
              (Features.Tag_At (Effective_Features, I) in Liga | Clig
               and then Features.Value_At (Effective_Features, I) > 0);
         end loop;
         Requested := Requested or else Enabled (Rlig, Scalar_Clusters (1));
         if not Requested or else Properties.Text_Direction /= Left_To_Right or else Scalar_Count < 2
           or else not Results.Is_Success
             (Faces.Find_Table (Fonts.Source_Face (Font), Fonts.Face_Number (Font),
                                Tags.Table_Tag (Tags.Make ('G', 'S', 'U', 'B')), Info))
         then
            return;
         end if;
         if not Results.Is_Success (Faces.Table_Data (Fonts.Source_Face (Font), Info, View))
           or else not Results.Is_Success (Fonts.Glyph_Count (Font, Glyph_Count))
         then
            raise Malformed;
         end if;
         if Read (0) /= 1 then
            return;
         end if;
         Scripts_At := Read (4);
         Features_At := Read (6);
         Lookups_At := Read (8);
         Script := Find_Script (Script_Tag);
         if Script = 0 then
            Script := Find_Script ("DFLT");
         end if;
         if Script = 0 then
            Script := Find_Script ("latn");
         end if;
         if Script = 0 or else Read (Script) = 0 then
            return;
         end if;
         Lang := Script + Read (Script);
         for J in 0 .. Read (Lang + 4) - 1 loop
            Index := Read (Lang + 6 + 2 * J);
            if Index >= Read (Features_At) then
               raise Malformed;
            end if;
            P := Features_At + 2 + 6 * Index;
            for Tag of Ligature_Features loop
               if Read (P) = Natural (Tag (1)) * 256 + Natural (Tag (2))
                 and then Read (P + 2) = Natural (Tag (3)) * 256 + Natural (Tag (4))
               then
                  Feature := Features_At + Read (P + 4);
                  for K in 0 .. Read (Feature + 2) - 1 loop
                     Index := Read (Feature + 4 + 2 * K);
                     if Index >= Read (Lookups_At) then
                        raise Malformed;
                     end if;
                     Select_Lookup (Index, Tag);
                  end loop;
               end if;
            end loop;
         end loop;
         for Chosen of Selected (1 .. Selected_Count) loop
            Lookup := Lookups_At + Read (Lookups_At + 2 + 2 * Chosen.Index);
            if Read (Lookup) in 4 | 7 and then Read (Lookup + 2) = 0 then
               for L in 0 .. Read (Lookup + 4) - 1 loop
                  P := Lookup + Read (Lookup + 6 + 2 * L);
                  if Read (Lookup) = 7 then
                     --  ExtensionSubstFormat1: the type it wraps and a 32-bit offset from P.
                     if Read (P) /= 1 then
                        raise Malformed;
                     end if;
                     if Read (P + 2) = 4 then
                        P := P + Read (P + 4) * 65_536 + Read (P + 6);
                     else
                        P := 0;
                     end if;
                  end if;
                  if P /= 0 then
                     if Table_Count = Tables'Length then
                        raise Exhausted;
                     end if;
                     Table_Count := Table_Count + 1;
                     Tables (Table_Count) := (P, Chosen.Feature);
                  end if;
               end loop;
            end if;
         end loop;
      end Prepare;

      function Coverage (Base : Natural) return Integer is
         Format : constant Natural := Read (Base);
         Low : Natural := 0;
         High : Natural := Read (Base + 2);
         Mid, P, First, Last : Natural;
         ID : constant Natural := Natural (Glyph_ID_Value);
      begin
         if Format not in 1 .. 2 then
            raise Malformed;
         end if;
         while Low < High loop
            Mid := (High + Low) / 2;
            P := Base + 4 + Mid * (if Format = 1 then 2 else 6);
            First := Read (P);
            Last := (if Format = 1 then First else Read (P + 2));
            if ID < First then
               High := Mid;
            elsif ID > Last then
               Low := Mid + 1;
            else
               return (if Format = 1 then Mid else Read (P + 4) + ID - First);
            end if;
         end loop;
         return -1;
      end Coverage;

      procedure Substitute is
         Base, Group, Candidate, Length, ID : Natural;
         Index : Integer;
         Other : Glyph_ID;
         Match : Boolean;
      begin
         if Table_Count = 0 or else Is_Missing or else Variation_Mapped or else Scalar_Index = Scalar_Count then
            return;
         end if;
         for T in 1 .. Table_Count loop
            if not Enabled (Tables (T).Feature, Scalar_Clusters (Scalar_Index)) then
               goto Next_Table;
            end if;
            Base := Tables (T).Offset;
            if Read (Base) /= 1 then
               raise Malformed;
            end if;
            Index := Coverage (Base + Read (Base + 2));
            if Index >= Read (Base + 4) then
               raise Malformed;
            elsif Index >= 0 then
               Group := Base + Read (Base + 6 + 2 * Index);
               for K in 0 .. Read (Group) - 1 loop
                  Candidate := Group + Read (Group + 2 + 2 * K);
                  Length := Read (Candidate + 2);
                  if Length < 2 then
                     raise Malformed;
                  elsif Length <= Scalar_Count - Scalar_Index + 1 then
                     Match := True;
                     for J in 1 .. Length - 1 loop
                        if not Enabled (Tables (T).Feature, Scalar_Clusters (Scalar_Index + J))
                          or else Fonts.Map_Nominal_Glyph (Font, Scalars (Scalar_Index + J), Other) /= Fonts.Mapped
                          or else Other /= Glyph_ID (Read (Candidate + 2 + 2 * J))
                        then
                           Match := False;
                           exit;
                        end if;
                     end loop;
                     if Match then
                        ID := Read (Candidate);
                        if ID = 0 or else ID >= Glyph_Count then
                           raise Malformed;
                        end if;
                        Glyph_ID_Value := Glyph_ID (ID);
                        Last_Source_Index := Source_Index (Scalar_Index + Length - 1);
                        return;
                     end if;
                  end if;
               end loop;
            end if;
            <<Next_Table>>
         end loop;
      end Substitute;
   begin
      Count := 0;
      Buffers.Reset (Workspace);

      if Options.Mandatory_Feature_Mode = Protect_Mandatory_Features then
         Status :=
           Features.Protect_Mandatory
             (Set => Active_Features,
              Result => Effective_Features);
      else
         Status :=
           Features.Normalize
             (Set => Active_Features,
              Result => Effective_Features);
      end if;
      if not Results.Is_Success (Status) then
         return Status;
      end if;
      if Features.Count (Effective_Features) > Features.Max_Features then
         return Results.Failure (Errors.Internal_Error);
      end if;

      if Output'Length = 0 then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      if Options.Cancellation /= null
        and then Options.Cancellation.Cancelled
      then
         return Results.Failure (Errors.Cancelled);
      end if;

      if Options.Invalid_Policy = Replace_Malformed_Text then
         Status :=
           Text.Decode_Replacing_Invalid
             (Text => Input_Text,
              Output => Scalars,
              Clusters => Scalar_Clusters,
              Count => Scalar_Count);
      else
         Status :=
           Text.Decode
             (Text => Input_Text,
              Output => Scalars,
              Clusters => Scalar_Clusters,
              Count => Scalar_Count);
      end if;
      if not Results.Is_Success (Status) then
         Count := 0;
         return Status;
      end if;
      Apply_Default_Ignorable_Policy
        (Scalars => Scalars,
         Clusters => Scalar_Clusters,
         Count => Scalar_Count,
         Drop_Default_Ignorable_Items => Options.Default_Ignorable_Mode = Drop_Default_Ignorables);
      Insert_Dotted_Circle :=
        Options.Dotted_Circle_Mode = Insert_Dotted_Circle_For_Broken_Clusters
        and then Scalar_Count > 0
        and then Unicode.Category_Of (Scalars (Scalars'First)) = Unicode.Nonspacing_Mark;
      Required_Glyphs := Scalar_Count + (if Insert_Dotted_Circle then 1 else 0);

      if Required_Glyphs > Options.Maximum_Output_Glyphs then
         Count := 0;
         return Results.Failure (Errors.Resource_Limit_Exceeded);
      end if;

      if Required_Glyphs > Output'Length then
         Count := 0;
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      Internal.Glyph_Buffers.Clear (Glyph_Buffer);
      if Insert_Dotted_Circle then
         Status := Internal.Operation_Budgets.Consume (Budget);
         if not Results.Is_Success (Status) then
            Count := 0;
            return Status;
         end if;

         Positioned :=
           (ID => 0,
            Cluster => Scalar_Clusters (Scalar_Clusters'First),
            X_Advance => 0,
            Y_Advance => 0,
            X_Offset => 0,
            Y_Offset => 0,
            Flags =>
              (Unsafe_To_Break => True,
               Unsafe_To_Concatenate => False,
               Safe_To_Insert_Tatweel => False,
               Synthetic => True,
               Missing => True));
         Status :=
           Internal.Glyph_Buffers.Append
             (Buffer => Glyph_Buffer,
              Glyph => Positioned,
              First_Source => 1,
              Last_Source => 1,
              Workspace => Workspace);
         if not Results.Is_Success (Status) then
            Count := 0;
            return Status;
         end if;
      end if;

      Prepare;
      Scalar_Index := 1;
      while Scalar_Index <= Scalar_Count loop
         if Options.Cancellation /= null
           and then Options.Cancellation.Cancelled
         then
            Count := 0;
            return Results.Failure (Errors.Cancelled);
         end if;

         Status := Internal.Operation_Budgets.Consume (Budget);
         if not Results.Is_Success (Status) then
            Count := 0;
            return Status;
         end if;

         Last_Source_Index := Source_Index (Scalar_Index);
         Variation_Mapped := False;
         declare
            Mapping : Fonts.Mapping_Status;
         begin
            if Scalar_Index < Scalar_Count
              and then Unicode.Is_Variation_Selector (Scalars (Scalar_Index + 1))
            then
               Mapping :=
                 Fonts.Map_Variation_Glyph
                   (Item => Font,
                    Base => Scalars (Scalar_Index),
                    Selector => Scalars (Scalar_Index + 1),
                    Glyph => Glyph_ID_Value);
               if Mapping = Fonts.Mapped then
                  Last_Source_Index := Source_Index (Scalar_Index + 1);
                  Variation_Mapped := True;
               end if;
            else
               Mapping := Fonts.Unsupported_Mapping;
            end if;

            if Mapping /= Fonts.Mapped then
               Mapping := Fonts.Map_Nominal_Glyph (Font, Scalars (Scalar_Index), Glyph_ID_Value);
            end if;

            if Mapping = Fonts.Font_Invalid then
               Count := 0;
               return Results.Failure (Errors.Invalid_Argument);
            elsif Mapping = Fonts.Mapped then
               Is_Missing := False;
               null;
            else
               Glyph_ID_Value := 0;
               Is_Missing := True;
            end if;
         end;

         Substitute;
         X_Advance := 0;
         Y_Advance := 0;
         if Compute_Advances and then not Is_Missing then
            case Properties.Text_Direction is
               when Left_To_Right | Right_To_Left =>
                  Status := Fonts.Horizontal_Advance (Font, Glyph_ID_Value, X_Advance);
               when Top_To_Bottom | Bottom_To_Top =>
                  Status := Fonts.Vertical_Advance (Font, Glyph_ID_Value, Y_Advance);
            end case;

            if not Results.Is_Success (Status) then
               X_Advance := 0;
               Y_Advance := 0;
            end if;
         end if;
         Status := Scale_Position (Font, X_Advance, Fonts.X_Scale (Font), X_Position);
         if not Results.Is_Success (Status) then
            Count := 0;
            return Status;
         end if;

         Status := Scale_Position (Font, Y_Advance, Fonts.Y_Scale (Font), Y_Position);
         if not Results.Is_Success (Status) then
            Count := 0;
            return Status;
         end if;

         Positioned :=
           (ID => Glyph_ID_Value,
            Cluster => Scalar_Clusters (Scalar_Index),
            X_Advance => X_Position,
            Y_Advance => Y_Position,
            X_Offset => 0,
            Y_Offset => 0,
            Flags =>
              (Unsafe_To_Break => False,
               Unsafe_To_Concatenate => False,
               Safe_To_Insert_Tatweel => False,
               Synthetic => False,
               Missing => Is_Missing));
         Status :=
           Internal.Glyph_Buffers.Append
             (Buffer => Glyph_Buffer,
              Glyph => Positioned,
              First_Source => Source_Index (Scalar_Index),
              Last_Source => Last_Source_Index,
              Workspace => Workspace);
         if not Results.Is_Success (Status) then
            Count := 0;
            return Status;
         end if;

         Scalar_Index := Natural (Last_Source_Index) + 1;
      end loop;

      Count := Internal.Glyph_Buffers.Length (Glyph_Buffer);
      case Properties.Text_Direction is
         when Right_To_Left | Bottom_To_Top =>
            for Index in 1 .. Count loop
               Output (Output'First + Index - 1) :=
                 Internal.Glyph_Buffers.Glyph_At
                   (Glyph_Buffer, Internal.Glyph_Buffers.Glyph_Index (Count - Index + 1));
            end loop;
         when Left_To_Right | Top_To_Bottom =>
            for Index in 1 .. Count loop
               Output (Output'First + Index - 1) :=
                 Internal.Glyph_Buffers.Glyph_At
                   (Glyph_Buffer, Internal.Glyph_Buffers.Glyph_Index (Index));
            end loop;
      end case;

      return Results.Success;
   exception
      when Exhausted =>
         Count := 0;
         return Results.Failure (Errors.Resource_Limit_Exceeded);
      when Malformed =>
         Count := 0;
         return Results.Failure (Errors.Malformed_Font);
   end Shape_Bounded;
end Shaping.Shaping;
