with Interfaces;
with Shaping.Diagnostics;
with Shaping.Errors;
with Shaping.Features;
with Shaping.Glyphs;
with Shaping.Scripts;
with Shaping.Tags;
with Shaping.Tracing;

package body Shaping.Serialization
  with SPARK_Mode
is
   use type Interfaces.Unsigned_64;

   function Image (Policy : Redaction_Policy) return String is
   begin
      case Policy is
         when Include_Content =>
            return "include-content";
         when Include_Fingerprints_Only =>
            return "include-fingerprints-only";
         when Redact_Content =>
            return "redact-content";
      end case;
   end Image;

   function Serialize_Shape_Result
     (Result  : Shape_Results.Shape_Result;
      Policy  : Redaction_Policy;
      Output  : in out String;
      Written : out Natural) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Serialize_Shape_Result_Checked (Result, Policy, Output, Written, Status);
      return Status;
   end Serialize_Shape_Result;

   procedure Serialize_Shape_Result_Checked
     (Result  : Shape_Results.Shape_Result;
      Policy  : Redaction_Policy;
      Output  : in out String;
      Written : out Natural;
      Status  : out Results.Status)
   is
      Cursor : Natural := 0;

      function Has_Capacity (Length : Natural) return Boolean is
        (Cursor <= Output'Length and then Length <= Output'Length - Cursor);

      procedure Put (Text : String; Status : in out Results.Status);

      procedure Put_String (Text : String; Status : in out Results.Status);

      procedure Put_Boolean (Value : Boolean; Status : in out Results.Status);

      procedure Put_U64 (Value : Interfaces.Unsigned_64; Status : in out Results.Status);

      procedure Put_I64 (Value : Long_Long_Integer; Status : in out Results.Status);

      procedure Put_Hex
        (Value  : Shape_Results.Fingerprint_Bytes;
         Status : in out Results.Status);

      procedure Put_Tag_Bytes
        (Value  : Tags.Tag_Value;
         Status : in out Results.Status);

      procedure Put_Diagnostic
        (Item   : Diagnostics.Diagnostic;
         Status : in out Results.Status);

      procedure Put_Feature_Set
        (Set    : Features.Feature_Set;
         Status : in out Results.Status);

      procedure Put (Text : String; Status : in out Results.Status) is
      begin
         if not Results.Is_Success (Status) then
            return;
         end if;

         if not Has_Capacity (Text'Length) then
            Status := Results.Failure (Errors.Capacity_Exceeded);
            return;
         end if;

         for Index in Text'Range loop
            Cursor := Cursor + 1;
            Output (Output'First + Cursor - 1) := Text (Index);
         end loop;
      end Put;

      procedure Put_String (Text : String; Status : in out Results.Status) is
      begin
         Put ("""", Status);
         Put (Text, Status);
         Put ("""", Status);
      end Put_String;

      procedure Put_Boolean (Value : Boolean; Status : in out Results.Status) is
      begin
         Put ((if Value then "true" else "false"), Status);
      end Put_Boolean;

      procedure Put_U64 (Value : Interfaces.Unsigned_64; Status : in out Results.Status) is
         Buffer : String (1 .. 20) := [others => '0'];
         First : Positive := Buffer'Last;
         Current : Interfaces.Unsigned_64 := Value;
      begin
         loop
            Buffer (First) :=
              Character'Val
                (Character'Pos ('0')
                 + Natural (Current mod Interfaces.Unsigned_64 (10)));
            Current := Current / Interfaces.Unsigned_64 (10);
            exit when Current = 0;
            First := First - 1;
         end loop;

         Put (Buffer (First .. Buffer'Last), Status);
      end Put_U64;

      procedure Put_I64 (Value : Long_Long_Integer; Status : in out Results.Status) is
      begin
         if Value < 0 then
            Put ("-", Status);
            Put_U64 (Interfaces.Unsigned_64 (-Value), Status);
         else
            Put_U64 (Interfaces.Unsigned_64 (Value), Status);
         end if;
      end Put_I64;

      procedure Put_Hex
        (Value  : Shape_Results.Fingerprint_Bytes;
         Status : in out Results.Status)
      is
         Hex : constant String := "0123456789abcdef";
      begin
         Put ("""", Status);
         for Index in Value'Range loop
            Put
              (Hex (Natural (Value (Index) / 16) + 1)
               & Hex (Natural (Value (Index) mod 16) + 1),
               Status);
         end loop;
         Put ("""", Status);
      end Put_Hex;

      procedure Put_Tag_Bytes
        (Value  : Tags.Tag_Value;
         Status : in out Results.Status)
      is
      begin
         Put ("[", Status);
         for Index in Value'Range loop
            if Index > Value'First then
               Put (",", Status);
            end if;

            Put_U64 (Interfaces.Unsigned_64 (Value (Index)), Status);
         end loop;
         Put ("]", Status);
      end Put_Tag_Bytes;

      procedure Put_Diagnostic
        (Item   : Diagnostics.Diagnostic;
         Status : in out Results.Status)
      is
      begin
         Put ("{""id"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Diagnostics.ID (Item)), Status);
         Put (",""severity"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Errors.Severity'Pos (Diagnostics.Level (Item))), Status);
         Put (",""severity_name"":", Status);
         Put_String (Errors.Image (Diagnostics.Level (Item)), Status);
         Put (",""subsystem"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Diagnostics.Subsystem'Pos (Diagnostics.Area (Item))), Status);
         Put (",""subsystem_name"":", Status);
         Put_String (Diagnostics.Image (Diagnostics.Area (Item)), Status);
         Put (",""error_code"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Errors.Error_Code'Pos (Diagnostics.Code (Item))), Status);
         Put (",""error_code_name"":", Status);
         Put_String (Errors.Image (Diagnostics.Code (Item)), Status);
         Put (",""has_table_tag"":", Status);
         Put_Boolean (Diagnostics.Has_Table_Tag (Item), Status);
         Put (",""table_tag_bytes"":", Status);
         Put_Tag_Bytes (Diagnostics.Table_Tag_Of (Item), Status);
         Put (",""has_source_range"":", Status);
         Put_Boolean (Diagnostics.Has_Source_Range (Item), Status);
         Put (",""source_first"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Diagnostics.Source_First_Of (Item)), Status);
         Put (",""source_last"":", Status);
         Put_U64 (Interfaces.Unsigned_64 (Diagnostics.Source_Last_Of (Item)), Status);
         Put ("}", Status);
      end Put_Diagnostic;

      procedure Put_Feature_Set
        (Set    : Features.Feature_Set;
         Status : in out Results.Status)
      is
      begin
         Put ("[", Status);
         for Index in 1 .. Features.Count (Set) loop
            if Index > 1 then
               Put (",", Status);
            end if;

            Put ("{""tag_bytes"":", Status);
            Put_Tag_Bytes (Tags.Tag_Value (Features.Tag_At (Set, Index)), Status);
            Put (",""value"":", Status);
            Put_I64 (Long_Long_Integer (Features.Value_At (Set, Index)), Status);
            Put (",""first_cluster"":", Status);
            Put_U64 (Interfaces.Unsigned_64 (Features.First_Cluster_At (Set, Index)), Status);
            Put (",""last_cluster"":", Status);
            Put_U64 (Interfaces.Unsigned_64 (Features.Last_Cluster_At (Set, Index)), Status);
            Put ("}", Status);
         end loop;
         Put ("]", Status);
      end Put_Feature_Set;

      Glyph : Glyphs.Positioned_Glyph;
      Usage : Shape_Results.Resource_Usage;
      Properties : Shape_Results.Segment_Properties;
   begin
      Status := Results.Success;
      Put ("{""schema_version"":1,""kind"":""shape_result"",""success"":", Status);
      Put_Boolean (Shape_Results.Is_Success (Result), Status);
      Put (",""error_code"":", Status);
      Put_U64
        (Interfaces.Unsigned_64
           (Errors.Error_Code'Pos (Results.Code (Shape_Results.Status (Result)))),
         Status);
      Put (",""error_code_name"":", Status);
      Put_String (Errors.Image (Results.Code (Shape_Results.Status (Result))), Status);
      Put (",""redaction"":", Status);
      Put_String (Image (Policy), Status);
      Put (",""glyph_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Shape_Results.Glyph_Count (Result)), Status);
      Put (",""operation_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Shape_Results.Operation_Count (Result)), Status);
      Usage := Shape_Results.Usage (Result);
      Put (",""resource_usage"":{""operations"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Usage.Operations), Status);
      Put (",""glyph_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Usage.Glyphs), Status);
      Put (",""missing_glyph_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Usage.Missing_Glyphs), Status);
      Put (",""trace_event_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Usage.Trace_Events), Status);
      Put ("}", Status);
      Put (",""selected_pipeline"":", Status);
      Put_U64
        (Interfaces.Unsigned_64
           (Scripts.Pipeline_Kind'Pos (Shape_Results.Selected_Pipeline (Result))),
         Status);
      Put (",""selected_pipeline_name"":", Status);
      Put_String (Scripts.Image (Shape_Results.Selected_Pipeline (Result)), Status);
      Put (",""compatibility_profile"":", Status);
      Put_U64
        (Interfaces.Unsigned_64
           (Standard.Shaping.Compatibility_Profile'Pos
              (Shape_Results.Compatibility_Profile (Result))),
         Status);
      Put (",""compatibility_profile_name"":", Status);
      Put_String (Standard.Shaping.Image (Shape_Results.Compatibility_Profile (Result)), Status);
      Properties := Shape_Results.Properties (Result);
      Put (",""segment"":{""direction"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Standard.Shaping.Direction'Pos (Properties.Text_Direction)), Status);
      Put (",""direction_name"":", Status);
      Put_String (Standard.Shaping.Image (Properties.Text_Direction), Status);
      Put (",""script"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Properties.Script), Status);
      Put (",""language"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Properties.Language), Status);
      Put (",""bidi_level"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Properties.Bidi_Level), Status);
      Put ("}", Status);
      Put (",""features"":", Status);
      Put_Feature_Set (Shape_Results.Feature_Set (Result), Status);

      if Policy /= Redact_Content then
         Put (",""font_fingerprint"":", Status);
         Put_Hex (Shape_Results.Font_Fingerprint (Result), Status);
         Put (",""plan_fingerprint"":", Status);
         Put_Hex (Shape_Results.Plan_Fingerprint (Result), Status);
         Put (",""text_fingerprint"":", Status);
         Put_Hex (Shape_Results.Text_Fingerprint (Result), Status);
      end if;

      if Policy = Include_Content then
         Put (",""glyphs"":[", Status);
         for Index in 1 .. Shape_Results.Glyph_Count (Result) loop
            if Index > 1 then
               Put (",", Status);
            end if;

            Glyph := Shape_Results.Glyph_At (Result, Index);
            Put ("{""id"":", Status);
            Put_U64 (Interfaces.Unsigned_64 (Glyph.ID), Status);
            Put (",""cluster"":", Status);
            Put_U64 (Interfaces.Unsigned_64 (Glyph.Cluster), Status);
            Put (",""x_advance"":", Status);
            Put_I64 (Long_Long_Integer (Glyph.X_Advance), Status);
            Put (",""y_advance"":", Status);
            Put_I64 (Long_Long_Integer (Glyph.Y_Advance), Status);
            Put (",""x_offset"":", Status);
            Put_I64 (Long_Long_Integer (Glyph.X_Offset), Status);
            Put (",""y_offset"":", Status);
            Put_I64 (Long_Long_Integer (Glyph.Y_Offset), Status);
            Put (",""missing"":", Status);
            Put_Boolean (Glyph.Flags.Missing, Status);
            Put (",""synthetic"":", Status);
            Put_Boolean (Glyph.Flags.Synthetic, Status);
            Put ("}", Status);
         end loop;
         Put ("]", Status);
      end if;

      Put (",""trace_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Shape_Results.Trace_Count (Result)), Status);
      Put (",""diagnostic_count"":", Status);
      Put_U64 (Interfaces.Unsigned_64 (Shape_Results.Diagnostic_Count (Result)), Status);
      if Policy = Include_Content then
         Put (",""trace_families"":[", Status);
         for Index in 1 .. Shape_Results.Trace_Count (Result) loop
            if Index > 1 then
               Put (",", Status);
            end if;

            Put_U64
              (Interfaces.Unsigned_64
                 (Tracing.Trace_Event_Family'Pos
                    (Shape_Results.Trace_Family_At (Result, Index))),
               Status);
         end loop;
         Put ("]", Status);
         Put (",""trace_family_names"":[", Status);
         for Index in 1 .. Shape_Results.Trace_Count (Result) loop
            if Index > 1 then
               Put (",", Status);
            end if;

            Put_String (Tracing.Image (Shape_Results.Trace_Family_At (Result, Index)), Status);
         end loop;
         Put ("]", Status);
         Put (",""trace_ids"":[", Status);
         for Index in 1 .. Shape_Results.Trace_Count (Result) loop
            if Index > 1 then
               Put (",", Status);
            end if;

            Put_U64
              (Interfaces.Unsigned_64 (Shape_Results.Trace_ID_At (Result, Index)),
               Status);
         end loop;
         Put ("]", Status);
         Put (",""diagnostics"":[", Status);
         for Index in 1 .. Shape_Results.Diagnostic_Count (Result) loop
            if Index > 1 then
               Put (",", Status);
            end if;

            Put_Diagnostic (Shape_Results.Diagnostic_At (Result, Index), Status);
         end loop;
         Put ("]", Status);
      end if;

      Put ("}", Status);
      if not Results.Is_Success (Status) then
         Written := 0;
         return;
      end if;

      Written := Cursor;
      Status := Results.Success;
   end Serialize_Shape_Result_Checked;

end Shaping.Serialization;
