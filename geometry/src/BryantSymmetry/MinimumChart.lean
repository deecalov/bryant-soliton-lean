import BryantSymmetry.PositiveMorse
import DifferentialGeometry.Topology.Morse.NormalForm.Manifold
import DifferentialGeometry.Topology.Morse.RegularLevel.NoCriticalValues

noncomputable section
open Set
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 0
namespace BryantVerification.PotentialTopology
open DifferentialGeometry.Topology.Morse DifferentialGeometry.Topology.Morse.CellAttachment
section MorseChart
variable {n : ℕ} {H : Type*} [TopologicalSpace H] {M : Type*} [TopologicalSpace M]
  [ChartedSpace H M] {I : ModelWithCorners ℝ (MorseModel n) H} [I.Boundaryless]
  [IsManifold I ∞ M] {f : M → ℝ} {p : M}
private theorem positive_minimum_index_zero (hf : ContMDiff I 𝓘(ℝ, ℝ) ∞ f)
    (hnd : IsNondegenerateCriticalPointAt I f p) (hmin : ∀ x, f p ≤ f x) :
    sigNeg (chartHessianAt
      (g := fun y => f ((extChartAt I p).symm y)) (extChartAt I p p)) = 0 := by
  classical
  let Q := chartHessianAt (g := fun y => f ((extChartAt I p).symm y)) (extChartAt I p p)
  let k := sigNeg Q
  have hk : k ≤ n := by
    have hdim : Module.finrank ℝ (MorseModel n) = n := by simp [MorseModel]
    exact hdim ▸ sigPos_le_finrank (-Q)
  obtain ⟨R, hR, Φ, _, _, _, _, hnormal, _⟩ := morse_lemma I f hf p k hk hnd rfl
  by_contra hzero
  have hkpos : 0 < k := Nat.pos_of_ne_zero hzero
  let u : EuclideanSpace ℝ (Fin k) := EuclideanSpace.single ⟨0, hkpos⟩ 1
  have hu : ‖u‖ = 1 := by simp [u, EuclideanSpace.single, PiLp.norm_single]
  have hsqrt : Real.sqrt (2 * (R ^ 2 / 2)) = R := by
    rw [show 2 * (R ^ 2 / 2) = R ^ 2 by ring, Real.sqrt_sq hR.le]
  have hbound : morseNorm n (cellMap R u) ≤ R := by
    have h := norm_cellMap_le hk (R ^ 2 / 2) R (hsqrt.le) u hu.le
    rw [hsqrt] at h
    exact h
  have heq := hnormal (cellMap R u) hbound
  rw [morseNormalForm_cellMap, hu] at heq
  have hle := hmin (Φ (cellMap R u))
  nlinarith [sq_pos_of_pos hR]

