with Interfaces;
with Shaping.Faces;
with Shaping.Fonts;

--  The GSUB engine the script shapers share: a run of glyphs with feature
--  masks, the font's layout tables for one script, and the application of
--  features' lookups (types 1 to 7, with GDEF classes and lookup flags).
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

   type Item is record
      Code : Code_Point := 0;
      Glyph : Natural := 0;
      Cluster : Positive := 1;
      Mask : Mask_Type := 0;
      Cat : Category := Other;
      Pos : Position := End_Position;
      --  Formed by a ligature substitution, and split since by a multiple one.
      Ligated, Multiplied : Boolean := False;
      Syllable : Natural := 0;
   end record;

   Max_Items : constant := 3 * Max_Text + 16;
   type Item_Array is array (1 .. Max_Items) of Item;
   type Run is record
      Items : Item_Array;
      Length : Natural := 0;
   end record;

   --  The reads left to one call of Shape.
   type Counter is record
      Value : Natural := 4_000_000;
   end record;
   type Counter_Access is access all Counter;

   --  The font's layout tables for one script, and the read budget of one call.
   type Layout is record
      GSUB, GDEF : Faces.Table_View;
      Has_GSUB, Has_GDEF : Boolean := False;
      Lang, Features_At, Lookups_At : Natural := 0;
      Classes_At, Mark_Classes_At, Mark_Sets_At : Natural := 0;
      Budget : Counter_Access;
   end record;

   --  Read the font's GDEF and GSUB, under the first script record of
   --  Script_Tags (4-letter tags one after another) the font has, else DFLT.
   procedure Open (L : in out Layout; Font : Fonts.Font; Script_Tags : String);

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
