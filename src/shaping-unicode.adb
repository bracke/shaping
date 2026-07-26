package body Shaping.Unicode is

   function Is_Valid_Scalar (Value : Code_Point) return Boolean is
   begin
      return Value <= 16#10_FFFF#
        and then not (Value in 16#D800# .. 16#DFFF#);
   end Is_Valid_Scalar;

end Shaping.Unicode;
