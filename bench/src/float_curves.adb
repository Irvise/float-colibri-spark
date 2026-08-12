pragma SPARK_Mode;

package body Float_Curves with SPARK_Mode is

   function Norm2 (X, Y : Float) return Float is
   begin
      return X * X + Y * Y;
   end Norm2;

   function Cubic_Bezier (T, P0, P1, P2, P3 : Float) return Float is
      U : constant Float := 1.0 - T;
   begin
      return U * U * U * P0
             + 3.0 * U * U * T * P1
             + 3.0 * U * T * T * P2
             + T * T * T * P3;
   end Cubic_Bezier;

end Float_Curves;
