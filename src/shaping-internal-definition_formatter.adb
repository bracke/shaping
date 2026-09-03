with Shaping.Errors;
with Shaping.Internal.Definition_Lexer;

package body Shaping.Internal.Definition_Formatter is
   use type Definition_Lexer.Source_Position;

   subtype Source_Span is Definition_Parser.Source_Span;

   function Required_Length
     (Source : String;
      Parsed : Definition_Parser.Parsed_Unit) return Natural
      with SPARK_Mode;

   function Span_Length (Span : Source_Span) return Natural
      with SPARK_Mode;

   procedure Write_Span
     (Source : String;
      Span   : Source_Span;
      Output : in out String;
      Cursor : in out Natural)
      with SPARK_Mode;

   procedure Write_Text
     (Text   : String;
      Output : in out String;
      Cursor : in out Natural)
      with SPARK_Mode;

   function Span_Length (Span : Source_Span) return Natural
      with SPARK_Mode
   is
   begin
      if Span.First = 0 or else Span.Last < Span.First then
         return 0;
      end if;

      return Natural (Span.Last - Span.First + 1);
   end Span_Length;

   function Required_Length
     (Source : String;
      Parsed : Definition_Parser.Parsed_Unit) return Natural
      with SPARK_Mode
   is
      Total : Natural := 0;
      Dependency : Source_Span;
      Target : Source_Span;
      Value : Source_Span;
      First_Value : Source_Span;
      Last_Value : Source_Span;
      Table_Name : Source_Span;
      Table_Tag : Source_Span;
      Field_Name : Source_Span;
      Field_Kind : Source_Span;
      Field_Offset : Source_Span;
      Field_ID : Source_Span;
      Comment : Source_Span;
      pragma Unreferenced (Source);
   begin
      for Index in 1 .. Definition_Parser.Dependency_Count (Parsed) loop
         Dependency := Definition_Parser.Dependency_Span (Parsed, Index);
         Total := Total + 5 + Span_Length (Dependency) + 2;
      end loop;

      for Index in 1 .. Definition_Parser.Stable_ID_Count (Parsed) loop
         Target := Definition_Parser.Stable_ID_Target_Span (Parsed, Index);
         Value := Definition_Parser.Stable_ID_Value_Span (Parsed, Index);
         Total := Total + 3 + Span_Length (Target) + 4 + Span_Length (Value) + 2;
      end loop;

      for Index in 1 .. Definition_Parser.Category_Count (Parsed) loop
         Target := Definition_Parser.Category_Target_Span (Parsed, Index);
         First_Value := Definition_Parser.Category_First_Span (Parsed, Index);
         Last_Value := Definition_Parser.Category_Last_Span (Parsed, Index);
         Total := Total
           + 9 + Span_Length (Target)
           + 4 + Span_Length (First_Value)
           + 4 + Span_Length (Last_Value) + 2;
      end loop;

      for Index in 1 .. Definition_Parser.Range_Count (Parsed) loop
         Target := Definition_Parser.Range_Target_Span (Parsed, Index);
         First_Value := Definition_Parser.Range_First_Span (Parsed, Index);
         Last_Value := Definition_Parser.Range_Last_Span (Parsed, Index);
         Total := Total
           + 6 + Span_Length (Target)
           + 4 + Span_Length (First_Value)
           + 4 + Span_Length (Last_Value) + 2;
      end loop;

      for Table_Index in 1 .. Definition_Parser.Table_Count (Parsed) loop
         Table_Name := Definition_Parser.Table_Name_Span (Parsed, Table_Index);
         Table_Tag := Definition_Parser.Table_Tag_Span (Parsed, Table_Index);
         Total := Total + 6 + Span_Length (Table_Name) + 5 + Span_Length (Table_Tag) + 4;

         for Field_Index in 1 .. Definition_Parser.Table_Field_Count (Parsed, Table_Index) loop
            Field_Name :=
              Definition_Parser.Table_Field_Name_Span (Parsed, Table_Index, Field_Index);
            Field_Kind :=
              Definition_Parser.Table_Field_Kind_Span (Parsed, Table_Index, Field_Index);
            Field_Offset :=
              Definition_Parser.Table_Field_Offset_Span (Parsed, Table_Index, Field_Index);
            Field_ID :=
              Definition_Parser.Table_Field_ID_Span (Parsed, Table_Index, Field_Index);
            Total := Total
              + 9 + Span_Length (Field_Name)
              + 3 + Span_Length (Field_Kind)
              + 4 + Span_Length (Field_Offset)
              + 4 + Span_Length (Field_ID) + 2;
         end loop;

         Total := Total + 11;
      end loop;

      for Index in 1 .. Definition_Parser.Comment_Count (Parsed) loop
         Comment := Definition_Parser.Comment_Span (Parsed, Index);
         Total := Total + Span_Length (Comment) + 1;
      end loop;

      return Total;
   end Required_Length;

   procedure Write_Span
     (Source : String;
      Span   : Source_Span;
      Output : in out String;
      Cursor : in out Natural)
      with SPARK_Mode
   is
   begin
      for Index in Natural (Span.First) .. Natural (Span.Last) loop
         Output (Cursor) := Source (Index);
         Cursor := Cursor + 1;
      end loop;
   end Write_Span;

   procedure Write_Text
     (Text   : String;
      Output : in out String;
      Cursor : in out Natural)
      with SPARK_Mode
   is
   begin
      for Value of Text loop
         Output (Cursor) := Value;
         Cursor := Cursor + 1;
      end loop;
   end Write_Text;

   function Format
     (Source  : not null access constant String;
      Output  : in out String;
      Written : out Natural) return Results.Status
      with SPARK_Mode => Off
   is
      Parsed : Definition_Parser.Parsed_Unit;
      Status : Results.Status;
   begin
      Written := 0;

      Status := Definition_Parser.Parse (Source, Parsed);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Format_Parsed_Checked (Source.all, Parsed, Output, Written, Status);
      return Status;
   end Format;

   procedure Format_Parsed_Checked
     (Source  : String;
      Parsed  : Definition_Parser.Parsed_Unit;
      Output  : in out String;
      Written : out Natural;
      Status  : out Results.Status)
      with SPARK_Mode
   is
      Needed : Natural;
      Cursor : Natural := Output'First;
   begin
      Written := 0;

      Needed := Required_Length (Source, Parsed);
      if Output'Length < Needed then
         Status := Results.Failure (Errors.Capacity_Exceeded);
         return;
      end if;

      for Index in 1 .. Definition_Parser.Dependency_Count (Parsed) loop
         Write_Text ("with ", Output, Cursor);
         Write_Span
           (Source,
            Definition_Parser.Dependency_Span (Parsed, Index),
            Output,
            Cursor);
         Write_Text (";" & Character'Val (10), Output, Cursor);
      end loop;

      for Index in 1 .. Definition_Parser.Stable_ID_Count (Parsed) loop
         Write_Text ("id ", Output, Cursor);
         Write_Span
           (Source,
            Definition_Parser.Stable_ID_Target_Span (Parsed, Index),
            Output,
            Cursor);
         Write_Text (" => ", Output, Cursor);
         Write_Span
           (Source,
            Definition_Parser.Stable_ID_Value_Span (Parsed, Index),
            Output,
            Cursor);
         Write_Text (";" & Character'Val (10), Output, Cursor);
      end loop;

      for Index in 1 .. Definition_Parser.Category_Count (Parsed) loop
         Write_Text ("category ", Output, Cursor);
         Write_Span
           (Source,
            Definition_Parser.Category_Target_Span (Parsed, Index),
            Output,
            Cursor);
         Write_Text (" => ", Output, Cursor);
         Write_Span
           (Source,
            Definition_Parser.Category_First_Span (Parsed, Index),
            Output,
            Cursor);
         Write_Text (" .. ", Output, Cursor);
         Write_Span
           (Source,
            Definition_Parser.Category_Last_Span (Parsed, Index),
            Output,
            Cursor);
         Write_Text (";" & Character'Val (10), Output, Cursor);
      end loop;

      for Index in 1 .. Definition_Parser.Range_Count (Parsed) loop
         Write_Text ("range ", Output, Cursor);
         Write_Span
           (Source,
            Definition_Parser.Range_Target_Span (Parsed, Index),
            Output,
            Cursor);
         Write_Text (" => ", Output, Cursor);
         Write_Span
           (Source,
            Definition_Parser.Range_First_Span (Parsed, Index),
            Output,
            Cursor);
         Write_Text (" .. ", Output, Cursor);
         Write_Span
           (Source,
            Definition_Parser.Range_Last_Span (Parsed, Index),
            Output,
            Cursor);
         Write_Text (";" & Character'Val (10), Output, Cursor);
      end loop;

      for Table_Index in 1 .. Definition_Parser.Table_Count (Parsed) loop
         Write_Text ("table ", Output, Cursor);
         Write_Span
           (Source,
            Definition_Parser.Table_Name_Span (Parsed, Table_Index),
            Output,
            Cursor);
         Write_Text (" tag ", Output, Cursor);
         Write_Span
           (Source,
            Definition_Parser.Table_Tag_Span (Parsed, Table_Index),
            Output,
            Cursor);
         Write_Text (" is" & Character'Val (10), Output, Cursor);

         for Field_Index in 1 .. Definition_Parser.Table_Field_Count (Parsed, Table_Index) loop
            Write_Text ("   field ", Output, Cursor);
            Write_Span
              (Source,
               Definition_Parser.Table_Field_Name_Span (Parsed, Table_Index, Field_Index),
               Output,
               Cursor);
            Write_Text (" : ", Output, Cursor);
            Write_Span
              (Source,
               Definition_Parser.Table_Field_Kind_Span (Parsed, Table_Index, Field_Index),
               Output,
               Cursor);
            Write_Text (" at ", Output, Cursor);
            Write_Span
              (Source,
               Definition_Parser.Table_Field_Offset_Span (Parsed, Table_Index, Field_Index),
               Output,
               Cursor);
            Write_Text (" id ", Output, Cursor);
            Write_Span
              (Source,
               Definition_Parser.Table_Field_ID_Span (Parsed, Table_Index, Field_Index),
               Output,
               Cursor);
            Write_Text (";" & Character'Val (10), Output, Cursor);
         end loop;

         Write_Text ("end table;" & Character'Val (10), Output, Cursor);
      end loop;

      for Index in 1 .. Definition_Parser.Comment_Count (Parsed) loop
         Write_Span
           (Source,
            Definition_Parser.Comment_Span (Parsed, Index),
            Output,
            Cursor);
         Write_Text (Character'Val (10) & "", Output, Cursor);
      end loop;

      Written := Needed;
      Status := Results.Success;
   end Format_Parsed_Checked;

end Shaping.Internal.Definition_Formatter;
