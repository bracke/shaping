with Shaping.Errors;
with Shaping.Internal.Definition_Lexer;
with Shaping.Internal.Definition_Numbers;

package body Shaping.Internal.Definition_Semantics is
   use type Interfaces.Unsigned_32;
   use type Definition_Lexer.Source_Position;

   type Visit_State is (Unvisited, Visiting, Visited);

   type Visit_State_Array is array (Positive range <>) of Visit_State;

   function Failure return Results.Status;

   function Find_Unit
     (Source : String;
      Units  : Semantic_Unit_Array;
      Name   : Source_Span) return Natural;

   function Invalid_Unit return Semantic_Unit;

   function Is_Zero (Span : Source_Span) return Boolean;

   function Span_In_Source
     (Source : String;
      Span   : Source_Span) return Boolean;

   function Same_Text
     (Source : String;
      Left   : Source_Span;
      Right  : Source_Span) return Boolean;

   function Visit
     (Source : String;
      Units  : Semantic_Unit_Array;
      States : in out Visit_State_Array;
      Index  : Positive) return Results.Status;

   function Zero_Span return Source_Span;

   function Failure return Results.Status is
   begin
      return Results.Failure (Errors.Invalid_Text);
   end Failure;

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
         Category_Total => 0);
   end Invalid_Unit;

   function Is_Zero (Span : Source_Span) return Boolean is
   begin
      return Span.First = 0 or else Span.Last = 0;
   end Is_Zero;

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

   function Zero_Span return Source_Span is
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

   function Unit_Name_Span (Unit : Semantic_Unit) return Source_Span is
   begin
      return Unit.Name;
   end Unit_Name_Span;

   function Dependency_Count (Unit : Semantic_Unit) return Natural is
   begin
      return Unit.Dependency_Total;
   end Dependency_Count;

   function Dependency_Span
     (Unit  : Semantic_Unit;
      Index : Positive) return Source_Span
   is
   begin
      if Index > Unit.Dependency_Total then
         return Zero_Span;
      end if;

      return Unit.Dependencies (Index);
   end Dependency_Span;

   function Stable_ID_Count (Unit : Semantic_Unit) return Natural is
   begin
      return Unit.Stable_ID_Total;
   end Stable_ID_Count;

   function Stable_ID_Target_Span
     (Unit  : Semantic_Unit;
      Index : Positive) return Source_Span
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
   is
   begin
      if Index > Unit.Stable_ID_Total then
         return Zero_Span;
      end if;

      return Unit.Stable_IDs (Index).Value;
   end Stable_ID_Value_Span;

   function Category_Count (Unit : Semantic_Unit) return Natural is
   begin
      return Unit.Category_Total;
   end Category_Count;

   function Category_Target_Span
     (Unit  : Semantic_Unit;
      Index : Positive) return Source_Span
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
   is
   begin
      if Index > Unit.Category_Total then
         return 0;
      end if;

      return Unit.Categories (Index).Last_Value;
   end Category_Last_Value;

   function Range_Count (Unit : Semantic_Unit) return Natural is
   begin
      return Unit.Range_Total;
   end Range_Count;

   function Range_Target_Span
     (Unit  : Semantic_Unit;
      Index : Positive) return Source_Span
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
   is
   begin
      if Index > Unit.Range_Total then
         return 0;
      end if;

      return Unit.Ranges (Index).Last_Value;
   end Range_Last_Value;

end Shaping.Internal.Definition_Semantics;
