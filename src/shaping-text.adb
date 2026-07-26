package body Shaping.Text is

   function From_UTF_8 (Data : not null Byte_Array_Access) return Text_View is
   begin
      return (Data => Data);
   end From_UTF_8;

   function Byte_Length (Text : Text_View) return Byte_Count is
   begin
      return Byte_Count (Text.Data'Length);
   end Byte_Length;

end Shaping.Text;
