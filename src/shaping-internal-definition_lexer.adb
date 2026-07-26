with Shaping.Errors;

package body Shaping.Internal.Definition_Lexer is
   function At_End (State : Lexer_State) return Boolean;

   function Current (State : Lexer_State) return Character;

   function Is_Digit (Value : Character) return Boolean;

   function Is_Identifier_Continue (Value : Character) return Boolean;

   function Is_Identifier_Start (Value : Character) return Boolean;

   function Is_Letter (Value : Character) return Boolean;

   function Is_Space (Value : Character) return Boolean;

   function Lower (Value : Character) return Character;

   function Matches (Text, Word : String) return Boolean;

   function Make
     (Kind  : Token_Kind;
      First : Source_Position;
      Last  : Source_Position) return Token;

   procedure Skip_Whitespace (State : in out Lexer_State);

   function At_End (State : Lexer_State) return Boolean is
   begin
      return State.Source = null
        or else Natural (State.Cursor) > State.Source'Last;
   end At_End;

   function Current (State : Lexer_State) return Character is
   begin
      return State.Source (Natural (State.Cursor));
   end Current;

   function Is_Digit (Value : Character) return Boolean is
   begin
      return Value in '0' .. '9';
   end Is_Digit;

   function Is_Identifier_Continue (Value : Character) return Boolean is
   begin
      return Is_Letter (Value) or else Is_Digit (Value) or else Value = '_';
   end Is_Identifier_Continue;

   function Is_Identifier_Start (Value : Character) return Boolean is
   begin
      return Is_Letter (Value);
   end Is_Identifier_Start;

   function Is_Letter (Value : Character) return Boolean is
   begin
      return Value in 'A' .. 'Z' or else Value in 'a' .. 'z';
   end Is_Letter;

   function Is_Space (Value : Character) return Boolean is
   begin
      return Value in ' ' | Character'Val (9) | Character'Val (10)
        | Character'Val (12) | Character'Val (13);
   end Is_Space;

   function Lower (Value : Character) return Character is
   begin
      if Value in 'A' .. 'Z' then
         return Character'Val
           (Character'Pos (Value) - Character'Pos ('A') + Character'Pos ('a'));
      end if;

      return Value;
   end Lower;

   function Matches (Text, Word : String) return Boolean is
   begin
      if Text'Length /= Word'Length then
         return False;
      end if;

      for Offset in 0 .. Text'Length - 1 loop
         if Lower (Text (Text'First + Offset))
           /= Lower (Word (Word'First + Offset))
         then
            return False;
         end if;
      end loop;

      return True;
   end Matches;

   function Make
     (Kind  : Token_Kind;
      First : Source_Position;
      Last  : Source_Position) return Token
   is
   begin
      return (Stored_Kind => Kind, Stored_Span => (First => First, Last => Last));
   end Make;

   procedure Skip_Whitespace (State : in out Lexer_State) is
   begin
      while not At_End (State) and then Is_Space (Current (State)) loop
         State.Cursor := State.Cursor + 1;
      end loop;
   end Skip_Whitespace;

   function Create (Source : not null access constant String) return Lexer_State is
   begin
      return (Source => Source, Cursor => Source_Position (Source'First));
   end Create;

   function Is_Reserved_Word (Text : String) return Boolean is
   begin
      return Matches (Text, "abort")
        or else Matches (Text, "abs")
        or else Matches (Text, "abstract")
        or else Matches (Text, "accept")
        or else Matches (Text, "access")
        or else Matches (Text, "aliased")
        or else Matches (Text, "all")
        or else Matches (Text, "and")
        or else Matches (Text, "array")
        or else Matches (Text, "at")
        or else Matches (Text, "begin")
        or else Matches (Text, "body")
        or else Matches (Text, "case")
        or else Matches (Text, "constant")
        or else Matches (Text, "declare")
        or else Matches (Text, "delay")
        or else Matches (Text, "delta")
        or else Matches (Text, "digits")
        or else Matches (Text, "do")
        or else Matches (Text, "else")
        or else Matches (Text, "elsif")
        or else Matches (Text, "end")
        or else Matches (Text, "entry")
        or else Matches (Text, "exception")
        or else Matches (Text, "exit")
        or else Matches (Text, "for")
        or else Matches (Text, "function")
        or else Matches (Text, "generic")
        or else Matches (Text, "goto")
        or else Matches (Text, "if")
        or else Matches (Text, "in")
        or else Matches (Text, "interface")
        or else Matches (Text, "is")
        or else Matches (Text, "limited")
        or else Matches (Text, "loop")
        or else Matches (Text, "mod")
        or else Matches (Text, "new")
        or else Matches (Text, "not")
        or else Matches (Text, "null")
        or else Matches (Text, "of")
        or else Matches (Text, "or")
        or else Matches (Text, "others")
        or else Matches (Text, "out")
        or else Matches (Text, "overriding")
        or else Matches (Text, "package")
        or else Matches (Text, "pragma")
        or else Matches (Text, "private")
        or else Matches (Text, "procedure")
        or else Matches (Text, "protected")
        or else Matches (Text, "raise")
        or else Matches (Text, "range")
        or else Matches (Text, "record")
        or else Matches (Text, "rem")
        or else Matches (Text, "renames")
        or else Matches (Text, "requeue")
        or else Matches (Text, "return")
        or else Matches (Text, "reverse")
        or else Matches (Text, "select")
        or else Matches (Text, "separate")
        or else Matches (Text, "some")
        or else Matches (Text, "subtype")
        or else Matches (Text, "synchronized")
        or else Matches (Text, "tagged")
        or else Matches (Text, "task")
        or else Matches (Text, "terminate")
        or else Matches (Text, "then")
        or else Matches (Text, "type")
        or else Matches (Text, "until")
        or else Matches (Text, "use")
        or else Matches (Text, "when")
        or else Matches (Text, "while")
        or else Matches (Text, "with")
        or else Matches (Text, "xor");
   end Is_Reserved_Word;

   function Next
     (State : in out Lexer_State;
      Item  : out Token) return Results.Status
   is
      First : Source_Position;
   begin
      Item := Make (End_Of_Input, 0, 0);

      if State.Source = null then
         return Results.Failure (Errors.Invalid_Argument);
      end if;

      Skip_Whitespace (State);
      if At_End (State) then
         Item := Make (End_Of_Input, State.Cursor, State.Cursor);
         return Results.Success;
      end if;

      First := State.Cursor;

      if Current (State) = '-' then
         State.Cursor := State.Cursor + 1;
         if not At_End (State) and then Current (State) = '-' then
            while not At_End (State)
              and then Current (State) not in Character'Val (10) | Character'Val (13)
            loop
               State.Cursor := State.Cursor + 1;
            end loop;

            Item := Make (Comment, First, State.Cursor - 1);
            return Results.Success;
         end if;

         Item := Make (Unknown, First, First);
         return Results.Success;
      end if;

      if Is_Identifier_Start (Current (State)) then
         while not At_End (State)
           and then Is_Identifier_Continue (Current (State))
         loop
            State.Cursor := State.Cursor + 1;
         end loop;

         if Is_Reserved_Word
           (State.Source (Natural (First) .. Natural (State.Cursor - 1)))
         then
            Item := Make (Reserved_Word, First, State.Cursor - 1);
         else
            Item := Make (Identifier, First, State.Cursor - 1);
         end if;

         return Results.Success;
      end if;

      if Is_Digit (Current (State)) then
         while not At_End (State)
           and then (Is_Identifier_Continue (Current (State))
                     or else Current (State) = '#')
         loop
            State.Cursor := State.Cursor + 1;
         end loop;

         Item := Make (Numeric_Literal, First, State.Cursor - 1);
         return Results.Success;
      end if;

      case Current (State) is
         when ';' =>
            State.Cursor := State.Cursor + 1;
            Item := Make (Semicolon, First, First);
         when ',' =>
            State.Cursor := State.Cursor + 1;
            Item := Make (Comma, First, First);
         when ':' =>
            State.Cursor := State.Cursor + 1;
            Item := Make (Colon, First, First);
         when '(' =>
            State.Cursor := State.Cursor + 1;
            Item := Make (Left_Parenthesis, First, First);
         when ')' =>
            State.Cursor := State.Cursor + 1;
            Item := Make (Right_Parenthesis, First, First);
         when '=' =>
            State.Cursor := State.Cursor + 1;
            if not At_End (State) and then Current (State) = '>' then
               State.Cursor := State.Cursor + 1;
               Item := Make (Association, First, State.Cursor - 1);
            else
               Item := Make (Unknown, First, First);
            end if;
         when '.' =>
            State.Cursor := State.Cursor + 1;
            if not At_End (State) and then Current (State) = '.' then
               State.Cursor := State.Cursor + 1;
               Item := Make (Range_Delimiter, First, State.Cursor - 1);
            else
               Item := Make (Dot, First, First);
            end if;
         when others =>
            State.Cursor := State.Cursor + 1;
            Item := Make (Unknown, First, First);
      end case;

      return Results.Success;
   end Next;

   function Kind (Item : Token) return Token_Kind is
   begin
      return Item.Stored_Kind;
   end Kind;

   function Span (Item : Token) return Source_Span is
   begin
      return Item.Stored_Span;
   end Span;

   function Is_Identifier (Item : Token) return Boolean is
   begin
      return Kind (Item) = Identifier;
   end Is_Identifier;

   function Text_Equals
     (Source : String;
      Item   : Token;
      Text   : String) return Boolean
   is
      Item_Span : constant Source_Span := Span (Item);
   begin
      if Item_Span.First = 0
        or else Item_Span.Last < Item_Span.First
        or else Natural (Item_Span.First) < Source'First
        or else Natural (Item_Span.Last) > Source'Last
      then
         return False;
      end if;

      return Matches
        (Source (Natural (Item_Span.First) .. Natural (Item_Span.Last)),
         Text);
   end Text_Equals;

   function Spans_Text_Equal
     (Source : String;
      Left   : Source_Span;
      Right  : Source_Span) return Boolean
   is
   begin
      if Left.First = 0
        or else Right.First = 0
        or else Left.Last < Left.First
        or else Right.Last < Right.First
        or else Natural (Left.First) < Source'First
        or else Natural (Left.Last) > Source'Last
        or else Natural (Right.First) < Source'First
        or else Natural (Right.Last) > Source'Last
      then
         return False;
      end if;

      return Matches
        (Source (Natural (Left.First) .. Natural (Left.Last)),
         Source (Natural (Right.First) .. Natural (Right.Last)));
   end Spans_Text_Equal;

end Shaping.Internal.Definition_Lexer;
