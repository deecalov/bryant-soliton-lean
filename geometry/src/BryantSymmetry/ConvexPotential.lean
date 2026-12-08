import BryantSymmetry.ScalarDecay
import DifferentialGeometry.Geometry.Comparison.Hessian.AlongGeodesic
import DifferentialGeometry.Geometry.Exponential.Intrinsic.Geodesic.Smoothness
import DifferentialGeometry.Geometry.Exponential.MinimizingGeodesic

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 0

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Riemannian
open DifferentialGeometry.Geometry.Riemannian.Exponential
open DifferentialGeometry.Geometry.Riemannian.Geodesic
open DifferentialGeometry.Geometry.Riemannian.HopfRinow
open BryantVerification.UpstreamAdapter

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

section Generic
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {N : Type*} [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N]
  [T2Space N] [SigmaCompactSpace N] [ConnectedSpace N]

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [T2Space N] [SigmaCompactSpace N]
  [ConnectedSpace N] in
theorem mfderiv_zero_of_gradient_zero (g : SmoothRiemannianMetric I N)
    (F : N → ℝ) (p : N) (hp : gradFun g F p = 0) : mfderiv I 𝓘(ℝ, ℝ) F p = 0 := by
  ext v
  change mfderiv I 𝓘(ℝ, ℝ) F p v = 0
  rw [← inner_gradFun g F p v, hp]
  simp

theorem positive_hessian_strict_minimum (g : SmoothRiemannianMetric I N)
    (hcomplete : RiemannianMetricComplete g) {F : N → ℝ}
    (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hH : ∀ x, ∀ v : TangentSpace I x, v ≠ 0 → 0 < hessFun g F x v v)
    (p : N) (hp : mfderiv I 𝓘(ℝ, ℝ) F p = 0)
    (q : N) (hqp : q ≠ p) : F p < F q := by
  let _ : IsManifold I 1 N := IsManifold.of_le (n := ∞) (by decide)
  let _ : TopologicalSpace.MetrizableSpace N := Manifold.metrizableSpace I N
  let _ : T3Space N := inferInstance
  let _ : RiemannianBundle (fun x : N => TangentSpace I x) := ⟨g.toRiemannianMetric⟩
  let _ : IsContinuousRiemannianBundle E (fun x : N => TangentSpace I x) :=
    ⟨⟨g.inner, g.contMDiff.continuous, by intro x v w; rfl⟩⟩
  let _ : EMetricSpace N := EMetricSpace.ofRiemannianMetric I N
  let _ : PseudoEMetricSpace N := (EMetricSpace.ofRiemannianMetric I N).toPseudoEMetricSpace
  let _ : CompleteSpace N := hcomplete.complete
  let _ : T2Space (TangentBundle I N) := inferInstance
  have hEnorm : IsMetricNorm g := fun x v => tensor0SBundle_enorm_eq_riemannianBundle_enorm g x v
  obtain ⟨v, hv, _hmin⟩ := hopf_rinow_expMapIntrinsic_surjective_minimizing g hEnorm p q
  have hv0 : v ≠ 0 := by
    intro hz
    rw [hz, expMapIntrinsic_zero] at hv
    exact hqp hv.symm
  let c := intrinsicGeodesic g hEnorm p v
  have hc : ContMDiff 𝓘(ℝ, ℝ) I ∞ c := intrinsicGeodesic_contMDiff g hEnorm p v
  have hgeo : IsGeodesic g c := intrinsicGeodesic_isGeodesic g hEnorm p v
  have hvel (t : ℝ) : mfderiv 𝓘(ℝ, ℝ) I c t 1 ≠ 0 := by
    intro hz
    have hs := intrinsicGeodesic_speedSq_eq g hEnorm p v t
    change g.inner (c t) (mfderiv 𝓘(ℝ, ℝ) I c t 1) (mfderiv 𝓘(ℝ, ℝ) I c t 1) =
      g.inner p v v at hs
    rw [hz] at hs
    simp only [map_zero] at hs
    exact (ne_of_gt (g.pos p v hv0)) hs.symm
  have hfc : ContDiff ℝ ∞ (F ∘ c) := contMDiff_iff_contDiff.mp (hF.comp hc)
  have hdc : ContDiff ℝ ∞ (deriv (F ∘ c)) := by simpa using ContDiff.iterate_deriv 1 hfc
  have hsecond (t : ℝ) : 0 < deriv (deriv (F ∘ c)) t := by
    have hh := deriv2_comp_geo g hF hc hgeo t
    change deriv (deriv (F ∘ c)) t =
      hessFun g F (c t) (mfderiv 𝓘(ℝ, ℝ) I c t 1) (mfderiv 𝓘(ℝ, ℝ) I c t 1) at hh
    rw [hh]
    exact hH _ _ (hvel t)
  have hd0 : deriv (F ∘ c) 0 = 0 := by
    have hc0 : c 0 = p := intrinsicGeodesic_zero g hEnorm p v
    have hgp : gradFun g F p = 0 := gradFun_eq_zero_of_mfderiv_eq_zero g F hp
    have hgc : gradFun g F (c 0) = 0 := hc0.symm ▸ hgp
    rw [deriv_comp_eq_inner_grad_velocity g hF hc, hgc]
    simp
  have hdmono : StrictMonoOn (deriv (F ∘ c)) (univ : Set ℝ) :=
    strictMonoOn_of_deriv_pos convex_univ hdc.continuous.continuousOn (fun t _ => hsecond t)
  have hdpos (t : ℝ) (ht : 0 < t) : 0 < deriv (F ∘ c) t := by
    have hh := hdmono (mem_univ 0) (mem_univ t) ht
    rwa [hd0] at hh
  have hfmono : StrictMonoOn (F ∘ c) (Ici 0) := by
    apply strictMonoOn_of_deriv_pos (convex_Ici 0) hfc.continuous.continuousOn
    intro t ht
    exact hdpos t (by simpa only [interior_Ici, mem_Ioi] using ht)
  have hh := hfmono (by simp) (by simp) (by norm_num : (0 : ℝ) < 1)
  change F (c 0) < F (c 1) at hh
  simpa only [c, intrinsicGeodesic_zero, ← expMapIntrinsic_def, hv] using hh

