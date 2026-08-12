pragma SPARK_Mode;

package body Float_Hard with SPARK_Mode is

   function Logistic (X : Float) return Float is
   begin
      return 3.0 * X * (1.0 - X);
   end Logistic;

   function Harmonic_Mean (A, B : Float) return Float is
   begin
      return 2.0 / (1.0 / A + 1.0 / B);
   end Harmonic_Mean;

   function Fraction (X, Y : Float) return Float is
   begin
      return X / (X + Y);
   end Fraction;

   function Stable_Mean (A, B : Float) return Float is
   begin
      return A + (B - A) / 2.0;
   end Stable_Mean;

   function Sq_Diff (X, Y : Float) return Float is
   begin
      return X * X - Y * Y;
   end Sq_Diff;

end Float_Hard;
