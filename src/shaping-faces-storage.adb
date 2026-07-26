with Ada.Unchecked_Deallocation;

package body Shaping.Faces.Storage is

   procedure Free is new Ada.Unchecked_Deallocation
     (Object => Byte_Array,
      Name   => Owned_Byte_Array_Access);

   procedure Release (Data : in out Owned_Byte_Array_Access) is
   begin
      if Data /= null then
         Free (Data);
      end if;
   end Release;

end Shaping.Faces.Storage;
