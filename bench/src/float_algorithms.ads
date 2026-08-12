pragma SPARK_Mode;

package Float_Algorithms with SPARK_Mode is

   type Four_Floats is array (1 .. 4) of Float;

   --  Numerically-stable online mean: M := M + (x_i - M)/i.  The running
   --  mean of values in [0,100] must stay in [0,100] through every rounded
   --  update.  A complete, loop-based numerical computation.
   function Online_Mean (Xs : Four_Floats) return Float with
     Pre  => (for all I in Xs'Range => Xs (I) >= 0.0 and then Xs (I) <= 100.0),
     Post => Online_Mean'Result >= 0.0 and then Online_Mean'Result <= 100.0;

   --  Dot product of two vectors with entries in [-1,1]; the running sum
   --  after I terms must stay within [-I, I] despite rounding.
   function Dot_Product (A, B : Four_Floats) return Float with
     Pre  => (for all I in A'Range =>
                A (I) >= -1.0 and then A (I) <= 1.0
                and then B (I) >= -1.0 and then B (I) <= 1.0),
     Post => Dot_Product'Result >= -4.0 and then Dot_Product'Result <= 4.0;

   --  Newton-Raphson iteration for sqrt(X): G := (G + X/G)/2, starting from
   --  (X+1)/2.  The iterate must stay in [1, X+1] at every step -- including
   --  the division by G (which must not be zero) and all the rounding.
   function Newton_Sqrt (X : Float) return Float with
     Pre  => X >= 1.0 and then X <= 100.0,
     Post => Newton_Sqrt'Result >= 1.0 and then Newton_Sqrt'Result <= X + 1.0;

end Float_Algorithms;
