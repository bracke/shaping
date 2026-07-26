with Shaping.Results;

package Shaping.Internal.OpenType_Manifests is
   Max_Registries : constant Positive := 16;
   Max_Tables : constant Positive := 64;

   type Manifest_Info is private;

   --  Validate an OpenType source manifest.
   --  @param Source Manifest text.
   --  @param Info Parsed manifest summary returned on success.
   --  @return Success when required pinned fields and inventories are present.
   function Validate
     (Source : not null access constant String;
      Info   : out Manifest_Info) return Results.Status;

   --  Return the number of listed OpenType registries.
   --  @param Info Manifest summary to inspect.
   --  @return Registry count.
   function Registry_Count (Info : Manifest_Info) return Natural;

   --  Return the number of listed initial schema tables.
   --  @param Info Manifest summary to inspect.
   --  @return Initial schema table count.
   function Table_Count (Info : Manifest_Info) return Natural;

private
   type Manifest_Info is record
      Registries : Natural := 0;
      Tables : Natural := 0;
   end record;
end Shaping.Internal.OpenType_Manifests;
