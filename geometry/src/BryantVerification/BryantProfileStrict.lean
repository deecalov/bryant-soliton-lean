import BryantVerification.Geometry

namespace BryantVerification

theorem normalizedTipSlope_neg {n : ℝ} (hn : 2 < n) : normalizedTipSlope n < 0 := by
  unfold normalizedTipSlope
  exact div_neg_of_neg_of_pos (neg_neg_of_pos (sq_pos_of_ne_zero (by linarith)))
    (mul_pos (by linarith) (by linarith))

end BryantVerification
