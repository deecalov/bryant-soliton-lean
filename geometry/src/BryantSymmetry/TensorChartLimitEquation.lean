import BryantSymmetry.ChartFlowAdapters
import BryantSymmetry.SystemLimitPassage

/-! The limit of solutions of the tensor heat equations in a chart solves the tensor heat
equation of the limit metric.

The sequence is described only by functions on space-time: components `u n ab` and matrix
fields `P n`, `Γ0 n`, `Γ1 n`, `Rm n`, `Ric n` (inverse metric, connection, its coordinate
derivatives, curvature and Ricci matrices), which may come from metrics on different
manifolds. The limit is a family `A t` of two-tensor fields and a family `g t` of metrics
on one manifold with a chart `α`.

* `continuous_jetFirst`, `continuous_lichZero`: the coefficients of the system depend
  continuously on the matrices.
* `tensorComponent_system_rhs`: the right hand side of the system of the components of
  `A` for the metrics `g` is the Lichnerowicz operator on the coordinate frame.
* `limit_tensor_heat_frame`: **if the components `u n` solve the systems of the matrices,
  converge to the components of `A` with all derivatives on compact subsets of `U`, and the
  matrices converge pointwise on `U` to the matrices of `g` in the chart, then**

      ∂_t A(∂_a, ∂_b) = tensorLichnerowiczAt (g t) (A t) (∂_a, ∂_b)

  **at the points over `U`.** The extension to arbitrary tangent vectors (bilinearity) is not
  in this module. -/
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

section Continuity
variable {X : Type*} [TopologicalSpace X] {P K0 : X → M3} {Γ0 K1 : X → Fin 3 → M3}
  {Γ1 K2 : X → Fin 3 → Fin 3 → M3}

theorem cont_conAct {γ Y : X → M3} (hγ : Continuous γ) (hY : Continuous Y) :
    Continuous fun x => conAct (γ x) (Y x) := by
  unfold conAct
  fun_prop

theorem cont_jetNabla (hΓ0 : Continuous Γ0) (hK0 : Continuous K0) (hK1 : Continuous K1)
    (l : Fin 3) : Continuous fun x => jetNabla (Γ0 x) (K0 x) (K1 x) l :=
  ((continuous_apply l).comp hK1).sub (cont_conAct ((continuous_apply l).comp hΓ0) hK0)

theorem cont_jetHess (hΓ0 : Continuous Γ0) (hΓ1 : Continuous Γ1) (hK0 : Continuous K0)
    (hK1 : Continuous K1) (hK2 : Continuous K2) (k l : Fin 3) :
    Continuous fun x => jetHess (Γ0 x) (Γ1 x) (K0 x) (K1 x) (K2 x) k l := by
  have a1 : Continuous fun x => K2 x k l :=
    (continuous_apply l).comp ((continuous_apply k).comp hK2)
  have a2 : Continuous fun x => conAct (Γ1 x k l) (K0 x) :=
    cont_conAct ((continuous_apply l).comp ((continuous_apply k).comp hΓ1)) hK0
  have a3 : Continuous fun x => conAct (Γ0 x l) (K1 x k) :=
    cont_conAct ((continuous_apply l).comp hΓ0) ((continuous_apply k).comp hK1)
  have a4 : Continuous fun x => ∑ m, Γ0 x k l m • jetNabla (Γ0 x) (K0 x) (K1 x) m :=
    continuous_finsetSum _ fun m _ =>
      (Continuous.matrix_elem ((continuous_apply k).comp hΓ0) l m).smul
        (cont_jetNabla hΓ0 hK0 hK1 m)
  have a5 : Continuous fun x => conAct (Γ0 x k) (jetNabla (Γ0 x) (K0 x) (K1 x) l) :=
    cont_conAct ((continuous_apply k).comp hΓ0) (cont_jetNabla hΓ0 hK0 hK1 l)
  exact (((a1.sub a2).sub a3).sub a4).sub a5

