pragma SPARK_Mode;

package body Float_Real_Bugs with SPARK_Mode is

   function Bug_Classic_Double (A, B : Long_Float) return Long_Float is
   begin
      return A + B;
   end Bug_Classic_Double;

   function Bug_Price_Total return Long_Float is
      S : Long_Float := 0.0;
   begin
      S := S + 0.1;
      S := S + 0.2;
      S := S + 0.3;
      return S;
   end Bug_Price_Total;

   function Bug_Mult_Assoc (X, Y, Z : Float) return Float is
   begin
      return (X * Y) * Z;
   end Bug_Mult_Assoc;

   function Bug_Conversion (X : Float) return Short_Integer is
   begin
      return Short_Integer (X);
   end Bug_Conversion;

end Float_Real_Bugs;
