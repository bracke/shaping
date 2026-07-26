private package Shaping.Faces.Storage is

   --  Release owned face byte storage and clear the access value.
   --  @param Data Owned byte storage to release.
   procedure Release (Data : in out Owned_Byte_Array_Access);

end Shaping.Faces.Storage;