theorem cont_jetLaplacian (hP : Continuous P) (hΓ0 : Continuous Γ0) (hΓ1 : Continuous Γ1)
    (hK0 : Continuous K0) (hK1 : Continuous K1) (hK2 : Continuous K2) :
    Continuous fun x => jetLaplacian (P x) (Γ0 x) (Γ1 x) (K0 x) (K1 x) (K2 x) := by
  have h : Continuous fun x => ∑ k, ∑ l,
      P x k l • jetHess (Γ0 x) (Γ1 x) (K0 x) (K1 x) (K2 x) k l :=
    continuous_finsetSum _ fun k _ => continuous_finsetSum _ fun l _ =>
      (Continuous.matrix_elem hP k l).smul (cont_jetHess hΓ0 hΓ1 hK0 hK1 hK2 k l)
  exact h

end Continuity

/-- The first order coefficients of the system depend continuously on the matrices. -/
theorem continuous_jetFirst (k : Fin 3) (ab pq : J) :
    Continuous fun q : M3 × (Fin 3 → M3) × (Fin 3 → Fin 3 → M3) =>
      jetFirst q.1 q.2.1 q.2.2 k ab pq :=
  Continuous.matrix_elem (cont_jetLaplacian (K0 := fun _ => 0)
    (K1 := fun _ => Pi.single k (unitMatrix pq)) (K2 := fun _ => 0) continuous_fst
    (continuous_fst.comp continuous_snd) (continuous_snd.comp continuous_snd) continuous_const
    continuous_const continuous_const) ab.1 ab.2

/-- The zeroth order coefficients of the system depend continuously on the matrices. -/
theorem continuous_lichZero (ab pq : J) :
    Continuous fun q : M3 × (Fin 3 → M3) × (Fin 3 → Fin 3 → M3) × (Fin 3 → Fin 3 → M3) × M3 =>
      lichZero q.1 q.2.1 q.2.2.1 q.2.2.2.1 q.2.2.2.2 ab pq := by
  have he : (fun q : M3 × (Fin 3 → M3) × (Fin 3 → Fin 3 → M3) × (Fin 3 → Fin 3 → M3) × M3 =>
      lichZero q.1 q.2.1 q.2.2.1 q.2.2.2.1 q.2.2.2.2 ab pq) =
      fun q => jetZero q.1 q.2.1 q.2.2.1 ab pq -
        (2 * Matrix.trace (q.2.2.2.1 ab.1 ab.2 * q.1 * (unitMatrix pq).transpose * q.1) +
          conAct q.2.2.2.2 (unitMatrix pq) ab.1 ab.2) := rfl
  have hΓ0 : Continuous fun q : M3 × (Fin 3 → M3) × (Fin 3 → Fin 3 → M3) ×
      (Fin 3 → Fin 3 → M3) × M3 => q.2.1 := continuous_fst.comp continuous_snd
  have hΓ1 : Continuous fun q : M3 × (Fin 3 → M3) × (Fin 3 → Fin 3 → M3) ×
      (Fin 3 → Fin 3 → M3) × M3 => q.2.2.1 :=
    continuous_fst.comp (continuous_snd.comp continuous_snd)
  have hRm : Continuous fun q : M3 × (Fin 3 → M3) × (Fin 3 → Fin 3 → M3) ×
      (Fin 3 → Fin 3 → M3) × M3 => q.2.2.2.1 ab.1 ab.2 :=
    (continuous_apply ab.2).comp ((continuous_apply ab.1).comp
      (continuous_fst.comp (continuous_snd.comp (continuous_snd.comp continuous_snd))))
  have hRic : Continuous fun q : M3 × (Fin 3 → M3) × (Fin 3 → Fin 3 → M3) ×
      (Fin 3 → Fin 3 → M3) × M3 => q.2.2.2.2 :=
    continuous_snd.comp (continuous_snd.comp (continuous_snd.comp continuous_snd))
  have hz : Continuous fun q : M3 × (Fin 3 → M3) × (Fin 3 → Fin 3 → M3) ×
      (Fin 3 → Fin 3 → M3) × M3 => jetZero q.1 q.2.1 q.2.2.1 ab pq :=
    Continuous.matrix_elem (cont_jetLaplacian (K0 := fun _ => unitMatrix pq)
      (K1 := fun _ => 0) (K2 := fun _ => 0) continuous_fst hΓ0 hΓ1 continuous_const
      continuous_const continuous_const) ab.1 ab.2
  have hT : Continuous fun q : M3 × (Fin 3 → M3) × (Fin 3 → Fin 3 → M3) ×
      (Fin 3 → Fin 3 → M3) × M3 =>
      Matrix.trace (q.2.2.2.1 ab.1 ab.2 * q.1 * (unitMatrix pq).transpose * q.1) :=
    (((hRm.matrix_mul continuous_fst).matrix_mul continuous_const).matrix_mul
      continuous_fst).matrix_trace
  have hC : Continuous fun q : M3 × (Fin 3 → M3) × (Fin 3 → Fin 3 → M3) ×
      (Fin 3 → Fin 3 → M3) × M3 => conAct q.2.2.2.2 (unitMatrix pq) ab.1 ab.2 :=
    Continuous.matrix_elem (cont_conAct hRic continuous_const) ab.1 ab.2
  rw [he]
  exact hz.sub ((continuous_const.mul hT).add hC)

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))
local notation "T₂" => Tensor0SField (I := model 3) (M := M) (n := ∞) 2

