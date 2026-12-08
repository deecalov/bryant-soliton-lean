import BryantSymmetry.HeatCutoffIdentity

noncomputable section
open MeasureTheory LineDeriv
open scoped ENNReal LineDeriv MatrixOrder
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

def heatFirstSixNorm (b : OrthonormalBasis (Fin 3) ℝ E3) (f : SchwartzMap ST3 ℂ) : ℝ :=
  ∑ i, lpNorm (∂_{heatSpaceDirection (b i)} f : SchwartzMap ST3 ℂ) 6 volume

def heatFirstSixNormOn (b : OrthonormalBasis (Fin 3) ℝ E3) (f : SchwartzMap ST3 ℂ)
    (Ω : Set ST3) : ℝ :=
  ∑ i, lpNorm (Ω.indicator (∂_{heatSpaceDirection (b i)} f : SchwartzMap ST3 ℂ)) 6 volume

theorem cutoff_mul_restrict_Lsix (c f : ST3 → ℂ) (Ω : Set ST3)
    (hf : MemLp f 6 volume) (hc : AEStronglyMeasurable c volume) (hΩ : MeasurableSet Ω)
    {K : ℝ} (hK : 0 ≤ K) (hs : Function.support c ⊆ Ω) (hb : ∀ z, ‖c z‖ ≤ K) :
    MemLp (fun z => c z * f z) 6 volume ∧
      lpNorm (fun z => c z * f z) 6 volume ≤ K * lpNorm (Ω.indicator f) 6 volume := by
  classical
  have he : (fun z => c z * Ω.indicator f z) = (fun z => c z * f z) := by
    funext z
    by_cases hz : z ∈ Ω
    · rw [Set.indicator_of_mem hz]
    · have hc0 : c z = 0 := by
        by_contra h; exact hz (hs (Function.mem_support.2 h))
      simp only [hc0, zero_mul]
  have hh := lpNorm_bounded_mul (hf.indicator hΩ) hc hK (fun z hz => hb z)
  rwa [he] at hh

theorem cutoff_triple_Lsix (η c f : SchwartzMap ST3 ℂ) (a : ST3 → ℂ)
    (Ω : Set ST3) (hΩ : MeasurableSet Ω) (hηΩ : tsupport η ⊆ Ω)
    {M K : ℝ} (hM : 0 ≤ M) (hK : 0 ≤ K)
    (ha : AEStronglyMeasurable a volume)
    (hs : tsupport c ⊆ tsupport η)
    (hb : ∀ z ∈ tsupport η, ‖a z‖ ≤ M) (hc : ∀ z, ‖c z‖ ≤ K) :
    MemLp (fun z => a z * (c z * f z)) 6 volume ∧
      lpNorm (fun z => a z * (c z * f z)) 6 volume ≤ M * K * lpNorm (Ω.indicator f) 6 volume := by
  have hcf := cutoff_mul_restrict_Lsix c f Ω (f.memLp 6 volume)
    (c.memLp 6 volume).aestronglyMeasurable hΩ hK
    ((subset_tsupport c).trans (hs.trans hηΩ)) hc
  have hprod := lpNorm_bounded_mul hcf.1 ha hM (fun z hz =>
    hb z (hs (subset_tsupport _ (Function.mem_support.2 (left_ne_zero_of_mul hz)))))
  refine ⟨hprod.1, hprod.2.trans ?_⟩
  exact (mul_le_mul_of_nonneg_left hcf.2 hM).trans_eq (by ring)

