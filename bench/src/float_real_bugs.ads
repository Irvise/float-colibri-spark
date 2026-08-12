pragma SPARK_Mode;

package Float_Real_Bugs with SPARK_Mode is

   --  Real-world bug: 0.1 + 0.2 /= 0.3 in double precision.  (Note: if the
   --  two operands are written as constants, gnat2why constant-folds the sum
   --  in exact rational arithmetic and "proves" 0.1+0.2=0.3; with symbolic
   --  operands the correct IEEE rounding applies and the bug is found.)
   function Bug_Classic_Double (A, B : Long_Float) return Long_Float with
     Post => Bug_Classic_Double'Result = 0.3;

   --  Real-world bug (money / decimal arithmetic): 0.1 + 0.2 + 0.3 /= 0.6
   --  in double precision (it is 0.6000000000000001).  Summing three
   --  "clean" prices does not add up.
   function Bug_Price_Total return Long_Float with
     Post => Bug_Price_Total'Result = 0.6;

   --  Real-world bug: float multiplication is not associative, so
   --  (X*Y)*Z /= X*(Y*Z) in general.
   function Bug_Mult_Assoc (X, Y, Z : Float) return Float with
     Pre  => X >= 1.0 and then X <= 10.0 and then Y >= 1.0 and then Y <= 10.0
             and then Z >= 1.0 and then Z <= 10.0,
     Post => Bug_Mult_Assoc'Result = X * (Y * Z);

   --  Real-world bug (Ariane 5): converting a large Float to a 16-bit integer
   --  overflows the target range.  X in [0, 1e5] is far beyond
   --  Short_Integer'Range (-32768 .. 32767), so the conversion check fails.
   function Bug_Conversion (X : Float) return Short_Integer with
     Pre  => X >= 0.0 and then X <= 1.0e5,
     Post => Bug_Conversion'Result >= 0;

end Float_Real_Bugs;
