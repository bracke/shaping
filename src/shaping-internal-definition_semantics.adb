with Shaping.Errors;
with Shaping.Internal.Definition_Lexer;
with Shaping.Internal.Definition_Numbers;

package body Shaping.Internal.Definition_Semantics is
   use type Interfaces.Unsigned_32;
   use type Definition_Lexer.Source_Position;

   type Visit_State is (Unvisited, Visiting, Visited);

   type Visit_State_Array is array (Positive range <>) of Visit_State;

   function Failure return Results.Status;

   function Field_Size (Kind : Table_Field_Kind) return Table_Length;

   function Find_Unit
     (Source : String;
      Units  : Semantic_Unit_Array;
      Name   : Source_Span) return Natural;

   function Invalid_Unit return Semantic_Unit;

   function Is_Zero (Span : Source_Span) return Boolean;

   function Overlaps
     (Left  : Semantic_Table_Field;
      Right : Semantic_Table_Field) return Boolean;

   function Parse_Field_Kind
     (Source : String;
      Span   : Source_Span;
      Kind   : out Table_Field_Kind) return Results.Status;

   function Span_In_Source
     (Source : String;
      Span   : Source_Span) return Boolean;

   function Span_Text_Equals
     (Source : String;
      Span   : Source_Span;
      Text   : String) return Boolean;

   function Same_Text
     (Source : String;
      Left   : Source_Span;
      Right  : Source_Span) return Boolean;

   function Visit
     (Source : String;
      Units  : Semantic_Unit_Array;
      States : in out Visit_State_Array;
      Index  : Positive) return Results.Status;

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
      Units  : Semantic_Unit_Array;
      Name   : Source_Span) return Natural
   is
   begin
      for Index in Units'Range loop
         if Same_Text (Source, Units (Index).Name, Name) then
            return Index;
         end if;
      end loop;

      return 0;
   end Find_Unit;

   function Invalid_Unit return Semantic_Unit is
   begin
      return
        (Name => Zero_Span,
         Dependencies => [others => Zero_Span],
         Dependency_Total => 0,
         Stable_IDs =>
           [others => (Target => Zero_Span,
                       Value => Zero_Span)],
         Stable_ID_Total => 0,
         Ranges =>
           [others => (Target => Zero_Span,
                       First_Value => 0,
                       Last_Value => 0)],
         Range_Total => 0,
         Categories =>
           [others => (Target => Zero_Span,
                       First_Value => 0,
                       Last_Value => 0)],
         Category_Total => 0,
         Tables =>
           [others => (Name => Zero_Span,
                       Tag => 0,
                       First_Field => 0,
                       Field_Total => 0,
                       Minimum => 0)],
         Table_Total => 0,
         Table_Fields =>
           [others => (Name => Zero_Span,
                       Kind => OpenType_Schemas.UInt16_Field,
                       Offset => 0,
                       Size => 0,
                       Stable_ID => Zero_Span)],
         Table_Field_Total => 0);
   end Invalid_Unit;

   function Is_Zero (Span : Source_Span) return Boolean is
   begin
      return Span.First = 0 or else Span.Last = 0;
   end Is_Zero;

   function Overlaps
     (Left  : Semantic_Table_Field;
      Right : Semantic_Table_Field) return Boolean
   is
      Left_End : Table_Offset;
      Right_End : Table_Offset;
   begin
      if Left.Size = 0 or else Right.Size = 0 then
         return False;
      end if;

      Left_End := Left.Offset + Table_Offset (Left.Size) - 1;
      Right_End := Right.Offset + Table_Offset (Right.Size) - 1;
      return Left.Offset <= Right_End and then Right.Offset <= Left_End;
   end Overlaps;

   function Parse_Field_Kind
     (Source : String;
      Span   : Source_Span;
      Kind   : out Table_Field_Kind) return Results.Status
   is
   begin
      Kind := OpenType_Schemas.UInt16_Field;

      if not Span_In_Source (Source, Span) then
         return Failure;
      elsif Span_Text_Equals (Source, Span, "uint16")
      then
         Kind := OpenType_Schemas.UInt16_Field;
      elsif Span_Text_Equals (Source, Span, "int16")
      then
         Kind := OpenType_Schemas.Int16_Field;
      elsif Span_Text_Equals (Source, Span, "uint32")
      then
         Kind := OpenType_Schemas.UInt32_Field;
      elsif Span_Text_Equals (Source, Span, "fixed16_16")
      then
         Kind := OpenType_Schemas.Fixed_16_16_Field;
      elsif Span_Text_Equals (Source, Span, "longdatetime")
      then
         Kind := OpenType_Schemas.Long_Date_Time_Field;
      elsif Span_Text_Equals (Source, Span, "tag")
      then
         Kind := OpenType_Schemas.Tag_Field;
      else
         return Failure;
      end if;

      return Results.Success;
   end Parse_Field_Kind;

   function Span_In_Source
     (Source : String;
      Span   : Source_Span) return Boolean
   is
   begin
      if Is_Zero (Span) or else Span.Last < Span.First then
         return False;
      end if;

      return Natural (Span.First) >= Source'First
        and then Natural (Span.Last) <= Source'Last;
   end Span_In_Source;

   function Span_Text_Equals
     (Source : String;
      Span   : Source_Span;
      Text   : String) return Boolean
   is
      Source_Index : Natural;
      Source_Char : Character;
      Text_Char : Character;
   begin
      if not Span_In_Source (Source, Span)
        or else Natural (Span.Last - Span.First + 1) /= Text'Length
      then
         return False;
      end if;

      for Text_Index in Text'Range loop
         Source_Index := Natural (Span.First) + Text_Index - Text'First;
         Source_Char := Source (Source_Index);
         Text_Char := Text (Text_Index);

         if Source_Char in 'A' .. 'Z' then
            Source_Char := Character'Val (Character'Pos (Source_Char) + 32);
         end if;

         if Text_Char in 'A' .. 'Z' then
            Text_Char := Character'Val (Character'Pos (Text_Char) + 32);
         end if;

         if Source_Char /= Text_Char then
            return False;
         end if;
      end loop;

      return True;
   end Span_Text_Equals;

   function Same_Text
     (Source : String;
      Left   : Source_Span;
      Right  : Source_Span) return Boolean
   is
   begin
      if Is_Zero (Left) or else Is_Zero (Right) then
         return False;
      end if;

      if Natural (Left.First) < Source'First
        or else Natural (Left.Last) > Source'Last
        or else Natural (Right.First) < Source'First
        or else Natural (Right.Last) > Source'Last
      then
         return False;
      end if;

      return Definition_Lexer.Spans_Text_Equal (Source, Left, Right);
   end Same_Text;

   function Visit
     (Source : String;
      Units  : Semantic_Unit_Array;
      States : in out Visit_State_Array;
      Index  : Positive) return Results.Status
   is
      Dependency_Index : Natural;
      Status : Results.Status;
   begin
      if States (Index) = Visiting then
         return Failure;
      elsif States (Index) = Visited then
         return Results.Success;
      end if;

      States (Index) := Visiting;

      for Dependency in 1 .. Units (Index).Dependency_Total loop
         Dependency_Index :=
           Find_Unit (Source, Units, Units (Index).Dependencies (Dependency));
         if Dependency_Index = 0 then
            return Failure;
         end if;

         Status := Visit (Source, Units, States, Dependency_Index);
         if not Results.Is_Success (Status) then
            return Status;
         end if;
      end loop;

      States (Index) := Visited;
      return Results.Success;
   end Visit;

   function Zero_Span return Source_Span
      with SPARK_Mode
   is
   begin
      return (First => 0, Last => 0);
   end Zero_Span;

   function Validate_Unit
     (Source    : not null access constant String;
      Unit_Name : Source_Span;
      Parsed    : Definition_Parser.Parsed_Unit;
      Semantic  : out Semantic_Unit) return Results.Status
   is
      Dependency : Source_Span;
      Stable_ID_Target : Source_Span;
      Stable_ID : Source_Span;
      Category_Target : Source_Span;
      Range_Target : Source_Span;
      First_Span : Source_Span;
      Last_Span : Source_Span;
      Category_First : Interfaces.Unsigned_32;
      Category_Last : Interfaces.Unsigned_32;
      Range_First : Interfaces.Unsigned_32;
      Range_Last : Interfaces.Unsigned_32;
      Table_Name : Source_Span;
      Table_Tag_Span : Source_Span;
      Field_Name : Source_Span;
      Field_Kind_Span : Source_Span;
      Field_Offset_Span : Source_Span;
      Field_ID : Source_Span;
      Table_Tag_U32 : Interfaces.Unsigned_32;
      Field_Offset_U32 : Interfaces.Unsigned_32;
      Kind : Table_Field_Kind;
      Size : Table_Length;
      Minimum : Table_Length;
      First_Field : Natural;
      Candidate : Semantic_Table_Field;
      Status : Results.Status;
   begin
      Semantic := Invalid_Unit;

      if not Span_In_Source (Source.all, Unit_Name) then
         return Failure;
      end if;

      for Index in 1 .. Definition_Parser.Dependency_Count (Parsed) loop
         Dependency := Definition_Parser.Dependency_Span (Parsed, Index);
         if not Span_In_Source (Source.all, Dependency) then
            return Failure;
         end if;

         for Previous in 1 .. Semantic.Dependency_Total loop
            if Same_Text (Source.all, Semantic.Dependencies (Previous), Dependency) then
               Semantic := Invalid_Unit;
               return Failure;
            end if;
         end loop;

         Semantic.Dependency_Total := Semantic.Dependency_Total + 1;
         Semantic.Dependencies (Semantic.Dependency_Total) := Dependency;
      end loop;

      for Index in 1 .. Definition_Parser.Stable_ID_Count (Parsed) loop
         Stable_ID_Target := Definition_Parser.Stable_ID_Target_Span (Parsed, Index);
         Stable_ID := Definition_Parser.Stable_ID_Value_Span (Parsed, Index);
         if not Span_In_Source (Source.all, Stable_ID_Target)
           or else not Span_In_Source (Source.all, Stable_ID)
         then
            return Failure;
         end if;

         for Previous in 1 .. Semantic.Stable_ID_Total loop
            if Same_Text (Source.all, Semantic.Stable_IDs (Previous).Target, Stable_ID_Target)
              or else Same_Text (Source.all, Semantic.Stable_IDs (Previous).Value, Stable_ID)
            then
               Semantic := Invalid_Unit;
               return Failure;
            end if;
         end loop;

         Semantic.Stable_ID_Total := Semantic.Stable_ID_Total + 1;
         Semantic.Stable_IDs (Semantic.Stable_ID_Total) :=
           (Target => Stable_ID_Target,
            Value => Stable_ID);
      end loop;

      for Index in 1 .. Definition_Parser.Category_Count (Parsed) loop
         Category_Target := Definition_Parser.Category_Target_Span (Parsed, Index);
         if not Span_In_Source (Source.all, Category_Target) then
            return Failure;
         end if;

         for Previous in 1 .. Semantic.Category_Total loop
            if Same_Text
              (Source.all, Semantic.Categories (Previous).Target, Category_Target)
            then
               Semantic := Invalid_Unit;
               return Failure;
            end if;
         end loop;

         First_Span := Definition_Parser.Category_First_Span (Parsed, Index);
         Last_Span := Definition_Parser.Category_Last_Span (Parsed, Index);
         if not Span_In_Source (Source.all, First_Span)
           or else not Span_In_Source (Source.all, Last_Span)
         then
            Semantic := Invalid_Unit;
            return Failure;
         end if;

         Status :=
           Definition_Numbers.Parse_U32
             (Source.all
                (Natural (First_Span.First) .. Natural (First_Span.Last)),
              Category_First);
         if not Results.Is_Success (Status) then
            Semantic := Invalid_Unit;
            return Status;
         end if;

         Status :=
           Definition_Numbers.Parse_U32
             (Source.all
                (Natural (Last_Span.First) .. Natural (Last_Span.Last)),
              Category_Last);
         if not Results.Is_Success (Status) then
            Semantic := Invalid_Unit;
            return Status;
         end if;

         if Category_First > Category_Last then
            Semantic := Invalid_Unit;
            return Failure;
         end if;

         Semantic.Category_Total := Semantic.Category_Total + 1;
         Semantic.Categories (Semantic.Category_Total) :=
           (Target => Category_Target,
            First_Value => Category_First,
            Last_Value => Category_Last);
      end loop;

      for Index in 1 .. Definition_Parser.Range_Count (Parsed) loop
         Range_Target := Definition_Parser.Range_Target_Span (Parsed, Index);
         if not Span_In_Source (Source.all, Range_Target) then
            return Failure;
         end if;

         for Previous in 1 .. Semantic.Range_Total loop
            if Same_Text (Source.all, Semantic.Ranges (Previous).Target, Range_Target) then
               Semantic := Invalid_Unit;
               return Failure;
            end if;
         end loop;

         First_Span := Definition_Parser.Range_First_Span (Parsed, Index);
         Last_Span := Definition_Parser.Range_Last_Span (Parsed, Index);
         if not Span_In_Source (Source.all, First_Span)
           or else not Span_In_Source (Source.all, Last_Span)
         then
            Semantic := Invalid_Unit;
            return Failure;
         end if;

         Status :=
           Definition_Numbers.Parse_U32
             (Source.all
                (Natural (First_Span.First) .. Natural (First_Span.Last)),
              Range_First);
         if not Results.Is_Success (Status) then
            Semantic := Invalid_Unit;
            return Status;
         end if;

         Status :=
           Definition_Numbers.Parse_U32
             (Source.all
                (Natural (Last_Span.First) .. Natural (Last_Span.Last)),
              Range_Last);
         if not Results.Is_Success (Status) then
            Semantic := Invalid_Unit;
            return Status;
         end if;

         if Range_First > Range_Last then
            Semantic := Invalid_Unit;
            return Failure;
         end if;

         Semantic.Range_Total := Semantic.Range_Total + 1;
         Semantic.Ranges (Semantic.Range_Total) :=
           (Target => Range_Target,
            First_Value => Range_First,
            Last_Value => Range_Last);
      end loop;

      for Table_Index in 1 .. Definition_Parser.Table_Count (Parsed) loop
         Table_Name := Definition_Parser.Table_Name_Span (Parsed, Table_Index);
         Table_Tag_Span := Definition_Parser.Table_Tag_Span (Parsed, Table_Index);
         if not Span_In_Source (Source.all, Table_Name)
           or else not Span_In_Source (Source.all, Table_Tag_Span)
         then
            Semantic := Invalid_Unit;
            return Failure;
         end if;

         Status :=
           Definition_Numbers.Parse_U32
             (Source.all
                (Natural (Table_Tag_Span.First) .. Natural (Table_Tag_Span.Last)),
              Table_Tag_U32);
         if not Results.Is_Success (Status) or else Table_Tag_U32 = 0 then
            Semantic := Invalid_Unit;
            return Failure;
         end if;

         for Previous in 1 .. Semantic.Table_Total loop
            if Same_Text (Source.all, Semantic.Tables (Previous).Name, Table_Name)
              or else Semantic.Tables (Previous).Tag = Table_Tag (Table_Tag_U32)
            then
               Semantic := Invalid_Unit;
               return Failure;
            end if;
         end loop;

         if Definition_Parser.Table_Field_Count (Parsed, Table_Index) = 0 then
            Semantic := Invalid_Unit;
            return Failure;
         end if;

         First_Field := Semantic.Table_Field_Total + 1;
         Minimum := 0;

         for Field_Index in 1 .. Definition_Parser.Table_Field_Count (Parsed, Table_Index) loop
            Field_Name :=
              Definition_Parser.Table_Field_Name_Span (Parsed, Table_Index, Field_Index);
            Field_Kind_Span :=
              Definition_Parser.Table_Field_Kind_Span (Parsed, Table_Index, Field_Index);
            Field_Offset_Span :=
              Definition_Parser.Table_Field_Offset_Span (Parsed, Table_Index, Field_Index);
            Field_ID :=
              Definition_Parser.Table_Field_ID_Span (Parsed, Table_Index, Field_Index);

            if not Span_In_Source (Source.all, Field_Name)
              or else not Span_In_Source (Source.all, Field_Kind_Span)
              or else not Span_In_Source (Source.all, Field_Offset_Span)
              or else not Span_In_Source (Source.all, Field_ID)
            then
               Semantic := Invalid_Unit;
               return Failure;
            end if;

            Status := Parse_Field_Kind (Source.all, Field_Kind_Span, Kind);
            if not Results.Is_Success (Status) then
               Semantic := Invalid_Unit;
               return Status;
            end if;

            Status :=
              Definition_Numbers.Parse_U32
                (Source.all
                   (Natural (Field_Offset_Span.First) .. Natural (Field_Offset_Span.Last)),
                 Field_Offset_U32);
            if not Results.Is_Success (Status) then
               Semantic := Invalid_Unit;
               return Status;
            end if;

            Size := Field_Size (Kind);
            if Field_Offset_U32 > Interfaces.Unsigned_32'Last - Interfaces.Unsigned_32 (Size) then
               Semantic := Invalid_Unit;
               return Results.Failure (Errors.Arithmetic_Overflow);
            end if;

            Candidate :=
              (Name => Field_Name,
               Kind => Kind,
               Offset => Table_Offset (Field_Offset_U32),
               Size => Size,
               Stable_ID => Field_ID);

            if Semantic.Table_Field_Total >= Max_Table_Fields then
               Semantic := Invalid_Unit;
               return Results.Failure (Errors.Capacity_Exceeded);
            end if;

            if Semantic.Table_Field_Total >= First_Field then
               for Previous in First_Field .. Semantic.Table_Field_Total loop
                  if Same_Text (Source.all, Semantic.Table_Fields (Previous).Name, Field_Name)
                    or else Same_Text
                      (Source.all, Semantic.Table_Fields (Previous).Stable_ID, Field_ID)
                    or else Overlaps (Semantic.Table_Fields (Previous), Candidate)
                  then
                     Semantic := Invalid_Unit;
                     return Failure;
                  end if;
               end loop;
            end if;

            if Table_Length (Field_Offset_U32) + Size > Minimum then
               Minimum := Table_Length (Field_Offset_U32) + Size;
            end if;

            Semantic.Table_Field_Total := Semantic.Table_Field_Total + 1;
            Semantic.Table_Fields (Semantic.Table_Field_Total) := Candidate;
         end loop;

         Semantic.Table_Total := Semantic.Table_Total + 1;
         Semantic.Tables (Semantic.Table_Total) :=
           (Name => Table_Name,
            Tag => Table_Tag (Table_Tag_U32),
            First_Field => First_Field,
            Field_Total => Definition_Parser.Table_Field_Count (Parsed, Table_Index),
            Minimum => Minimum);
      end loop;

      Semantic.Name := Unit_Name;
      return Results.Success;
   end Validate_Unit;

   function Validate_Dependency_Graph
     (Source : not null access constant String;
      Units  : Semantic_Unit_Array) return Results.Status
   is
      States : Visit_State_Array (Units'Range) := [others => Unvisited];
      Status : Results.Status;
   begin
      if Units'Length = 0 or else Units'Length > Max_Units then
         return Failure;
      end if;

      for Index in Units'Range loop
         if Is_Zero (Units (Index).Name) then
            return Failure;
         end if;

         if Index > Units'First then
            for Previous in Units'First .. Index - 1 loop
               if Same_Text
                 (Source.all, Units (Previous).Name, Units (Index).Name)
               then
                  return Failure;
               end if;
            end loop;
         end if;
      end loop;

      for Index in Units'Range loop
         Status := Visit (Source.all, Units, States, Index);
         if not Results.Is_Success (Status) then
            return Status;
         end if;
      end loop;

      return Results.Success;
   end Validate_Dependency_Graph;

   function Empty_Unit return Semantic_Unit is
   begin
      return Invalid_Unit;
   end Empty_Unit;

   function Unit_Name_Span (Unit : Semantic_Unit) return Source_Span
      with SPARK_Mode
   is
   begin
      return Unit.Name;
   end Unit_Name_Span;

   function Dependency_Count (Unit : Semantic_Unit) return Natural
      with SPARK_Mode
   is
   begin
      return Unit.Dependency_Total;
   end Dependency_Count;

   function Dependency_Span
     (Unit  : Semantic_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Index > Unit.Dependency_Total then
         return Zero_Span;
      end if;

      return Unit.Dependencies (Index);
   end Dependency_Span;

   function Stable_ID_Count (Unit : Semantic_Unit) return Natural
      with SPARK_Mode
   is
   begin
      return Unit.Stable_ID_Total;
   end Stable_ID_Count;

   function Stable_ID_Target_Span
     (Unit  : Semantic_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Index > Unit.Stable_ID_Total then
         return Zero_Span;
      end if;

      return Unit.Stable_IDs (Index).Target;
   end Stable_ID_Target_Span;

   function Stable_ID_Value_Span
     (Unit  : Semantic_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Index > Unit.Stable_ID_Total then
         return Zero_Span;
      end if;

      return Unit.Stable_IDs (Index).Value;
   end Stable_ID_Value_Span;

   function Category_Count (Unit : Semantic_Unit) return Natural
      with SPARK_Mode
   is
   begin
      return Unit.Category_Total;
   end Category_Count;

   function Category_Target_Span
     (Unit  : Semantic_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Index > Unit.Category_Total then
         return Zero_Span;
      end if;

      return Unit.Categories (Index).Target;
   end Category_Target_Span;

   function Category_First_Value
     (Unit  : Semantic_Unit;
      Index : Positive) return Interfaces.Unsigned_32
      with SPARK_Mode
   is
   begin
      if Index > Unit.Category_Total then
         return 0;
      end if;

      return Unit.Categories (Index).First_Value;
   end Category_First_Value;

   function Category_Last_Value
     (Unit  : Semantic_Unit;
      Index : Positive) return Interfaces.Unsigned_32
      with SPARK_Mode
   is
   begin
      if Index > Unit.Category_Total then
         return 0;
      end if;

      return Unit.Categories (Index).Last_Value;
   end Category_Last_Value;

   function Range_Count (Unit : Semantic_Unit) return Natural
      with SPARK_Mode
   is
   begin
      return Unit.Range_Total;
   end Range_Count;

   function Range_Target_Span
     (Unit  : Semantic_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Index > Unit.Range_Total then
         return Zero_Span;
      end if;

      return Unit.Ranges (Index).Target;
   end Range_Target_Span;

   function Range_First_Value
     (Unit  : Semantic_Unit;
      Index : Positive) return Interfaces.Unsigned_32
      with SPARK_Mode
   is
   begin
      if Index > Unit.Range_Total then
         return 0;
      end if;

      return Unit.Ranges (Index).First_Value;
   end Range_First_Value;

   function Range_Last_Value
     (Unit  : Semantic_Unit;
      Index : Positive) return Interfaces.Unsigned_32
      with SPARK_Mode
   is
   begin
      if Index > Unit.Range_Total then
         return 0;
      end if;

      return Unit.Ranges (Index).Last_Value;
   end Range_Last_Value;

   function Table_Count (Unit : Semantic_Unit) return Natural
      with SPARK_Mode
   is
   begin
      return Unit.Table_Total;
   end Table_Count;

   function Table_Name_Span
     (Unit  : Semantic_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Index > Unit.Table_Total then
         return Zero_Span;
      end if;

      return Unit.Tables (Index).Name;
   end Table_Name_Span;

   function Table_Tag_Value
     (Unit  : Semantic_Unit;
      Index : Positive) return Table_Tag
      with SPARK_Mode
   is
   begin
      if Index > Unit.Table_Total then
         return 0;
      end if;

      return Unit.Tables (Index).Tag;
   end Table_Tag_Value;

   function Table_Minimum_Length
     (Unit  : Semantic_Unit;
      Index : Positive) return Table_Length
      with SPARK_Mode
   is
   begin
      if Index > Unit.Table_Total then
         return 0;
      end if;

      return Unit.Tables (Index).Minimum;
   end Table_Minimum_Length;

   function Table_Field_Count
     (Unit        : Semantic_Unit;
      Table_Index : Positive) return Natural
      with SPARK_Mode
   is
   begin
      if Table_Index > Unit.Table_Total then
         return 0;
      end if;

      return Unit.Tables (Table_Index).Field_Total;
   end Table_Field_Count;

   function Table_Field_Name_Span
     (Unit        : Semantic_Unit;
      Table_Index : Positive;
      Field_Index : Positive) return Source_Span
      with SPARK_Mode
   is
      Field : Natural;
   begin
      if Table_Index > Unit.Table_Total
        or else Field_Index > Unit.Tables (Table_Index).Field_Total
      then
         return Zero_Span;
      end if;

      Field := Unit.Tables (Table_Index).First_Field + Field_Index - 1;
      return Unit.Table_Fields (Field).Name;
   end Table_Field_Name_Span;

   function Table_Field_Kind_Value
     (Unit        : Semantic_Unit;
      Table_Index : Positive;
      Field_Index : Positive) return Table_Field_Kind
      with SPARK_Mode
   is
      Field : Natural;
   begin
      if Table_Index > Unit.Table_Total
        or else Field_Index > Unit.Tables (Table_Index).Field_Total
      then
         return OpenType_Schemas.UInt16_Field;
      end if;

      Field := Unit.Tables (Table_Index).First_Field + Field_Index - 1;
      return Unit.Table_Fields (Field).Kind;
   end Table_Field_Kind_Value;

   function Table_Field_Offset_Value
     (Unit        : Semantic_Unit;
      Table_Index : Positive;
      Field_Index : Positive) return Table_Offset
      with SPARK_Mode
   is
      Field : Natural;
   begin
      if Table_Index > Unit.Table_Total
        or else Field_Index > Unit.Tables (Table_Index).Field_Total
      then
         return 0;
      end if;

      Field := Unit.Tables (Table_Index).First_Field + Field_Index - 1;
      return Unit.Table_Fields (Field).Offset;
   end Table_Field_Offset_Value;

   function Table_Field_ID_Span
     (Unit        : Semantic_Unit;
      Table_Index : Positive;
      Field_Index : Positive) return Source_Span
      with SPARK_Mode
   is
      Field : Natural;
   begin
      if Table_Index > Unit.Table_Total
        or else Field_Index > Unit.Tables (Table_Index).Field_Total
      then
         return Zero_Span;
      end if;

      Field := Unit.Tables (Table_Index).First_Field + Field_Index - 1;
      return Unit.Table_Fields (Field).Stable_ID;
   end Table_Field_ID_Span;

end Shaping.Internal.Definition_Semantics;
