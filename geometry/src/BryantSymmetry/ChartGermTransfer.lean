import BryantSymmetry.TensorChartLimitVectors
import BryantSymmetry.NativeCoefficientGerms

/-! The tensor system for metrics and tensors on varying manifolds.

In the accepted Cheeger–Gromov–Hamilton data the pulled back metrics live on source domains,
which are different manifolds for different indices, while their extensions `gSeqExt` live
on the limit manifold and agree with them on growing cores. The sequence statements of
Parts 27 and 28 are for metrics on one manifold. This module connects the two.

* `chart_geometry_eq_of_gram_germ`, `geo_eq_of_gram_germ`: the five matrix fields of the
  tensor system (inverse metric, connection, its derivatives, curvature, Ricci) of two
  metrics on two manifolds coincide at a point of a common coordinate domain where the germs
  of the Gram matrices coincide.
* `tensorComponent_heat_transfer`: the components of a solution of the tensor heat equation
  on one manifold solve the system written with the matrices of a metric on another
  manifold with the same Gram germs.
* `tensorSystem_jet_bounds`, `tensorSystem_smooth_subsequence`: the interior estimates and
  the smooth subsequence for arbitrary functions solving the systems of a sequence of
  metrics on one manifold (the components need not come from tensor fields on it).
* `tensorComponent_jet_bounds_transfer`: **interior estimates of all orders for the
  components of tensor fields on a sequence of manifolds `N n`, solving the tensor heat
  equations of metrics `H n` on `N n` whose Gram germs in the charts `β n` coincide over `U`
  with those of metrics `G n` on one manifold with `ChartGeometryClass U G α`.**
* `chartMetricFlow_of_bounds_local`: `ChartMetricFlow` when the Ricci flow equation is known
  only at the points over `U` (the extended metrics are Ricci flows on the cores only).
* `eventually_of_shift`: a property of a shifted sequence holds eventually for the
  sequence. -/
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.VectorTransport BryantVerification.Killing
open BryantVerification.ParabolicJets BryantVerification.ParabolicLp
open BryantVerification.CGHCoordinates
set_option autoImplicit false
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ
local notation "J" => Fin 3 × Fin 3
local notation "Idx" => Fin (Module.finrank ℝ (Model 3))
local notation "e" => localModelBasis
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

/-- A property of a shifted sequence holds eventually for the sequence. -/
theorem eventually_of_shift {p : ℕ → Prop} (N : ℕ) (h : ∀ᶠ n in atTop, p (N + n)) :
    ∀ᶠ n in atTop, p n := by
  obtain ⟨m, hm⟩ := eventually_atTop.mp h
  refine eventually_atTop.mpr ⟨N + m, fun n hn => ?_⟩
  have h1 := hm (n - N) (by omega)
  rwa [Nat.add_sub_cancel' (by omega)] at h1

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {N : Type*} [TopologicalSpace N] [ChartedSpace (Model 3) N]
  [IsManifold (model 3) ∞ N] [T2Space N]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))
private local instance : ∀ x : N, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : N, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