theorem positive_hessian_critical_unique (g : SmoothRiemannianMetric I N)
    (hcomplete : RiemannianMetricComplete g) {F : N → ℝ}
    (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    (hH : ∀ x, ∀ v : TangentSpace I x, v ≠ 0 → 0 < hessFun g F x v v)
    (p q : N) (hp : mfderiv I 𝓘(ℝ, ℝ) F p = 0) (hq : mfderiv I 𝓘(ℝ, ℝ) F q = 0) : p = q := by
  by_contra hne
  have h1 := positive_hessian_strict_minimum g hcomplete hF hH p hp q (fun heq => hne heq.symm)
  have h2 := positive_hessian_strict_minimum g hcomplete hF hH q hq p hne
  exact (lt_asymm h1 h2)

end Generic

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

omit [T2Space M] [SigmaCompactSpace M] in
theorem paperPotential_mfderiv_zero_of_grad_zero (p : M) (hp : gradFun g f p = 0) :
    mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) p = 0 := by
  have hdf : mfderiv (model 3) 𝓘(ℝ, ℝ) (f : M → ℝ) p = 0 := by
    ext v
    change mfderiv (model 3) 𝓘(ℝ, ℝ) (f : M → ℝ) p v = 0
    rw [← inner_gradFun g f p v, hp]
    simp
  have hd := (f.contMDiff.mdifferentiable (by decide) p).hasMFDerivAt
  rw [hdf] at hd
  have hneg := hd.neg
  change HasMFDerivAt (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) p (-0) at hneg
  simpa only [neg_zero] using hneg.mfderiv

theorem steady_unique_potential_minimum (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) p = 0 ∧
      (∀ q : M, q ≠ p → paperPotential f p < paperPotential f q) ∧
      (∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p) := by
  let _ : ConnectedSpace M := h.connected
  let _ : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  let q : M := Classical.choice inferInstance
  obtain ⟨p, _hmax, hp⟩ := steady_exists_scalar_maximizer_and_critical h q
  have hcrit := paperPotential_mfderiv_zero_of_grad_zero p hp
  have hH := steady_paperPotential_hessian_positive h
  refine ⟨p, hcrit, ?_, ?_⟩
  · exact positive_hessian_strict_minimum g h.complete (paperPotential f).contMDiff hH p hcrit
  · intro z hz
    exact positive_hessian_critical_unique g h.complete (paperPotential f).contMDiff hH z p hz hcrit

end BryantVerification.Symmetry
