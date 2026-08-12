pragma SPARK_Mode;

package body Float_Algorithms with SPARK_Mode is

   function Online_Mean (Xs : Four_Floats) return Float is
      M : Float := Xs (Xs'First);
   begin
      for I in Xs'First + 1 .. Xs'Last loop
         pragma Loop_Invariant (M >= 0.0 and then M <= 100.0);
         M := M + (Xs (I) - M) / Float (I);
      end loop;
      return M;
   end Online_Mean;

   function Dot_Product (A, B : Four_Floats) return Float is
      S : Float := 0.0;
   begin
      for I in A'Range loop
         pragma Loop_Invariant (S >= -Float (I - 1) and then S <= Float (I - 1));
         S := S + A (I) * B (I);
      end loop;
      return S;
   end Dot_Product;

   function Newton_Sqrt (X : Float) return Float is
      G : Float := (X + 1.0) / 2.0;
   begin
      for I in 1 .. 6 loop
         pragma Loop_Invariant (G >= 1.0 and then G <= X + 1.0);
         G := (G + X / G) / 2.0;
      end loop;
      return G;
   end Newton_Sqrt;

end Float_Algorithms;
