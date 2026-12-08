import BryantSymmetry.TensorChartLichnerowicz
import BryantSymmetry.CoefficientAlgebra
import BryantSymmetry.SystemJetBounds
import BryantSymmetry.EuclideanModelCoordinates

/-! The tensor heat equation in a chart as a parabolic system on space-time.

`stCoord` identifies space-time `ST3` with `ℝ × Model 3` (time and the coordinates of a chart),
and `lift F` is a real function of time and coordinates as a complex function on space-time.
For a family `A t` of covariant two-tensor fields, `tensorComponent α A (a, b)` is the lift of
the component `(t, y) ↦ A_t(∂_a, ∂_b)(y)` in the chart `α`.

* `lift_dv_space`, `lift_dv_time`: the derivatives of a lift along the frame of space-time are
  the lifts of the coordinate derivatives at fixed time and of the time derivative at a fixed
  point of the chart.
* `tensorComponent_heat`: if `∂_t A = tensorLichnerowiczAt (G t) (A t)` pointwise and the
  components are smooth on an open set `U` of space-time over the chart, then on `U`

      ∂_t u_ab = Σ P_kl ∂_k ∂_l u_ab + Σ b_k,ab,pq ∂_k u_pq + Σ c_ab,pq u_pq,

  with `P` the inverse metric matrix and `b`, `c` the coefficients `jetFirst`, `lichZero` of
  `chart_tensorLichnerowicz_system` for the metric `G t`.
* `ChartGeometryClass U G α`: the inverse metric matrices, the connection matrices, the
  curvature matrices and the Ricci matrices of the metrics `G n t` in the chart, as functions
  on `U`, are coefficient sequences (all derivatives along the frame eventually bounded near
  every point), and the inverse metric matrices are eventually locally uniformly elliptic.
* `chartSystemSeq`: under this hypothesis the coefficients form a `SystemSeq`.
* `tensorComponent_jet_bounds`: **all derivatives of the components of locally bounded
  solutions `A n` of the tensor heat equations of the metrics `G n` are eventually bounded on
  compact subsets of `U`.** -/
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.VectorTransport BryantVerification.Killing
open BryantVerification.ParabolicJets BryantVerification.ParabolicLp
set_option autoImplicit false
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ
local notation "J" => Fin 3 × Fin 3
local notation "e" => localModelBasis

/-- Space-time as the product of the time axis and the model space of the charts. -/
def stCoord : ST3 ≃L[ℝ] ℝ × Model 3 := realSpaceTimeCoordinates stdFrame

theorem stCoord_tdir : stCoord tdir = (1, 0) := realSpaceTimeCoordinates_time stdFrame

theorem stCoord_sdir (i : Fin 3) : stCoord (sdir i) = (0, e i) :=
  realSpaceTimeCoordinates_space stdFrame i

/-- A real function of time and coordinates as a complex function on space-time. -/
def lift (F : ℝ × Model 3 → ℝ) (z : ST3) : ℂ := ((F (stCoord z) : ℝ) : ℂ)

theorem lift_dv {F : ℝ × Model 3 → ℝ} {z : ST3} (hF : DifferentiableAt ℝ F (stCoord z))
    (v : ST3) : dv v (lift F) z = ((fderiv ℝ F (stCoord z) (stCoord v) : ℝ) : ℂ) := by
  have h := Complex.ofRealCLM.hasFDerivAt.comp z (hF.hasFDerivAt.comp z stCoord.hasFDerivAt)
  have hl : lift F = (⇑Complex.ofRealCLM ∘ (F ∘ ⇑stCoord)) := rfl
  unfold dv
  rw [hl, h.fderiv]
  rfl

