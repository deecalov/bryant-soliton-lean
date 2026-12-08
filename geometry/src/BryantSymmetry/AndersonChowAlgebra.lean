import Mathlib.Tactic

/-! Pointwise algebra for the three-dimensional Anderson--Chow inequality.

Here `a`, `b`, `c` are the sectional curvatures of the planes 23, 13, 12,
respectively, in an orthonormal basis diagonalizing the symmetric tensor.
This file proves the polynomial inequality, including degenerate sectional
curvatures. It does not assert the differential inequality or kernel rigidity.
-/
namespace BryantVerification.Killing

set_option maxHeartbeats 1200000

def sectionalRicciSquare (a b c : ℝ) : ℝ :=
  (b + c) ^ 2 + (a + c) ^ 2 + (a + b) ^ 2

def andersonChowDiagonalDefect (a b c x y z : ℝ) : ℝ :=
  sectionalRicciSquare a b c * (x ^ 2 + y ^ 2 + z ^ 2) -
    4 * (a + b + c) * (c * x * y + b * x * z + a * y * z)

/-- A sum of squares for the determinant of the comparison quadratic form. -/
theorem andersonChow_determinant_sos (a b c : ℝ) :
    (sectionalRicciSquare a b c) ^ 3 -
        4 * (a + b + c) ^ 2 * sectionalRicciSquare a b c *
          (a ^ 2 + b ^ 2 + c ^ 2) -
        16 * (a + b + c) ^ 3 * a * b * c =
      4 * (c ^ 2 * (a - b) ^ 2 *
          (2 * a ^ 2 + 3 * a * b + 2 * b ^ 2 + c * (a + b)) +
        b ^ 2 * (a - c) ^ 2 *
          (2 * a ^ 2 + 3 * a * c + 2 * c ^ 2 + b * (a + c)) +
        a ^ 2 * (b - c) ^ 2 *
          (2 * b ^ 2 + 3 * b * c + 2 * c ^ 2 + a * (b + c))) := by
  unfold sectionalRicciSquare
  ring

theorem andersonChow_determinant_nonneg {a b c : ℝ}
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) :
    0 ≤ (sectionalRicciSquare a b c) ^ 3 -
        4 * (a + b + c) ^ 2 * sectionalRicciSquare a b c *
          (a ^ 2 + b ^ 2 + c ^ 2) -
        16 * (a + b + c) ^ 3 * a * b * c := by
  rw [andersonChow_determinant_sos]
  positivity

/-- The diagonal tensor comparison holds for every nonnegative sectional triple.
The principal-minor argument also handles a rank-one curvature operator. -/
theorem andersonChow_diagonal_defect_nonneg {a b c : ℝ}
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (x y z : ℝ) :
    0 ≤ andersonChowDiagonalDefect a b c x y z := by
  by_cases hab : a = 0 ∧ b = 0
  · rcases hab with ⟨rfl, rfl⟩
    have he : andersonChowDiagonalDefect 0 0 c x y z =
        2 * c ^ 2 * ((x - y) ^ 2 + z ^ 2) := by
      unfold andersonChowDiagonalDefect sectionalRicciSquare
      ring
    rw [he]
    positivity
  let s := a + b + c
  let d := sectionalRicciSquare a b c
  let m := d ^ 2 - 4 * s ^ 2 * c ^ 2
  let det := d ^ 3 - 4 * s ^ 2 * d * (a ^ 2 + b ^ 2 + c ^ 2) -
    16 * s ^ 3 * a * b * c
  have hbase : 0 < a ^ 2 + b ^ 2 + a * b := by
    have habpos : 0 < a ∨ 0 < b := by
      by_contra hn
      push Not at hn
      exact hab ⟨le_antisymm hn.1 ha, le_antisymm hn.2 hb⟩
    rcases habpos with h | h
    · nlinarith [sq_pos_of_pos h, sq_nonneg b, mul_nonneg ha hb]
    · nlinarith [sq_pos_of_pos h, sq_nonneg a, mul_nonneg ha hb]
  have hs : 0 ≤ s := by dsimp [s]; positivity
  have hdc : d - 2 * s * c = 2 * (a ^ 2 + b ^ 2 + a * b) := by
    dsimp [d, s, sectionalRicciSquare]
    ring
  have hdminus : 0 < d - 2 * s * c := by rw [hdc]; positivity
  have hd : 0 < d := by nlinarith [mul_nonneg hs hc]
  have hdplus : 0 < d + 2 * s * c := by positivity
  have hm : 0 < m := by
    have he : m = (d - 2 * s * c) * (d + 2 * s * c) := by dsimp [m]; ring
    rw [he]
    exact mul_pos hdminus hdplus
  have hdet : 0 ≤ det := andersonChow_determinant_nonneg ha hb hc
  have he : d * m * andersonChowDiagonalDefect a b c x y z =
      m * (d * x - 2 * s * c * y - 2 * s * b * z) ^ 2 +
        (m * y - (2 * s * a * d + 4 * s ^ 2 * b * c) * z) ^ 2 +
        d * det * z ^ 2 := by
    dsimp [m, det, andersonChowDiagonalDefect]
    dsimp [d, s, sectionalRicciSquare]
    ring
  have hprod : 0 ≤ d * m * andersonChowDiagonalDefect a b c x y z := by
    rw [he]
    positivity
  exact nonneg_of_mul_nonneg_right hprod (mul_pos hd hm)

end BryantVerification.Killing
