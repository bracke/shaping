with Shaping.Errors;
with Shaping.Generated.OpenType_Head;
with Shaping.Internal.Byte_Views;

package body Shaping.Fonts is
   use type Tags.Axis_Tag;

   Head_Tag : constant Tags.Table_Tag :=
     [1 => 16#68#, 2 => 16#65#, 3 => 16#61#, 4 => 16#64#];

   function Create (Source : Faces.Face) return Font is
   begin
      return
        (Source_Face => Source,
         X_Scale => 0,
         Y_Scale => 0,
         Variations => Empty_Variations,
         Instance => No_Named_Instance,
         Service => null);
   end Create;

   function Is_Valid (Item : Font) return Boolean is
   begin
      return Faces.Is_Valid (Item.Source_Face);
   end Is_Valid;

   function Source_Face (Item : Font) return Faces.Face is
   begin
      return Item.Source_Face;
   end Source_Face;

   function With_Scale
     (Item    : Font;
      X_Scale : Design_Units;
      Y_Scale : Design_Units) return Font
   is
   begin
      return
        (Source_Face => Item.Source_Face,
         X_Scale => X_Scale,
         Y_Scale => Y_Scale,
         Variations => Item.Variations,
         Instance => Item.Instance,
         Service => Item.Service);
   end With_Scale;

   function X_Scale (Item : Font) return Design_Units is
   begin
      return Item.X_Scale;
   end X_Scale;

   function Y_Scale (Item : Font) return Design_Units is
   begin
      return Item.Y_Scale;
   end Y_Scale;

   function Empty_Variations return Variation_Set
      with SPARK_Mode
   is
   begin
      return (Entries => [others => <>], Total => 0);
   end Empty_Variations;

   function Include
     (Item       : Variation_Set;
      Tag        : Tags.Axis_Tag;
      Coordinate : Variation_Coordinate;
      Result     : out Variation_Set) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Include_Checked (Item, Tag, Coordinate, Result, Status);
      return Status;
   end Include;

   procedure Include_Checked
     (Item       : Variation_Set;
      Tag        : Tags.Axis_Tag;
      Coordinate : Variation_Coordinate;
      Result     : out Variation_Set;
      Status     : out Results.Status)
      with SPARK_Mode
   is
   begin
      Result := Item;

      for Index in 1 .. Result.Total loop
         if Result.Entries (Index).Tag = Tag then
            Result.Entries (Index).Coordinate := Coordinate;
            Status := Results.Success;
            return;
         end if;
      end loop;

      if Result.Total = Max_Variation_Coordinates then
         Result := Empty_Variations;
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Result.Total := Result.Total + 1;
      Result.Entries (Result.Total) := (Tag => Tag, Coordinate => Coordinate);
      Status := Results.Success;
   end Include_Checked;

   function Variation_Count (Item : Variation_Set) return Natural
      with SPARK_Mode
   is
   begin
      return Item.Total;
   end Variation_Count;

   function Variation_Tag
     (Item  : Variation_Set;
      Index : Positive) return Tags.Axis_Tag
      with SPARK_Mode
   is
   begin
      if Index > Item.Total then
         return [others => 0];
      end if;

      return Item.Entries (Index).Tag;
   end Variation_Tag;

   function Variation_Coordinate_At
     (Item  : Variation_Set;
      Index : Positive) return Variation_Coordinate
      with SPARK_Mode
   is
   begin
      if Index > Item.Total then
         return 0;
      end if;

      return Item.Entries (Index).Coordinate;
   end Variation_Coordinate_At;

   function With_Variations
     (Item       : Font;
      Variations : Variation_Set) return Font
   is
   begin
      return
        (Source_Face => Item.Source_Face,
         X_Scale => Item.X_Scale,
         Y_Scale => Item.Y_Scale,
         Variations => Variations,
         Instance => Item.Instance,
         Service => Item.Service);
   end With_Variations;

   function With_Service
     (Item    : Font;
      Service : Font_Service_Access) return Font
   is
   begin
      return
        (Source_Face => Item.Source_Face,
         X_Scale => Item.X_Scale,
         Y_Scale => Item.Y_Scale,
         Variations => Item.Variations,
         Instance => Item.Instance,
         Service => Service);
   end With_Service;

   function Has_Custom_Service (Item : Font) return Boolean is
   begin
      return Item.Service /= null;
   end Has_Custom_Service;

   function Variation_Count (Item : Font) return Natural is
   begin
      return Item.Variations.Total;
   end Variation_Count;

   function Variation_Tag
     (Item  : Font;
      Index : Positive) return Tags.Axis_Tag
   is
   begin
      return Variation_Tag (Item.Variations, Index);
   end Variation_Tag;

   function Variation_Coordinate_At
     (Item  : Font;
      Index : Positive) return Variation_Coordinate
   is
   begin
      return Variation_Coordinate_At (Item.Variations, Index);
   end Variation_Coordinate_At;

   function With_Named_Instance
     (Item     : Font;
      Instance : Named_Instance_ID) return Font
   is
   begin
      return
        (Source_Face => Item.Source_Face,
         X_Scale => Item.X_Scale,
         Y_Scale => Item.Y_Scale,
         Variations => Item.Variations,
         Instance => Instance,
         Service => Item.Service);
   end With_Named_Instance;

   function Named_Instance (Item : Font) return Named_Instance_ID is
   begin
      return Item.Instance;
   end Named_Instance;

   function Has_Named_Instance (Item : Font) return Boolean is
   begin
      return Item.Instance /= No_Named_Instance;
   end Has_Named_Instance;

   function Units_Per_Em
     (Item  : Font;
      Units : out Natural) return Results.Status
   is
      Info : Faces.Table_Info;
      View : Faces.Table_View;
      Data : aliased Byte_Array := [1 .. 54 => 0];
      Table_View : Internal.Byte_Views.Byte_View;
      Head : Generated.OpenType_Head.Head_Table;
      Byte_Value : Byte;
      Status : Results.Status;
   begin
      Units := 0;

      if not Is_Valid (Item) then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Status := Faces.Find_Table (Item.Source_Face, 0, Head_Tag, Info);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Faces.Table_Data (Item.Source_Face, Info, View);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Faces.Byte_Length (View) < 54 then
         return Results.Failure (Errors.Malformed_Font);
      end if;

      for Index in Data'Range loop
         Status := Faces.Read_Byte (View, Table_Offset (Index - 1), Byte_Value);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         Data (Index) := Byte_Value;
      end loop;

      Table_View := Internal.Byte_Views.Borrow (Data'Unchecked_Access);
      Status := Generated.OpenType_Head.Read (Table_View, Head);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Units := Generated.OpenType_Head.Units_Per_Em (Head);
      return Results.Success;
   end Units_Per_Em;

   function Map_Nominal_Glyph
     (Item  : Font;
      Value : Code_Point;
      Glyph : out Glyph_ID) return Mapping_Status
   is
   begin
      Glyph := 0;

      if not Is_Valid (Item) then
         return Font_Invalid;
      end if;

      if Item.Service /= null then
         return Nominal_Glyph (Item.Service.all, Value, Glyph);
      end if;

      return Unsupported_Mapping;
   end Map_Nominal_Glyph;

end Shaping.Fonts;