/-- A function with a smooth lift is differentiable. -/
theorem differentiableAt_of_lift {U : Set ST3} (hU : IsOpen U) {F : ℝ × Model 3 → ℝ}
    (hF : ContDiffOn ℝ ∞ (lift F) U) {z : ST3} (hz : z ∈ U) :
    DifferentiableAt ℝ F (stCoord z) := by
  have hd : DifferentiableAt ℝ (lift F) z := differentiableAt_of_contDiffOn hU hF hz
  have he : F = fun p => Complex.reCLM (lift F (stCoord.symm p)) := by
    funext p
    unfold lift
    rw [stCoord.apply_symm_apply]
    exact (Complex.ofReal_re _).symm
  have h1 : DifferentiableAt ℝ (lift F) (stCoord.symm (stCoord z)) := by
    rw [stCoord.symm_apply_apply]
    exact hd
  rw [he]
  exact Complex.reCLM.differentiableAt.comp _ (h1.comp _ stCoord.symm.differentiableAt)

/-- The derivative in a space direction of the product is the derivative of the slice. -/
theorem fderiv_slice_space {F : ℝ × Model 3 → ℝ} {t : ℝ} {y : Model 3}
    (hF : DifferentiableAt ℝ F (t, y)) (v : Model 3) :
    fderiv ℝ F (t, y) (0, v) = fderiv ℝ (fun y' => F (t, y')) y v := by
  have h := hF.hasFDerivAt.comp y (hasFDerivAt_prodMk_right t y)
  have hc : (fun y' => F (t, y')) = F ∘ fun y' => (t, y') := rfl
  rw [hc, h.fderiv]
  rfl

/-- The derivative in the time direction of the product is the derivative of the slice. -/
theorem hasDerivAt_slice_time {F : ℝ × Model 3 → ℝ} {t : ℝ} {y : Model 3}
    (hF : DifferentiableAt ℝ F (t, y)) :
    HasDerivAt (fun s => F (s, y)) (fderiv ℝ F (t, y) (1, 0)) t := by
  have h := hF.hasFDerivAt.comp t (hasFDerivAt_prodMk_left (𝕜 := ℝ) t y)
  exact h.hasDerivAt

section Lift
variable {U : Set ST3} {F : ℝ × Model 3 → ℝ}

/-- The space derivatives of a lift. -/
theorem lift_dv_space (hU : IsOpen U) (hF : ContDiffOn ℝ ∞ (lift F) U) {z : ST3} (hz : z ∈ U)
    (k : Fin 3) :
    dv (sdir k) (lift F) z = lift (fun p => fderiv ℝ (fun y' => F (p.1, y')) p.2 (e k)) z := by
  have hd := differentiableAt_of_lift hU hF hz
  rw [lift_dv hd, stCoord_sdir]
  exact congrArg (fun r : ℝ => (r : ℂ))
    (fderiv_slice_space (t := (stCoord z).1) (y := (stCoord z).2) hd (e k))

/-- The time derivative of a lift. -/
theorem lift_dv_time (hU : IsOpen U) (hF : ContDiffOn ℝ ∞ (lift F) U) {z : ST3} (hz : z ∈ U) :
    dv tdir (lift F) z =
      ((deriv (fun s => F (s, (stCoord z).2)) (stCoord z).1 : ℝ) : ℂ) := by
  have hd := differentiableAt_of_lift hU hF hz
  rw [lift_dv hd, stCoord_tdir,
    (hasDerivAt_slice_time (t := (stCoord z).1) (y := (stCoord z).2) hd).deriv]

/-- The lift of the space derivative is smooth. -/
theorem lift_dv_space_smooth (hU : IsOpen U) (hF : ContDiffOn ℝ ∞ (lift F) U) (k : Fin 3) :
    ContDiffOn ℝ ∞ (lift (fun p => fderiv ℝ (fun y' => F (p.1, y')) p.2 (e k))) U :=
  (dv_contDiffOn hU hF (sdir k)).congr fun _ hz => (lift_dv_space hU hF hz k).symm

end Lift

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))
local notation "T₂" => Tensor0SField (I := model 3) (M := M) (n := ∞) 2

/-- The components of a family of two-tensor fields in a chart as functions on space-time. -/
def tensorComponent (α : M) (A : ℝ → T₂) (ab : J) : ST3 → ℂ :=
  lift (fun p => chartMatrix α (A p.1) p.2 ab.1 ab.2)

/-- The inverse metric matrix of a family of metrics in a chart on space-time. -/
def geoInv (G : ℝ → SmoothRiemannianMetric (model 3) M) (α : M) (z : ST3) : M3 :=
  (localMetricMatrix (G (stCoord z).1) α (stCoord z).2)⁻¹

