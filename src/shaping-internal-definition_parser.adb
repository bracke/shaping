with Shaping.Errors;

package body Shaping.Internal.Definition_Parser is
   use type Definition_Lexer.Token_Kind;

   function Failure return Results.Status;

   function Invalid_Unit return Parsed_Unit;

   function Join
     (First : Source_Span;
      Last  : Source_Span) return Source_Span;

   function Next_Non_Comment
     (Source : String;
      Lexer  : in out Definition_Lexer.Lexer_State;
      Token  : out Definition_Lexer.Token;
      Unit   : in out Parsed_Unit) return Results.Status;

   function Parse_Qualified_Name
     (Source : String;
      Lexer  : in out Definition_Lexer.Lexer_State;
      Token  : in out Definition_Lexer.Token;
      Span   : out Source_Span;
      Unit   : in out Parsed_Unit) return Results.Status;

   function Parse_Category
     (Source : String;
      Lexer  : in out Definition_Lexer.Lexer_State;
      Token  : in out Definition_Lexer.Token;
      Unit   : in out Parsed_Unit) return Results.Status;

   function Parse_Stable_ID
     (Source : String;
      Lexer  : in out Definition_Lexer.Lexer_State;
      Token  : in out Definition_Lexer.Token;
      Unit   : in out Parsed_Unit) return Results.Status;

   function Parse_Table
     (Source : String;
      Lexer  : in out Definition_Lexer.Lexer_State;
      Token  : in out Definition_Lexer.Token;
      Unit   : in out Parsed_Unit) return Results.Status;

   function Parse_Range
     (Source : String;
      Lexer  : in out Definition_Lexer.Lexer_State;
      Token  : in out Definition_Lexer.Token;
      Unit   : in out Parsed_Unit) return Results.Status;

   function Parse_With
     (Source : String;
      Lexer  : in out Definition_Lexer.Lexer_State;
      Token  : in out Definition_Lexer.Token;
      Unit   : in out Parsed_Unit) return Results.Status;

   function Zero_Span return Source_Span
      with SPARK_Mode;

   function Failure return Results.Status is
   begin
      return Results.Failure (Errors.Invalid_Text);
   end Failure;

   function Invalid_Unit return Parsed_Unit is
   begin
      return
        (Dependencies => [others => Zero_Span],
         Dependency_Total => 0,
         Comments => [others => Zero_Span],
         Comment_Total => 0,
         Stable_IDs =>
           [others => (Target => Zero_Span, Value => Zero_Span)],
         Stable_ID_Total => 0,
         Ranges =>
           [others => (Target => Zero_Span,
                       First_Value => Zero_Span,
                       Last_Value => Zero_Span)],
         Range_Total => 0,
         Categories =>
           [others => (Target => Zero_Span,
                       First_Value => Zero_Span,
                       Last_Value => Zero_Span)],
         Category_Total => 0,
         Tables =>
           [others => (Name => Zero_Span,
                       Tag => Zero_Span,
                       First_Field => 0,
                       Field_Total => 0)],
         Table_Total => 0,
         Table_Fields =>
           [others => (Name => Zero_Span,
                       Kind => Zero_Span,
                       Offset => Zero_Span,
                       Stable_ID => Zero_Span)],
         Table_Field_Total => 0);
   end Invalid_Unit;

   function Join
     (First : Source_Span;
      Last  : Source_Span) return Source_Span
   is
   begin
      return (First => First.First, Last => Last.Last);
   end Join;

   function Next_Non_Comment
     (Source : String;
      Lexer  : in out Definition_Lexer.Lexer_State;
      Token  : out Definition_Lexer.Token;
      Unit   : in out Parsed_Unit) return Results.Status
   is
      Status : Results.Status;
      pragma Unreferenced (Source);
   begin
      loop
         Status := Definition_Lexer.Next (Lexer, Token);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         exit when Definition_Lexer.Kind (Token) /= Definition_Lexer.Comment;

         if Unit.Comment_Total = Max_Comments then
            return Results.Failure (Errors.Capacity_Exceeded);
         end if;

         Unit.Comment_Total := Unit.Comment_Total + 1;
         Unit.Comments (Unit.Comment_Total) := Definition_Lexer.Span (Token);
      end loop;

      return Results.Success;
   end Next_Non_Comment;

   function Parse_Qualified_Name
     (Source : String;
      Lexer  : in out Definition_Lexer.Lexer_State;
      Token  : in out Definition_Lexer.Token;
      Span   : out Source_Span;
      Unit   : in out Parsed_Unit) return Results.Status
   is
      First : Source_Span;
      Last : Source_Span;
      Dot : Definition_Lexer.Token;
      Status : Results.Status;
   begin
      Span := Zero_Span;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Identifier then
         return Failure;
      end if;

      First := Definition_Lexer.Span (Token);
      Last := First;

      loop
         Status := Next_Non_Comment (Source, Lexer, Dot, Unit);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         exit when Definition_Lexer.Kind (Dot) /= Definition_Lexer.Dot;

         Status := Next_Non_Comment (Source, Lexer, Token, Unit);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         if Definition_Lexer.Kind (Token) /= Definition_Lexer.Identifier then
            return Failure;
         end if;

         Last := Definition_Lexer.Span (Token);
      end loop;

      Token := Dot;
      Span := Join (First, Last);
      return Results.Success;
   end Parse_Qualified_Name;

   function Parse_Category
     (Source : String;
      Lexer  : in out Definition_Lexer.Lexer_State;
      Token  : in out Definition_Lexer.Token;
      Unit   : in out Parsed_Unit) return Results.Status
   is
      Target : Source_Span;
      First_Value : Source_Span;
      Last_Value : Source_Span;
      Status : Results.Status;
   begin
      if Unit.Category_Total = Max_Categories then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Identifier then
         return Failure;
      end if;
      Target := Definition_Lexer.Span (Token);

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Association then
         return Failure;
      end if;

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Numeric_Literal then
         return Failure;
      end if;
      First_Value := Definition_Lexer.Span (Token);

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Range_Delimiter then
         return Failure;
      end if;

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Numeric_Literal then
         return Failure;
      end if;
      Last_Value := Definition_Lexer.Span (Token);

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Semicolon then
         return Failure;
      end if;

      Unit.Category_Total := Unit.Category_Total + 1;
      Unit.Categories (Unit.Category_Total) :=
        (Target => Target,
         First_Value => First_Value,
         Last_Value => Last_Value);
      return Results.Success;
   end Parse_Category;

   function Parse_Stable_ID
     (Source : String;
      Lexer  : in out Definition_Lexer.Lexer_State;
      Token  : in out Definition_Lexer.Token;
      Unit   : in out Parsed_Unit) return Results.Status
   is
      Target : Source_Span;
      Value : Source_Span;
      Status : Results.Status;
   begin
      if Unit.Stable_ID_Total = Max_Stable_IDs then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Identifier then
         return Failure;
      end if;
      Target := Definition_Lexer.Span (Token);

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Association then
         return Failure;
      end if;

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Parse_Qualified_Name (Source, Lexer, Token, Value, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Semicolon then
         return Failure;
      end if;

      Unit.Stable_ID_Total := Unit.Stable_ID_Total + 1;
      Unit.Stable_IDs (Unit.Stable_ID_Total) :=
        (Target => Target, Value => Value);
      return Results.Success;
   end Parse_Stable_ID;

   function Parse_Range
     (Source : String;
      Lexer  : in out Definition_Lexer.Lexer_State;
      Token  : in out Definition_Lexer.Token;
      Unit   : in out Parsed_Unit) return Results.Status
   is
      Target : Source_Span;
      First_Value : Source_Span;
      Last_Value : Source_Span;
      Status : Results.Status;
   begin
      if Unit.Range_Total = Max_Ranges then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Identifier then
         return Failure;
      end if;
      Target := Definition_Lexer.Span (Token);

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Association then
         return Failure;
      end if;

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Numeric_Literal then
         return Failure;
      end if;
      First_Value := Definition_Lexer.Span (Token);

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Range_Delimiter then
         return Failure;
      end if;

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Numeric_Literal then
         return Failure;
      end if;
      Last_Value := Definition_Lexer.Span (Token);

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Semicolon then
         return Failure;
      end if;

      Unit.Range_Total := Unit.Range_Total + 1;
      Unit.Ranges (Unit.Range_Total) :=
        (Target => Target,
         First_Value => First_Value,
         Last_Value => Last_Value);
      return Results.Success;
   end Parse_Range;

   function Parse_Table
     (Source : String;
      Lexer  : in out Definition_Lexer.Lexer_State;
      Token  : in out Definition_Lexer.Token;
      Unit   : in out Parsed_Unit) return Results.Status
   is
      Table_Name : Source_Span;
      Table_Tag : Source_Span;
      First_Field : Natural;
      Field_Total : Natural := 0;
      Field_Name : Source_Span;
      Field_Kind : Source_Span;
      Field_Offset : Source_Span;
      Field_ID : Source_Span;
      Status : Results.Status;
   begin
      if Unit.Table_Total = Max_Tables then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Identifier then
         return Failure;
      end if;
      Table_Name := Definition_Lexer.Span (Token);

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Identifier
        or else not Definition_Lexer.Text_Equals (Source, Token, "tag")
      then
         return Failure;
      end if;

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Numeric_Literal then
         return Failure;
      end if;
      Table_Tag := Definition_Lexer.Span (Token);

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Reserved_Word
        or else not Definition_Lexer.Text_Equals (Source, Token, "is")
      then
         return Failure;
      end if;

      First_Field := Unit.Table_Field_Total + 1;
      loop
         Status := Next_Non_Comment (Source, Lexer, Token, Unit);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         exit when Definition_Lexer.Kind (Token) = Definition_Lexer.Reserved_Word
           and then Definition_Lexer.Text_Equals (Source, Token, "end");

         if Unit.Table_Field_Total = Max_Table_Fields then
            return Results.Failure (Errors.Capacity_Exceeded);
         end if;

         if Definition_Lexer.Kind (Token) /= Definition_Lexer.Identifier
           or else not Definition_Lexer.Text_Equals (Source, Token, "field")
         then
            return Failure;
         end if;

         Status := Next_Non_Comment (Source, Lexer, Token, Unit);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         if Definition_Lexer.Kind (Token) /= Definition_Lexer.Identifier then
            return Failure;
         end if;
         Field_Name := Definition_Lexer.Span (Token);

         Status := Next_Non_Comment (Source, Lexer, Token, Unit);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         if Definition_Lexer.Kind (Token) /= Definition_Lexer.Colon then
            return Failure;
         end if;

         Status := Next_Non_Comment (Source, Lexer, Token, Unit);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         if Definition_Lexer.Kind (Token) /= Definition_Lexer.Identifier then
            return Failure;
         end if;
         Field_Kind := Definition_Lexer.Span (Token);

         Status := Next_Non_Comment (Source, Lexer, Token, Unit);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         if Definition_Lexer.Kind (Token) /= Definition_Lexer.Reserved_Word
           or else not Definition_Lexer.Text_Equals (Source, Token, "at")
         then
            return Failure;
         end if;

         Status := Next_Non_Comment (Source, Lexer, Token, Unit);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         if Definition_Lexer.Kind (Token) /= Definition_Lexer.Numeric_Literal then
            return Failure;
         end if;
         Field_Offset := Definition_Lexer.Span (Token);

         Status := Next_Non_Comment (Source, Lexer, Token, Unit);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         if Definition_Lexer.Kind (Token) /= Definition_Lexer.Identifier
           or else not Definition_Lexer.Text_Equals (Source, Token, "id")
         then
            return Failure;
         end if;

         Status := Next_Non_Comment (Source, Lexer, Token, Unit);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         Status := Parse_Qualified_Name (Source, Lexer, Token, Field_ID, Unit);
         if not Results.Is_Success (Status) then
            return Status;
         end if;

         if Definition_Lexer.Kind (Token) /= Definition_Lexer.Semicolon then
            return Failure;
         end if;

         Unit.Table_Field_Total := Unit.Table_Field_Total + 1;
         Unit.Table_Fields (Unit.Table_Field_Total) :=
           (Name => Field_Name,
            Kind => Field_Kind,
            Offset => Field_Offset,
            Stable_ID => Field_ID);
         Field_Total := Field_Total + 1;
      end loop;

      if Field_Total = 0 then
         return Failure;
      end if;

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Identifier
        or else not Definition_Lexer.Text_Equals (Source, Token, "table")
      then
         return Failure;
      end if;

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Semicolon then
         return Failure;
      end if;

      Unit.Table_Total := Unit.Table_Total + 1;
      Unit.Tables (Unit.Table_Total) :=
        (Name => Table_Name,
         Tag => Table_Tag,
         First_Field => First_Field,
         Field_Total => Field_Total);
      return Results.Success;
   end Parse_Table;

   function Parse_With
     (Source : String;
      Lexer  : in out Definition_Lexer.Lexer_State;
      Token  : in out Definition_Lexer.Token;
      Unit   : in out Parsed_Unit) return Results.Status
   is
      Dependency : Source_Span;
      Status : Results.Status;
   begin
      if Unit.Dependency_Total = Max_Dependencies then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      Status := Next_Non_Comment (Source, Lexer, Token, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Status := Parse_Qualified_Name (Source, Lexer, Token, Dependency, Unit);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      if Definition_Lexer.Kind (Token) /= Definition_Lexer.Semicolon then
         return Failure;
      end if;

      Unit.Dependency_Total := Unit.Dependency_Total + 1;
      Unit.Dependencies (Unit.Dependency_Total) := Dependency;
      return Results.Success;
   end Parse_With;

   function Zero_Span return Source_Span
      with SPARK_Mode
   is
   begin
      return (First => 0, Last => 0);
   end Zero_Span;

   function Parse
     (Source : not null access constant String;
      Unit   : out Parsed_Unit) return Results.Status
   is
      Lexer : Definition_Lexer.Lexer_State := Definition_Lexer.Create (Source);
      Token : Definition_Lexer.Token;
      Status : Results.Status;
   begin
      Unit := Invalid_Unit;

      loop
         Status := Next_Non_Comment (Source.all, Lexer, Token, Unit);
         if not Results.Is_Success (Status) then
            Unit := Invalid_Unit;
            return Status;
         end if;

         exit when Definition_Lexer.Kind (Token) = Definition_Lexer.End_Of_Input;

         if Definition_Lexer.Kind (Token) = Definition_Lexer.Reserved_Word
           and then Definition_Lexer.Text_Equals (Source.all, Token, "with")
         then
            Status := Parse_With (Source.all, Lexer, Token, Unit);
         elsif Definition_Lexer.Kind (Token) = Definition_Lexer.Identifier
           and then Definition_Lexer.Text_Equals (Source.all, Token, "id")
         then
            Status := Parse_Stable_ID (Source.all, Lexer, Token, Unit);
         elsif Definition_Lexer.Kind (Token) = Definition_Lexer.Identifier
           and then Definition_Lexer.Text_Equals (Source.all, Token, "category")
         then
            Status := Parse_Category (Source.all, Lexer, Token, Unit);
         elsif Definition_Lexer.Kind (Token) = Definition_Lexer.Reserved_Word
           and then Definition_Lexer.Text_Equals (Source.all, Token, "range")
         then
            Status := Parse_Range (Source.all, Lexer, Token, Unit);
         elsif Definition_Lexer.Kind (Token) = Definition_Lexer.Identifier
           and then Definition_Lexer.Text_Equals (Source.all, Token, "table")
         then
            Status := Parse_Table (Source.all, Lexer, Token, Unit);
         else
            Status := Failure;
         end if;

         if not Results.Is_Success (Status) then
            Unit := Invalid_Unit;
            return Status;
         end if;
      end loop;

      return Results.Success;
   end Parse;

   function Dependency_Count (Unit : Parsed_Unit) return Natural
      with SPARK_Mode
   is
   begin
      return Unit.Dependency_Total;
   end Dependency_Count;

   function Dependency_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Index > Unit.Dependency_Total then
         return Zero_Span;
      end if;

      return Unit.Dependencies (Index);
   end Dependency_Span;

   function Comment_Count (Unit : Parsed_Unit) return Natural
      with SPARK_Mode
   is
   begin
      return Unit.Comment_Total;
   end Comment_Count;

   function Comment_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Index > Unit.Comment_Total then
         return Zero_Span;
      end if;

      return Unit.Comments (Index);
   end Comment_Span;

   function Stable_ID_Count (Unit : Parsed_Unit) return Natural
      with SPARK_Mode
   is
   begin
      return Unit.Stable_ID_Total;
   end Stable_ID_Count;

   function Stable_ID_Target_Span
     (Unit  : Parsed_Unit;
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
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Index > Unit.Stable_ID_Total then
         return Zero_Span;
      end if;

      return Unit.Stable_IDs (Index).Value;
   end Stable_ID_Value_Span;

   function Category_Count (Unit : Parsed_Unit) return Natural
      with SPARK_Mode
   is
   begin
      return Unit.Category_Total;
   end Category_Count;

   function Category_Target_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Index > Unit.Category_Total then
         return Zero_Span;
      end if;

      return Unit.Categories (Index).Target;
   end Category_Target_Span;

   function Category_First_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Index > Unit.Category_Total then
         return Zero_Span;
      end if;

      return Unit.Categories (Index).First_Value;
   end Category_First_Span;

   function Category_Last_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Index > Unit.Category_Total then
         return Zero_Span;
      end if;

      return Unit.Categories (Index).Last_Value;
   end Category_Last_Span;

   function Range_Count (Unit : Parsed_Unit) return Natural
      with SPARK_Mode
   is
   begin
      return Unit.Range_Total;
   end Range_Count;

   function Range_Target_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Index > Unit.Range_Total then
         return Zero_Span;
      end if;

      return Unit.Ranges (Index).Target;
   end Range_Target_Span;

   function Range_First_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Index > Unit.Range_Total then
         return Zero_Span;
      end if;

      return Unit.Ranges (Index).First_Value;
   end Range_First_Span;

   function Range_Last_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Index > Unit.Range_Total then
         return Zero_Span;
      end if;

      return Unit.Ranges (Index).Last_Value;
   end Range_Last_Span;

   function Table_Count (Unit : Parsed_Unit) return Natural
      with SPARK_Mode
   is
   begin
      return Unit.Table_Total;
   end Table_Count;

   function Table_Name_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Index > Unit.Table_Total then
         return Zero_Span;
      end if;

      return Unit.Tables (Index).Name;
   end Table_Name_Span;

   function Table_Tag_Span
     (Unit  : Parsed_Unit;
      Index : Positive) return Source_Span
      with SPARK_Mode
   is
   begin
      if Index > Unit.Table_Total then
         return Zero_Span;
      end if;

      return Unit.Tables (Index).Tag;
   end Table_Tag_Span;

   function Table_Field_Count
     (Unit        : Parsed_Unit;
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
     (Unit        : Parsed_Unit;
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

   function Table_Field_Kind_Span
     (Unit        : Parsed_Unit;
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
      return Unit.Table_Fields (Field).Kind;
   end Table_Field_Kind_Span;

   function Table_Field_Offset_Span
     (Unit        : Parsed_Unit;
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
      return Unit.Table_Fields (Field).Offset;
   end Table_Field_Offset_Span;

   function Table_Field_ID_Span
     (Unit        : Parsed_Unit;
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

end Shaping.Internal.Definition_Parser;
