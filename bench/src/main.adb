with Float_Bench;     use Float_Bench;
with Float_Hard;      use Float_Hard;
with Float_Bugs;      use Float_Bugs;
with Float_Curves;    use Float_Curves;
with Float_Real_Bugs; use Float_Real_Bugs;
with Float_Algorithms; use Float_Algorithms;

procedure Main with SPARK_Mode is
   X : constant Float := 3.0;
begin
   pragma Assert (Horner (1.0, 2.0, 3.0, X) >= 0.0);
   pragma Assert (Mean (1.0, 2.0, 4.0) >= 0.0 and then Mean (1.0, 2.0, 4.0) <= 5.0);
   pragma Assert (Sum_Squares (0.5, 5) >= 0.0 and then Sum_Squares (0.5, 5) <= 6.0);
   pragma Assert (Normalized (50.0, 2.0) <= 100.0);
   pragma Assert (Product (10.0, 10.0) <= 100.0);
   pragma Assert (Distance (-50.0, 75.0) <= 200.0);
   pragma Assert (Small_Positive (5.0) > 0.0);

   pragma Assert (Logistic (0.5) >= 0.0 and then Logistic (0.5) <= 1.0);
   pragma Assert (Harmonic_Mean (2.0, 3.0) >= 1.0 and then Harmonic_Mean (2.0, 3.0) <= 100.0);
   pragma Assert (Fraction (30.0, 70.0) >= 0.0 and then Fraction (30.0, 70.0) <= 1.0);
   pragma Assert (abs (Stable_Mean (1.0e-2, 1.0e2) - (1.0e-2 + 1.0e2) / 2.0) <= 1.0e-2);
   pragma Assert (abs (Sq_Diff (1.0005, 1.0) ) <= 1.0e-2);

   pragma Assert (Norm2 (0.5, -0.5) >= 0.0 and then Norm2 (0.5, -0.5) <= 4.0);
   pragma Assert (Cubic_Bezier (0.5, 0.0, 1.0, 1.0, 0.0) >= 0.0
                  and then Cubic_Bezier (0.5, 0.0, 1.0, 1.0, 0.0) <= 1.0);

   pragma Assert (Online_Mean ((0.0, 50.0, 100.0, 75.0)) >= 0.0
                  and then Online_Mean ((0.0, 50.0, 100.0, 75.0)) <= 100.0);
   pragma Assert (Dot_Product ((1.0, -1.0, 0.5, 0.0), (1.0, 1.0, 0.5, 1.0)) >= -4.0
                  and then Dot_Product ((1.0, -1.0, 0.5, 0.0), (1.0, 1.0, 0.5, 1.0)) <= 4.0);
   pragma Assert (Newton_Sqrt (4.0) >= 1.0 and then Newton_Sqrt (4.0) <= 5.0);

   pragma Assert (Bug_Classic_Double (0.1, 0.2) = 0.3);
   pragma Assert (Bug_Price_Total = 0.6);
   pragma Assert (Bug_Mult_Assoc (3.0, 7.0, 2.0) = 3.0 * (7.0 * 2.0));
   pragma Assert (Bug_Conversion (1.0e5) >= 0);

   pragma Assert (Bug_Associativity (0.1, 0.2, 0.3) = 0.1 + (0.2 + 0.3));
   pragma Assert (Bug_Roundtrip (10.0, 3.0) = 10.0);
   pragma Assert (Bug_Cancellation (1.0, 1.0e7) = 1.0);
   pragma Assert (Bug_Overflow_Sum (Float'Last * 0.75, Float'Last * 0.75) <= Float'Last);
   pragma Assert (Bug_Overflow_Square (1.0e19) <= Float'Last);
end Main;