/-- The connection matrices of a family of metrics in a chart on space-time. -/
def geoGamma (G : ℝ → SmoothRiemannianMetric (model 3) M) (α : M) (z : ST3) (l : Fin 3) : M3 :=
  chartGamma (G (stCoord z).1) α (stCoord z).2 l

/-- The coordinate derivatives of the connection matrices on space-time. -/
def geoGammaD1 (G : ℝ → SmoothRiemannianMetric (model 3) M) (α : M) (z : ST3) (k l : Fin 3) :
    M3 :=
  chartGammaD1 (G (stCoord z).1) α (stCoord z).2 k l

/-- The curvature matrices of a family of metrics in a chart on space-time. -/
def geoRm (G : ℝ → SmoothRiemannianMetric (model 3) M) (α : M) (z : ST3) (a b : Fin 3) : M3 :=
  chartRm (G (stCoord z).1) α (stCoord z).2 a b

/-- The Ricci matrix of a family of metrics in a chart on space-time. -/
def geoRic (G : ℝ → SmoothRiemannianMetric (model 3) M) (α : M) (z : ST3) : M3 :=
  chartRic (G (stCoord z).1) α (stCoord z).2

omit [T2Space M] [SigmaCompactSpace M] in
theorem chartMatrix_eq_vec2 (α : M) (T : T₂) (y : Model 3) (a b : Fin 3) :
    chartMatrix α T y a b = T ((extChartAt (model 3) α).symm y)
      (vec2 (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e a))
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e b))) := by
  unfold chartMatrix chartSlots
  congr 1
  funext c
  fin_cases c <;> rfl

