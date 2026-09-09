with Shaping.Results;

package Shaping.Text
  with Pure
is
   type Text_Encoding is (UTF_8, UTF_16, UTF_32, Code_Points);

   type Text_View is private;

   --  Create a UTF-8 text view over immutable caller-owned bytes.
   --  @param Data UTF-8 bytes.
   --  @return Text view. Data must outlive the view.
   function From_UTF_8 (Data : not null Byte_Array_Access) return Text_View;

   --  Create a UTF-16 text view over immutable caller-owned code units.
   --  @param Data UTF-16 code units.
   --  @return Text view. Data must outlive the view.
   function From_UTF_16
     (Data : not null UTF_16_Code_Unit_Array_Access) return Text_View;

   --  Create a UTF-32 text view over immutable caller-owned code units.
   --  @param Data UTF-32 code units.
   --  @return Text view. Data must outlive the view.
   function From_UTF_32
     (Data : not null UTF_32_Code_Unit_Array_Access) return Text_View;

   --  Create a scalar text view over immutable caller-owned scalars and clusters.
   --  @param Data Unicode scalar values.
   --  @param Clusters Caller-owned source cluster IDs.
   --  @return Text view. Data and Clusters must outlive the view.
   function From_Code_Points
     (Data     : not null Code_Point_Array_Access;
      Clusters : not null Cluster_ID_Array_Access) return Text_View;

   --  Return a text view with an explicit decoded item range.
   --  @param Text Text view to copy.
   --  @param First_Source One-based first decoded source item.
   --  @param Last_Source One-based last decoded source item.
   --  @param Result Updated text view when successful.
   --  @return Success or invalid-argument failure for invalid ranges.
   function With_Item_Range
     (Text         : Text_View;
      First_Source : Source_Index;
      Last_Source  : Source_Index;
      Result       : out Text_View) return Results.Status;

   --  Return whether a text view has an explicit decoded item range.
   --  @param Text Text view to inspect.
   --  @return True when an item range is present.
   function Has_Item_Range (Text : Text_View) return Boolean;

   --  Return the first item in the explicit decoded item range.
   --  @param Text Text view to inspect.
   --  @return First item, or zero when no range is present.
   function Item_First (Text : Text_View) return Source_Index;

   --  Return the last item in the explicit decoded item range.
   --  @param Text Text view to inspect.
   --  @return Last item, or zero when no range is present.
   function Item_Last (Text : Text_View) return Source_Index;

   --  Return a text view with an explicit decoded surrounding context range.
   --  @param Text Text view to copy.
   --  @param First_Source One-based first decoded context item.
   --  @param Last_Source One-based last decoded context item.
   --  @param Result Updated text view when successful.
   --  @return Success or invalid-argument failure for invalid ranges.
   function With_Context_Range
     (Text         : Text_View;
      First_Source : Source_Index;
      Last_Source  : Source_Index;
      Result       : out Text_View) return Results.Status;

   --  Return whether a text view has an explicit surrounding context range.
   --  @param Text Text view to inspect.
   --  @return True when a context range is present.
   function Has_Context_Range (Text : Text_View) return Boolean;

   --  Return the first item in the explicit decoded context range.
   --  @param Text Text view to inspect.
   --  @return First context item, or zero when no range is present.
   function Context_First (Text : Text_View) return Source_Index;

   --  Return the last item in the explicit decoded context range.
   --  @param Text Text view to inspect.
   --  @return Last context item, or zero when no range is present.
   function Context_Last (Text : Text_View) return Source_Index;

   --  Return the encoding used by a text view.
   --  @param Text Text view.
   --  @return Text encoding.
   function Encoding (Text : Text_View) return Text_Encoding;

   --  Return the canonical locale-neutral image for a text encoding.
   --  @param Encoding Text encoding to image.
   --  @return Stable text-encoding name.
   function Image (Encoding : Text_Encoding) return String;

   --  Return the number of source bytes in a text view.
   --  @param Text Text view.
   --  @return Byte count.
   function Byte_Length (Text : Text_View) return Byte_Count;

   --  Return whether caller-owned scalar and cluster arrays can be paired.
   --  @param Data Unicode scalar values.
   --  @param Clusters Caller-owned source cluster IDs.
   --  @return True when both arrays expose the same number of entries.
   function Scalar_Cluster_Lengths_Match
     (Data     : Code_Point_Array;
      Clusters : Cluster_ID_Array) return Boolean
      with SPARK_Mode;

   --  Return whether explicit decoded item-range bounds are structurally valid.
   --  @param First_Source One-based first decoded item.
   --  @param Last_Source One-based last decoded item.
   --  @return True when the bounds are nonzero and ordered.
   function Valid_Range_Bounds
     (First_Source : Source_Index;
      Last_Source  : Source_Index) return Boolean
      with SPARK_Mode;

   --  Return whether explicit item-range bounds fit a decoded item count.
   --  @param First_Source One-based first decoded item.
   --  @param Last_Source One-based last decoded item.
   --  @param Decoded_Count Number of decoded source items.
   --  @return True when bounds are structurally valid and within count.
   function Range_Fits_Decoded_Count
     (First_Source  : Source_Index;
      Last_Source   : Source_Index;
      Decoded_Count : Natural) return Boolean
      with SPARK_Mode;

   --  Return whether a context range contains an item range.
   --  @param Item_First One-based first decoded item.
   --  @param Item_Last One-based last decoded item.
   --  @param Context_First One-based first context item.
   --  @param Context_Last One-based last context item.
   --  @return True when both ranges are valid and context contains item bounds.
   function Context_Contains_Item_Range
     (Item_First    : Source_Index;
      Item_Last     : Source_Index;
      Context_First : Source_Index;
      Context_Last  : Source_Index) return Boolean
      with SPARK_Mode;

   --  Decode UTF-8 bytes through a SPARK-compatible checked profile.
   --  @param Data UTF-8 bytes.
   --  @param Output Caller-owned scalar output storage.
   --  @param Count Number of decoded scalar values on success.
   --  @param Status Success or a structured invalid-text/capacity failure.
   procedure Decode_UTF_8_Checked
     (Data   : Byte_Array;
      Output : in out Code_Point_Array;
      Count  : out Natural;
      Status : out Results.Status)
      with SPARK_Mode;

   --  Decode UTF-16 code units through a SPARK-compatible checked profile.
   --  @param Data UTF-16 code units.
   --  @param Output Caller-owned scalar output storage.
   --  @param Count Number of decoded scalar values on success.
   --  @param Status Success or a structured invalid-text/capacity failure.
   procedure Decode_UTF_16_Checked
     (Data   : UTF_16_Code_Unit_Array;
      Output : in out Code_Point_Array;
      Count  : out Natural;
      Status : out Results.Status)
      with SPARK_Mode;

   --  Decode UTF-32 code units through a SPARK-compatible checked profile.
   --  @param Data UTF-32 code units.
   --  @param Output Caller-owned scalar output storage.
   --  @param Count Number of decoded scalar values on success.
   --  @param Status Success or a structured invalid-text/capacity failure.
   procedure Decode_UTF_32_Checked
     (Data   : UTF_32_Code_Unit_Array;
      Output : in out Code_Point_Array;
      Count  : out Natural;
      Status : out Results.Status)
      with SPARK_Mode;

   --  Decode UTF-8 bytes, replacing malformed source units with U+FFFD.
   --  @param Data UTF-8 bytes.
   --  @param Output Caller-owned scalar output storage.
   --  @param Count Number of decoded scalar values on success.
   --  @param Status Success or capacity failure.
   procedure Decode_UTF_8_Replacing_Checked
     (Data   : Byte_Array;
      Output : in out Code_Point_Array;
      Count  : out Natural;
      Status : out Results.Status)
      with SPARK_Mode;

   --  Decode UTF-16 code units, replacing malformed surrogates with U+FFFD.
   --  @param Data UTF-16 code units.
   --  @param Output Caller-owned scalar output storage.
   --  @param Count Number of decoded scalar values on success.
   --  @param Status Success or capacity failure.
   procedure Decode_UTF_16_Replacing_Checked
     (Data   : UTF_16_Code_Unit_Array;
      Output : in out Code_Point_Array;
      Count  : out Natural;
      Status : out Results.Status)
      with SPARK_Mode;

   --  Decode UTF-32 code units, replacing invalid scalar values with U+FFFD.
   --  @param Data UTF-32 code units.
   --  @param Output Caller-owned scalar output storage.
   --  @param Count Number of decoded scalar values on success.
   --  @param Status Success or capacity failure.
   procedure Decode_UTF_32_Replacing_Checked
     (Data   : UTF_32_Code_Unit_Array;
      Output : in out Code_Point_Array;
      Count  : out Natural;
      Status : out Results.Status)
      with SPARK_Mode;

   --  Decode UTF-8 into caller-owned scalar storage.
   --  @param Text UTF-8 text view.
   --  @param Output Caller-owned scalar output storage.
   --  @param Count Number of decoded scalar values on success.
   --  @return Success or a structured invalid-text/capacity failure.
   function Decode_UTF_8
     (Text   : Text_View;
      Output : in out Code_Point_Array;
      Count  : out Natural) return Results.Status;

   --  Decode UTF-16 into caller-owned scalar storage.
   --  @param Text UTF-16 text view.
   --  @param Output Caller-owned scalar output storage.
   --  @param Count Number of decoded scalar values on success.
   --  @return Success or a structured invalid-text/capacity failure.
   function Decode_UTF_16
     (Text   : Text_View;
      Output : in out Code_Point_Array;
      Count  : out Natural) return Results.Status;

   --  Decode UTF-32 into caller-owned scalar storage.
   --  @param Text UTF-32 text view.
   --  @param Output Caller-owned scalar output storage.
   --  @param Count Number of decoded scalar values on success.
   --  @return Success or a structured invalid-text/capacity failure.
   function Decode_UTF_32
     (Text   : Text_View;
      Output : in out Code_Point_Array;
      Count  : out Natural) return Results.Status;

   --  Decode any supported text view into caller-owned scalar and cluster storage.
   --  @param Text Text view.
   --  @param Output Caller-owned scalar output storage.
   --  @param Clusters Caller-owned cluster output storage.
   --  @param Count Number of decoded scalar values on success.
   --  @return Success or a structured invalid-text/capacity failure.
   function Decode
     (Text     : Text_View;
      Output   : in out Code_Point_Array;
      Clusters : in out Cluster_ID_Array;
      Count    : out Natural) return Results.Status;

   --  Decode any supported text view, replacing malformed text with U+FFFD.
   --  @param Text Text view.
   --  @param Output Caller-owned scalar output storage.
   --  @param Clusters Caller-owned cluster output storage.
   --  @param Count Number of decoded scalar values on success.
   --  @return Success or a structured capacity/argument failure.
   function Decode_Replacing_Invalid
     (Text     : Text_View;
      Output   : in out Code_Point_Array;
      Clusters : in out Cluster_ID_Array;
      Count    : out Natural) return Results.Status;

private
   type Text_View (Kind : Text_Encoding := UTF_8) is record
      Has_Range : Boolean := False;
      Range_First : Source_Index := 0;
      Range_Last : Source_Index := 0;
      Has_Context : Boolean := False;
      Context_Range_First : Source_Index := 0;
      Context_Range_Last : Source_Index := 0;
      case Kind is
         when UTF_8 =>
            UTF_8_Data : Byte_Array_Access;
         when UTF_16 =>
            UTF_16_Data : UTF_16_Code_Unit_Array_Access;
         when UTF_32 =>
            UTF_32_Data : UTF_32_Code_Unit_Array_Access;
         when Code_Points =>
            Scalar_Data : Code_Point_Array_Access;
            Scalar_Clusters : Cluster_ID_Array_Access;
      end case;
   end record;
end Shaping.Text;
