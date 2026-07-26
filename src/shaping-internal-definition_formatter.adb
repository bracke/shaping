with Shaping.Errors;
with Shaping.Internal.Definition_Lexer;
with Shaping.Internal.Definition_Parser;

package body Shaping.Internal.Definition_Formatter is
   use type Definition_Lexer.Source_Position;

   subtype Source_Span is Definition_Parser.Source_Span;

   function Required_Length
     (Source : String;
      Parsed : Definition_Parser.Parsed_Unit) return Natural;

   function Span_Length (Span : Source_Span) return Natural;

   procedure Write_Span
     (Source : String;
      Span   : Source_Span;
      Output : in out String;
      Cursor : in out Natural);

   procedure Write_Text
     (Text   : String;
      Output : in out String;
      Cursor : in out Natural);

   function Span_Length (Span : Source_Span) return Natural is
   begin
      if Span.First = 0 or else Span.Last < Span.First then
         return 0;
      end if;

      return Natural (Span.Last - Span.First + 1);
   end Span_Length;

   function Required_Length
     (Source : String;
      Parsed : Definition_Parser.Parsed_Unit) return Natural
   is
      Total : Natural := 0;
      Dependency : Source_Span;
      Target : Source_Span;
      Value : Source_Span;
      First_Value : Source_Span;
      Last_Value : Source_Span;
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
   is
      Parsed : Definition_Parser.Parsed_Unit;
      Status : Results.Status;
      Needed : Natural;
      Cursor : Natural := Output'First;
   begin
      Written := 0;

      Status := Definition_Parser.Parse (Source, Parsed);
      if not Results.Is_Success (Status) then
         return Status;
      end if;

      Needed := Required_Length (Source.all, Parsed);
      if Output'Length < Needed then
         return Results.Failure (Errors.Capacity_Exceeded);
      end if;

      for Index in 1 .. Definition_Parser.Dependency_Count (Parsed) loop
         Write_Text ("with ", Output, Cursor);
         Write_Span
           (Source.all,
            Definition_Parser.Dependency_Span (Parsed, Index),
            Output,
            Cursor);
         Write_Text (";" & Character'Val (10), Output, Cursor);
      end loop;

      for Index in 1 .. Definition_Parser.Stable_ID_Count (Parsed) loop
         Write_Text ("id ", Output, Cursor);
         Write_Span
           (Source.all,
            Definition_Parser.Stable_ID_Target_Span (Parsed, Index),
            Output,
            Cursor);
         Write_Text (" => ", Output, Cursor);
         Write_Span
           (Source.all,
            Definition_Parser.Stable_ID_Value_Span (Parsed, Index),
            Output,
            Cursor);
         Write_Text (";" & Character'Val (10), Output, Cursor);
      end loop;

      for Index in 1 .. Definition_Parser.Category_Count (Parsed) loop
         Write_Text ("category ", Output, Cursor);
         Write_Span
           (Source.all,
            Definition_Parser.Category_Target_Span (Parsed, Index),
            Output,
            Cursor);
         Write_Text (" => ", Output, Cursor);
         Write_Span
           (Source.all,
            Definition_Parser.Category_First_Span (Parsed, Index),
            Output,
            Cursor);
         Write_Text (" .. ", Output, Cursor);
         Write_Span
           (Source.all,
            Definition_Parser.Category_Last_Span (Parsed, Index),
            Output,
            Cursor);
         Write_Text (";" & Character'Val (10), Output, Cursor);
      end loop;

      for Index in 1 .. Definition_Parser.Range_Count (Parsed) loop
         Write_Text ("range ", Output, Cursor);
         Write_Span
           (Source.all,
            Definition_Parser.Range_Target_Span (Parsed, Index),
            Output,
            Cursor);
         Write_Text (" => ", Output, Cursor);
         Write_Span
           (Source.all,
            Definition_Parser.Range_First_Span (Parsed, Index),
            Output,
            Cursor);
         Write_Text (" .. ", Output, Cursor);
         Write_Span
           (Source.all,
            Definition_Parser.Range_Last_Span (Parsed, Index),
            Output,
            Cursor);
         Write_Text (";" & Character'Val (10), Output, Cursor);
      end loop;

      for Index in 1 .. Definition_Parser.Comment_Count (Parsed) loop
         Write_Span
           (Source.all,
            Definition_Parser.Comment_Span (Parsed, Index),
            Output,
            Cursor);
         Write_Text (Character'Val (10) & "", Output, Cursor);
      end loop;

      Written := Needed;
      return Results.Success;
   end Format;

end Shaping.Internal.Definition_Formatter;