omit [SigmaCompactSpace M] in
/-- **The tensor heat equation for the components in a chart.** -/
theorem tensorComponent_heat (G : ℝ → SmoothRiemannianMetric (model 3) M) (A : ℝ → T₂) (α : M)
    {U : Set ST3} (hU : IsOpen U)
    (htarget : ∀ z ∈ U, (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hsm : ∀ ab, ContDiffOn ℝ ∞ (tensorComponent α A ab) U)
    (heq : ∀ z ∈ U, ∀ v w : TangentSpace (model 3) ((extChartAt (model 3) α).symm (stCoord z).2),
      HasDerivAt (fun s => A s ((extChartAt (model 3) α).symm (stCoord z).2) (vec2 v w))
        (tensorLichnerowiczAt (G (stCoord z).1) (A (stCoord z).1)
          ((extChartAt (model 3) α).symm (stCoord z).2) v w) (stCoord z).1)
    {z : ST3} (hz : z ∈ U) (ab : J) :
    dv tdir (tensorComponent α A ab) z =
      (∑ k, ∑ l, ((geoInv G α z k l : ℝ) : ℂ) *
        dv (sdir k) (dv (sdir l) (tensorComponent α A ab)) z) +
      (∑ k, ∑ pq : J, ((jetFirst (geoInv G α z) (geoGamma G α z) (geoGammaD1 G α z) k ab pq : ℝ) : ℂ) *
        dv (sdir k) (tensorComponent α A pq) z) +
      ∑ pq : J, ((lichZero (geoInv G α z) (geoGamma G α z) (geoGammaD1 G α z) (geoRm G α z)
        (geoRic G α z) ab pq : ℝ) : ℂ) * tensorComponent α A pq z := by
  have hy := htarget z hz
  -- the time derivative
  have ht : dv tdir (tensorComponent α A ab) z =
      ((tensorLichnerowiczAt (G (stCoord z).1) (A (stCoord z).1)
        ((extChartAt (model 3) α).symm (stCoord z).2)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm (stCoord z).2) (e ab.1))
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm (stCoord z).2) (e ab.2)) : ℝ) : ℂ) := by
    unfold tensorComponent
    rw [lift_dv_time hU (hsm ab) hz]
    congr 1
    have he : (fun s => chartMatrix α (A s) (stCoord z).2 ab.1 ab.2) =
        fun s => A s ((extChartAt (model 3) α).symm (stCoord z).2)
          (vec2 (trivFromE (model 3) α ((extChartAt (model 3) α).symm (stCoord z).2) (e ab.1))
            (trivFromE (model 3) α ((extChartAt (model 3) α).symm (stCoord z).2) (e ab.2))) :=
      funext fun s => chartMatrix_eq_vec2 α (A s) _ _ _
    have hd : deriv (fun s => chartMatrix α (A s) (stCoord z).2 ab.1 ab.2) (stCoord z).1 =
        tensorLichnerowiczAt (G (stCoord z).1) (A (stCoord z).1)
          ((extChartAt (model 3) α).symm (stCoord z).2)
          (trivFromE (model 3) α ((extChartAt (model 3) α).symm (stCoord z).2) (e ab.1))
          (trivFromE (model 3) α ((extChartAt (model 3) α).symm (stCoord z).2) (e ab.2)) := by
      rw [he]
      exact (heq z hz _ _).deriv
    exact hd
  -- the space derivatives
  have h0 : ∀ pq : J, tensorComponent α A pq z =
      ((chartMatrix α (A (stCoord z).1) (stCoord z).2 pq.1 pq.2 : ℝ) : ℂ) := fun _ => rfl
  have h1 : ∀ (pq : J) (k : Fin 3), dv (sdir k) (tensorComponent α A pq) z =
      ((chartD1 α (A (stCoord z).1) (stCoord z).2 k pq.1 pq.2 : ℝ) : ℂ) :=
    fun pq k => lift_dv_space hU (hsm pq) hz k
  have h2 : ∀ k l : Fin 3, dv (sdir k) (dv (sdir l) (tensorComponent α A ab)) z =
      ((chartD2 α (A (stCoord z).1) (stCoord z).2 k l ab.1 ab.2 : ℝ) : ℂ) := by
    intro k l
    have hc := dv_congr hU (fun z' hz' => lift_dv_space hU (hsm ab) hz' l) (sdir k) z hz
    exact hc.trans (lift_dv_space hU (lift_dv_space_smooth hU (hsm ab) l) hz k)
  rw [ht, chart_tensorLichnerowicz_system (G (stCoord z).1) α (A (stCoord z).1) hy ab]
  simp only [h0, h1, h2, Complex.ofReal_add, Complex.ofReal_sum, Complex.ofReal_mul]
  rfl

/-- The geometric data of the metrics `G n t` in the chart `α` are coefficient sequences on
`U`, with eventually locally uniformly elliptic inverse metric matrices. -/
structure ChartGeometryClass (U : Set ST3) (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M)
    (α : M) : Prop where
  inv : MC U (fun n z => geoInv (G n) α z)
  gamma : ∀ l, MC U (fun n z => geoGamma (G n) α z l)
  rm : ∀ a b, MC U (fun n z => geoRm (G n) α z a b)
  ric : MC U (fun n z => geoRic (G n) α z)
  elliptic : ∀ z₀ ∈ U, ∃ ρ : ℝ, 0 < ρ ∧ ∃ ell : ℝ, 0 < ell ∧ ∀ᶠ n in atTop,
    ∀ z ∈ parabolicCylinder ρ, (geoInv (G n) α (z₀ + z)).PosDef ∧
      HeatEllipticLower stdFrame (geoInv (G n) α (z₀ + z)) ell

omit [SigmaCompactSpace M] in
/-- The coordinate derivatives of the connection matrices are coefficient sequences. -/
theorem ChartGeometryClass.gammaD1 {U : Set ST3} (hU : IsOpen U)
    {G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M} {α : M} (h : ChartGeometryClass U G α)
    (k l : Fin 3) : MC U (fun n z => geoGammaD1 (G n) α z k l) := by
  intro i m
  have hc := h.gamma l i m
  refine CoefClass.congr hU (hc.diff hU (some k)) fun n z hz => ?_
  exact (lift_dv_space (F := fun p => chartGamma (G n p.1) α p.2 l i m) hU (hc.1 n) hz k).symm

/-- **The sequence of the parabolic systems of the tensor heat equations in a chart.** -/
def chartSystemSeq {U : Set ST3} (hU : IsOpen U)
    (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M) (α : M) (h : ChartGeometryClass U G α) :
    SystemSeq U J where
  a n z := geoInv (G n) α z
  b n k ab pq z := ((jetFirst (geoInv (G n) α z) (geoGamma (G n) α z) (geoGammaD1 (G n) α z)
    k ab pq : ℝ) : ℂ)
  c n ab pq z := ((lichZero (geoInv (G n) α z) (geoGamma (G n) α z) (geoGammaD1 (G n) α z)
    (geoRm (G n) α z) (geoRic (G n) α z) ab pq : ℝ) : ℂ)
  a_smooth n i j := (h.inv i j).1 n
  b_smooth n k ab pq := (rc_jetFirst hU h.inv h.gamma (h.gammaD1 hU) k ab pq).1 n
  c_smooth n ab pq := (rc_lichZero hU h.inv h.gamma (h.gammaD1 hU) h.rm h.ric ab pq).1 n
  a_bdd i j := (h.inv i j).2
  b_bdd k ab pq := (rc_jetFirst hU h.inv h.gamma (h.gammaD1 hU) k ab pq).2
  c_bdd ab pq := (rc_lichZero hU h.inv h.gamma (h.gammaD1 hU) h.rm h.ric ab pq).2
  elliptic := h.elliptic

omit [SigmaCompactSpace M] in
/-- **Interior estimates of all orders for the components of solutions of the tensor heat
equations in a chart.** -/
theorem tensorComponent_jet_bounds {U : Set ST3} (hU : IsOpen U)
    (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M) (A : ℕ → ℝ → T₂) (α : M)
    (htarget : ∀ z ∈ U, (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hgeo : ChartGeometryClass U G α)
    (hsm : ∀ n ab, ContDiffOn ℝ ∞ (tensorComponent α (A n) ab) U)
    (heq : ∀ n, ∀ z ∈ U,
      ∀ v w : TangentSpace (model 3) ((extChartAt (model 3) α).symm (stCoord z).2),
      HasDerivAt (fun s => A n s ((extChartAt (model 3) α).symm (stCoord z).2) (vec2 v w))
        (tensorLichnerowiczAt (G n (stCoord z).1) (A n (stCoord z).1)
          ((extChartAt (model 3) α).symm (stCoord z).2) v w) (stCoord z).1)
    (hbdd : ∀ ab, LocBdd U (fun n => tensorComponent α (A n) ab))
    (ab : J) (j : ℕ) {K : Set ST3} (hK : IsCompact K) (hKU : K ⊆ U) :
    ∃ B : ℝ, ∀ᶠ n in atTop, ∀ x ∈ K,
      ‖iteratedFDeriv ℝ j (tensorComponent α (A n) ab) x‖ ≤ B := by
  have hsol : (chartSystemSeq hU G α hgeo).Solves (fun n ab => tensorComponent α (A n) ab)
      (fun _ _ _ => 0) := by
    intro n ab z hz
    have h := tensorComponent_heat (G n) (A n) α hU htarget (hsm n) (heq n) hz ab
    unfold lowerTerms
    change dv tdir (tensorComponent α (A n) ab) z -
        ∑ k : Fin 3, ∑ l : Fin 3, ((geoInv (G n) α z k l : ℝ) : ℂ) *
          dv (sdir k) (dv (sdir l) (tensorComponent α (A n) ab)) z =
      (∑ k : Fin 3, ∑ pq : J, ((jetFirst (geoInv (G n) α z) (geoGamma (G n) α z)
          (geoGammaD1 (G n) α z) k ab pq : ℝ) : ℂ) *
          dv (sdir k) (tensorComponent α (A n) pq) z) +
        (∑ pq : J, ((lichZero (geoInv (G n) α z) (geoGamma (G n) α z) (geoGammaD1 (G n) α z)
          (geoRm (G n) α z) (geoRic (G n) α z) ab pq : ℝ) : ℂ) *
          tensorComponent α (A n) pq z) + 0
    rw [h]
    ring
  exact (chartSystemSeq hU G α hgeo).jet_bounds hU (fun n ab => tensorComponent α (A n) ab)
    hsm hsol hbdd ab j hK hKU

end BryantVerification.TensorChart
