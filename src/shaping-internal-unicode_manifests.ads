with Shaping.Results;

package Shaping.Internal.Unicode_Manifests
  with SPARK_Mode
is
   Max_Files : constant Positive := 32;

   type Manifest_Info is private;

   --  Validate a Unicode source manifest.
   --  @param Source Manifest text.
   --  @param Info Parsed manifest summary returned on success.
   --  @return Success when required pinned fields and file inventory are present.
   function Validate
     (Source : not null access constant String;
      Info   : out Manifest_Info) return Results.Status
      with SPARK_Mode => Off;

   procedure Validate_Checked
     (Source : not null access constant String;
      Info   : out Manifest_Info;
      Status : out Results.Status);

   --  Return the number of listed source files.
   --  @param Info Manifest summary to inspect.
   --  @return Listed source-file count.
   function File_Count (Info : Manifest_Info) return Natural;

private
   type Manifest_Info is record
      Files : Natural range 0 .. Max_Files := 0;
   end record;
end Shaping.Internal.Unicode_Manifests;
