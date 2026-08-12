pragma SPARK_Mode;

package Float_Curves with SPARK_Mode is

   --  Squared Euclidean norm  X*X + Y*Y  of a vector in [-1,1]^2.  The result
   --  must stay in [0,4] even though every operation rounds.  Hard-valid:
   --  proving the upper bound needs rounding-aware monotonicity of + and *.
   function Norm2 (X, Y : Float) return Float with
     Pre  => X >= -1.0 and then X <= 1.0 and then Y >= -1.0 and then Y <= 1.0,
     Post => Norm2'Result >= 0.0 and then Norm2'Result <= 4.0;

   --  Point on a cubic Bezier curve with all control points in [0,1].  The
   --  mathematical convex-hull property says the point stays in [0,1], but
   --  the rounded evaluation of the Bernstein coefficients can push it
   --  slightly out of range -- a very subtle, realistic graphics bug.
   function Cubic_Bezier (T, P0, P1, P2, P3 : Float) return Float with
     Pre  => T >= 0.0 and then T <= 1.0
             and then P0 >= 0.0 and then P0 <= 1.0
             and then P1 >= 0.0 and then P1 <= 1.0
             and then P2 >= 0.0 and then P2 <= 1.0
             and then P3 >= 0.0 and then P3 <= 1.0,
     Post => Cubic_Bezier'Result >= 0.0 and then Cubic_Bezier'Result <= 1.0;

end Float_Curves;
