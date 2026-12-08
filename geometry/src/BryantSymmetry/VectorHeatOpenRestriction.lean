import BryantSymmetry.VectorHeatFamilyTransport
import DifferentialGeometry.Geometry.Curvature.Naturality.OpenSubtype
import DifferentialGeometry.Geometry.Curvature.RicciRestriction

noncomputable section
set_option autoImplicit false
open Bundle Manifold
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace I x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup E)
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace I x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ E)

abbrev openVector (U : TopologicalSpace.Opens M) (V : VectorSection I M) :=
  restrictOpenTangentSection (I := I) U V

omit [I.Boundaryless] in
theorem openVector_covariantAlong (g : SmoothRiemannianMetric I M)
    (U : TopologicalSpace.Opens M) (V Y : VectorSection I M) :
    covariantAlong (g.restrictOpen U) (openVector U V) (openVector U Y) =
      openVector U (covariantAlong g V Y) := by
  ext x
  simpa only [covariantAlong, openVector, ContMDiffSection.coeFn_mk,
    restrictOpenTangentSection, restrictOpenTangentField_apply, LeviCivita, metricCov]
    using! metricCov_restrictOpen_apply_section g U Y V x

variable [NeZero (Module.finrank ℝ E)]

omit [I.Boundaryless] in
theorem openVector_roughLaplacian (g : SmoothRiemannianMetric I M)
    (U : TopologicalSpace.Opens M) (V : VectorSection I M) (x : U) :
    rawBundleConnLap (g.restrictOpen U) (LeviCivita (g.restrictOpen U)) (openVector U V) x =
      rawBundleConnLap g (LeviCivita g) V (x : M) := by
  classical
  let q := g.restrictOpen U
  let Y (i : Fin (Module.finrank ℝ E)) : VectorSection I M :=
    ⟨smoothOrthoFrame g (x : M) i,smoothOrthoFrame_smooth g (x : M) i⟩
  let X (i : Fin (Module.finrank ℝ E)) := openVector U (Y i)
  have horth (i j) : q.inner x (X i x) (X j x) = if i=j then (1:ℝ) else 0 := by
    simpa only [q,X,Y,openVector,restrictOpenTangentSection_apply,ContMDiffSection.coeFn_mk,
      SmoothRiemannianMetric.restrictOpen_inner]
      using smoothOrthoFrame_orthonormal_at_center g (x : M) i j
  have hc : CovariantDerivative.ContMDiffCovariantDerivative (LeviCivita q) ∞ := by
    simpa [LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative q
  have hlap := rawBundleConnLap_eq_sum_covariantDerivative_of_orthonormal_of_contMDiffAt
    q (LeviCivita q) hc (σ := fun y => openVector U V y)
    ((openVector U V).contMDiff.contMDiffAt.of_le (by decide : (2:ℕ∞ω)≤∞))
    (fun i y => X i y) horth (fun i => (X i).contMDiff.mdifferentiableAt (by simp))
  rw [hlap]
  have he (W : VectorSection I M) (v : E) :
      LeviCivita q (openVector U W) x v = LeviCivita g W (x : M) v := by
    simpa only [q,openVector,restrictOpenTangentSection,ContMDiffSection.coeFn_mk,
      LeviCivita,metricCov] using metricCov_restrictOpen_globalSection g U W x v
  have ht (i : Fin (Module.finrank ℝ E)) :
      LeviCivita q (fun y => LeviCivita q (openVector U V) y (X i y)) x (X i x) -
        LeviCivita q (openVector U V) x (LeviCivita q (X i) x (X i x)) =
      LeviCivita g (fun y => LeviCivita g V y (Y i y)) (x : M) (Y i (x : M)) -
        LeviCivita g V (x : M) (LeviCivita g (Y i) (x : M) (Y i (x : M))) := by
    change LeviCivita q (covariantAlong q (openVector U V) (X i)) x (X i x) - _ = _
    rw [openVector_covariantAlong g U V (Y i)]
    simp only [X,openVector,restrictOpenTangentSection_apply]
    rw [he,he,he]
    rfl
  simp_rw [ht]
  rfl

theorem openVector_heatVector (g : SmoothRiemannianMetric I M)
    (U : TopologicalSpace.Opens M) (V : VectorSection I M) (x : U) :
    heatVector (g.restrictOpen U) (openVector U V) x = heatVector g V (x : M) := by
  unfold heatVector
  rw [openVector_roughLaplacian]
  have hh : ricciSharp (g.restrictOpen U) x (openVector U V x) =
      ricciSharp g (x : M) (V (x : M)) := by
    simpa only [mfderiv_subtype_val_apply,openVector,restrictOpenTangentSection_apply]
      using ricciSharp_restrictOpen g U x (openVector U V x)
  rw [hh]

theorem openVector_heat_family (g : ℝ → SmoothRiemannianMetric I M)
    (A : TopologicalSpace.Opens M) (U Q : ℝ → VectorSection I M) (t : ℝ) (x : A)
    (h : HasDerivAt (fun s => U s (x : M)) (heatVector (g t) (U t) (x : M)-Q t (x : M)) t) :
    HasDerivAt (fun s => openVector A (U s) x)
      (heatVector ((g t).restrictOpen A) (openVector A (U t)) x-openVector A (Q t) x) t := by
  simpa only [openVector_heatVector,openVector,restrictOpenTangentSection_apply] using h

end BryantVerification.VectorTransport
