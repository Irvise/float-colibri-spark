pragma SPARK_Mode;

package body Float_Bench with SPARK_Mode is

   --  ((C * X + B) * X + A)
   function Horner (A, B, C, X : Float) return Float is
      R : Float := C;
   begin
      pragma Assert (R >= 0.0);
      R := R * X + B;
      pragma Assert (R >= B);
      R := R * X + A;
      pragma Assert (R >= A);
      return R;
   end Horner;

   --  (A + B + C) / 3.0
   function Mean (A, B, C : Float) return Float is
      S : Float := A + B;
   begin
      pragma Assert (S >= A and then S >= B);
      S := S + C;
      pragma Assert (S >= C and then S >= A);
      return S / 3.0;
   end Mean;

   --  S = sum over I in 1..N of X*X
   function Sum_Squares (X : Float; N : Positive) return Float is
      S : Float := 0.0;
   begin
      for I in 1 .. N loop
         pragma Loop_Invariant (S >= 0.0 and then S <= Float (I - 1) + 1.0);
         S := S + X * X;
      end loop;
      return S;
   end Sum_Squares;

   --  X / Scale
   function Normalized (X, Scale : Float) return Float is
   begin
      return X / Scale;
   end Normalized;

   --  X * Y
   function Product (X, Y : Float) return Float is
   begin
      return X * Y;
   end Product;

   --  abs X + abs Y
   function Distance (X, Y : Float) return Float is
   begin
      return abs X + abs Y;
   end Distance;

   --  X / 100000.0
   function Small_Positive (X : Float) return Float is
   begin
      return X / 100000.0;
   end Small_Positive;

end Float_Bench;
