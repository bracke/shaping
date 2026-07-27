with Ada.Strings.Fixed;
with Shaping.Errors;

package body Shaping.Internal.Release_Qualification is

   function Contains
     (Source : String;
      Needle : String) return Boolean;

   function Contains
     (Source : String;
      Needle : String) return Boolean
   is
   begin
      return Ada.Strings.Fixed.Index (Source, Needle) /= 0;
   end Contains;

   function Validate_Release_Gate
     (Source : not null access constant String) return Results.Status
   is
   begin
      if Contains (Source.all, """schema_version"": 1")
        and then Contains (Source.all, """id"": ""REL-GATE-V1""")
        and then Contains (Source.all, """implemented_tool"": ""tools/bin/shaping_tool release-check""")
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
   is
      Complete_Count : Natural := 0;
      Incomplete_Count : Natural := 0;
      Cursor : Natural := Source.all'First;
      Found : Natural;
      Complete_Needle : constant String := """v1_complete"": true";
      Incomplete_Needle : constant String := """v1_complete"": false";
   begin
      Status := Not_Qualified;
      if not Contains (Source.all, """schema_version"": 1")
        or else not Contains (Source.all, """capabilities""")
      then
         return Results.Failure (Errors.Invalid_Text);
      end if;

      while Cursor <= Source.all'Last loop
         Found := Ada.Strings.Fixed.Index (Source.all (Cursor .. Source.all'Last), Complete_Needle);
         exit when Found = 0;
         Complete_Count := Complete_Count + 1;
         Cursor := Found + Complete_Needle'Length;
      end loop;

      Cursor := Source.all'First;
      while Cursor <= Source.all'Last loop
         Found := Ada.Strings.Fixed.Index (Source.all (Cursor .. Source.all'Last), Incomplete_Needle);
         exit when Found = 0;
         Incomplete_Count := Incomplete_Count + 1;
         Cursor := Found + Incomplete_Needle'Length;
      end loop;

      if Complete_Count = 0 and then Incomplete_Count > 0 then
         Status := Foundation_Qualified;
      elsif Complete_Count > 0 and then Incomplete_Count = 0 then
         Status := V1_Qualified;
      else
         Status := Not_Qualified;
      end if;

      return Results.Success;
   end Validate_Capability_Closure;

   function Validate_Qualification_Report
     (Source : not null access constant String) return Results.Status
   is
   begin
      if Contains (Source.all, """schema_version"": 1")
        and then Contains (Source.all, """qualification_stage"": ""Stage 14""")
        and then Contains (Source.all, """status"": ""foundation-qualified""")
        and then Contains (Source.all, """v1_complete"": false")
        and then Contains (Source.all, """release_gate"": ""tools/bin/shaping_tool release-check""")
      then
         return Results.Success;
      end if;

      return Results.Failure (Errors.Invalid_Text);
   end Validate_Qualification_Report;
end Shaping.Internal.Release_Qualification;
