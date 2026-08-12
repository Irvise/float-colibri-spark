pragma SPARK_Mode;

package body Float_Bugs with SPARK_Mode is

   function Bug_Associativity (X, Y, Z : Float) return Float is
   begin
      return (X + Y) + Z;
   end Bug_Associativity;

   function Bug_Roundtrip (X, Y : Float) return Float is
   begin
      return (X / Y) * Y;
   end Bug_Roundtrip;

   function Bug_Cancellation (X, Y : Float) return Float is
   begin
      return (X + Y) - Y;
   end Bug_Cancellation;

   function Bug_Overflow_Sum (A, B : Float) return Float is
   begin
      return A + B;
   end Bug_Overflow_Sum;

   function Bug_Overflow_Square (X : Float) return Float is
   begin
      return X * X;
   end Bug_Overflow_Square;

end Float_Bugs;