omit [SigmaCompactSpace M] in
/-- The right hand side of the system of the components of a family of tensor fields is the
Lichnerowicz operator on the coordinate frame. -/
theorem tensorComponent_system_rhs (g : ℝ → SmoothRiemannianMetric (model 3) M) (A : ℝ → T₂)
    (α : M) {U : Set ST3} (hU : IsOpen U)
    (htarget : ∀ z ∈ U, (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hsm : ∀ ab, ContDiffOn ℝ ∞ (tensorComponent α A ab) U) {z : ST3} (hz : z ∈ U) (ab : J) :
    ((tensorLichnerowiczAt (g (stCoord z).1) (A (stCoord z).1)
        ((extChartAt (model 3) α).symm (stCoord z).2)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm (stCoord z).2) (e ab.1))
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm (stCoord z).2) (e ab.2)) : ℝ) : ℂ) =
      (∑ k, ∑ l, ((geoInv g α z k l : ℝ) : ℂ) *
        dv (sdir k) (dv (sdir l) (tensorComponent α A ab)) z) +
      (∑ k, ∑ pq : J, ((jetFirst (geoInv g α z) (geoGamma g α z) (geoGammaD1 g α z) k ab pq : ℝ) : ℂ) *
        dv (sdir k) (tensorComponent α A pq) z) +
      ∑ pq : J, ((lichZero (geoInv g α z) (geoGamma g α z) (geoGammaD1 g α z) (geoRm g α z)
        (geoRic g α z) ab pq : ℝ) : ℂ) * tensorComponent α A pq z := by
  have hy := htarget z hz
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
  rw [chart_tensorLichnerowicz_system (g (stCoord z).1) α (A (stCoord z).1) hy ab]
  simp only [h0, h1, h2, Complex.ofReal_add, Complex.ofReal_sum, Complex.ofReal_mul]
  rfl

