with Shaping.Generated.Unicode_Data;
with Shaping.Errors;

package body Shaping.Unicode
  with SPARK_Mode
is
   use type Interfaces.Unsigned_32;

   S_Base : constant Interfaces.Unsigned_32 := 16#AC00#;
   L_Base : constant Interfaces.Unsigned_32 := 16#1100#;
   V_Base : constant Interfaces.Unsigned_32 := 16#1161#;
   T_Base : constant Interfaces.Unsigned_32 := 16#11A7#;
   L_Count : constant Interfaces.Unsigned_32 := 19;
   V_Count : constant Interfaces.Unsigned_32 := 21;
   T_Count : constant Interfaces.Unsigned_32 := 28;
   N_Count : constant Interfaces.Unsigned_32 := V_Count * T_Count;
   S_Count : constant Interfaces.Unsigned_32 := L_Count * N_Count;

   function Required_Decomposition_Length (Value : Code_Point) return Natural;

   function Is_Valid_Scalar (Value : Interfaces.Unsigned_32) return Boolean is
   begin
      return Value <= 16#10_FFFF#
        and then not (Value in 16#D800# .. 16#DFFF#);
   end Is_Valid_Scalar;

   function Category_Of (Value : Code_Point) return General_Category_Kind is
   begin
      return Shaping.Generated.Unicode_Data.Category_Of (Value);
   end Category_Of;

   function Canonical_Combining_Class (Value : Code_Point) return Natural is
   begin
      return Shaping.Generated.Unicode_Data.Canonical_Combining_Class (Value);
   end Canonical_Combining_Class;

   function Script_Of (Value : Code_Point) return Script_Property is
   begin
      return Shaping.Generated.Unicode_Data.Script_Of (Value);
   end Script_Of;

   function Joining_Type_Of (Value : Code_Point) return Joining_Type_Kind is
   begin
      return Shaping.Generated.Unicode_Data.Joining_Type_Of (Value);
   end Joining_Type_Of;

   function Joining_Group_Of (Value : Code_Point) return Joining_Group_Kind is
   begin
      return Shaping.Generated.Unicode_Data.Joining_Group_Of (Value);
   end Joining_Group_Of;

   function Vertical_Orientation_Of (Value : Code_Point) return Vertical_Orientation_Kind is
   begin
      return Shaping.Generated.Unicode_Data.Vertical_Orientation_Of (Value);
   end Vertical_Orientation_Of;

   function Image (Kind : General_Category_Kind) return String is
   begin
      case Kind is
         when Other_Category =>
            return "other";
         when Uppercase_Letter =>
            return "uppercase-letter";
         when Lowercase_Letter =>
            return "lowercase-letter";
         when Other_Letter =>
            return "other-letter";
         when Nonspacing_Mark =>
            return "nonspacing-mark";
         when Decimal_Number =>
            return "decimal-number";
         when Space_Separator =>
            return "space-separator";
         when Format =>
            return "format";
      end case;
   end Image;

   function Image (Script : Script_Property) return String is
   begin
      case Script is
         when Unknown_Script_Property =>
            return "unknown";
         when Common =>
            return "common";
         when Inherited =>
            return "inherited";
         when Latin =>
            return "latin";
         when Greek =>
            return "greek";
         when Cyrillic =>
            return "cyrillic";
         when Hebrew =>
            return "hebrew";
         when Arabic =>
            return "arabic";
         when Devanagari =>
            return "devanagari";
         when Bengali =>
            return "bengali";
         when Thai =>
            return "thai";
         when Lao =>
            return "lao";
         when Tibetan =>
            return "tibetan";
         when Hangul =>
            return "hangul";
      end case;
   end Image;

   function Image (Kind : Joining_Type_Kind) return String is
   begin
      case Kind is
         when Non_Joining =>
            return "non-joining";
         when Right_Joining =>
            return "right-joining";
         when Left_Joining =>
            return "left-joining";
         when Dual_Joining =>
            return "dual-joining";
         when Join_Causing =>
            return "join-causing";
         when Transparent_Joining =>
            return "transparent";
      end case;
   end Image;

   function Image (Kind : Joining_Group_Kind) return String is
   begin
      case Kind is
         when No_Joining_Group =>
            return "none";
         when Alef_Group =>
            return "alef";
         when Beh_Group =>
            return "beh";
         when Dal_Group =>
            return "dal";
         when Heh_Group =>
            return "heh";
         when Lam_Group =>
            return "lam";
         when Reh_Group =>
            return "reh";
         when Yeh_Group =>
            return "yeh";
      end case;
   end Image;

   function Image (Kind : Vertical_Orientation_Kind) return String is
   begin
      case Kind is
         when Upright =>
            return "upright";
         when Rotated =>
            return "rotated";
         when Transformed_Upright =>
            return "transformed-upright";
         when Transformed_Rotated =>
            return "transformed-rotated";
      end case;
   end Image;

   function Is_Default_Ignorable (Value : Code_Point) return Boolean is
   begin
      return Shaping.Generated.Unicode_Data.Is_Default_Ignorable (Value);
   end Is_Default_Ignorable;

   function Is_Variation_Selector (Value : Code_Point) return Boolean is
   begin
      return Shaping.Generated.Unicode_Data.Is_Variation_Selector (Value);
   end Is_Variation_Selector;

   function Is_Noncharacter (Value : Code_Point) return Boolean is
   begin
      return Shaping.Generated.Unicode_Data.Is_Noncharacter (Value);
   end Is_Noncharacter;

   function Is_Normalization_Starter (Value : Code_Point) return Boolean is
   begin
      return Canonical_Combining_Class (Value) = 0;
   end Is_Normalization_Starter;

   function Required_Decomposition_Length (Value : Code_Point) return Natural is
      Scalar : constant Interfaces.Unsigned_32 := Interfaces.Unsigned_32 (Value);
   begin
      if Decomposition_Length (Value) > 0 then
         return Decomposition_Length (Value);
      elsif Is_Hangul_Syllable (Value) then
         if (Scalar - S_Base) mod T_Count = 0 then
            return 2;
         else
            return 3;
         end if;
      else
         return 1;
      end if;
   end Required_Decomposition_Length;

   procedure Reorder_Canonical (Text : in out Code_Point_Array) is
      Index : Positive;
      Previous_Class : Natural;
      Current_Class : Natural;
      Item : Code_Point;
   begin
      if Text'Length < 2 then
         return;
      end if;

      for Pass in 1 .. Text'Length loop
         pragma Unreferenced (Pass);
         Index := Text'First + 1;
         while Index <= Text'Last loop
            Previous_Class := Canonical_Combining_Class (Text (Index - 1));
            Current_Class := Canonical_Combining_Class (Text (Index));

            if Current_Class /= 0
              and then Previous_Class > Current_Class
            then
               Item := Text (Index - 1);
               Text (Index - 1) := Text (Index);
               Text (Index) := Item;
            end if;

            Index := Index + 1;
         end loop;
      end loop;
   end Reorder_Canonical;

   function Decomposition_Length (Value : Code_Point) return Natural is
   begin
      return Shaping.Generated.Unicode_Data.Decomposition_Length (Value);
   end Decomposition_Length;

   function Decomposition_Code
     (Value : Code_Point;
      Index : Positive) return Code_Point
   is
   begin
      return Shaping.Generated.Unicode_Data.Decomposition_Code (Value, Index);
   end Decomposition_Code;

   procedure Decompose_Canonical_Checked
     (Value    : Code_Point;
      Output   : in out Code_Point_Array;
      Written  : out Natural;
      Required : out Natural;
      Status   : out Results.Status)
   is
      First : Code_Point;
      Second : Code_Point;
      Third : Code_Point;
   begin
      Written := 0;
      Required := Required_Decomposition_Length (Value);

      if Output'Length < Required then
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      if Is_Hangul_Syllable (Value) then
         Decompose_Hangul (Value, First, Second, Third, Written);
         Output (Output'First) := First;
         Output (Output'First + 1) := Second;
         if Written = 3 then
            Output (Output'First + 2) := Third;
         end if;
      elsif Decomposition_Length (Value) > 0 then
         Written := Decomposition_Length (Value);
         for Index in 1 .. Written loop
            Output (Output'First + Index - 1) := Decomposition_Code (Value, Index);
         end loop;
      else
         Written := 1;
         Output (Output'First) := Value;
      end if;

      Status := Results.Success;
   end Decompose_Canonical_Checked;

   function Decompose_Canonical
     (Value    : Code_Point;
      Output   : in out Code_Point_Array;
      Written  : out Natural;
      Required : out Natural) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Decompose_Canonical_Checked (Value, Output, Written, Required, Status);
      return Status;
   end Decompose_Canonical;

   procedure Decompose_Canonical_Run_Checked
     (Input    : Code_Point_Array;
      Output   : in out Code_Point_Array;
      Written  : out Natural;
      Required : out Natural;
      Status   : out Results.Status)
   is
      Local_Buffer : Code_Point_Array (1 .. 3) := [others => 0];
      Local_Written : Natural;
      Local_Required : Natural;
      Cursor : Natural;
   begin
      Written := 0;
      Required := 0;

      for Index in Input'Range loop
         Required := Required + Required_Decomposition_Length (Input (Index));
      end loop;

      if Output'Length < Required then
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Cursor := Output'First;
      for Index in Input'Range loop
         Decompose_Canonical_Checked
             (Input (Index),
              Local_Buffer,
              Local_Written,
              Local_Required,
              Status);
         pragma Assert (Local_Required >= Local_Written);
         if not Results.Is_Success (Status) then
            Written := 0;
            return;
         end if;

         for Item in 1 .. Local_Written loop
            Output (Cursor) := Local_Buffer (Item);
            Cursor := Cursor + 1;
         end loop;
      end loop;

      Written := Required;
      if Written > 1 then
         Reorder_Canonical (Output (Output'First .. Output'First + Written - 1));
      end if;

      Status := Results.Success;
   end Decompose_Canonical_Run_Checked;

   function Decompose_Canonical_Run
     (Input    : Code_Point_Array;
      Output   : in out Code_Point_Array;
      Written  : out Natural;
      Required : out Natural) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Decompose_Canonical_Run_Checked (Input, Output, Written, Required, Status);
      return Status;
   end Decompose_Canonical_Run;

   procedure Compose_Checked
     (First    : Code_Point;
      Second   : Code_Point;
      Composed : out Code_Point;
      Found    : out Boolean)
   is
   begin
      Shaping.Generated.Unicode_Data.Compose_Checked
        (First, Second, Composed, Found);
      if Found then
         return;
      end if;

      Compose_Hangul_Checked (First, Second, Composed, Found);
   end Compose_Checked;

   function Compose
     (First    : Code_Point;
      Second   : Code_Point;
      Composed : out Code_Point) return Boolean
      with SPARK_Mode => Off
   is
      Found : Boolean;
   begin
      Compose_Checked (First, Second, Composed, Found);
      return Found;
   end Compose;

   procedure Compose_Canonical_Run_Checked
     (Input    : Code_Point_Array;
      Output   : in out Code_Point_Array;
      Written  : out Natural;
      Required : out Natural;
      Status   : out Results.Status)
   is
      Starter : Natural := 0;
      Last_Class : Natural := 0;
      Current_Class : Natural;
      Composed : Code_Point := 0;
      Cursor : Natural;
      Remove_At : Natural;
      Found : Boolean;
   begin
      Written := 0;
      Required := Input'Length;

      if Output'Length < Required then
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      Cursor := Output'First;
      for Index in Input'Range loop
         Output (Cursor) := Input (Index);
         Cursor := Cursor + 1;
      end loop;

      Written := Input'Length;
      if Written = 0 then
         Status := Results.Success;
         return;
      end if;

      Cursor := Output'First;
      while Cursor <= Output'First + Written - 1 loop
         Current_Class := Canonical_Combining_Class (Output (Cursor));
         Found := False;
         if Starter /= 0
           and then (Last_Class = 0 or else Last_Class < Current_Class)
         then
            Compose_Checked (Output (Starter), Output (Cursor), Composed, Found);
         end if;

         if Found then
            Output (Starter) := Composed;
            Remove_At := Cursor;
            while Remove_At < Output'First + Written - 1 loop
               Output (Remove_At) := Output (Remove_At + 1);
               Remove_At := Remove_At + 1;
            end loop;
            Written := Written - 1;
         else
            if Current_Class = 0 then
               Starter := Cursor;
            end if;

            Last_Class := Current_Class;
            Cursor := Cursor + 1;
         end if;
      end loop;

      Required := Written;
      Status := Results.Success;
   end Compose_Canonical_Run_Checked;

   function Compose_Canonical_Run
     (Input    : Code_Point_Array;
      Output   : in out Code_Point_Array;
      Written  : out Natural;
      Required : out Natural) return Results.Status
      with SPARK_Mode => Off
   is
      Status : Results.Status;
   begin
      Compose_Canonical_Run_Checked (Input, Output, Written, Required, Status);
      return Status;
   end Compose_Canonical_Run;

   function Is_Hangul_Syllable (Value : Code_Point) return Boolean is
      Scalar : constant Interfaces.Unsigned_32 := Interfaces.Unsigned_32 (Value);
   begin
      return Scalar in S_Base .. S_Base + S_Count - 1;
   end Is_Hangul_Syllable;

   procedure Decompose_Hangul
     (Value  : Code_Point;
      First  : out Code_Point;
      Second : out Code_Point;
      Third  : out Code_Point;
      Length : out Natural)
   is
      Scalar : constant Interfaces.Unsigned_32 := Interfaces.Unsigned_32 (Value);
      S_Index : Interfaces.Unsigned_32;
      L_Index : Interfaces.Unsigned_32;
      V_Index : Interfaces.Unsigned_32;
      T_Index : Interfaces.Unsigned_32;
   begin
      First := Value;
      Second := 0;
      Third := 0;
      Length := 1;

      if not Is_Hangul_Syllable (Value) then
         return;
      end if;

      S_Index := Scalar - S_Base;
      L_Index := S_Index / N_Count;
      V_Index := (S_Index mod N_Count) / T_Count;
      T_Index := S_Index mod T_Count;

      First := Code_Point (L_Base + L_Index);
      Second := Code_Point (V_Base + V_Index);
      if T_Index = 0 then
         Length := 2;
      else
         Third := Code_Point (T_Base + T_Index);
         Length := 3;
      end if;
   end Decompose_Hangul;

   procedure Compose_Hangul_Checked
     (First    : Code_Point;
      Second   : Code_Point;
      Composed : out Code_Point;
      Found    : out Boolean)
   is
      Left : constant Interfaces.Unsigned_32 := Interfaces.Unsigned_32 (First);
      Right : constant Interfaces.Unsigned_32 := Interfaces.Unsigned_32 (Second);
      L_Index : Interfaces.Unsigned_32;
      V_Index : Interfaces.Unsigned_32;
      S_Index : Interfaces.Unsigned_32;
      T_Index : Interfaces.Unsigned_32;
   begin
      Composed := 0;
      Found := False;

      if Left in L_Base .. L_Base + L_Count - 1
        and then Right in V_Base .. V_Base + V_Count - 1
      then
         L_Index := Left - L_Base;
         V_Index := Right - V_Base;
         Composed := Code_Point (S_Base + (L_Index * V_Count + V_Index) * T_Count);
         Found := True;
      elsif Left in S_Base .. S_Base + S_Count - 1
        and then (Left - S_Base) mod T_Count = 0
        and then Right in T_Base + 1 .. T_Base + T_Count - 1
      then
         S_Index := Left - S_Base;
         T_Index := Right - T_Base;
         Composed := Code_Point (S_Base + S_Index + T_Index);
         Found := True;
      end if;
   end Compose_Hangul_Checked;

   function Compose_Hangul
     (First    : Code_Point;
      Second   : Code_Point;
      Composed : out Code_Point) return Boolean
      with SPARK_Mode => Off
   is
      Found : Boolean;
   begin
      Compose_Hangul_Checked (First, Second, Composed, Found);
      return Found;
   end Compose_Hangul;

end Shaping.Unicode;
