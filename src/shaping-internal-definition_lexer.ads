with Shaping.Results;

package Shaping.Internal.Definition_Lexer
  with Pure
is
   type Source_Position is new Natural;

   type Source_Span is record
      First : Source_Position := 0;
      Last : Source_Position := 0;
   end record;

   type Token_Kind is
     (End_Of_Input,
      Identifier,
      Reserved_Word,
      Numeric_Literal,
      Comment,
      Semicolon,
      Comma,
      Colon,
      Dot,
      Range_Delimiter,
      Association,
      Left_Parenthesis,
      Right_Parenthesis,
      Unknown);

   type Lexer_State is private;

   type Token is private;

   --  Create a lexer state for a Shaping-DSL source string.
   --  @param Source Source text to scan.
   --  @return Lexer state positioned at the first source character.
   function Create (Source : not null access constant String) return Lexer_State;

   --  Return the next lexical token and advance the lexer.
   --  @param State Lexer state to advance.
   --  @param Item Token returned on success.
   --  @return Success unless State is structurally invalid.
   function Next
     (State : in out Lexer_State;
      Item  : out Token) return Results.Status;

   --  Return a token's kind.
   --  @param Item Token to inspect.
   --  @return Token kind.
   function Kind (Item : Token) return Token_Kind;

   --  Return a token's source span.
   --  @param Item Token to inspect.
   --  @return One-based inclusive source span, or a zero-width EOF span.
   function Span (Item : Token) return Source_Span;

   --  Return True when the token is an identifier accepted by the DSL.
   --  @param Item Token to inspect.
   --  @return True only for Identifier tokens.
   function Is_Identifier (Item : Token) return Boolean;

   --  Return True when Text is an Ada reserved word, case-insensitively.
   --  @param Text Candidate identifier text.
   --  @return True when Text is reserved.
   function Is_Reserved_Word (Text : String) return Boolean;

   --  Return True when a token's source text matches Text case-insensitively.
   --  @param Source Source text that produced Item.
   --  @param Item Token to compare.
   --  @param Text Expected text.
   --  @return True when Item's span names Text, ignoring ASCII case.
   function Text_Equals
     (Source : String;
      Item   : Token;
      Text   : String) return Boolean;

   --  Return True when two source spans name the same text case-insensitively.
   --  @param Source Source text containing both spans.
   --  @param Left First span to compare.
   --  @param Right Second span to compare.
   --  @return True when both spans are valid and their text matches.
   function Spans_Text_Equal
     (Source : String;
      Left   : Source_Span;
      Right  : Source_Span) return Boolean;

private
   type Lexer_State is record
      Source : access constant String;
      Cursor : Source_Position := 1;
   end record;

   type Token is record
      Stored_Kind : Token_Kind := End_Of_Input;
      Stored_Span : Source_Span := (First => 0, Last => 0);
   end record;
end Shaping.Internal.Definition_Lexer;
