with Shaping.Results;

package Shaping.Text
  with Pure
is
   type Text_View is private;

   --  Create a UTF-8 text view over immutable caller-owned bytes.
   --  @param Data UTF-8 bytes.
   --  @return Text view. Data must outlive the view.
   function From_UTF_8 (Data : not null Byte_Array_Access) return Text_View;

   --  Return the number of source bytes in a text view.
   --  @param Text Text view.
   --  @return Byte count.
   function Byte_Length (Text : Text_View) return Byte_Count;

   --  Decode UTF-8 into caller-owned scalar storage.
   --  @param Text UTF-8 text view.
   --  @param Output Caller-owned scalar output storage.
   --  @param Count Number of decoded scalar values on success.
   --  @return Success or a structured invalid-text/capacity failure.
   function Decode_UTF_8
     (Text   : Text_View;
      Output : in out Code_Point_Array;
      Count  : out Natural) return Results.Status;

private
   type Text_View is record
      Data : Byte_Array_Access;
   end record;
end Shaping.Text;