theorem heatCutoffError_Lsix (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : ST3 → M3) (η f : SchwartzMap ST3 ℂ)
    (Ω : Set ST3) (hΩ : MeasurableSet Ω) (hηΩ : tsupport η ⊆ Ω)
    {M Kt K1 K2 : ℝ} (hM : 0 ≤ M) (ht : 0 ≤ Kt) (h1 : 0 ≤ K1) (h2 : 0 ≤ K2)
    (ha : ∀ i j, AEStronglyMeasurable (fun z => (a z i j : ℂ)) volume)
    (hb : ∀ z ∈ tsupport η, ∀ i j, |a z i j| ≤ M)
    (hηt : ∀ z, ‖heatTimeSchwartz η z‖ ≤ Kt)
    (hη1 : ∀ i z, ‖(∂_{heatSpaceDirection (b i)} η) z‖ ≤ K1)
    (hη2 : ∀ i j z, ‖spaceSecondSchwartz (b i) (b j) η z‖ ≤ K2) :
    MemLp (heatCutoffError b a η f) 6 volume ∧
      lpNorm (heatCutoffError b a η f) 6 volume ≤
        (Kt + 9 * M * K2) * lpNorm (Ω.indicator f) 6 volume +
          6 * M * K1 * heatFirstSixNormOn b f Ω := by
  have hb' (i j : Fin 3) (z : ST3) (hz : z ∈ tsupport η) : ‖(a z i j : ℂ)‖ ≤ M := by
    simpa only [Complex.norm_real, Real.norm_eq_abs] using hb z hz i j
  have ht0 := cutoff_mul_restrict_Lsix (heatTimeSchwartz η) f Ω (f.memLp 6 volume)
    ((heatTimeSchwartz η).memLp 6 volume).aestronglyMeasurable hΩ ht
    ((subset_tsupport _).trans ((SchwartzMap.tsupport_lineDerivOp_subset _ η).trans hηΩ)) hηt
  have hh (i j : Fin 3) := cutoff_triple_Lsix η (spaceSecondSchwartz (b i) (b j) η) f
    (fun z => (a z i j : ℂ)) Ω hΩ hηΩ hM h2 (ha i j) (spaceSecond_tsupport_subset _ _ η) (hb' i j) (hη2 i j)
  have hleft (i j : Fin 3) := cutoff_triple_Lsix η (∂_{heatSpaceDirection (b i)} η)
    (∂_{heatSpaceDirection (b j)} f) (fun z => (a z i j : ℂ)) Ω hΩ hηΩ hM h1 (ha i j)
    (SchwartzMap.tsupport_lineDerivOp_subset _ _) (hb' i j) (hη1 i)
  have hright (i j : Fin 3) := cutoff_triple_Lsix η (∂_{heatSpaceDirection (b j)} η)
    (∂_{heatSpaceDirection (b i)} f) (fun z => (a z i j : ℂ)) Ω hΩ hηΩ hM h1 (ha i j)
    (SchwartzMap.tsupport_lineDerivOp_subset _ _) (hb' i j) (hη1 j)
  let g (i j : Fin 3) : ST3 → ℂ := fun z => (a z i j : ℂ) *
    (spaceSecondSchwartz (b i) (b j) η z * f z +
      (∂_{heatSpaceDirection (b i)} η) z * (∂_{heatSpaceDirection (b j)} f) z +
      (∂_{heatSpaceDirection (b j)} η) z * (∂_{heatSpaceDirection (b i)} f) z)
  have hgEq (i j : Fin 3) : g i j = (fun z => (a z i j : ℂ) * (spaceSecondSchwartz (b i) (b j) η z * f z)) +
        (fun z => (a z i j : ℂ) * ((∂_{heatSpaceDirection (b i)} η) z * (∂_{heatSpaceDirection (b j)} f) z)) +
        (fun z => (a z i j : ℂ) * ((∂_{heatSpaceDirection (b j)} η) z * (∂_{heatSpaceDirection (b i)} f) z)) := by
    funext z; simp only [g, mul_add, Pi.add_apply]
  have hg (i j : Fin 3) : MemLp (g i j) 6 volume := by
    rw [hgEq]; exact ((hh i j).1.add (hleft i j).1).add (hright i j).1
  have hg0 (i j : Fin 3) : lpNorm (g i j) 6 volume ≤
      M * K2 * lpNorm (Ω.indicator f) 6 volume +
      M * K1 * lpNorm (Ω.indicator (∂_{heatSpaceDirection (b j)} f : SchwartzMap ST3 ℂ)) 6 volume +
      M * K1 * lpNorm (Ω.indicator (∂_{heatSpaceDirection (b i)} f : SchwartzMap ST3 ℂ)) 6 volume := by
    rw [hgEq]
    have hfirst := lpNorm_add_le (hh i j).1
      (g := fun z => (a z i j : ℂ) * ((∂_{heatSpaceDirection (b i)} η) z *
        (∂_{heatSpaceDirection (b j)} f) z)) (by norm_num : (1:ℝ≥0∞) ≤ 6)
    have hlast := lpNorm_add_le ((hh i j).1.add (hleft i j).1)
      (g := fun z => (a z i j : ℂ) * ((∂_{heatSpaceDirection (b j)} η) z *
        (∂_{heatSpaceDirection (b i)} f) z)) (by norm_num : (1:ℝ≥0∞) ≤ 6)
    exact (hlast.trans (add_le_add hfirst le_rfl)).trans
      (add_le_add (add_le_add (hh i j).2 (hleft i j).2) (hright i j).2)
  have hsum : MemLp (∑ i, ∑ j, g i j) 6 volume :=
    memLp_finsetSum Finset.univ (f := fun i => ∑ j, g i j)
      (fun i hi => memLp_finsetSum Finset.univ (f := g i) (fun j hj => hg i j))
  have herr : heatCutoffError b a η f = (fun z => heatTimeSchwartz η z * f z) - ∑ i, ∑ j, g i j := by
    funext z; simp only [heatCutoffError, g, Pi.sub_apply, Finset.sum_apply]
  rw [herr]
  refine ⟨ht0.1.sub hsum, ?_⟩
  have hs := lpNorm_sum_le (s := Finset.univ) (f := fun i => ∑ j, g i j)
    (fun i hi => memLp_finsetSum Finset.univ (f := g i) (fun j hj => hg i j))
    (by norm_num : (1:ℝ≥0∞) ≤ 6)
  have hs' := Finset.sum_le_sum (fun i (hi : i ∈ (Finset.univ : Finset (Fin 3))) =>
    (lpNorm_sum_le (s := Finset.univ) (f := g i) (fun j hj => hg i j) (by norm_num)).trans
      (Finset.sum_le_sum (fun j hj => hg0 i j)))
  have htri := (lpNorm_sub_le ht0.1 (g := ∑ i, ∑ j, g i j) (by norm_num : (1:ℝ≥0∞) ≤ 6)).trans
    (add_le_add ht0.2 (hs.trans hs'))
  simp only [heatFirstSixNormOn, Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ,
    Fintype.card_fin, nsmul_eq_mul, ← Finset.mul_sum] at htri ⊢
  norm_num only [Nat.cast_ofNat] at htri
  nlinarith only [htri]

end BryantVerification.ParabolicLp
