with Shaping.Errors;

package body Shaping.Internal.Release_Qualification
  with SPARK_Mode
is

   function Contains
     (Source : String;
      Needle : String) return Boolean;

   function Count_Occurrences
     (Source : String;
      Needle : String) return Natural;

   function Has_V1_Evidence (Source : String) return Boolean;

   function Contains
     (Source : String;
      Needle : String) return Boolean
   is
   begin
      if Needle'Length > Source'Length then
         return False;
      end if;

      for Start in Source'First .. Source'Last - Needle'Length + 1 loop
         if Source (Start .. Start + Needle'Length - 1) = Needle then
            return True;
         end if;
      end loop;

      return False;
   end Contains;

   function Count_Occurrences
     (Source : String;
      Needle : String) return Natural
   is
      Count : Natural := 0;
      Cursor : Natural := Source'First;
      Matches : Boolean;
   begin
      if Needle'Length = 0 or else Needle'Length > Source'Length then
         return 0;
      end if;

      while Cursor <= Source'Last - Needle'Length + 1 loop
         pragma Loop_Variant (Increases => Cursor);
         Matches := Source (Cursor .. Cursor + Needle'Length - 1) = Needle;
         if Matches then
            Count := Count + 1;
            Cursor := Cursor + Needle'Length;
         else
            Cursor := Cursor + 1;
         end if;
      end loop;

      return Count;
   end Count_Occurrences;

   function Has_V1_Evidence (Source : String) return Boolean is
   begin
      return Contains (Source, """v1_evidence""")
        and then Contains (Source, """implementation""")
        and then Contains (Source, """aunit""")
        and then Contains (Source, """proof""")
        and then Contains (Source, """conformance""")
        and then Contains (Source, """documentation""")
        and then Contains (Source, """release_gate""");
   end Has_V1_Evidence;

   function Validate_Release_Gate
     (Source : not null access constant String) return Results.Status
   is
   begin
      if Contains (Source.all, """schema_version"": 1")
        and then Contains (Source.all, """id"": ""REL-GATE-V1""")
        and then Contains (Source.all, """implemented_tool"": ""tools/bin/shaping_tool release-check""")
        and then Contains (Source.all, """status"": ""foundation-qualified""")
        and then Contains (Source.all, """generated OpenType schema family version-pinned""")
        and then Contains (Source.all, """AI API manifest contract and package-map validation""")
        and then Contains (Source.all, """AI standards DSL and platform baseline validation""")
        and then Contains (Source.all, """AI file-role invariant and proof manifest validation""")
        and then Contains (Source.all, """dependency subordinate crate and prohibited runtime validation""")
        and then Contains (Source.all, """subordinate benchmark crate entry-point validation""")
        and then Contains (Source.all, """subordinate conformance crate entry-point validation""")
        and then Contains (Source.all, """prohibited implementation shortcut policy validation""")
        and then Contains (Source.all, """cryptolib provenance file digest verification""")
        and then Contains (Source.all, """complete generated-output provenance digest verification""")
        and then Contains (Source.all, """subordinate examples crate public API boundary""")
        and then Contains (Source.all, """subordinate examples build and executable checks""")
        and then Contains (Source.all, """expected-difference registry validation""")
        and then Contains (Source.all, """GNATprove""")
        and then Contains (Source.all, """mandatory V1 capability closure""")
      then
         return Results.Success;
      end if;

      return Results.Failure (Errors.Invalid_Text);
   end Validate_Release_Gate;

   function Validate_Capability_Closure
     (Source : not null access constant String;
      Status : out Qualification_Status) return Results.Status
      with SPARK_Mode => Off
   is
      Result : Results.Status;
   begin
      Validate_Capability_Closure_Checked (Source, Status, Result);
      return Result;
   end Validate_Capability_Closure;

   procedure Validate_Capability_Closure_Checked
     (Source : not null access constant String;
      Status : out Qualification_Status;
      Result : out Results.Status)
   is
      Complete_Needle : constant String := """v1_complete"": true";
      Incomplete_Needle : constant String := """v1_complete"": false";
   begin
      Status := Not_Qualified;
      if not Contains (Source.all, """schema_version"": 1")
        or else not Contains (Source.all, """capabilities""")
      then
         Result := Results.Failure (Errors.Invalid_Text);
         return;
      end if;

      declare
         Complete_Count : constant Natural :=
           Count_Occurrences (Source.all, Complete_Needle);
         Incomplete_Count : constant Natural :=
           Count_Occurrences (Source.all, Incomplete_Needle);
         Evidence_Count : constant Natural :=
           Count_Occurrences (Source.all, """v1_evidence""");
      begin
         if Incomplete_Count > 0 or else Contains (Source.all, """status"": ""foundation""") then
            Status := Foundation_Qualified;
         elsif Complete_Count > 0 and then Incomplete_Count = 0
           and then Evidence_Count = Complete_Count
           and then Has_V1_Evidence (Source.all)
         then
            Status := V1_Qualified;
         else
            Status := Not_Qualified;
         end if;
      end;

      Result := Results.Success;
   end Validate_Capability_Closure_Checked;

   function Validate_Qualification_Report
     (Source : not null access constant String) return Results.Status
   is
   begin
      if Contains (Source.all, """schema_version"": 1")
        and then Contains (Source.all, """qualification_stage"": ""Foundation""")
        and then Contains (Source.all, """status"": ""foundation-qualified""")
        and then Contains (Source.all, """v1_complete"": false")
        and then Contains (Source.all, """release_gate"": ""tools/bin/shaping_tool release-check""")
      then
         return Results.Success;
      end if;

      return Results.Failure (Errors.Invalid_Text);
   end Validate_Qualification_Report;
end Shaping.Internal.Release_Qualification;
