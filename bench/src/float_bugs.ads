pragma SPARK_Mode;

package Float_Bugs with SPARK_Mode is

   --  DELIBERATE BUG: float addition is not associative.  The body computes
   --  (X + Y) + Z but the postcondition claims it equals X + (Y + Z).  For
   --  example (0.1 + 0.2) + 0.3 /= 0.1 + (0.2 + 0.3).  A solver with good
   --  floating-point reasoning should produce a concrete counterexample.
   function Bug_Associativity (X, Y, Z : Float) return Float with
     Pre  => X >= 0.0 and then X <= 1.0 and then Y >= 0.0 and then Y <= 1.0
             and then Z >= 0.0 and then Z <= 1.0,
     Post => Bug_Associativity'Result = X + (Y + Z);

   --  DELIBERATE BUG: division does not round-trip.  (X/Y)*Y /= X in general.
   function Bug_Roundtrip (X, Y : Float) return Float with
     Pre  => X >= 1.0 and then X <= 100.0 and then Y >= 3.0 and then Y <= 13.0,
     Post => Bug_Roundtrip'Result = X;

   --  DELIBERATE BUG: catastrophic cancellation.  (X + Y) - Y loses the small
   --  value of X when Y is much larger than X, so the result is not X.
   function Bug_Cancellation (X, Y : Float) return Float with
     Pre  => X >= 1.0 and then X <= 100.0 and then Y >= 1.0e7 and then Y <= 1.0e8,
     Post => Bug_Cancellation'Result = X;

   --  DELIBERATE BUG: adding two large values overflows even though each one
   --  individually is a valid float.  The sum is not representable.
   function Bug_Overflow_Sum (A, B : Float) return Float with
     Pre  => A > Float'Last / 2.0 and then B > Float'Last / 2.0,
     Post => Bug_Overflow_Sum'Result <= Float'Last;

   --  DELIBERATE BUG: squaring a moderately large value overflows
   --  (X > sqrt(Float'Last) makes X*X infinite).
   function Bug_Overflow_Square (X : Float) return Float with
     Pre  => X >= 1.0 and then X <= 1.0e20,
     Post => Bug_Overflow_Square'Result <= Float'Last;

end Float_Bugs;
