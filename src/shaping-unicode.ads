package Shaping.Unicode
  with Pure
is
   --  Return True when Value is a valid Unicode scalar value.
   --  @param Value Code point candidate.
   --  @return True for valid scalar values.
   function Is_Valid_Scalar (Value : Code_Point) return Boolean;
end Shaping.Unicode;
