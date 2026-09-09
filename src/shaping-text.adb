with Shaping.Errors;

package body Shaping.Text is
   function Decode_UTF_8_Replacing
     (Text   : Text_View;
      Output : in out Code_Point_Array;
      Count  : out Natural) return Results.Status;

   function Decode_UTF_16_Replacing
     (Text   : Text_View;
      Output : in out Code_Point_Array;
      Count  : out Natural) return Results.Status;

   function Decode_UTF_32_Replacing
     (Text   : Text_View;
      Output : in out Code_Point_Array;
      Count  : out Natural) return Results.Status;

   function Decode_Common
     (Text     : Text_View;
      Output   : in out Code_Point_Array;
      Clusters : in out Cluster_ID_Array;
      Count    : out Natural;
      Replace_Invalid : Boolean) return Results.Status;

   function From_UTF_8 (Data : not null Byte_Array_Access) return Text_View is
   begin
      return
        (Kind => UTF_8,
         Has_Range => False,
         Range_First => 0,
         Range_Last => 0,
         Has_Context => False,
         Context_Range_First => 0,
         Context_Range_Last => 0,
         UTF_8_Data => Data);
   end From_UTF_8;

   function From_UTF_16
     (Data : not null UTF_16_Code_Unit_Array_Access) return Text_View is
   begin
      return
        (Kind => UTF_16,
         Has_Range => False,
         Range_First => 0,
         Range_Last => 0,
         Has_Context => False,
         Context_Range_First => 0,
         Context_Range_Last => 0,
         UTF_16_Data => Data);
   end From_UTF_16;

   function From_UTF_32
     (Data : not null UTF_32_Code_Unit_Array_Access) return Text_View is
   begin
      return
        (Kind => UTF_32,
         Has_Range => False,
         Range_First => 0,
         Range_Last => 0,
         Has_Context => False,
         Context_Range_First => 0,
         Context_Range_Last => 0,
         UTF_32_Data => Data);
   end From_UTF_32;

   function From_Code_Points
     (Data     : not null Code_Point_Array_Access;
      Clusters : not null Cluster_ID_Array_Access) return Text_View is
   begin
      return
        (Kind => Code_Points,
         Has_Range => False,
         Range_First => 0,
         Range_Last => 0,
         Has_Context => False,
         Context_Range_First => 0,
         Context_Range_Last => 0,
         Scalar_Data => Data,
         Scalar_Clusters => Clusters);
   end From_Code_Points;

   function With_Item_Range
     (Text         : Text_View;
      First_Source : Source_Index;
      Last_Source  : Source_Index;
      Result       : out Text_View) return Results.Status
   is
   begin
      Result := Text;
      if not Valid_Range_Bounds (First_Source, Last_Source) then
         Result := Text;
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Result.Has_Range := True;
      Result.Range_First := First_Source;
      Result.Range_Last := Last_Source;
      if Result.Has_Context
        and then
          (Result.Context_Range_First > First_Source
           or else Result.Context_Range_Last < Last_Source)
      then
         Result := Text;
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      return Results.Success;
   end With_Item_Range;

   function Has_Item_Range (Text : Text_View) return Boolean is
   begin
      return Text.Has_Range;
   end Has_Item_Range;

   function Item_First (Text : Text_View) return Source_Index is
   begin
      if not Text.Has_Range then
         return 0;
      end if;

      return Text.Range_First;
   end Item_First;

   function Item_Last (Text : Text_View) return Source_Index is
   begin
      if not Text.Has_Range then
         return 0;
      end if;

      return Text.Range_Last;
   end Item_Last;

   function With_Context_Range
     (Text         : Text_View;
      First_Source : Source_Index;
      Last_Source  : Source_Index;
      Result       : out Text_View) return Results.Status
   is
   begin
      Result := Text;
      if not Valid_Range_Bounds (First_Source, Last_Source) then
         Result := Text;
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      if Text.Has_Range
        and then not Context_Contains_Item_Range
          (Item_First => Text.Range_First,
           Item_Last => Text.Range_Last,
           Context_First => First_Source,
           Context_Last => Last_Source)
      then
         Result := Text;
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Result.Has_Context := True;
      Result.Context_Range_First := First_Source;
      Result.Context_Range_Last := Last_Source;
      return Results.Success;
   end With_Context_Range;

   function Has_Context_Range (Text : Text_View) return Boolean is
   begin
      return Text.Has_Context;
   end Has_Context_Range;

   function Context_First (Text : Text_View) return Source_Index is
   begin
      if not Text.Has_Context then
         return 0;
      end if;

      return Text.Context_Range_First;
   end Context_First;

   function Context_Last (Text : Text_View) return Source_Index is
   begin
      if not Text.Has_Context then
         return 0;
      end if;

      return Text.Context_Range_Last;
   end Context_Last;

   function Encoding (Text : Text_View) return Text_Encoding is
   begin
      return Text.Kind;
   end Encoding;

   function Image (Encoding : Text_Encoding) return String is
   begin
      case Encoding is
         when UTF_8 =>
            return "UTF-8";
         when UTF_16 =>
            return "UTF-16";
         when UTF_32 =>
            return "UTF-32";
         when Code_Points =>
            return "code-points";
      end case;
   end Image;

   function Byte_Length (Text : Text_View) return Byte_Count is
   begin
      case Text.Kind is
         when UTF_8 =>
            return Byte_Count (Text.UTF_8_Data'Length);
         when UTF_16 =>
            if Text.UTF_16_Data'Length > Natural (Byte_Count'Last / 2) then
               return Byte_Count'Last;
            end if;

            return Byte_Count (Text.UTF_16_Data'Length * 2);
         when UTF_32 =>
            if Text.UTF_32_Data'Length > Natural (Byte_Count'Last / 4) then
               return Byte_Count'Last;
            end if;

            return Byte_Count (Text.UTF_32_Data'Length * 4);
         when Code_Points =>
            if Text.Scalar_Data'Length > Natural (Byte_Count'Last / 4) then
               return Byte_Count'Last;
            end if;

            return Byte_Count (Text.Scalar_Data'Length * 4);
      end case;
   end Byte_Length;

   function Scalar_Cluster_Lengths_Match
     (Data     : Code_Point_Array;
      Clusters : Cluster_ID_Array) return Boolean
      with SPARK_Mode
   is
   begin
      return Data'Length = Clusters'Length;
   end Scalar_Cluster_Lengths_Match;

   function Valid_Range_Bounds
     (First_Source : Source_Index;
      Last_Source  : Source_Index) return Boolean
      with SPARK_Mode
   is
   begin
      return First_Source /= 0 and then First_Source <= Last_Source;
   end Valid_Range_Bounds;

   function Range_Fits_Decoded_Count
     (First_Source  : Source_Index;
      Last_Source   : Source_Index;
      Decoded_Count : Natural) return Boolean
      with SPARK_Mode
   is
   begin
      return Valid_Range_Bounds (First_Source, Last_Source)
        and then Last_Source <= Source_Index (Decoded_Count);
   end Range_Fits_Decoded_Count;

   function Context_Contains_Item_Range
     (Item_First    : Source_Index;
      Item_Last     : Source_Index;
      Context_First : Source_Index;
      Context_Last  : Source_Index) return Boolean
      with SPARK_Mode
   is
   begin
      return Valid_Range_Bounds (Item_First, Item_Last)
        and then Valid_Range_Bounds (Context_First, Context_Last)
        and then Context_First <= Item_First
        and then Context_Last >= Item_Last;
   end Context_Contains_Item_Range;

   procedure Decode_UTF_8_Checked
     (Data   : Byte_Array;
      Output : in out Code_Point_Array;
      Count  : out Natural;
      Status : out Results.Status)
      with SPARK_Mode
   is
      Cursor : Natural;
      Last : constant Natural := Natural (Data'Last);
      Written : Natural := 0;

      function Has_Continuation (At_Index : Natural) return Boolean is
        (At_Index >= Natural (Data'First)
         and then At_Index <= Last
         and then Data (Positive (At_Index)) in 16#80# .. 16#BF#);

      function Continuation_Value (At_Index : Natural) return Code_Point is
        (Code_Point (Data (Positive (At_Index)) and 16#3F#));

      procedure Store
        (Value  : Code_Point;
         Store_Status : out Results.Status);

      procedure Store
        (Value  : Code_Point;
         Store_Status : out Results.Status)
      is
      begin
         if Written = Output'Length then
            Count := 0;
            Store_Status := Results.Failure (Errors.Capacity_Exceeded);
            return;
         end if;

         Written := Written + 1;
         Output (Output'First + Written - 1) := Value;
         Store_Status := Results.Success;
      end Store;

      Lead : Byte;
      Value : Code_Point;
   begin
      Count := 0;
      Status := Results.Success;
      if Data'Length = 0 then
         return;
      end if;

      Cursor := Natural (Data'First);
      while Cursor <= Last loop
         pragma Loop_Variant (Increases => Cursor);
         Lead := Data (Positive (Cursor));
         if Lead <= 16#7F# then
            Store (Code_Point (Lead), Status);
            if not Results.Is_Success (Status) then
               return;
            end if;
            Cursor := Cursor + 1;
         elsif Lead in 16#C2# .. 16#DF#
           and then Has_Continuation (Cursor + 1)
         then
            Value :=
              Code_Point (Lead and 16#1F#) * 2 ** 6
              + Continuation_Value (Cursor + 1);
            Store (Value, Status);
            if not Results.Is_Success (Status) then
               return;
            end if;
            Cursor := Cursor + 2;
         elsif Lead in 16#E0# .. 16#EF#
           and then Has_Continuation (Cursor + 1)
           and then Has_Continuation (Cursor + 2)
         then
            if (Lead = 16#E0# and then Data (Positive (Cursor + 1)) < 16#A0#)
              or else (Lead = 16#ED# and then Data (Positive (Cursor + 1)) >= 16#A0#)
            then
               Count := 0;
               Status := Results.Failure (Errors.Invalid_Text);
               return;
            end if;

            Value :=
              Code_Point (Lead and 16#0F#) * 2 ** 12
              + Continuation_Value (Cursor + 1) * 2 ** 6
              + Continuation_Value (Cursor + 2);
            Store (Value, Status);
            if not Results.Is_Success (Status) then
               return;
            end if;
            Cursor := Cursor + 3;
         elsif Lead in 16#F0# .. 16#F4#
           and then Has_Continuation (Cursor + 1)
           and then Has_Continuation (Cursor + 2)
           and then Has_Continuation (Cursor + 3)
         then
            if (Lead = 16#F0# and then Data (Positive (Cursor + 1)) < 16#90#)
              or else (Lead = 16#F4# and then Data (Positive (Cursor + 1)) > 16#8F#)
            then
               Count := 0;
               Status := Results.Failure (Errors.Invalid_Text);
               return;
            end if;

            Value :=
              Code_Point (Lead and 16#07#) * 2 ** 18
              + Continuation_Value (Cursor + 1) * 2 ** 12
              + Continuation_Value (Cursor + 2) * 2 ** 6
              + Continuation_Value (Cursor + 3);
            Store (Value, Status);
            if not Results.Is_Success (Status) then
               return;
            end if;
            Cursor := Cursor + 4;
         else
            Count := 0;
            Status := Results.Failure (Errors.Invalid_Text);
            return;
         end if;
      end loop;

      Count := Written;
   end Decode_UTF_8_Checked;

   procedure Decode_UTF_16_Checked
     (Data   : UTF_16_Code_Unit_Array;
      Output : in out Code_Point_Array;
      Count  : out Natural;
      Status : out Results.Status)
      with SPARK_Mode
   is
      Required : Natural := 0;
      Cursor : Natural;
      Last : constant Natural := Natural (Data'Last);

      function Is_High_Surrogate (Unit : UTF_16_Code_Unit) return Boolean is
        (Unit in 16#D800# .. 16#DBFF#);

      function Is_Low_Surrogate (Unit : UTF_16_Code_Unit) return Boolean is
        (Unit in 16#DC00# .. 16#DFFF#);

      function Scalar_From_Pair
        (High : UTF_16_Code_Unit;
         Low  : UTF_16_Code_Unit) return Code_Point is
        (16#1_0000#
         + Code_Point (High - 16#D800#) * 2 ** 10
         + Code_Point (Low - 16#DC00#));
   begin
      Count := 0;
      Status := Results.Success;
      if Data'Length = 0 then
         return;
      end if;

      Cursor := Natural (Data'First);
      while Cursor <= Last loop
         pragma Loop_Variant (Increases => Cursor);
         if Is_High_Surrogate (Data (Positive (Cursor))) then
            if Cursor = Last
              or else not Is_Low_Surrogate (Data (Positive (Cursor + 1)))
            then
               Status := Results.Failure (Errors.Invalid_Text);
               return;
            end if;

            Cursor := Cursor + 2;
         elsif Is_Low_Surrogate (Data (Positive (Cursor))) then
            Status := Results.Failure (Errors.Invalid_Text);
            return;
         else
            Cursor := Cursor + 1;
         end if;

         Required := Required + 1;
      end loop;

      if Required > Output'Length then
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Cursor := Natural (Data'First);
      while Cursor <= Last loop
         pragma Loop_Variant (Increases => Cursor);
         Count := Count + 1;
         if Is_High_Surrogate (Data (Positive (Cursor))) then
            Output (Output'First + Count - 1) :=
              Scalar_From_Pair
                (High => Data (Positive (Cursor)),
                 Low  => Data (Positive (Cursor + 1)));
            Cursor := Cursor + 2;
         else
            Output (Output'First + Count - 1) :=
              Code_Point (Data (Positive (Cursor)));
            Cursor := Cursor + 1;
         end if;
      end loop;
   end Decode_UTF_16_Checked;

   procedure Decode_UTF_32_Checked
     (Data   : UTF_32_Code_Unit_Array;
      Output : in out Code_Point_Array;
      Count  : out Natural;
      Status : out Results.Status)
      with SPARK_Mode
   is
      Unit : UTF_32_Code_Unit;
   begin
      Count := 0;
      Status := Results.Success;
      if Data'Length > Output'Length then
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      for Index in Data'Range loop
         Unit := Data (Index);
         if Unit > 16#10_FFFF#
           or else Unit in 16#D800# .. 16#DFFF#
         then
            Count := 0;
            Status := Results.Failure (Errors.Invalid_Text);
            return;
         end if;
      end loop;

      for Index in Data'Range loop
         Count := Count + 1;
         Output (Output'First + Count - 1) := Code_Point (Data (Index));
      end loop;
   end Decode_UTF_32_Checked;

   procedure Decode_UTF_8_Replacing_Checked
     (Data   : Byte_Array;
      Output : in out Code_Point_Array;
      Count  : out Natural;
      Status : out Results.Status)
      with SPARK_Mode
   is
      Replacement : constant Code_Point := 16#FFFD#;
      Cursor : Natural;
      Last : constant Natural := Natural (Data'Last);
      Written : Natural := 0;

      function Has_Continuation (At_Index : Natural) return Boolean is
        (At_Index >= Natural (Data'First)
         and then At_Index <= Last
         and then Data (Positive (At_Index)) in 16#80# .. 16#BF#);

      function Continuation_Value (At_Index : Natural) return Code_Point is
        (Code_Point (Data (Positive (At_Index)) and 16#3F#));

      procedure Store
        (Value  : Code_Point;
         Store_Status : out Results.Status);

      procedure Store
        (Value  : Code_Point;
         Store_Status : out Results.Status)
      is
      begin
         if Written = Output'Length then
            Count := 0;
            Store_Status := Results.Failure (Errors.Capacity_Exceeded);
            return;
         end if;

         Written := Written + 1;
         Output (Output'First + Written - 1) := Value;
         Store_Status := Results.Success;
      end Store;

      Lead : Byte;
      Value : Code_Point;
   begin
      Count := 0;
      Status := Results.Success;
      if Data'Length = 0 then
         return;
      end if;

      Cursor := Natural (Data'First);
      while Cursor <= Last loop
         pragma Loop_Variant (Increases => Cursor);
         Lead := Data (Positive (Cursor));
         if Lead <= 16#7F# then
            Store (Code_Point (Lead), Status);
            Cursor := Cursor + 1;
         elsif Lead in 16#C2# .. 16#DF#
           and then Has_Continuation (Cursor + 1)
         then
            Value :=
              Code_Point (Lead and 16#1F#) * 2 ** 6
              + Continuation_Value (Cursor + 1);
            Store (Value, Status);
            Cursor := Cursor + 2;
         elsif Lead in 16#E0# .. 16#EF#
           and then Has_Continuation (Cursor + 1)
           and then Has_Continuation (Cursor + 2)
           and then not (Lead = 16#E0# and then Data (Positive (Cursor + 1)) < 16#A0#)
           and then not (Lead = 16#ED# and then Data (Positive (Cursor + 1)) >= 16#A0#)
         then
            Value :=
              Code_Point (Lead and 16#0F#) * 2 ** 12
              + Continuation_Value (Cursor + 1) * 2 ** 6
              + Continuation_Value (Cursor + 2);
            Store (Value, Status);
            Cursor := Cursor + 3;
         elsif Lead in 16#F0# .. 16#F4#
           and then Has_Continuation (Cursor + 1)
           and then Has_Continuation (Cursor + 2)
           and then Has_Continuation (Cursor + 3)
           and then not (Lead = 16#F0# and then Data (Positive (Cursor + 1)) < 16#90#)
           and then not (Lead = 16#F4# and then Data (Positive (Cursor + 1)) > 16#8F#)
         then
            Value :=
              Code_Point (Lead and 16#07#) * 2 ** 18
              + Continuation_Value (Cursor + 1) * 2 ** 12
              + Continuation_Value (Cursor + 2) * 2 ** 6
              + Continuation_Value (Cursor + 3);
            Store (Value, Status);
            Cursor := Cursor + 4;
         else
            Store (Replacement, Status);
            Cursor := Cursor + 1;
         end if;

         if not Results.Is_Success (Status) then
            return;
         end if;
      end loop;

      Count := Written;
   end Decode_UTF_8_Replacing_Checked;

   procedure Decode_UTF_16_Replacing_Checked
     (Data   : UTF_16_Code_Unit_Array;
      Output : in out Code_Point_Array;
      Count  : out Natural;
      Status : out Results.Status)
      with SPARK_Mode
   is
      Replacement : constant Code_Point := 16#FFFD#;
      Cursor : Natural;
      Last : constant Natural := Natural (Data'Last);

      function Is_High_Surrogate (Unit : UTF_16_Code_Unit) return Boolean is
        (Unit in 16#D800# .. 16#DBFF#);

      function Is_Low_Surrogate (Unit : UTF_16_Code_Unit) return Boolean is
        (Unit in 16#DC00# .. 16#DFFF#);

      function Scalar_From_Pair
        (High : UTF_16_Code_Unit;
         Low  : UTF_16_Code_Unit) return Code_Point is
        (16#1_0000#
         + Code_Point (High - 16#D800#) * 2 ** 10
         + Code_Point (Low - 16#DC00#));
   begin
      Count := 0;
      Status := Results.Success;
      if Data'Length = 0 then
         return;
      end if;

      Cursor := Natural (Data'First);
      while Cursor <= Last loop
         pragma Loop_Variant (Increases => Cursor);
         if Count = Output'Length then
            Count := 0;
            Status := Results.Failure (Errors.Capacity_Exceeded);
            return;
         end if;

         Count := Count + 1;
         if Is_High_Surrogate (Data (Positive (Cursor)))
           and then Cursor < Last
           and then Is_Low_Surrogate (Data (Positive (Cursor + 1)))
         then
            Output (Output'First + Count - 1) :=
              Scalar_From_Pair
                (High => Data (Positive (Cursor)),
                 Low  => Data (Positive (Cursor + 1)));
            Cursor := Cursor + 2;
         elsif Is_High_Surrogate (Data (Positive (Cursor)))
           or else Is_Low_Surrogate (Data (Positive (Cursor)))
         then
            Output (Output'First + Count - 1) := Replacement;
            Cursor := Cursor + 1;
         else
            Output (Output'First + Count - 1) :=
              Code_Point (Data (Positive (Cursor)));
            Cursor := Cursor + 1;
         end if;
      end loop;
   end Decode_UTF_16_Replacing_Checked;

   procedure Decode_UTF_32_Replacing_Checked
     (Data   : UTF_32_Code_Unit_Array;
      Output : in out Code_Point_Array;
      Count  : out Natural;
      Status : out Results.Status)
      with SPARK_Mode
   is
      Replacement : constant Code_Point := 16#FFFD#;
      Unit : UTF_32_Code_Unit;
   begin
      Count := 0;
      Status := Results.Success;
      if Data'Length > Output'Length then
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      for Index in Data'Range loop
         Count := Count + 1;
         Unit := Data (Index);
         if Unit > 16#10_FFFF#
           or else Unit in 16#D800# .. 16#DFFF#
         then
            Output (Output'First + Count - 1) := Replacement;
         else
            Output (Output'First + Count - 1) := Code_Point (Unit);
         end if;
      end loop;
   end Decode_UTF_32_Replacing_Checked;

   function Decode_UTF_8
     (Text   : Text_View;
      Output : in out Code_Point_Array;
      Count  : out Natural) return Results.Status
   is
      Status : Results.Status;
   begin
      Count := 0;
      if Text.Kind /= UTF_8 then
         return Results.Failure (Errors.Invalid_Text);
      end if;

      Decode_UTF_8_Checked (Text.UTF_8_Data.all, Output, Count, Status);
      return Status;
   end Decode_UTF_8;

   function Decode_UTF_16
     (Text   : Text_View;
      Output : in out Code_Point_Array;
      Count  : out Natural) return Results.Status
   is
      Status : Results.Status;
   begin
      Count := 0;
      if Text.Kind /= UTF_16 then
         return Results.Failure (Errors.Invalid_Text);
      end if;

      Decode_UTF_16_Checked (Text.UTF_16_Data.all, Output, Count, Status);
      return Status;
   end Decode_UTF_16;

   function Decode_UTF_32
     (Text   : Text_View;
      Output : in out Code_Point_Array;
      Count  : out Natural) return Results.Status
   is
      Status : Results.Status;
   begin
      Count := 0;
      if Text.Kind /= UTF_32 then
         return Results.Failure (Errors.Invalid_Text);
      end if;

      Decode_UTF_32_Checked (Text.UTF_32_Data.all, Output, Count, Status);
      return Status;
   end Decode_UTF_32;

   function Decode_UTF_8_Replacing
     (Text   : Text_View;
      Output : in out Code_Point_Array;
      Count  : out Natural) return Results.Status
   is
      Status : Results.Status;
   begin
      Count := 0;
      if Text.Kind /= UTF_8 then
         return Results.Failure (Errors.Invalid_Text);
      end if;

      Decode_UTF_8_Replacing_Checked (Text.UTF_8_Data.all, Output, Count, Status);
      return Status;
   end Decode_UTF_8_Replacing;

   function Decode_UTF_16_Replacing
     (Text   : Text_View;
      Output : in out Code_Point_Array;
      Count  : out Natural) return Results.Status
   is
      Status : Results.Status;
   begin
      Count := 0;
      if Text.Kind /= UTF_16 then
         return Results.Failure (Errors.Invalid_Text);
      end if;

      Decode_UTF_16_Replacing_Checked (Text.UTF_16_Data.all, Output, Count, Status);
      return Status;
   end Decode_UTF_16_Replacing;

   function Decode_UTF_32_Replacing
     (Text   : Text_View;
      Output : in out Code_Point_Array;
      Count  : out Natural) return Results.Status
   is
      Status : Results.Status;
   begin
      Count := 0;
      if Text.Kind /= UTF_32 then
         return Results.Failure (Errors.Invalid_Text);
      end if;

      Decode_UTF_32_Replacing_Checked (Text.UTF_32_Data.all, Output, Count, Status);
      return Status;
   end Decode_UTF_32_Replacing;

   function Decode_Common
     (Text     : Text_View;
      Output   : in out Code_Point_Array;
      Clusters : in out Cluster_ID_Array;
      Count    : out Natural;
      Replace_Invalid : Boolean) return Results.Status
   is
      Status : Results.Status;
      Full_Count : Natural;
      Selected_Count : Natural := 0;
      Uses_Caller_Clusters : Boolean := False;
   begin
      Count := 0;
      if Clusters'Length < Output'Length then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      case Text.Kind is
         when UTF_8 =>
            if Replace_Invalid then
               Status := Decode_UTF_8_Replacing (Text, Output, Count);
            else
               Status := Decode_UTF_8 (Text, Output, Count);
            end if;
         when UTF_16 =>
            if Replace_Invalid then
               Status := Decode_UTF_16_Replacing (Text, Output, Count);
            else
               Status := Decode_UTF_16 (Text, Output, Count);
            end if;
         when UTF_32 =>
            if Replace_Invalid then
               Status := Decode_UTF_32_Replacing (Text, Output, Count);
            else
               Status := Decode_UTF_32 (Text, Output, Count);
            end if;
         when Code_Points =>
            if not Scalar_Cluster_Lengths_Match
              (Text.Scalar_Data.all, Text.Scalar_Clusters.all)
            then
               return Results.Failure (Errors.Invalid_Argument);
            end if;

            if Text.Scalar_Data'Length > Output'Length then
               return Results.Failure (Errors.Capacity_Exceeded);
            end if;

            for Index in Text.Scalar_Data'Range loop
               Count := Count + 1;
               Output (Output'First + Count - 1) := Text.Scalar_Data (Index);
               Clusters (Clusters'First + Count - 1) :=
                 Text.Scalar_Clusters (Text.Scalar_Clusters'First + Count - 1);
            end loop;

            Uses_Caller_Clusters := True;
            Status := Results.Success;
      end case;

      if not Results.Is_Success (Status) then
         Count := 0;
         return Status;
      end if;

      if not Uses_Caller_Clusters then
         for Index in 1 .. Count loop
            Clusters (Clusters'First + Index - 1) := Cluster_ID (Index - 1);
         end loop;
      end if;

      if Text.Has_Range then
         if not Range_Fits_Decoded_Count
           (Text.Range_First, Text.Range_Last, Count)
         then
            Count := 0;
            return Results.Failure (Errors.Invalid_Argument);
         end if;

         Full_Count := Count;
         for Index in 1 .. Full_Count loop
            if Source_Index (Index) in Text.Range_First .. Text.Range_Last then
               Selected_Count := Selected_Count + 1;
               Output (Output'First + Selected_Count - 1) :=
                 Output (Output'First + Index - 1);
               Clusters (Clusters'First + Selected_Count - 1) :=
                 Clusters (Clusters'First + Index - 1);
            end if;
         end loop;

         Count := Selected_Count;
      end if;

      return Results.Success;
   end Decode_Common;

   function Decode
     (Text     : Text_View;
      Output   : in out Code_Point_Array;
      Clusters : in out Cluster_ID_Array;
      Count    : out Natural) return Results.Status
   is
   begin
      return Decode_Common (Text, Output, Clusters, Count, False);
   end Decode;

   function Decode_Replacing_Invalid
     (Text     : Text_View;
      Output   : in out Code_Point_Array;
      Clusters : in out Cluster_ID_Array;
      Count    : out Natural) return Results.Status
   is
   begin
      return Decode_Common (Text, Output, Clusters, Count, True);
   end Decode_Replacing_Invalid;

end Shaping.Text;
