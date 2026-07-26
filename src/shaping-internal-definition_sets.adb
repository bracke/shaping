with Shaping.Errors;
with Shaping.Internal.Definition_Lexer;

package body Shaping.Internal.Definition_Sets is
   use type Definition_Lexer.Source_Position;

   type Visit_State is (Unvisited, Visiting, Visited);

   type Visit_State_Array is array (Positive range 1 .. Max_Units) of Visit_State;

   function Failure return Results.Status;

   function Find_Unit
     (Set    : Definition_Set;
      Source : not null Source_Text_Access;
      Name   : Source_Span) return Natural;

   function Has_Duplicate_Category_Targets (Set : Definition_Set) return Boolean;

   function Has_Duplicate_Range_Targets (Set : Definition_Set) return Boolean;

   function Has_Duplicate_Stable_IDs (Set : Definition_Set) return Boolean;

   function Is_Zero (Span : Source_Span) return Boolean;

   function Same_Text
     (Left_Source  : String;
      Left         : Source_Span;
      Right_Source : String;
      Right        : Source_Span) return Boolean;

   function Span_In_Source
     (Source : String;
      Span   : Source_Span) return Boolean;

   function Visit
     (Set    : Definition_Set;
      States : in out Visit_State_Array;
      Index  : Positive) return Results.Status;

   function Failure return Results.Status is
   begin
      return Results.Failure (Errors.Invalid_Text);
   end Failure;

   function Find_Unit
     (Set    : Definition_Set;
      Source : not null Source_Text_Access;
      Name   : Source_Span) return Natural
   is
      Candidate_Name : Source_Span;
   begin
      for Index in 1 .. Set.Unit_Total loop
         Candidate_Name :=
           Definition_Semantics.Unit_Name_Span (Set.Units (Index));

         if Same_Text
           (Source.all,
            Name,
            Set.Sources (Index).all,
            Candidate_Name)
         then
            return Index;
         end if;
      end loop;

      return 0;
   end Find_Unit;

   function Has_Duplicate_Category_Targets (Set : Definition_Set) return Boolean is
      Left_Count : Natural;
      Right_Count : Natural;
      Left_Target : Source_Span;
      Right_Target : Source_Span;
   begin
      for Left_Unit in 1 .. Set.Unit_Total loop
         Left_Count := Definition_Semantics.Category_Count (Set.Units (Left_Unit));

         for Left_Index in 1 .. Left_Count loop
            Left_Target :=
              Definition_Semantics.Category_Target_Span
                (Set.Units (Left_Unit), Left_Index);

            for Right_Unit in Left_Unit .. Set.Unit_Total loop
               Right_Count :=
                 Definition_Semantics.Category_Count (Set.Units (Right_Unit));

               for Right_Index in 1 .. Right_Count loop
                  if Right_Unit /= Left_Unit or else Right_Index > Left_Index then
                     Right_Target :=
                       Definition_Semantics.Category_Target_Span
                         (Set.Units (Right_Unit), Right_Index);

                     if Same_Text
                       (Set.Sources (Left_Unit).all,
                        Left_Target,
                        Set.Sources (Right_Unit).all,
                        Right_Target)
                     then
                        return True;
                     end if;
                  end if;
               end loop;
            end loop;
         end loop;
      end loop;

      return False;
   end Has_Duplicate_Category_Targets;

   function Has_Duplicate_Range_Targets (Set : Definition_Set) return Boolean is
      Left_Count : Natural;
      Right_Count : Natural;
      Left_Target : Source_Span;
      Right_Target : Source_Span;
   begin
      for Left_Unit in 1 .. Set.Unit_Total loop
         Left_Count := Definition_Semantics.Range_Count (Set.Units (Left_Unit));

         for Left_Index in 1 .. Left_Count loop
            Left_Target :=
              Definition_Semantics.Range_Target_Span
                (Set.Units (Left_Unit), Left_Index);

            for Right_Unit in Left_Unit .. Set.Unit_Total loop
               Right_Count := Definition_Semantics.Range_Count (Set.Units (Right_Unit));

               for Right_Index in 1 .. Right_Count loop
                  if Right_Unit /= Left_Unit or else Right_Index > Left_Index then
                     Right_Target :=
                       Definition_Semantics.Range_Target_Span
                         (Set.Units (Right_Unit), Right_Index);

                     if Same_Text
                       (Set.Sources (Left_Unit).all,
                        Left_Target,
                        Set.Sources (Right_Unit).all,
                        Right_Target)
                     then
                        return True;
                     end if;
                  end if;
               end loop;
            end loop;
         end loop;
      end loop;

      return False;
   end Has_Duplicate_Range_Targets;

   function Has_Duplicate_Stable_IDs (Set : Definition_Set) return Boolean is
      Left_Count : Natural;
      Right_Count : Natural;
      Left_Target : Source_Span;
      Left_Value : Source_Span;
      Right_Target : Source_Span;
      Right_Value : Source_Span;
   begin
      for Left_Unit in 1 .. Set.Unit_Total loop
         Left_Count := Definition_Semantics.Stable_ID_Count (Set.Units (Left_Unit));

         for Left_Index in 1 .. Left_Count loop
            Left_Target :=
              Definition_Semantics.Stable_ID_Target_Span
                (Set.Units (Left_Unit), Left_Index);
            Left_Value :=
              Definition_Semantics.Stable_ID_Value_Span
                (Set.Units (Left_Unit), Left_Index);

            for Right_Unit in Left_Unit .. Set.Unit_Total loop
               Right_Count :=
                 Definition_Semantics.Stable_ID_Count (Set.Units (Right_Unit));

               for Right_Index in 1 .. Right_Count loop
                  if Right_Unit /= Left_Unit or else Right_Index > Left_Index then
                     Right_Target :=
                       Definition_Semantics.Stable_ID_Target_Span
                         (Set.Units (Right_Unit), Right_Index);
                     Right_Value :=
                       Definition_Semantics.Stable_ID_Value_Span
                         (Set.Units (Right_Unit), Right_Index);

                     if Same_Text
                       (Set.Sources (Left_Unit).all,
                        Left_Target,
                        Set.Sources (Right_Unit).all,
                        Right_Target)
                       or else Same_Text
                         (Set.Sources (Left_Unit).all,
                          Left_Value,
                          Set.Sources (Right_Unit).all,
                          Right_Value)
                     then
                        return True;
                     end if;
                  end if;
               end loop;
            end loop;
         end loop;
      end loop;

      return False;
   end Has_Duplicate_Stable_IDs;

   function Is_Zero (Span : Source_Span) return Boolean is
   begin
      return Span.First = 0 or else Span.Last = 0;
   end Is_Zero;

   function Same_Text
     (Left_Source  : String;
      Left         : Source_Span;
      Right_Source : String;
      Right        : Source_Span) return Boolean
   is
      Left_Length : Natural;
      Right_Length : Natural;
   begin
      if not Span_In_Source (Left_Source, Left)
        or else not Span_In_Source (Right_Source, Right)
      then
         return False;
      end if;

      Left_Length := Natural (Left.Last - Left.First) + 1;
      Right_Length := Natural (Right.Last - Right.First) + 1;

      if Left_Length /= Right_Length then
         return False;
      end if;

      for Offset in 0 .. Left_Length - 1 loop
         if Left_Source (Natural (Left.First) + Offset)
           /= Right_Source (Natural (Right.First) + Offset)
         then
            return False;
         end if;
      end loop;

      return True;
   end Same_Text;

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

   function Visit
     (Set    : Definition_Set;
      States : in out Visit_State_Array;
      Index  : Positive) return Results.Status
   is
      Dependency : Source_Span;
      Dependency_Index : Natural;
      Status : Results.Status;
   begin
      if States (Index) = Visiting then
         return Failure;
      elsif States (Index) = Visited then
         return Results.Success;
      end if;

      States (Index) := Visiting;

      for Dependency_Number in 1 .. Definition_Semantics.Dependency_Count (Set.Units (Index)) loop
         Dependency :=
           Definition_Semantics.Dependency_Span (Set.Units (Index), Dependency_Number);
         Dependency_Index := Find_Unit (Set, Set.Sources (Index), Dependency);

         if Dependency_Index = 0 then
            return Failure;
         end if;

         Status := Visit (Set, States, Dependency_Index);
         if not Results.Is_Success (Status) then
            return Status;
         end if;
      end loop;

      States (Index) := Visited;
      return Results.Success;
   end Visit;

   function Build
     (Inputs : Source_Unit_Input_Array;
      Set    : out Definition_Set) return Results.Status
   is
      Parsed : Definition_Parser.Parsed_Unit;
      States : Visit_State_Array := [others => Unvisited];
      Status : Results.Status;
   begin
      Set := (Sources => [others => null],
              Units => [others => Definition_Semantics.Empty_Unit],
              Unit_Total => 0);

      if Inputs'Length = 0 or else Inputs'Length > Max_Units then
         return Failure;
      end if;

      for Input_Index in Inputs'Range loop
         if Inputs (Input_Index).Source = null
           or else not Span_In_Source
             (Inputs (Input_Index).Source.all, Inputs (Input_Index).Unit_Name)
         then
            Set.Unit_Total := 0;
            return Failure;
         end if;

         Status := Definition_Parser.Parse (Inputs (Input_Index).Source, Parsed);
         if not Results.Is_Success (Status) then
            Set.Unit_Total := 0;
            return Status;
         end if;

         Set.Unit_Total := Set.Unit_Total + 1;
         Set.Sources (Set.Unit_Total) := Inputs (Input_Index).Source;
         Status :=
           Definition_Semantics.Validate_Unit
             (Inputs (Input_Index).Source,
              Inputs (Input_Index).Unit_Name,
              Parsed,
              Set.Units (Set.Unit_Total));
         if not Results.Is_Success (Status) then
            Set.Unit_Total := 0;
            return Status;
         end if;
      end loop;

      for Index in 1 .. Set.Unit_Total loop
         for Previous in 1 .. Index - 1 loop
            if Same_Text
              (Set.Sources (Previous).all,
               Definition_Semantics.Unit_Name_Span (Set.Units (Previous)),
               Set.Sources (Index).all,
               Definition_Semantics.Unit_Name_Span (Set.Units (Index)))
            then
               Set.Unit_Total := 0;
               return Failure;
            end if;
         end loop;
      end loop;

      if Has_Duplicate_Stable_IDs (Set) then
         Set.Unit_Total := 0;
         return Failure;
      end if;

      if Has_Duplicate_Category_Targets (Set)
        or else Has_Duplicate_Range_Targets (Set)
      then
         Set.Unit_Total := 0;
         return Failure;
      end if;

      for Index in 1 .. Set.Unit_Total loop
         Status := Visit (Set, States, Index);
         if not Results.Is_Success (Status) then
            Set.Unit_Total := 0;
            return Status;
         end if;
      end loop;

      return Results.Success;
   end Build;

   function Unit_Count (Set : Definition_Set) return Natural is
   begin
      return Set.Unit_Total;
   end Unit_Count;

   function Unit
     (Set   : Definition_Set;
      Index : Positive) return Definition_Semantics.Semantic_Unit
   is
   begin
      if Index > Set.Unit_Total then
         return Definition_Semantics.Empty_Unit;
      end if;

      return Set.Units (Index);
   end Unit;
end Shaping.Internal.Definition_Sets;
