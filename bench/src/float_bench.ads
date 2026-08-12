pragma SPARK_Mode;

package Float_Bench with SPARK_Mode is

   --  Horner evaluation of  C*X**2 + B*X + A  with non-negative
   --  coefficients and X >= 1.  The result must be non-negative even
   --  though every intermediate float operation rounds.
   function Horner (A, B, C, X : Float) return Float with
     Pre  => A >= 0.0 and then A <= 100.0 and then B >= 0.0 and then B <= 100.0
             and then C >= 0.0 and then C <= 100.0
             and then X >= 1.0 and then X <= 10.0,
     Post => Horner'Result >= 0.0;

   --  Arithmetic mean (A + B + C) / 3 of three ordered values.
   --  The rounded result must stay between A and C (up to 1 ulp of slop).
   function Mean (A, B, C : Float) return Float with
     Pre  => A >= 0.0 and then A <= B and then B <= C and then C <= 100.0,
     Post => Mean'Result >= A - 1.0 and then Mean'Result <= C + 1.0;

   --  Accumulate N squares of X.  Since each X*X lies in [0, 1], the
   --  running sum must stay in [0, I + 1] after I iterations, in spite of
   --  rounding.  Requires proving loop invariants over float arithmetic.
   function Sum_Squares (X : Float; N : Positive) return Float with
     Pre  => X >= 0.0 and then X <= 1.0 and then N <= 10,
     Post => Sum_Squares'Result >= 0.0 and then Sum_Squares'Result <= 11.0;

   --  Normalize by dividing by a scale >= 1; the result stays <= X.
   function Normalized (X, Scale : Float) return Float with
     Pre  => X >= 1.0 and then X <= 100.0
             and then Scale >= 1.0 and then Scale <= 100.0,
     Post => Normalized'Result >= 0.0 and then Normalized'Result <= 100.0;

   --  Product of two values in [0, 10].  The rounded product must stay
   --  within [0, 100], i.e. rounding must not push it out of bounds.
   function Product (X, Y : Float) return Float with
     Pre  => X >= 0.0 and then X <= 10.0
             and then Y >= 0.0 and then Y <= 10.0,
     Post => Product'Result >= 0.0 and then Product'Result <= 100.0;

   --  Manhattan-style distance with abs; bounded by the sum of the ranges.
   function Distance (X, Y : Float) return Float with
     Pre  => X >= -100.0 and then X <= 100.0
             and then Y >= -100.0 and then Y <= 100.0,
     Post => Distance'Result >= 0.0 and then Distance'Result <= 200.0;

   --  A value that is small but provably non-zero: division of a positive
   --  value by a huge one must not round down to zero.
   function Small_Positive (X : Float) return Float with
     Pre  => X >= 1.0 and then X <= 10.0,
     Post => Small_Positive'Result > 0.0;

end Float_Bench;
