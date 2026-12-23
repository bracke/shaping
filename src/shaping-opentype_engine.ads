with Interfaces;
with Shaping.Faces;
with Shaping.Fonts;

--  The OpenType layout engine the script shapers share: a run of glyphs with
--  feature masks, the font's GSUB or GPOS for one script, and the application
--  of features' lookups (GSUB types 1 to 7 and GPOS types 1 to 9, with GDEF
--  classes and lookup flags). Positioning follows HarfBuzz: glyphs in logical
--  order, advances and offsets in design units, attachments resolved last.
private package Shaping.OpenType_Engine is

   --  The most scalars a shaper takes at once.
   Max_Text : constant := 256;

   subtype Mask_Type is Interfaces.Unsigned_32;

   Malformed, Exhausted, Too_Long : exception;

   --  Character categories and positions in a syllable, after OpenType's
   --  Indic model. Positions are listed in the order of the initial sort.
   type Category is
     (Other, Consonant, Ra, Vowel, Matra, Halant, Nukta, Modifier, ZWJ, ZWNJ, Placeholder);
   type Position is
     (Reph_Position, Pre_Matra, Pre_Consonant, Base_Consonant, After_Main, Before_Sub, Below_Consonant,
      After_Sub, Post_Consonant, After_Post, Syllable_Modifier, End_Position);
   All_Masks : constant Mask_Type := Mask_Type'Last;
   type Attachment is (No_Attachment, Mark_Attachment, Cursive_Attachment);

   type Item is record
      Code : Code_Point := 0;
      Glyph : Natural := 0;
      Cluster : Positive := 1;
      Mask : Mask_Type := 0;
      Cat : Category := Other;
      Pos : Position := End_Position;
      --  Formed by a ligature substitution, and split since by a multiple one.
      Ligated, Multiplied : Boolean := False;
      --  Changed by any substitution, until a shaper clears it; and the index
      --  from 0 of the glyph among those a multiple substitution gave.
      Substituted : Boolean := False;
      Component : Natural := 0;
      --  HarfBuzz's ligature properties: a ligature's id and its number of
      --  components, or a mark's id of the ligature it sits in and the
      --  component (from 1) it belongs to; 0 for none.
      Lig_Id, Lig_Comps, Lig_Comp : Natural := 0;
      --  The shaper's own category of the scalar, for shapers other than Indic.
      Kind : Natural := 0;
      Syllable : Natural := 0;
      --  Positioning: the pen advance, the offset from the pen, and the glyph
      --  this one attaches to, Attach_Chain items away.
      X_Advance, X_Offset, Y_Offset : Integer := 0;
      Attach_Chain : Integer := 0;
      Attach_Kind : Attachment := No_Attachment;
   end record;

   Max_Items : constant := 3 * Max_Text + 16;
   type Item_Array is array (1 .. Max_Items) of Item;
   type Run is record
      Items : Item_Array;
      Length : Natural := 0;
      --  The last ligature id given, cycling through 1 .. 7 as HarfBuzz's do.
      Last_Lig_Id : Natural := 0;
      --  Whether a lookup's context stays in the syllable of the glyph it
      --  applies at, HarfBuzz's per-syllable features: a glyph that is not
      --  skipped and is of another syllable ends the match.
      Per_Syllable : Boolean := False;
   end record;

   --  The reads left to one call of Shape.
   type Counter is record
      Value : Natural := 4_000_000;
   end record;
   type Counter_Access is access all Counter;

   --  The font's layout tables for one script, and the read budget of one call.
   --  Table is the GSUB, or the GPOS when Positioning; Right_To_Left is the
   --  run's direction, which cursive attachment follows.
   type Layout is record
      Table, GDEF : Faces.Table_View;
      Has_Table, Has_GDEF : Boolean := False;
      Positioning, Right_To_Left : Boolean := False;
      --  Whether a script record of Script_Tags was found, rather than DFLT.
      Own_Script : Boolean := False;
      Lang, Features_At, Lookups_At : Natural := 0;
      Classes_At, Mark_Classes_At, Mark_Sets_At : Natural := 0;
      Budget : Counter_Access;
   end record;

   --  Read the font's GDEF and its GSUB, or its GPOS when Positioning, under
   --  the first script record of Script_Tags (4-letter tags one after
   --  another) the font has, else DFLT.
   procedure Open (L : in out Layout; Font : Fonts.Font; Script_Tags : String; Positioning : Boolean := False);

   --  Whether the opened table has a language system for the script.
   function Has_Script (L : Layout) return Boolean is (L.Has_Table and then L.Lang /= 0);

   --  Whether GDEF mark glyphs' advances are zeroed, before the GPOS
   --  lookups or after them, as HarfBuzz's shapers choose.
   type Mark_Widths is (Kept, Zeroed_First, Zeroed_Last);

   --  Position a run with a GPOS layout: each glyph's advance from hmtx,
   --  then the lookups of abvm, blwm, curs, dist, kern, mark and mkmk, with
   --  mark glyphs' advances zeroed as Marks says (without a GPOS the offset
   --  moves back by the advance); then each attached glyph's offset
   --  accumulates that of the glyph it attaches to.
   procedure Position_Run (L : Layout; R : in out Run; Font : Fonts.Font; Marks : Mark_Widths);

   Max_Context : constant := 64;
   type Positions is array (1 .. Max_Context) of Natural;

   --  A stage: the lookups of some features, in lookup order, each with the
   --  masks of the features naming it.
   type Feature_Mask is record
      Tag : String (1 .. 4);
      Mask : Mask_Type;
   end record;
   type Feature_Masks is array (Positive range <>) of Feature_Mask;

   --  Apply the stage's lookups to every glyph whose mask meets a feature's.
   procedure Apply_Stage (L : Layout; R : in out Run; Stage : Feature_Masks);

   --  Whether the feature's lookups change the glyph sequence.
   function Would_Substitute (L : Layout; Glyphs : Positions; Count : Positive; Tag : String) return Boolean;

end Shaping.OpenType_Engine;
