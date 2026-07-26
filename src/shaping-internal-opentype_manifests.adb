with Ada.Strings.Fixed;
with Shaping.Errors;

package body Shaping.Internal.OpenType_Manifests is

   type Section_Kind is (No_Section, Registry_Section, Table_Section);

   function Contains
     (Source : String;
      Needle : String) return Boolean;

   procedure Count_Lists
     (Source     : String;
      Registries : out Natural;
      Tables     : out Natural);

   function Contains
     (Source : String;
      Needle : String) return Boolean
   is
   begin
      return Ada.Strings.Fixed.Index (Source, Needle) /= 0;
   end Contains;

   procedure Count_Lists
     (Source     : String;
      Registries : out Natural;
      Tables     : out Natural)
   is
      Section : Section_Kind := No_Section;
      Line_Start : Positive := Source'First;
      Line_End : Natural;
   begin
      Registries := 0;
      Tables := 0;

      while Line_Start <= Source'Last loop
         Line_End := Line_Start;
         while Line_End <= Source'Last
           and then Source (Line_End) /= Character'Val (10)
         loop
            Line_End := Line_End + 1;
         end loop;

         declare
            Line : constant String := Source (Line_Start .. Line_End - 1);
         begin
            if Line = "registries:" then
               Section := Registry_Section;
            elsif Line = "initial-schema-tables:" then
               Section := Table_Section;
            elsif Line = "policy:" then
               Section := No_Section;
            elsif Line'Length >= 4 and then Line (Line'First .. Line'First + 3) = "  - " then
               case Section is
                  when Registry_Section =>
                     Registries := Registries + 1;
                  when Table_Section =>
                     Tables := Tables + 1;
                  when No_Section =>
                     null;
               end case;
            end if;
         end;

         Line_Start := Line_End + 1;
      end loop;
   end Count_Lists;

   function Validate
     (Source : not null access constant String;
      Info   : out Manifest_Info) return Results.Status
   is
      Registries : Natural;
      Tables : Natural;
   begin
      Info := (Registries => 0, Tables => 0);
      Count_Lists (Source.all, Registries, Tables);

      if Registries = 0
        or else Registries > Max_Registries
        or else Tables = 0
        or else Tables > Max_Tables
      then
         return Results.Failure (Errors.Invalid_Text);
      end if;

      if not Contains (Source.all, "version: 1.9.1")
        or else not Contains (Source.all, "digest-provider: cryptolib")
        or else not Contains (Source.all, "normal-build-downloads: false")
        or else not Contains (Source.all, "upstream-files-modified-in-place: false")
        or else not Contains (Source.all, "standards-update-tooling: Ada")
      then
         return Results.Failure (Errors.Invalid_Text);
      end if;

      Info := (Registries => Registries, Tables => Tables);
      return Results.Success;
   end Validate;

   function Registry_Count (Info : Manifest_Info) return Natural is
   begin
      return Info.Registries;
   end Registry_Count;

   function Table_Count (Info : Manifest_Info) return Natural is
   begin
      return Info.Tables;
   end Table_Count;

end Shaping.Internal.OpenType_Manifests;