omit [SigmaCompactSpace M] in
/-- **The limit of solutions of the tensor heat equations in a chart solves the tensor heat
equation of the limit metric on the coordinate frame.** -/
theorem limit_tensor_heat_frame (g : ℝ → SmoothRiemannianMetric (model 3) M) (A : ℝ → T₂)
    (α : M) {U : Set ST3} (hU : IsOpen U)
    (htarget : ∀ z ∈ U, (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hA : ∀ ab, ContDiffOn ℝ ∞ (tensorComponent α A ab) U)
    (u : ℕ → J → ST3 → ℂ) (hu : ∀ n ab, ContDiffOn ℝ ∞ (u n ab) U)
    (hc : ∀ ab, MapCInfConvergenceOnCompacts U (fun n => u n ab) (tensorComponent α A ab))
    (P Ric : ℕ → ST3 → M3) (Γ0 : ℕ → ST3 → Fin 3 → M3) (Γ1 Rm : ℕ → ST3 → Fin 3 → Fin 3 → M3)
    (hsys : ∀ n, ∀ z ∈ U, ∀ ab : J, dv tdir (u n ab) z =
      (∑ k : Fin 3, ∑ l : Fin 3, ((P n z k l : ℝ) : ℂ) * dv (sdir k) (dv (sdir l) (u n ab)) z) +
        (∑ k : Fin 3, ∑ pq : J, ((jetFirst (P n z) (Γ0 n z) (Γ1 n z) k ab pq : ℝ) : ℂ) *
          dv (sdir k) (u n pq) z) +
        ∑ pq : J, ((lichZero (P n z) (Γ0 n z) (Γ1 n z) (Rm n z) (Ric n z) ab pq : ℝ) : ℂ) *
          u n pq z)
    (hP : ∀ z ∈ U, Tendsto (fun n => P n z) atTop (𝓝 (geoInv g α z)))
    (hΓ0 : ∀ z ∈ U, Tendsto (fun n => Γ0 n z) atTop (𝓝 (geoGamma g α z)))
    (hΓ1 : ∀ z ∈ U, Tendsto (fun n => Γ1 n z) atTop (𝓝 (geoGammaD1 g α z)))
    (hRm : ∀ z ∈ U, Tendsto (fun n => Rm n z) atTop (𝓝 (geoRm g α z)))
    (hRic : ∀ z ∈ U, Tendsto (fun n => Ric n z) atTop (𝓝 (geoRic g α z)))
    {z : ST3} (hz : z ∈ U) (ab : J) :
    HasDerivAt (fun s => chartMatrix α (A s) (stCoord z).2 ab.1 ab.2)
      (tensorLichnerowiczAt (g (stCoord z).1) (A (stCoord z).1)
        ((extChartAt (model 3) α).symm (stCoord z).2)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm (stCoord z).2) (e ab.1))
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm (stCoord z).2) (e ab.2)))
      (stCoord z).1 := by
  -- the coefficients of the systems and of the limit system at the point
  obtain ⟨bn, hbn⟩ : ∃ bn : ℕ → Fin 3 → J → J → ST3 → ℂ, bn = fun n k ab pq z =>
      ((jetFirst (P n z) (Γ0 n z) (Γ1 n z) k ab pq : ℝ) : ℂ) := ⟨_, rfl⟩
  obtain ⟨cn, hcn⟩ : ∃ cn : ℕ → J → J → ST3 → ℂ, cn = fun n ab pq z =>
      ((lichZero (P n z) (Γ0 n z) (Γ1 n z) (Rm n z) (Ric n z) ab pq : ℝ) : ℂ) := ⟨_, rfl⟩
  obtain ⟨b', hb'⟩ : ∃ b' : Fin 3 → J → J → ST3 → ℂ, b' = fun k ab pq z =>
      ((jetFirst (geoInv g α z) (geoGamma g α z) (geoGammaD1 g α z) k ab pq : ℝ) : ℂ) :=
    ⟨_, rfl⟩
  obtain ⟨c', hc'⟩ : ∃ c' : J → J → ST3 → ℂ, c' = fun ab pq z =>
      ((lichZero (geoInv g α z) (geoGamma g α z) (geoGammaD1 g α z) (geoRm g α z)
        (geoRic g α z) ab pq : ℝ) : ℂ) := ⟨_, rfl⟩
  have haT : ∀ i j : Fin 3, Tendsto (fun n => P n z i j) atTop (𝓝 (geoInv g α z i j)) :=
    fun i j => ((Continuous.matrix_elem continuous_id i j).tendsto _).comp (hP z hz)
  have hbT : ∀ (k : Fin 3) (ab pq : J),
      Tendsto (fun n => bn n k ab pq z) atTop (𝓝 (b' k ab pq z)) := by
    intro k ab pq
    have h1 : Tendsto (fun n => (P n z, Γ0 n z, Γ1 n z)) atTop
        (𝓝 (geoInv g α z, geoGamma g α z, geoGammaD1 g α z)) :=
      (hP z hz).prodMk_nhds ((hΓ0 z hz).prodMk_nhds (hΓ1 z hz))
    have h2 := ((continuous_jetFirst k ab pq).tendsto
      (geoInv g α z, geoGamma g α z, geoGammaD1 g α z)).comp h1
    have h3 := (Complex.continuous_ofReal.tendsto _).comp h2
    simp only [Function.comp_def] at h3
    simp only [hbn, hb']
    exact h3
  have hcT : ∀ ab pq : J, Tendsto (fun n => cn n ab pq z) atTop (𝓝 (c' ab pq z)) := by
    intro ab pq
    have h1 : Tendsto (fun n => (P n z, Γ0 n z, Γ1 n z, Rm n z, Ric n z)) atTop
        (𝓝 (geoInv g α z, geoGamma g α z, geoGammaD1 g α z, geoRm g α z, geoRic g α z)) :=
      (hP z hz).prodMk_nhds ((hΓ0 z hz).prodMk_nhds ((hΓ1 z hz).prodMk_nhds
        ((hRm z hz).prodMk_nhds (hRic z hz))))
    have h2 := ((continuous_lichZero ab pq).tendsto
      (geoInv g α z, geoGamma g α z, geoGammaD1 g α z, geoRm g α z, geoRic g α z)).comp h1
    have h3 := (Complex.continuous_ofReal.tendsto _).comp h2
    simp only [Function.comp_def] at h3
    simp only [hcn, hc']
    exact h3
  have heq : ∀ (n : ℕ) (ab : J), dv tdir (u n ab) z =
      (∑ k : Fin 3, ∑ l : Fin 3, ((P n z k l : ℝ) : ℂ) * dv (sdir k) (dv (sdir l) (u n ab)) z) +
        (∑ k : Fin 3, ∑ pq : J, bn n k ab pq z * dv (sdir k) (u n pq) z) +
        ∑ pq : J, cn n ab pq z * u n pq z := by
    intro n ab
    simp only [hbn, hcn]
    exact hsys n z hz ab
  -- the limit system
  have hsysl := system_limit_equation hU u (fun ab => tensorComponent α A ab) hu hA hc
    P bn cn (geoInv g α) b' c' hz haT hbT hcT heq ab
  simp only [hb', hc'] at hsysl
  have hrhs := tensorComponent_system_rhs g A α hU htarget hA hz ab
  -- the time derivative of the component
  have hd := differentiableAt_of_lift hU (hA ab) hz
  have hD := hasDerivAt_slice_time (t := (stCoord z).1) (y := (stCoord z).2) hd
  have ht : dv tdir (tensorComponent α A ab) z =
      ((fderiv ℝ (fun p : ℝ × Model 3 => chartMatrix α (A p.1) p.2 ab.1 ab.2) (stCoord z)
        (1, 0) : ℝ) : ℂ) := by
    unfold tensorComponent
    rw [lift_dv hd, stCoord_tdir]
  have he : fderiv ℝ (fun p : ℝ × Model 3 => chartMatrix α (A p.1) p.2 ab.1 ab.2) (stCoord z)
      (1, 0) = tensorLichnerowiczAt (g (stCoord z).1) (A (stCoord z).1)
        ((extChartAt (model 3) α).symm (stCoord z).2)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm (stCoord z).2) (e ab.1))
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm (stCoord z).2) (e ab.2)) := by
    apply Complex.ofReal_injective
    rw [← ht, hrhs]
    exact hsysl
  rw [← he]
  exact hD

end BryantVerification.TensorChart
