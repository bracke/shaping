with Ada.Strings.Fixed;
with Shaping.Errors;

package body Shaping.Internal.Unicode_Manifests is

   function Contains
     (Source : String;
      Needle : String) return Boolean;

   function Count_Files (Source : String) return Natural;

   function Contains
     (Source : String;
      Needle : String) return Boolean
   is
   begin
      return Ada.Strings.Fixed.Index (Source, Needle) /= 0;
   end Contains;

   function Count_Files (Source : String) return Natural is
      Count : Natural := 0;
      At_Line_Start : Boolean := True;
   begin
      for Index in Source'Range loop
         if At_Line_Start
           and then Index + 3 <= Source'Last
           and then Source (Index .. Index + 3) = "  - "
         then
            Count := Count + 1;
         end if;

         At_Line_Start := Source (Index) = Character'Val (10);
      end loop;

      return Count;
   end Count_Files;

   function Validate
     (Source : not null access constant String;
      Info   : out Manifest_Info) return Results.Status
   is
      Files : constant Natural := Count_Files (Source.all);
   begin
      Info := (Files => 0);

      if Files = 0 or else Files > Max_Files then
         return Results.Failure (Errors.Invalid_Text);
      end if;

      if not Contains (Source.all, "version: 17.0.0")
        or else not Contains (Source.all, "digest-provider: cryptolib")
        or else not Contains (Source.all, "normal-build-downloads: false")
        or else not Contains (Source.all, "upstream-files-modified-in-place: false")
        or else not Contains (Source.all, "standards-update-tooling: Ada")
      then
         return Results.Failure (Errors.Invalid_Text);
      end if;

      Info := (Files => Files);
      return Results.Success;
   end Validate;

   function File_Count (Info : Manifest_Info) return Natural is
   begin
      return Info.Files;
   end File_Count;

end Shaping.Internal.Unicode_Manifests;