theorem exists_positive_minimum_chart (hf : ContMDiff I 𝓘(ℝ, ℝ) ∞ f)
    (hnd : IsNondegenerateCriticalPointAt I f p) (hmin : ∀ x, f p ≤ f x) :
    ∃ R : ℝ, 0 < R ∧
      ∃ Φ : PartialDiffeomorph 𝓘(ℝ, EuclideanSpace ℝ (Fin n)) I
          (EuclideanSpace ℝ (Fin n)) M ∞,
        Φ.source = Metric.ball 0 R ∧ Φ 0 = p ∧
          ∀ y ∈ Φ.source, f (Φ y) = f p + ‖y‖ ^ 2 / 2 := by
  obtain ⟨R, hR, Φ, _, _, hΦ0, hsource, hnormal, _, _, R', hR', hΦ, hΦinv⟩ :=
    morse_lemma I f hf p 0 (Nat.zero_le n) hnd (positive_minimum_index_zero hf hnd hmin)
  let L := PiLp.continuousLinearEquiv 2 ℝ (fun _ : Fin n => ℝ)
  let e := L.toHomeomorph.toOpenPartialHomeomorph.trans Φ
  let r := min R R'
  have hr : 0 < r := lt_min hR hR'
  have hLnorm (y : EuclideanSpace ℝ (Fin n)) : morseNorm n (L y) = ‖y‖ := rfl
  have hball (y : EuclideanSpace ℝ (Fin n)) (hy : y ∈ Metric.ball 0 r) :
      morseNorm n (L y) < r := by simpa only [hLnorm, Metric.mem_ball, dist_zero_right] using hy
  have hsub : Metric.ball 0 r ⊆ e.source := by
    intro y hy
    exact ⟨mem_univ _, hsource (L y) ((hball y hy).le.trans (min_le_left _ _))⟩
  let e' := e.restrOpen (Metric.ball 0 r) Metric.isOpen_ball
  have he'S : e'.source = Metric.ball 0 r := inter_eq_right.mpr hsub
  have hLball : MapsTo L (Metric.ball 0 r) (Metric.ball 0 R') := by
    intro y hy
    rw [Metric.mem_ball, dist_zero_right]
    exact (morseNorm_piNorm_le (L y)).trans_lt ((hball y hy).trans_le (min_le_right _ _))
  have hforward : ContMDiffOn 𝓘(ℝ, EuclideanSpace ℝ (Fin n)) I ∞ e' e'.source := by
    rw [he'S]
    exact hΦ.comp L.contDiff.contMDiff.contMDiffOn hLball
  have hinvsub : e'.target ⊆ Φ '' Metric.ball 0 R' := by
    intro x hx
    have hy : e'.symm x ∈ Metric.ball 0 r := he'S ▸ e'.map_target hx
    exact ⟨L (e'.symm x), hLball hy, e'.right_inv hx⟩
  have hinverse : ContMDiffOn I 𝓘(ℝ, EuclideanSpace ℝ (Fin n)) ∞ e'.symm e'.target := by
    exact L.symm.contDiff.contMDiff.comp_contMDiffOn (hΦinv.mono hinvsub)
  refine ⟨r, hr, ⟨e'.toPartialEquiv, e'.open_source, e'.open_target, hforward, hinverse⟩,
    he'S, ?_, ?_⟩
  · change Φ (L 0) = p
    simpa only [map_zero] using hΦ0
  · intro y hy
    change f (Φ (L y)) = f p + ‖y‖ ^ 2 / 2
    have heq := hnormal (L y) ((hball y (he'S ▸ hy)).le.trans (min_le_left _ _))
    rw [morseNormalForm] at heq
    have hsum : (∑ j : Fin (n - 0), (L y (posIdx (Nat.zero_le n) j)) ^ 2) = ‖y‖ ^ 2 := by
      simpa [posIdx, L] using (EuclideanSpace.real_norm_sq_eq y).symm
    rw [hsum] at heq
    simpa [div_eq_mul_inv, mul_comm] using heq



end MorseChart

theorem proper_unique_minimum_small_sublevel
    {X : Type*} [TopologicalSpace X] [T2Space X] {F : X → ℝ} {p : X}
    (hF : Continuous F) (hcompact : ∀ a, IsCompact {x | F x ≤ a})
    (hmin : ∀ x, x ≠ p → F p < F x)
    {U : Set X} (hU : IsOpen U) (hp : p ∈ U) :
    ∃ ε : ℝ, 0 < ε ∧ {x | F x ≤ F p + ε} ⊆ U := by
  classical
  let K := {x | F x ≤ F p + 1} ∩ Uᶜ
  have hK : IsCompact K := (hcompact (F p + 1)).inter_right hU.isClosed_compl
  by_cases hne : K.Nonempty
  · obtain ⟨q, hq, hqmin⟩ := hK.exists_isMinOn hne hF.continuousOn
    have hqp : q ≠ p := fun heq => hq.2 (heq ▸ hp)
    let ε := min 1 ((F q - F p) / 2)
    have hε : 0 < ε := lt_min zero_lt_one (by linarith [hmin q hqp])
    refine ⟨ε, hε, ?_⟩
    intro x hx
    by_contra hxU
    have hxK : x ∈ K := ⟨by dsimp at hx ⊢; linarith [min_le_left (1 : ℝ) ((F q - F p) / 2)], hxU⟩
    have hle := hqmin hxK
    change F q ≤ F x at hle
    have hεle : ε ≤ (F q - F p) / 2 := min_le_right _ _
    change F x ≤ F p + ε at hx
    linarith [hmin q hqp]
  · refine ⟨1, zero_lt_one, ?_⟩
    intro x hx
    by_contra hxU
    exact hne ⟨x, hx, hxU⟩

end BryantVerification.PotentialTopology

