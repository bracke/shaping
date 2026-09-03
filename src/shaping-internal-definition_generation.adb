with Shaping.Errors;
with Shaping.Internal.Definition_Lexer;

package body Shaping.Internal.Definition_Generation is
   use type Definition_Lexer.Source_Position;

   type Visit_State is (Unvisited, Visiting, Visited);

   type Visit_State_Array is array (Positive range <>) of Visit_State;

   function Failure return Results.Status;

   function Field_Size (Kind : Table_Field_Kind) return Table_Length;

   function Find_Unit
     (Source : String;
      Units  : Definition_Semantics.Semantic_Unit_Array;
      Name   : Source_Span) return Natural;

   function Invalid_Model return Generation_Model;

   function Is_Zero (Span : Source_Span) return Boolean;

   function Lower_ASCII (Value : Character) return Character;

   function Same_Text
     (Source : String;
      Left   : Source_Span;
      Right  : Source_Span) return Boolean;

   function Text_Less
     (Source : String;
      Left   : Source_Span;
      Right  : Source_Span) return Boolean;

   function Visit
     (Source : String;
      Units  : Definition_Semantics.Semantic_Unit_Array;
      States : in out Visit_State_Array;
      Index  : Positive;
      Model  : in out Generation_Model) return Results.Status;

   function Zero_Span return Source_Span
      with SPARK_Mode;

   function Failure return Results.Status is
   begin
      return Results.Failure (Errors.Invalid_Text);
   end Failure;

   function Field_Size (Kind : Table_Field_Kind) return Table_Length is
   begin
      case Kind is
         when OpenType_Schemas.UInt16_Field | OpenType_Schemas.Int16_Field =>
            return 2;
         when OpenType_Schemas.UInt32_Field
            | OpenType_Schemas.Fixed_16_16_Field
            | OpenType_Schemas.Tag_Field =>
            return 4;
         when OpenType_Schemas.Long_Date_Time_Field =>
            return 8;
      end case;
   end Field_Size;

   function Find_Unit
     (Source : String;
      Units  : Definition_Semantics.Semantic_Unit_Array;
      Name   : Source_Span) return Natural
   is
   begin
      for Index in Units'Range loop
         if Same_Text
           (Source,
            Definition_Semantics.Unit_Name_Span (Units (Index)),
            Name)
         then
            return Index;
         end if;
      end loop;

      return 0;
   end Find_Unit;

   function Invalid_Model return Generation_Model is
   begin
      return
        (Units => [others => (Name => Zero_Span,
                              Stable_ID_Total => 0,
                              Category_Total => 0,
                              Range_Total => 0,
                              Table_Total => 0,
                              Stable_IDs =>
                                [others => (Target => Zero_Span,
                                            Value => Zero_Span)],
                              Categories =>
                                [others => (Target => Zero_Span,
                                            First_Value => 0,
                                            Last_Value => 0)],
                              Ranges =>
                                [others => (Target => Zero_Span,
                                            First_Value => 0,
                                            Last_Value => 0)],
                              Tables =>
                                [others => (Name => Zero_Span,
                                            Tag => 0,
                                            First_Field => 0,
                                            Field_Total => 0,
                                            Minimum => 0)],
                              Table_Fields =>
                                [others => (Name => Zero_Span,
                                            Kind => OpenType_Schemas.UInt16_Field,
                                            Offset => 0,
                                            Size => 0,
                                            Stable_ID => Zero_Span)],
                              Table_Field_Total => 0)],
         Unit_Total => 0);
   end Invalid_Model;

   function Is_Zero (Span : Source_Span) return Boolean is
   begin
      return Span.First = 0 or else Span.Last = 0;
   end Is_Zero;

   function Lower_ASCII (Value : Character) return Character is
   begin
      if Value in 'A' .. 'Z' then
         return Character'Val
           (Character'Pos (Value) - Character'Pos ('A') + Character'Pos ('a'));
      end if;

      return Value;
   end Lower_ASCII;

   function Same_Text
     (Source : String;
      Left   : Source_Span;
      Right  : Source_Span) return Boolean
   is
   begin
      return Definition_Lexer.Spans_Text_Equal (Source, Left, Right);
   end Same_Text;

   function Text_Less
     (Source : String;
      Left   : Source_Span;
      Right  : Source_Span) return Boolean
   is
      Left_Length : Natural;
      Right_Length : Natural;
      Shared_Length : Natural;
      Left_Char : Character;
      Right_Char : Character;
   begin
      if Is_Zero (Left)
        or else Is_Zero (Right)
        or else Natural (Left.First) < Source'First
        or else Natural (Left.Last) > Source'Last
        or else Natural (Right.First) < Source'First
        or else Natural (Right.Last) > Source'Last
      then
         return False;
      end if;

      Left_Length := Natural (Left.Last - Left.First + 1);
      Right_Length := Natural (Right.Last - Right.First + 1);
      Shared_Length := Natural'Min (Left_Length, Right_Length);

      for Offset in 0 .. Shared_Length - 1 loop
         Left_Char := Lower_ASCII (Source (Natural (Left.First) + Offset));
         Right_Char := Lower_ASCII (Source (Natural (Right.First) + Offset));

         if Left_Char < Right_Char then
            return True;
         elsif Left_Char > Right_Char then
            return False;
         end if;
      end loop;

      return Left_Length < Right_Length;
   end Text_Less;

   function Visit
     (Source : String;
      Units  : Definition_Semantics.Semantic_Unit_Array;
      States : in out Visit_State_Array;
      Index  : Positive;
      Model  : in out Generation_Model) return Results.Status
   is
      Dependency_Index : Natural;
      Dependency_Span : Source_Span;
      Next_Dependency : Natural;
      Plan_Index : Positive;
      Status : Results.Status;
   begin
      if States (Index) = Visiting then
         return Failure;
      elsif States (Index) = Visited then
         return Results.Success;
      end if;

      States (Index) := Visiting;

      for Dependency_Order in 1 .. Definition_Semantics.Dependency_Count (Units (Index)) loop
         Next_Dependency := 0;

         for Candidate in 1 .. Definition_Semantics.Dependency_Count (Units (Index)) loop
            Dependency_Span :=
              Definition_Semantics.Dependency_Span (Units (Index), Candidate);
            Dependency_Index := Find_Unit (Source, Units, Dependency_Span);

            if Dependency_Index = 0 then
               return Failure;
            end if;

            if States (Dependency_Index) /= Visited
              and then (Next_Dependency = 0
                        or else Text_Less
                          (Source,
                           Definition_Semantics.Unit_Name_Span (Units (Dependency_Index)),
                           Definition_Semantics.Unit_Name_Span (Units (Next_Dependency))))
            then
               Next_Dependency := Dependency_Index;
            end if;
         end loop;

         if Next_Dependency /= 0 then
            Status := Visit (Source, Units, States, Next_Dependency, Model);
            if not Results.Is_Success (Status) then
               return Status;
            end if;
         end if;
      end loop;

      States (Index) := Visited;
      Model.Unit_Total := Model.Unit_Total + 1;
      Plan_Index := Model.Unit_Total;
      Model.Units (Plan_Index) :=
        (Name => Definition_Semantics.Unit_Name_Span (Units (Index)),
         Stable_ID_Total => Definition_Semantics.Stable_ID_Count (Units (Index)),
         Category_Total => Definition_Semantics.Category_Count (Units (Index)),
         Range_Total => Definition_Semantics.Range_Count (Units (Index)),
         Table_Total => Definition_Semantics.Table_Count (Units (Index)),
         Stable_IDs => [others => (Target => Zero_Span,
                                   Value => Zero_Span)],
         Categories => [others => (Target => Zero_Span,
                                   First_Value => 0,
                                   Last_Value => 0)],
         Ranges => [others => (Target => Zero_Span,
                               First_Value => 0,
                               Last_Value => 0)],
         Tables => [others => (Name => Zero_Span,
                               Tag => 0,
                               First_Field => 0,
                               Field_Total => 0,
                               Minimum => 0)],
         Table_Fields => [others => (Name => Zero_Span,
                                     Kind => OpenType_Schemas.UInt16_Field,
                                     Offset => 0,
                                     Size => 0,
                                     Stable_ID => Zero_Span)],
         Table_Field_Total => 0);

      for Stable_ID_Index in 1 .. Model.Units (Plan_Index).Stable_ID_Total loop
         Model.Units (Plan_Index).Stable_IDs (Stable_ID_Index) :=
           (Target =>
              Definition_Semantics.Stable_ID_Target_Span
                (Units (Index), Stable_ID_Index),
            Value =>
              Definition_Semantics.Stable_ID_Value_Span
                (Units (Index), Stable_ID_Index));
      end loop;

      for Category_Index in 1 .. Model.Units (Plan_Index).Category_Total loop
         Model.Units (Plan_Index).Categories (Category_Index) :=
           (Target =>
              Definition_Semantics.Category_Target_Span (Units (Index), Category_Index),
            First_Value =>
              Definition_Semantics.Category_First_Value (Units (Index), Category_Index),
            Last_Value =>
              Definition_Semantics.Category_Last_Value (Units (Index), Category_Index));
      end loop;

      for Range_Index in 1 .. Model.Units (Plan_Index).Range_Total loop
         Model.Units (Plan_Index).Ranges (Range_Index) :=
           (Target =>
              Definition_Semantics.Range_Target_Span (Units (Index), Range_Index),
            First_Value =>
              Definition_Semantics.Range_First_Value (Units (Index), Range_Index),
            Last_Value =>
              Definition_Semantics.Range_Last_Value (Units (Index), Range_Index));
      end loop;

      for Table_Index in 1 .. Model.Units (Plan_Index).Table_Total loop
         Model.Units (Plan_Index).Tables (Table_Index) :=
           (Name =>
              Definition_Semantics.Table_Name_Span (Units (Index), Table_Index),
            Tag =>
              Definition_Semantics.Table_Tag_Value (Units (Index), Table_Index),
            First_Field => Model.Units (Plan_Index).Table_Field_Total + 1,
            Field_Total =>
              Definition_Semantics.Table_Field_Count (Units (Index), Table_Index),
            Minimum =>
              Definition_Semantics.Table_Minimum_Length (Units (Index), Table_Index));

         for Field_Index in 1 .. Model.Units (Plan_Index).Tables (Table_Index).Field_Total loop
            Model.Units (Plan_Index).Table_Field_Total :=
              Model.Units (Plan_Index).Table_Field_Total + 1;
            Model.Units (Plan_Index).Table_Fields
              (Model.Units (Plan_Index).Table_Field_Total) :=
              (Name =>
                 Definition_Semantics.Table_Field_Name_Span
                   (Units (Index), Table_Index, Field_Index),
               Kind =>
                 Definition_Semantics.Table_Field_Kind_Value
                   (Units (Index), Table_Index, Field_Index),
               Offset =>
                 Definition_Semantics.Table_Field_Offset_Value
                   (Units (Index), Table_Index, Field_Index),
               Size =>
                 Field_Size
                   (Definition_Semantics.Table_Field_Kind_Value
                      (Units (Index), Table_Index, Field_Index)),
               Stable_ID =>
                 Definition_Semantics.Table_Field_ID_Span
                   (Units (Index), Table_Index, Field_Index));
         end loop;
      end loop;

      return Results.Success;
   end Visit;

   function Zero_Span return Source_Span
      with SPARK_Mode
   is
   begin
      return (First => 0, Last => 0);
   end Zero_Span;

   function Lower
     (Source : not null access constant String;
      Units  : Definition_Semantics.Semantic_Unit_Array;
      Model  : out Generation_Model) return Results.Status
   is
      States : Visit_State_Array (Units'Range) := [others => Unvisited];
      Next_Unit : Natural;
      Status : Results.Status;
   begin
      Model := Invalid_Model;

      Status := Definition_Semantics.Validate_Dependency_Graph (Source, Units);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      for Order in 1 .. Units'Length loop
         Next_Unit := 0;

         for Candidate in Units'Range loop
            if States (Candidate) = Unvisited
              and then (Next_Unit = 0
                        or else Text_Less
                          (Source.all,
                           Definition_Semantics.Unit_Name_Span (Units (Candidate)),
                           Definition_Semantics.Unit_Name_Span (Units (Next_Unit))))
            then
               Next_Unit := Candidate;
            end if;
         end loop;

         if Next_Unit /= 0 then
            Status := Visit (Source.all, Units, States, Next_Unit, Model);
            if not Results.Is_Success (Status) then
               Model := Invalid_Model;
               return Status;
            end if;
         end if;
      end loop;

      return Results.Success;
   end Lower;

   function Unit_Count (Model : Generation_Model) return Natural
      with SPARK_Mode
   is
   begin
      return Model.Unit_Total;
   end Unit_Count;

   function Unit_Name_Span
     (Model : Generation_Model;
      Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Index > Model.Unit_Total then
         return Zero_Span;
      end if;

      return Model.Units (Index).Name;
   end Unit_Name_Span;

   function Stable_ID_Count
     (Model : Generation_Model;
      Index : Positive) return Natural
      with SPARK_Mode
   is
   begin
      if Index > Model.Unit_Total then
         return 0;
      end if;

      return Model.Units (Index).Stable_ID_Total;
   end Stable_ID_Count;

   function Stable_ID_Target_Span
     (Model           : Generation_Model;
      Unit_Index      : Positive;
      Stable_ID_Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Unit_Index > Model.Unit_Total
        or else Stable_ID_Index > Model.Units (Unit_Index).Stable_ID_Total
      then
         return Zero_Span;
      end if;

      return Model.Units (Unit_Index).Stable_IDs (Stable_ID_Index).Target;
   end Stable_ID_Target_Span;

   function Stable_ID_Value_Span
     (Model           : Generation_Model;
      Unit_Index      : Positive;
      Stable_ID_Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Unit_Index > Model.Unit_Total
        or else Stable_ID_Index > Model.Units (Unit_Index).Stable_ID_Total
      then
         return Zero_Span;
      end if;

      return Model.Units (Unit_Index).Stable_IDs (Stable_ID_Index).Value;
   end Stable_ID_Value_Span;

   function Category_Count
     (Model : Generation_Model;
      Index : Positive) return Natural
      with SPARK_Mode
   is
   begin
      if Index > Model.Unit_Total then
         return 0;
      end if;

      return Model.Units (Index).Category_Total;
   end Category_Count;

   function Category_Target_Span
     (Model          : Generation_Model;
      Unit_Index     : Positive;
      Category_Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Unit_Index > Model.Unit_Total
        or else Category_Index > Model.Units (Unit_Index).Category_Total
      then
         return Zero_Span;
      end if;

      return Model.Units (Unit_Index).Categories (Category_Index).Target;
   end Category_Target_Span;

   function Category_First_Value
     (Model          : Generation_Model;
      Unit_Index     : Positive;
      Category_Index : Positive) return Interfaces.Unsigned_32
      with SPARK_Mode
   is
   begin
      if Unit_Index > Model.Unit_Total
        or else Category_Index > Model.Units (Unit_Index).Category_Total
      then
         return 0;
      end if;

      return Model.Units (Unit_Index).Categories (Category_Index).First_Value;
   end Category_First_Value;

   function Category_Last_Value
     (Model          : Generation_Model;
      Unit_Index     : Positive;
      Category_Index : Positive) return Interfaces.Unsigned_32
      with SPARK_Mode
   is
   begin
      if Unit_Index > Model.Unit_Total
        or else Category_Index > Model.Units (Unit_Index).Category_Total
      then
         return 0;
      end if;

      return Model.Units (Unit_Index).Categories (Category_Index).Last_Value;
   end Category_Last_Value;

   function Range_Count
     (Model : Generation_Model;
      Index : Positive) return Natural
      with SPARK_Mode
   is
   begin
      if Index > Model.Unit_Total then
         return 0;
      end if;

      return Model.Units (Index).Range_Total;
   end Range_Count;

   function Range_Target_Span
     (Model       : Generation_Model;
      Unit_Index  : Positive;
      Range_Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Unit_Index > Model.Unit_Total
        or else Range_Index > Model.Units (Unit_Index).Range_Total
      then
         return Zero_Span;
      end if;

      return Model.Units (Unit_Index).Ranges (Range_Index).Target;
   end Range_Target_Span;

   function Range_First_Value
     (Model       : Generation_Model;
      Unit_Index  : Positive;
      Range_Index : Positive) return Interfaces.Unsigned_32
      with SPARK_Mode
   is
   begin
      if Unit_Index > Model.Unit_Total
        or else Range_Index > Model.Units (Unit_Index).Range_Total
      then
         return 0;
      end if;

      return Model.Units (Unit_Index).Ranges (Range_Index).First_Value;
   end Range_First_Value;

   function Range_Last_Value
     (Model       : Generation_Model;
      Unit_Index  : Positive;
      Range_Index : Positive) return Interfaces.Unsigned_32
      with SPARK_Mode
   is
   begin
      if Unit_Index > Model.Unit_Total
        or else Range_Index > Model.Units (Unit_Index).Range_Total
      then
         return 0;
      end if;

      return Model.Units (Unit_Index).Ranges (Range_Index).Last_Value;
   end Range_Last_Value;

   function Table_Count
     (Model : Generation_Model;
      Index : Positive) return Natural
      with SPARK_Mode
   is
   begin
      if Index > Model.Unit_Total then
         return 0;
      end if;

      return Model.Units (Index).Table_Total;
   end Table_Count;

   function Table_Name_Span
     (Model       : Generation_Model;
      Unit_Index  : Positive;
      Table_Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Unit_Index > Model.Unit_Total
        or else Table_Index > Model.Units (Unit_Index).Table_Total
      then
         return Zero_Span;
      end if;

      return Model.Units (Unit_Index).Tables (Table_Index).Name;
   end Table_Name_Span;

   function Table_Tag_Value
     (Model       : Generation_Model;
      Unit_Index  : Positive;
      Table_Index : Positive) return Table_Tag
      with SPARK_Mode
   is
   begin
      if Unit_Index > Model.Unit_Total
        or else Table_Index > Model.Units (Unit_Index).Table_Total
      then
         return 0;
      end if;

      return Model.Units (Unit_Index).Tables (Table_Index).Tag;
   end Table_Tag_Value;

   function Table_Minimum_Length
     (Model       : Generation_Model;
      Unit_Index  : Positive;
      Table_Index : Positive) return Table_Length
      with SPARK_Mode
   is
   begin
      if Unit_Index > Model.Unit_Total
        or else Table_Index > Model.Units (Unit_Index).Table_Total
      then
         return 0;
      end if;

      return Model.Units (Unit_Index).Tables (Table_Index).Minimum;
   end Table_Minimum_Length;

   function Table_Field_Count
     (Model       : Generation_Model;
      Unit_Index  : Positive;
      Table_Index : Positive) return Natural
      with SPARK_Mode
   is
   begin
      if Unit_Index > Model.Unit_Total
        or else Table_Index > Model.Units (Unit_Index).Table_Total
      then
         return 0;
      end if;

      return Model.Units (Unit_Index).Tables (Table_Index).Field_Total;
   end Table_Field_Count;

end Shaping.Internal.Definition_Generation;
