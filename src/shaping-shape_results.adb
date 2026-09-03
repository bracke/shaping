package body Shaping.Shape_Results
  with SPARK_Mode
is
   function Empty
     (Properties : Segment_Properties;
      Features   : Shaping.Features.Feature_Set) return Shape_Result
   is
   begin
      return
        (Result_Status => Results.Success,
         Effective_Properties => Properties,
         Effective_Features => Features,
         Total => 0,
         Operations => 0,
         Diagnostics => Shaping.Diagnostics.Empty_Buffer,
         Trace => <>,
         Pipeline => Scripts.No_Pipeline,
         Profile => Standard.Shaping.Portable,
         Font_Fingerprint => [others => 0],
         Plan_Fingerprint => [others => 0],
         Text_Fingerprint => [others => 0],
         Stored_Glyphs => [others => <>]);
   end Empty;

   function Failed (Code : Errors.Error_Code) return Shape_Result is
   begin
      return
        (Result_Status => Results.Failure (Code),
         Effective_Properties => <>,
         Effective_Features => Shaping.Features.Empty,
         Total => 0,
         Operations => 0,
         Diagnostics => Shaping.Diagnostics.Empty_Buffer,
         Trace => <>,
         Pipeline => Scripts.No_Pipeline,
         Profile => Standard.Shaping.Portable,
         Font_Fingerprint => [others => 0],
         Plan_Fingerprint => [others => 0],
         Text_Fingerprint => [others => 0],
         Stored_Glyphs => [others => <>]);
   end Failed;

   function Status (Result : Shape_Result) return Results.Status is
   begin
      return Result.Result_Status;
   end Status;

   function Is_Success (Result : Shape_Result) return Boolean is
   begin
      return Results.Is_Success (Result.Result_Status);
   end Is_Success;

   function Glyph_Count (Result : Shape_Result) return Natural is
   begin
      if not Is_Success (Result) then
         return 0;
      end if;

      return Result.Total;
   end Glyph_Count;

   function Glyph_At
     (Result : Shape_Result;
      Index  : Positive) return Glyphs.Positioned_Glyph
   is
   begin
      if not Is_Success (Result) or else Index > Result.Total then
         return (others => <>);
      end if;

      return Result.Stored_Glyphs (Index);
   end Glyph_At;

   function Missing_Glyph_Count (Result : Shape_Result) return Natural is
      Total : Natural := 0;
   begin
      if not Is_Success (Result) then
         return 0;
      end if;

      for Index in 1 .. Result.Total loop
         if Result.Stored_Glyphs (Index).Flags.Missing then
            Total := Total + 1;
         end if;
      end loop;

      return Total;
   end Missing_Glyph_Count;

   function Missing_Cluster_At
     (Result : Shape_Result;
      Index  : Positive) return Cluster_ID
   is
      Seen : Natural := 0;
   begin
      if not Is_Success (Result) then
         return 0;
      end if;

      for Glyph_Index in 1 .. Result.Total loop
         if Result.Stored_Glyphs (Glyph_Index).Flags.Missing then
            Seen := Seen + 1;
            if Seen = Index then
               return Result.Stored_Glyphs (Glyph_Index).Cluster;
            end if;
         end if;
      end loop;

      return 0;
   end Missing_Cluster_At;

   function Missing_Glyph_At
     (Result : Shape_Result;
      Index  : Positive) return Missing_Glyph_Record
   is
      Seen : Natural := 0;
   begin
      if not Is_Success (Result) then
         return (others => <>);
      end if;

      for Glyph_Index in 1 .. Result.Total loop
         if Result.Stored_Glyphs (Glyph_Index).Flags.Missing then
            Seen := Seen + 1;
            if Seen = Index then
               return
                 (Glyph_Index => Glyph_Index,
                  Cluster => Result.Stored_Glyphs (Glyph_Index).Cluster,
                  Glyph => Result.Stored_Glyphs (Glyph_Index).ID);
            end if;
         end if;
      end loop;

      return (others => <>);
   end Missing_Glyph_At;

   function Operation_Count (Result : Shape_Result) return Shaping.Operation_Count is
   begin
      if not Is_Success (Result) then
         return 0;
      end if;

      return Result.Operations;
   end Operation_Count;

   function Usage (Result : Shape_Result) return Resource_Usage is
   begin
      if not Is_Success (Result) then
         return (others => <>);
      end if;

      return
        (Operations => Result.Operations,
         Glyphs => Result.Total,
         Missing_Glyphs => Missing_Glyph_Count (Result),
         Trace_Events => Tracing.Count (Result.Trace));
   end Usage;

   function Trace_Count (Result : Shape_Result) return Natural is
   begin
      if not Is_Success (Result) then
         return 0;
      end if;

      return Tracing.Count (Result.Trace);
   end Trace_Count;

   function Trace_Family_At
     (Result : Shape_Result;
      Index  : Positive) return Tracing.Trace_Event_Family
   is
   begin
      if not Is_Success (Result) then
         return Tracing.Operation_Lifecycle;
      end if;

      return Tracing.Family_At (Result.Trace, Index);
   end Trace_Family_At;

   function Trace_ID_At
     (Result : Shape_Result;
      Index  : Positive) return Tracing.Trace_Event_ID
   is
   begin
      if not Is_Success (Result) then
         return 0;
      end if;

      return Tracing.ID_At (Result.Trace, Index);
   end Trace_ID_At;

   function Diagnostic_Count (Result : Shape_Result) return Natural is
   begin
      if not Is_Success (Result) then
         return 0;
      end if;

      return Shaping.Diagnostics.Count (Result.Diagnostics);
   end Diagnostic_Count;

   function Diagnostic_At
     (Result : Shape_Result;
      Index  : Positive) return Diagnostics.Diagnostic
   is
   begin
      if not Is_Success (Result) then
         return Shaping.Diagnostics.Diagnostic_At (Shaping.Diagnostics.Empty_Buffer, Index);
      end if;

      return Shaping.Diagnostics.Diagnostic_At (Result.Diagnostics, Index);
   end Diagnostic_At;

   function Selected_Pipeline (Result : Shape_Result) return Scripts.Pipeline_Kind is
   begin
      if not Is_Success (Result) then
         return Scripts.No_Pipeline;
      end if;

      return Result.Pipeline;
   end Selected_Pipeline;

   function Selected_Script (Result : Shape_Result) return Scripts.Script_ID is
   begin
      if not Is_Success (Result) then
         return Scripts.Unknown_Script;
      end if;

      return Result.Effective_Properties.Script;
   end Selected_Script;

   function Selected_Language (Result : Shape_Result) return Languages.Language_ID is
   begin
      if not Is_Success (Result) then
         return Languages.Default_Language;
      end if;

      return Result.Effective_Properties.Language;
   end Selected_Language;

   function Compatibility_Profile (Result : Shape_Result) return Standard.Shaping.Compatibility_Profile is
   begin
      if not Is_Success (Result) then
         return Standard.Shaping.Portable;
      end if;

      return Result.Profile;
   end Compatibility_Profile;

   function Font_Fingerprint (Result : Shape_Result) return Fingerprint_Bytes is
   begin
      if not Is_Success (Result) then
         return [others => 0];
      end if;

      return Result.Font_Fingerprint;
   end Font_Fingerprint;

   function Plan_Fingerprint (Result : Shape_Result) return Fingerprint_Bytes is
   begin
      if not Is_Success (Result) then
         return [others => 0];
      end if;

      return Result.Plan_Fingerprint;
   end Plan_Fingerprint;

   function Text_Fingerprint (Result : Shape_Result) return Fingerprint_Bytes is
   begin
      if not Is_Success (Result) then
         return [others => 0];
      end if;

      return Result.Text_Fingerprint;
   end Text_Fingerprint;

   function Properties (Result : Shape_Result) return Segment_Properties is
   begin
      return Result.Effective_Properties;
   end Properties;

   function Feature_Set (Result : Shape_Result) return Shaping.Features.Feature_Set is
   begin
      return Result.Effective_Features;
   end Feature_Set;

   function From_Glyphs
     (Properties : Segment_Properties;
      Features   : Shaping.Features.Feature_Set;
      Glyphs     : Glyph_Array;
      Count      : Natural;
      Operations : Shaping.Operation_Count := 0;
      Profile    : Standard.Shaping.Compatibility_Profile := Standard.Shaping.Portable;
      Font_Fingerprint : Fingerprint_Bytes := [others => 0];
      Plan_Fingerprint : Fingerprint_Bytes := [others => 0];
      Text_Fingerprint : Fingerprint_Bytes := [others => 0];
      Diagnostics : Shaping.Diagnostics.Diagnostic_Buffer := Shaping.Diagnostics.Empty_Buffer;
      Result     : out Shape_Result) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      From_Glyphs_Checked
        (Properties => Properties,
         Features => Features,
         Glyphs => Glyphs,
         Count => Count,
         Operations => Operations,
         Profile => Profile,
         Font_Fingerprint => Font_Fingerprint,
         Plan_Fingerprint => Plan_Fingerprint,
         Text_Fingerprint => Text_Fingerprint,
         Diagnostics => Diagnostics,
         Result => Result,
         Status => Status);
      return Status;
   end From_Glyphs;

   procedure From_Glyphs_Checked
     (Properties : Segment_Properties;
      Features   : Shaping.Features.Feature_Set;
      Glyphs     : Glyph_Array;
      Count      : Natural;
      Operations : Shaping.Operation_Count;
      Profile    : Standard.Shaping.Compatibility_Profile;
      Font_Fingerprint : Fingerprint_Bytes;
      Plan_Fingerprint : Fingerprint_Bytes;
      Text_Fingerprint : Fingerprint_Bytes;
      Diagnostics : Shaping.Diagnostics.Diagnostic_Buffer;
      Result     : out Shape_Result;
      Status     : out Results.Status)
   is
   begin
      if Count > Glyphs'Length or else Count > Max_Result_Glyphs then
         Result := Failed (Errors.Capacity_Exceeded);
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Result := Empty (Properties, Features);
      Result.Total := Count;
      Result.Operations := Operations;
      Result.Pipeline := Scripts.Pipeline (Properties.Script);
      Result.Profile := Profile;
      Result.Diagnostics := Diagnostics;
      Result.Font_Fingerprint := Font_Fingerprint;
      Result.Plan_Fingerprint := Plan_Fingerprint;
      Result.Text_Fingerprint := Text_Fingerprint;
      for Index in 1 .. Count loop
         Result.Stored_Glyphs (Index) := Glyphs (Glyphs'First + Index - 1);
      end loop;

      Status := Results.Success;
   end From_Glyphs_Checked;

   function From_Glyphs_And_Trace
     (Properties : Segment_Properties;
      Features   : Shaping.Features.Feature_Set;
      Glyphs     : Glyph_Array;
      Count      : Natural;
      Operations : Shaping.Operation_Count;
      Profile    : Standard.Shaping.Compatibility_Profile;
      Font_Fingerprint : Fingerprint_Bytes;
      Plan_Fingerprint : Fingerprint_Bytes;
      Text_Fingerprint : Fingerprint_Bytes;
      Trace      : Tracing.Trace_Buffer;
      Diagnostics : Shaping.Diagnostics.Diagnostic_Buffer := Shaping.Diagnostics.Empty_Buffer;
      Result     : out Shape_Result) return Results.Status
     with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      From_Glyphs_And_Trace_Checked
        (Properties => Properties,
         Features => Features,
         Glyphs => Glyphs,
         Count => Count,
         Operations => Operations,
         Profile => Profile,
         Font_Fingerprint => Font_Fingerprint,
         Plan_Fingerprint => Plan_Fingerprint,
         Text_Fingerprint => Text_Fingerprint,
         Trace => Trace,
         Diagnostics => Diagnostics,
         Result => Result,
         Status => Status);
      return Status;
   end From_Glyphs_And_Trace;

   procedure From_Glyphs_And_Trace_Checked
     (Properties : Segment_Properties;
      Features   : Shaping.Features.Feature_Set;
      Glyphs     : Glyph_Array;
      Count      : Natural;
      Operations : Shaping.Operation_Count;
      Profile    : Standard.Shaping.Compatibility_Profile;
      Font_Fingerprint : Fingerprint_Bytes;
      Plan_Fingerprint : Fingerprint_Bytes;
      Text_Fingerprint : Fingerprint_Bytes;
      Trace      : Tracing.Trace_Buffer;
      Diagnostics : Shaping.Diagnostics.Diagnostic_Buffer;
      Result     : out Shape_Result;
      Status     : out Results.Status)
   is
   begin
      From_Glyphs_Checked
        (Properties => Properties,
         Features => Features,
         Glyphs => Glyphs,
         Count => Count,
         Operations => Operations,
         Profile => Profile,
         Font_Fingerprint => Font_Fingerprint,
         Plan_Fingerprint => Plan_Fingerprint,
         Text_Fingerprint => Text_Fingerprint,
         Diagnostics => Diagnostics,
         Result => Result,
         Status => Status);
      if not Results.Is_Success (Status) then
         return;
      end if;

      Result.Trace := Trace;
      Status := Results.Success;
   end From_Glyphs_And_Trace_Checked;
end Shaping.Shape_Results;
