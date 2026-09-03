package body Shaping.Results
  with SPARK_Mode
is
   use type Errors.Error_Code;

   function Success return Status is
   begin
      return (Stored_Code => Errors.Ok);
   end Success;

   function Failure (Code : Errors.Error_Code) return Status is
      Stored : constant Errors.Error_Code :=
        (if Code = Errors.Ok then Errors.Internal_Error else Code);
   begin
      return (Stored_Code => Stored);
   end Failure;

   function Is_Success (Item : Status) return Boolean is
   begin
      return Item.Stored_Code = Errors.Ok;
   end Is_Success;

   function Code (Item : Status) return Errors.Error_Code is
   begin
      return Item.Stored_Code;
   end Code;

end Shaping.Results;
