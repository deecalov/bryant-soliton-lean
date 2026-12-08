import BryantSymmetry.LocalGeometricSmoothness

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
set_option maxHeartbeats 1000000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

theorem joint_fderiv_snd_smooth {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F] (G : ℝ → E → F) (t : ℝ) (y : E)
    (hG : ContDiffAt ℝ ∞ (fun p : ℝ × E => G p.1 p.2) (t,y)) :
    ContDiffAt ℝ ∞ (fun p : ℝ × E => fderiv ℝ (G p.1) p.2) (t,y) := by
  have hf : ContDiffAt ℝ ∞
      (Function.uncurry (fun (p : ℝ × E) (z : E) => G p.1 z)) ((t,y),y) := by
    have he : Function.uncurry (fun (p : ℝ × E) (z : E) => G p.1 z) =
        (fun p : ℝ × E => G p.1 p.2) ∘ (fun q : (ℝ × E) × E => (q.1.1,q.2)) := rfl
    rw [he]
    exact hG.comp ((t,y),y) ((contDiffAt_fst.comp ((t,y),y) contDiffAt_fst).prodMk contDiffAt_snd)
  exact ContDiffAt.fderiv hf contDiffAt_snd (le_refl _)

local notation "E" => Model 3
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))
variable {M : Type*} [TopologicalSpace M] [ChartedSpace E M] [IsManifold (model 3) ∞ M] [T2Space M]

/-- Joint smoothness of all three actual geometric coefficient families in
any smooth spacetime parametrization landing in the chart. -/
theorem geometric_coefficients_smoothAt (g : ℝ → SmoothRiemannianMetric (model 3) M)
    (α : M) {S : Set ℝ} (hgram : chartGramFamilyJointSmoothOn g α S)
    (c : ST → ℝ × E) {z : ST} (hc : ContDiffAt ℝ ∞ c z)
    (ht : (c z).1 ∈ S) (hy : (c z).2 ∈ (extChartAt (model 3) α).target) :
    (∀ i j, ContDiffAt ℝ ∞ (fun q => geometricPrincipal (fun q => g (c q).1) α (fun q => (c q).2) q i j) z) ∧
    (∀ i k l, ContDiffAt ℝ ∞ (fun q => geometricFirst (fun q => g (c q).1) α (fun q => (c q).2) q i k l) z) ∧
    (∀ k l, ContDiffAt ℝ ∞ (fun q => geometricZero (fun q => g (c q).1) α (fun q => (c q).2) q k l) z) := by
  have ha (i j : Fin 3) := (inverseMetric_joint_smooth g α hgram ht hy i j).comp z hc
  have hΓ := connection_joint_smooth g α hgram ht hy
  have hG := hΓ.comp z hc
  have hDG := (joint_fderiv_snd_smooth (fun t y => localConnectionForm (g t) α y)
    (c z).1 (c z).2 hΓ).comp z hc
  have hRic := (ricciEndomorphism_joint_smooth g α hgram ht hy).comp z hc
  have hGa (v w : E) : ContDiffAt ℝ ∞
      (fun q => localConnectionForm (g (c q).1) α (c q).2 v w) z :=
    (hG.clm_apply contDiffAt_const).clm_apply contDiffAt_const
  have hGac (v w : E) (k : Fin 3) := contDiffAt_pi.mp (hGa v w) k
  have hDGa (v w u : E) :=
    ((hDG.clm_apply (contDiffAt_const (c := v))).clm_apply
      (contDiffAt_const (c := w))).clm_apply (contDiffAt_const (c := u))
  have hDGac (v w u : E) (k : Fin 3) := contDiffAt_pi.mp (hDGa v w u) k
  have hGcomp (v w u : E) :=
    (hG.clm_apply (contDiffAt_const (c := v))).clm_apply (hGa w u)
  have hGcompc (v w u : E) (k : Fin 3) := contDiffAt_pi.mp (hGcomp v w u) k
  have hGinner (v w u : E) :=
    (hG.clm_apply (hGa v w)).clm_apply (contDiffAt_const (c := u))
  have hGinnerc (v w u : E) (k : Fin 3) := contDiffAt_pi.mp (hGinner v w u) k
  have hRa (v : E) := hRic.clm_apply (contDiffAt_const (c := v))
  have hRac (v : E) (k : Fin 3) := contDiffAt_pi.mp (hRa v) k
  refine ⟨ha,?_,?_⟩
  · intro i k l
    unfold geometricFirst geometricPrincipal canonicalConnectionFirst
    simp only [two_smul,sub_apply,add_apply,smul_apply,sum_apply,Pi.add_apply,Pi.sub_apply,Pi.smul_apply,Finset.sum_apply,
      ContinuousLinearMap.id_apply,smul_eq_mul]
    have hh := ContDiffAt.sum (s := Finset.univ) fun j _ => (ha i j).mul (hGac (localModelBasis j) (localModelBasis l) k)
    exact (hh.add hh).sub
      ((ContDiffAt.sum fun r _ => ContDiffAt.sum fun s _ => (ha r s).mul (hGac (localModelBasis r) (localModelBasis s) i)).mul contDiffAt_const)
  · intro k l
    unfold geometricZero geometricPrincipal canonicalConnectionZero localHessianZeroth
    simp only [add_apply,sub_apply,smul_apply,sum_apply,ContinuousLinearMap.comp_apply,
      Pi.add_apply,Pi.sub_apply,Pi.smul_apply,Finset.sum_apply,smul_eq_mul]
    exact (ContDiffAt.sum fun i _ => ContDiffAt.sum fun j _ =>
      (ha i j).mul (((hDGac _ _ _ k).add (hGcompc _ _ _ k)).sub (hGinnerc _ _ _ k))).add (hRac _ k)

end BryantVerification.CGHCoordinates
