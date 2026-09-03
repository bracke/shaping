with Shaping.Errors;

package body Shaping.Internal.Unicode_Manifests
  with SPARK_Mode
is

   function Contains
     (Source : String;
      Needle : String) return Boolean;

   function Count_Files (Source : String) return Natural;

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

   function Count_Files (Source : String) return Natural is
      Count : Natural := 0;
      At_Line_Start : Boolean := True;
   begin
      for Index in Source'Range loop
         if At_Line_Start
           and then Index + 3 <= Source'Last
           and then Source (Index .. Index + 3) = "  - "
         then
            if Count < Max_Files then
               Count := Count + 1;
            else
               Count := Max_Files + 1;
            end if;
         end if;

         At_Line_Start := Source (Index) = Character'Val (10);
      end loop;

      return Count;
   end Count_Files;

   function Validate
     (Source : not null access constant String;
      Info   : out Manifest_Info) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Validate_Checked (Source, Info, Status);
      return Status;
   end Validate;

   procedure Validate_Checked
     (Source : not null access constant String;
      Info   : out Manifest_Info;
      Status : out Results.Status)
   is
      Files : constant Natural := Count_Files (Source.all);
   begin
      Info := (Files => 0);

      if Files = 0 or else Files > Max_Files then
         Status := Results.Failure (Errors.Invalid_Text);
         return;
      end if;

      if not Contains (Source.all, "version: 17.0.0")
        or else not Contains (Source.all, "digest-provider: cryptolib")
        or else not Contains (Source.all, "normal-build-downloads: false")
        or else not Contains (Source.all, "upstream-files-modified-in-place: false")
        or else not Contains (Source.all, "standards-update-tooling: Ada")
      then
         Status := Results.Failure (Errors.Invalid_Text);
         return;
      end if;

      Info := (Files => Files);
      Status := Results.Success;
   end Validate_Checked;

   function File_Count (Info : Manifest_Info) return Natural is
   begin
      return Info.Files;
   end File_Count;

end Shaping.Internal.Unicode_Manifests;