/-- **The matrix fields of the tensor system depend only on the germ of the Gram matrix in
the chart.** -/
theorem chart_geometry_eq_of_gram_germ (g : SmoothRiemannianMetric (model 3) M)
    (h : SmoothRiemannianMetric (model 3) N) (α : M) (β : N) {y : Model 3}
    (hα : y ∈ (extChartAt (model 3) α).target) (hβ : y ∈ (extChartAt (model 3) β).target)
    (hg : ∀ i j : Idx, chartGramOnE g α i j =ᶠ[𝓝 y] chartGramOnE h β i j) :
    (localMetricMatrix g α y)⁻¹ = (localMetricMatrix h β y)⁻¹ ∧
      chartGamma g α y = chartGamma h β y ∧ chartGammaD1 g α y = chartGammaD1 h β y ∧
      chartRm g α y = chartRm h β y ∧ chartRic g α y = chartRic h β y := by
  have hm := (metricMatrix_germ g h α β hg).eq_of_nhds
  have hc := connectionForm_germ g h α β hα hβ hg
  have hr := (ricciEndomorphism_germ g h α β hα hβ hg).eq_of_nhds
  have hR : ∀ i j k l : Idx, chartRiemannTensor g α i j k l y =
      chartRiemannTensor h β i j k l y := fun i j k l =>
    (riemann_germ g h α β hg i j k l).eq_of_nhds
  have hG : ∀ i j : Idx, chartGramOnE g α i j y = chartGramOnE h β i j y := fun i j =>
    (hg i j).eq_of_nhds
  refine ⟨by rw [hm], ?_, ?_, ?_, ?_⟩
  · funext l i m
    unfold chartGamma
    rw [hc.eq_of_nhds]
  · funext k l i m
    unfold chartGammaD1
    have he : (fun y' => chartGamma g α y' l i m) =ᶠ[𝓝 y] fun y' => chartGamma h β y' l i m :=
      hc.mono fun y' hy' => by
        show localConnectionForm g α y' (e l) (e i) m = localConnectionForm h β y' (e l) (e i) m
        rw [hy']
    rw [he.fderiv_eq]
  · funext a b p q
    rw [chartRm_native g α hα, chartRm_native h β hβ]
    simp only [hR, hG]
  · funext a m
    unfold chartRic
    rw [hr]

/-- The matrix fields of two families of metrics on space-time coincide where the germs of
the Gram matrices coincide. -/
theorem geo_eq_of_gram_germ (G : ℝ → SmoothRiemannianMetric (model 3) M)
    (H : ℝ → SmoothRiemannianMetric (model 3) N) (α : M) (β : N) {z : ST3}
    (hα : (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hβ : (stCoord z).2 ∈ (extChartAt (model 3) β).target)
    (hg : ∀ i j : Idx, chartGramOnE (G (stCoord z).1) α i j =ᶠ[𝓝 (stCoord z).2]
      chartGramOnE (H (stCoord z).1) β i j) :
    geoInv G α z = geoInv H β z ∧ geoGamma G α z = geoGamma H β z ∧
      geoGammaD1 G α z = geoGammaD1 H β z ∧ geoRm G α z = geoRm H β z ∧
      geoRic G α z = geoRic H β z :=
  chart_geometry_eq_of_gram_germ (G (stCoord z).1) (H (stCoord z).1) α β hα hβ hg

/-- **The components of a solution of the tensor heat equation on one manifold solve the
system of a metric on another manifold with the same Gram germs.** -/
theorem tensorComponent_heat_transfer (G : ℝ → SmoothRiemannianMetric (model 3) M) (α : M)
    (H : ℝ → SmoothRiemannianMetric (model 3) N)
    (B : ℝ → Tensor0SField (I := model 3) (M := N) (n := ∞) 2) (β : N)
    {U : Set ST3} (hU : IsOpen U)
    (hα : ∀ z ∈ U, (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hβ : ∀ z ∈ U, (stCoord z).2 ∈ (extChartAt (model 3) β).target)
    (hgerm : ∀ z ∈ U, ∀ i j : Idx, chartGramOnE (G (stCoord z).1) α i j =ᶠ[𝓝 (stCoord z).2]
      chartGramOnE (H (stCoord z).1) β i j)
    (hsm : ∀ ab, ContDiffOn ℝ ∞ (tensorComponent β B ab) U)
    (heq : ∀ z ∈ U, ∀ v w : TangentSpace (model 3) ((extChartAt (model 3) β).symm (stCoord z).2),
      HasDerivAt (fun s => B s ((extChartAt (model 3) β).symm (stCoord z).2) (vec2 v w))
        (tensorLichnerowiczAt (H (stCoord z).1) (B (stCoord z).1)
          ((extChartAt (model 3) β).symm (stCoord z).2) v w) (stCoord z).1)
    {z : ST3} (hz : z ∈ U) (ab : J) :
    dv tdir (tensorComponent β B ab) z =
      (∑ k : Fin 3, ∑ l : Fin 3, ((geoInv G α z k l : ℝ) : ℂ) *
        dv (sdir k) (dv (sdir l) (tensorComponent β B ab)) z) +
      (∑ k : Fin 3, ∑ pq : J,
        ((jetFirst (geoInv G α z) (geoGamma G α z) (geoGammaD1 G α z) k ab pq : ℝ) : ℂ) *
        dv (sdir k) (tensorComponent β B pq) z) +
      ∑ pq : J, ((lichZero (geoInv G α z) (geoGamma G α z) (geoGammaD1 G α z) (geoRm G α z)
        (geoRic G α z) ab pq : ℝ) : ℂ) * tensorComponent β B pq z := by
  have h := tensorComponent_heat H B β hU hβ hsm heq hz ab
  obtain ⟨e1, e2, e3, e4, e5⟩ := geo_eq_of_gram_germ G H α β (hα z hz) (hβ z hz) (hgerm z hz)
  rw [e1, e2, e3, e4, e5]
  exact h

section Abstract
variable {U : Set ST3} (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M) (α : M)

theorem tensorSystem_solves (hU : IsOpen U) (hgeo : ChartGeometryClass U G α)
    (u : ℕ → J → ST3 → ℂ)
    (hsys : ∀ n, ∀ z ∈ U, ∀ ab : J, dv tdir (u n ab) z =
      (∑ k : Fin 3, ∑ l : Fin 3, ((geoInv (G n) α z k l : ℝ) : ℂ) *
        dv (sdir k) (dv (sdir l) (u n ab)) z) +
      (∑ k : Fin 3, ∑ pq : J, ((jetFirst (geoInv (G n) α z) (geoGamma (G n) α z)
        (geoGammaD1 (G n) α z) k ab pq : ℝ) : ℂ) * dv (sdir k) (u n pq) z) +
      ∑ pq : J, ((lichZero (geoInv (G n) α z) (geoGamma (G n) α z) (geoGammaD1 (G n) α z)
        (geoRm (G n) α z) (geoRic (G n) α z) ab pq : ℝ) : ℂ) * u n pq z) :
    (chartSystemSeq hU G α hgeo).Solves u (fun _ _ _ => 0) := by
  intro n ab z hz
  have h := hsys n z hz ab
  unfold lowerTerms
  change dv tdir (u n ab) z -
      ∑ k : Fin 3, ∑ l : Fin 3, ((geoInv (G n) α z k l : ℝ) : ℂ) *
        dv (sdir k) (dv (sdir l) (u n ab)) z =
    (∑ k : Fin 3, ∑ pq : J, ((jetFirst (geoInv (G n) α z) (geoGamma (G n) α z)
        (geoGammaD1 (G n) α z) k ab pq : ℝ) : ℂ) * dv (sdir k) (u n pq) z) +
      (∑ pq : J, ((lichZero (geoInv (G n) α z) (geoGamma (G n) α z) (geoGammaD1 (G n) α z)
        (geoRm (G n) α z) (geoRic (G n) α z) ab pq : ℝ) : ℂ) * u n pq z) + 0
  rw [h]
  ring

/-- **Interior estimates of all orders for functions solving the tensor systems of a
sequence of metrics in a chart.** -/
theorem tensorSystem_jet_bounds (hU : IsOpen U) (hgeo : ChartGeometryClass U G α)
    (u : ℕ → J → ST3 → ℂ) (hu : ∀ n ab, ContDiffOn ℝ ∞ (u n ab) U)
    (hsys : ∀ n, ∀ z ∈ U, ∀ ab : J, dv tdir (u n ab) z =
      (∑ k : Fin 3, ∑ l : Fin 3, ((geoInv (G n) α z k l : ℝ) : ℂ) *
        dv (sdir k) (dv (sdir l) (u n ab)) z) +
      (∑ k : Fin 3, ∑ pq : J, ((jetFirst (geoInv (G n) α z) (geoGamma (G n) α z)
        (geoGammaD1 (G n) α z) k ab pq : ℝ) : ℂ) * dv (sdir k) (u n pq) z) +
      ∑ pq : J, ((lichZero (geoInv (G n) α z) (geoGamma (G n) α z) (geoGammaD1 (G n) α z)
        (geoRm (G n) α z) (geoRic (G n) α z) ab pq : ℝ) : ℂ) * u n pq z)
    (hbdd : ∀ ab, LocBdd U (fun n => u n ab)) (ab : J) (j : ℕ) {K : Set ST3}
    (hK : IsCompact K) (hKU : K ⊆ U) :
    ∃ B : ℝ, ∀ᶠ n in atTop, ∀ x ∈ K, ‖iteratedFDeriv ℝ j (u n ab) x‖ ≤ B :=
  (chartSystemSeq hU G α hgeo).jet_bounds hU u hu (tensorSystem_solves G α hU hgeo u hsys)
    hbdd ab j hK hKU

/-- **A subsequence of functions solving the tensor systems converges with all derivatives
on compact sets.** -/
theorem tensorSystem_smooth_subsequence (hU : IsOpen U) (hgeo : ChartGeometryClass U G α)
    (u : ℕ → J → ST3 → ℂ) (hu : ∀ n ab, ContDiffOn ℝ ∞ (u n ab) U)
    (hsys : ∀ n, ∀ z ∈ U, ∀ ab : J, dv tdir (u n ab) z =
      (∑ k : Fin 3, ∑ l : Fin 3, ((geoInv (G n) α z k l : ℝ) : ℂ) *
        dv (sdir k) (dv (sdir l) (u n ab)) z) +
      (∑ k : Fin 3, ∑ pq : J, ((jetFirst (geoInv (G n) α z) (geoGamma (G n) α z)
        (geoGammaD1 (G n) α z) k ab pq : ℝ) : ℂ) * dv (sdir k) (u n pq) z) +
      ∑ pq : J, ((lichZero (geoInv (G n) α z) (geoGamma (G n) α z) (geoGammaD1 (G n) α z)
        (geoRm (G n) α z) (geoRic (G n) α z) ab pq : ℝ) : ℂ) * u n pq z)
    (hbdd : ∀ ab, LocBdd U (fun n => u n ab)) :
    ∃ (σ : ℕ → ℕ) (v : J → ST3 → ℂ), StrictMono σ ∧ ∀ ab, ContDiffOn ℝ ∞ (v ab) U ∧
      MapCInfConvergenceOnCompacts U (fun n => u (σ n) ab) (v ab) :=
  (chartSystemSeq hU G α hgeo).smooth_subsequence hU u hu
    (tensorSystem_solves G α hU hgeo u hsys) hbdd

end Abstract

section Family
variable {Nf : ℕ → Type*} [∀ n, TopologicalSpace (Nf n)] [∀ n, ChartedSpace (Model 3) (Nf n)]
  [∀ n, IsManifold (model 3) ∞ (Nf n)] [∀ n, T2Space (Nf n)]
private local instance : ∀ (n : ℕ) (x : Nf n), NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ (n : ℕ) (x : Nf n), NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ _ => inferInstanceAs (NormedSpace ℝ (Model 3))

/-- **Interior estimates of all orders for the components of solutions of the tensor heat
equations on a sequence of manifolds whose metrics have, in the charts, the Gram germs of a
sequence of metrics on one manifold.** -/
theorem tensorComponent_jet_bounds_transfer {U : Set ST3} (hU : IsOpen U)
    (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M) (α : M)
    (hgeo : ChartGeometryClass U G α)
    (H : ∀ n, ℝ → SmoothRiemannianMetric (model 3) (Nf n))
    (B : ∀ n, ℝ → Tensor0SField (I := model 3) (M := Nf n) (n := ∞) 2) (β : ∀ n, Nf n)
    (hα : ∀ z ∈ U, (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hβ : ∀ n, ∀ z ∈ U, (stCoord z).2 ∈ (extChartAt (model 3) (β n)).target)
    (hgerm : ∀ n, ∀ z ∈ U, ∀ i j : Idx,
      chartGramOnE (G n (stCoord z).1) α i j =ᶠ[𝓝 (stCoord z).2]
        chartGramOnE (H n (stCoord z).1) (β n) i j)
    (hsm : ∀ n ab, ContDiffOn ℝ ∞ (tensorComponent (β n) (B n) ab) U)
    (heq : ∀ n, ∀ z ∈ U,
      ∀ v w : TangentSpace (model 3) ((extChartAt (model 3) (β n)).symm (stCoord z).2),
      HasDerivAt (fun s => B n s ((extChartAt (model 3) (β n)).symm (stCoord z).2) (vec2 v w))
        (tensorLichnerowiczAt (H n (stCoord z).1) (B n (stCoord z).1)
          ((extChartAt (model 3) (β n)).symm (stCoord z).2) v w) (stCoord z).1)
    (hbdd : ∀ ab, LocBdd U (fun n => tensorComponent (β n) (B n) ab))
    (ab : J) (j : ℕ) {K : Set ST3} (hK : IsCompact K) (hKU : K ⊆ U) :
    ∃ C : ℝ, ∀ᶠ n in atTop, ∀ x ∈ K,
      ‖iteratedFDeriv ℝ j (tensorComponent (β n) (B n) ab) x‖ ≤ C :=
  tensorSystem_jet_bounds G α hU hgeo (fun n ab => tensorComponent (β n) (B n) ab) hsm
    (fun n _ hz ab => tensorComponent_heat_transfer (G n) α (H n) (B n) (β n) hU hα (hβ n)
      (hgerm n) (hsm n) (heq n) hz ab) hbdd ab j hK hKU

end Family

/-- **A sequence of metrics which are Ricci flows at the points over `U`.** As
`chartMetricFlow_of_bounds`, with the equation required only where it is used. -/
theorem chartMetricFlow_of_bounds_local (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M)
    (α : M) {U : Set ST3} (hUo : IsOpen U) {S : Set ℝ} (hS : IsOpen S)
    (hU : ∀ z ∈ U, (stCoord z).1 ∈ S ∧ (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hsm : ∀ n, chartGramFamilyJointSmoothOn (I := model 3) (G n) α S)
    (hj : ∀ T : Set ℝ, IsCompact T → T ⊆ S → ∀ K : Set (Model 3), IsCompact K →
      K ⊆ (extChartAt (model 3) α).target → ∀ r : ℕ, ∃ C : ℝ, ∀ᶠ n in atTop, ∀ i j : Idx,
        ∀ t ∈ T, ∀ y ∈ K, ‖iteratedFDeriv ℝ r (chartGramOnE (G n t) α i j) y‖ ≤ C)
    (hi : ∀ T : Set ℝ, IsCompact T → T ⊆ S → ∀ K : Set (Model 3), IsCompact K →
      K ⊆ (extChartAt (model 3) α).target → ∃ C : ℝ, ∀ᶠ n in atTop, ∀ i j : Idx,
        ∀ t ∈ T, ∀ y ∈ K, |chartInvGramOnE (G n t) α i j y| ≤ C)
    (hflow : ∀ n, ∀ z ∈ U,
      ∀ v w : TangentSpace (model 3) ((extChartAt (model 3) α).symm (stCoord z).2),
      HasDerivAt (fun s => (G n s).inner ((extChartAt (model 3) α).symm (stCoord z).2) v w)
        ((-2 : ℝ) * ricciTensor (G n (stCoord z).1)
          ((extChartAt (model 3) α).symm (stCoord z).2) v w) (stCoord z).1) :
    ChartMetricFlow U G α := by
  have hgs := fun n i j => gramL_smooth_of_joint G α hsm hU n i j
  exact
    { target := fun z hz => (hU z hz).2
      gram_smooth := hgs
      inv_smooth := fun n i j => invL_smooth_of_joint G α hsm hU n i j
      gram_bdd := fun i j σ => locBdd_sDl_of_sliceJetBdd hUo (fun n => hgs n i j)
        (gram_sliceJetBdd G α hS hU hj i j) σ
      inv_bdd := fun i j => inv_locBdd G α hS hU hi i j
      flow := fun n i j z hz => chartGram_flow (G n) α (hU z hz).2 (hflow n z hz) i j }

end BryantVerification.TensorChart
