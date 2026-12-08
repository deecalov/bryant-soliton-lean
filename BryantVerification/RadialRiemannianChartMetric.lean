import BryantVerification.CoordinateGeodesicLocalContinuation
import Mathlib.Geometry.Manifold.VectorBundle.LocalFrame
import Mathlib.Geometry.Manifold.VectorBundle.Riemannian

/-! # Coordinate metric coefficients constructed from a Riemannian manifold

The coefficients are the Gram matrix of the genuine chart tangent frame.
Their local smoothness and positivity follow from the ordinary smooth
Riemannian bundle assumptions.
-/

namespace BryantVerification
namespace GlobalRadialChart

open Set Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

noncomputable def coordinateFrame (p : M) (i : Fin N) (q : M) :
    TangentSpace 𝓘(ℝ, Fin N → ℝ) q :=
  (trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) p).localFrame
    (Pi.basisFun ℝ (Fin N)) i q

noncomputable def riemannianChartMetric (p : M) (x : Fin N → ℝ) : Matrix (Fin N) (Fin N) ℝ :=
  Matrix.gram ℝ (fun i => coordinateFrame p i ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x))

omit [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
  (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem riemannianChartMetric_symm (p : M) (x : Fin N → ℝ) (i j : Fin N) :
    riemannianChartMetric p x i j = riemannianChartMetric p x j i :=
  by
    unfold riemannianChartMetric
    simp only [Matrix.gram_apply]
    exact real_inner_comm _ _

omit [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem coordinateFrame_contMDiffAt (p q : M)
    (hq : q ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source) (i : Fin N) :
    ContMDiffAt 𝓘(ℝ, Fin N → ℝ) (𝓘(ℝ, Fin N → ℝ).prod 𝓘(ℝ, Fin N → ℝ)) ∞
      (fun q => TotalSpace.mk' (Fin N → ℝ) q (coordinateFrame p i q)) q := by
  unfold coordinateFrame
  apply contMDiffAt_localFrame_of_mem
  simpa only [TangentBundle.trivializationAt_baseSet, extChartAt_source] using hq

theorem riemannianChartMetric_contDiffAt (p : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target) (i j : Fin N) :
    ContDiffAt ℝ ∞ (fun y => riemannianChartMetric p y i j) x := by
  let q := (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x
  have hq : q ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source :=
    (extChartAt 𝓘(ℝ, Fin N → ℝ) p).map_target hx
  have hi := coordinateFrame_contMDiffAt p q hq i
  have hj := coordinateFrame_contMDiffAt p q hq j
  have hinner := hi.inner_bundle hj
  have hc : ContMDiffAt 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞
      (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x :=
    (contMDiffWithinAt_extChartAt_symm_target p hx).contMDiffAt
      ((isOpen_extChartAt_target p).mem_nhds hx)
  exact (hinner.comp x hc).contDiffAt

omit [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
  (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem riemannianChartMetric_posDef (p : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target) :
    Matrix.PosDef (riemannianChartMetric p x) := by
  let q := (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x
  let e := trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) p
  have hq : q ∈ e.baseSet := by
    have h := (extChartAt 𝓘(ℝ, Fin N → ℝ) p).map_target hx
    simpa only [e, TangentBundle.trivializationAt_baseSet, extChartAt_source] using h
  have hb := (e.basisAt (Pi.basisFun ℝ (Fin N)) hq).linearIndependent
  have hGram := Matrix.posDef_gram_of_linearIndependent hb
  change Matrix.PosDef (Matrix.gram ℝ (fun i => e.localFrame (Pi.basisFun ℝ (Fin N)) i q))
  simpa only [
    e.localFrame_apply_of_mem_baseSet (Pi.basisFun ℝ (Fin N)) hq] using hGram

end GlobalRadialChart
end BryantVerification
