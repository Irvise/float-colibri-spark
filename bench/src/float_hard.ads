pragma SPARK_Mode;

package Float_Hard with SPARK_Mode is

   --  One iterate of the logistic map 3*x*(1-x) on [0,1].  Even though every
   --  operation rounds, the result must stay within [0,1]: proving this needs
   --  rounding-aware monotonicity through three consecutive operations.
   function Logistic (X : Float) return Float with
     Pre  => X >= 0.0 and then X <= 1.0,
     Post => Logistic'Result >= 0.0 and then Logistic'Result <= 1.0;

   --  Harmonic mean 2/(1/A + 1/B) of two values in [1,100].  The rounded
   --  result must stay within [1,100], through two divisions and one sum.
   function Harmonic_Mean (A, B : Float) return Float with
     Pre  => A >= 1.0 and then A <= 100.0 and then B >= 1.0 and then B <= 100.0,
     Post => Harmonic_Mean'Result >= 1.0 and then Harmonic_Mean'Result <= 100.0;

   --  Fraction X/(X+Y) of two non-negative values (not both zero).  Must stay
   --  in [0,1]; requires division monotonicity under rounding.
   function Fraction (X, Y : Float) return Float with
     Pre  => X >= 0.0 and then X <= 100.0 and then Y >= 0.0 and then Y <= 100.0
             and then X + Y > 0.0,
     Post => Fraction'Result >= 0.0 and then Fraction'Result <= 1.0;

   --  Two mathematically-equal ways to compute a mean, (A+B)/2 vs
   --  A + (B-A)/2.  They must agree to within 1e-2 for all inputs.  This is
   --  a rounding-error-magnitude bound; without the SPARK float lemma library
   --  no prover can discharge it automatically.
   function Stable_Mean (A, B : Float) return Float with
     Pre  => A >= 1.0e-3 and then A <= 1.0e3 and then B >= 1.0e-3 and then B <= 1.0e3,
     Post => abs (Stable_Mean'Result - (A + B) / 2.0) <= 1.0e-2;

   --  Error propagation through a difference of squares: small input
   --  differences stay small in the output (X*X - Y*Y with |X-Y| <= 1e-3).
   --  Also a rounding-error bound, hard without the lemma library.
   function Sq_Diff (X, Y : Float) return Float with
     Pre  => X >= 1.0 and then X <= 2.0 and then Y >= 1.0 and then Y <= 2.0
             and then abs (X - Y) <= 1.0e-3,
     Post => abs (Sq_Diff'Result) <= 1.0e-2;

end Float_Hard;
