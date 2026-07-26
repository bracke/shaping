with Shaping.Errors;

package body Shaping.Text is

   function From_UTF_8 (Data : not null Byte_Array_Access) return Text_View is
   begin
      return (Data => Data);
   end From_UTF_8;

   function Byte_Length (Text : Text_View) return Byte_Count is
   begin
      return Byte_Count (Text.Data'Length);
   end Byte_Length;

   function Decode_UTF_8
     (Text   : Text_View;
      Output : in out Code_Point_Array;
      Count  : out Natural) return Results.Status
   is
      Index : Positive := Text.Data'First;
      Written : Natural := 0;

      function Has_Continuation (At_Index : Positive) return Boolean;

      function Continuation_Value (At_Index : Positive) return Code_Point;

      procedure Store
        (Value  : Code_Point;
         Status : out Results.Status);

      function Has_Continuation (At_Index : Positive) return Boolean is
      begin
         return At_Index in Text.Data'Range
           and then Text.Data (At_Index) in 16#80# .. 16#BF#;
      end Has_Continuation;

      function Continuation_Value (At_Index : Positive) return Code_Point is
      begin
         return Code_Point (Text.Data (At_Index) and 16#3F#);
      end Continuation_Value;

      procedure Store
        (Value  : Code_Point;
         Status : out Results.Status) is
      begin
         if Written = Output'Length then
            Count := 0;
            Status := Results.Failure (Errors.Capacity_Exceeded);
            return;
         end if;

         Written := Written + 1;
         Output (Output'First + Written - 1) := Value;
         Status := Results.Success;
      end Store;

      Status : Results.Status;
      Lead : Byte;
      Value : Code_Point;
   begin
      Count := 0;
      while Index <= Text.Data'Last loop
         Lead := Text.Data (Index);
         if Lead <= 16#7F# then
            Store (Code_Point (Lead), Status);
            if not Results.Is_Success (Status) then
               return Status;
            end if;
            Index := Index + 1;
         elsif Lead in 16#C2# .. 16#DF#
           and then Has_Continuation (Index + 1)
         then
            Value :=
              Code_Point (Lead and 16#1F#) * 2 ** 6
              + Continuation_Value (Index + 1);
            Store (Value, Status);
            if not Results.Is_Success (Status) then
               return Status;
            end if;
            Index := Index + 2;
         elsif Lead in 16#E0# .. 16#EF#
           and then Has_Continuation (Index + 1)
           and then Has_Continuation (Index + 2)
         then
            if (Lead = 16#E0# and then Text.Data (Index + 1) < 16#A0#)
              or else (Lead = 16#ED# and then Text.Data (Index + 1) >= 16#A0#)
            then
               Count := 0;
               return Results.Failure (Errors.Invalid_Text);
            end if;

            Value :=
              Code_Point (Lead and 16#0F#) * 2 ** 12
              + Continuation_Value (Index + 1) * 2 ** 6
              + Continuation_Value (Index + 2);
            Store (Value, Status);
            if not Results.Is_Success (Status) then
               return Status;
            end if;
            Index := Index + 3;
         elsif Lead in 16#F0# .. 16#F4#
           and then Has_Continuation (Index + 1)
           and then Has_Continuation (Index + 2)
           and then Has_Continuation (Index + 3)
         then
            if (Lead = 16#F0# and then Text.Data (Index + 1) < 16#90#)
              or else (Lead = 16#F4# and then Text.Data (Index + 1) > 16#8F#)
            then
               Count := 0;
               return Results.Failure (Errors.Invalid_Text);
            end if;

            Value :=
              Code_Point (Lead and 16#07#) * 2 ** 18
              + Continuation_Value (Index + 1) * 2 ** 12
              + Continuation_Value (Index + 2) * 2 ** 6
              + Continuation_Value (Index + 3);
            Store (Value, Status);
            if not Results.Is_Success (Status) then
               return Status;
            end if;
            Index := Index + 4;
         else
            Count := 0;
            return Results.Failure (Errors.Invalid_Text);
         end if;
      end loop;

      Count := Written;
      return Results.Success;
   end Decode_UTF_8;

end Shaping.Text;
