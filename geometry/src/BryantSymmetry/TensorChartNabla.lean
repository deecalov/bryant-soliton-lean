import BryantSymmetry.LocalConnectionCoordinates
import DifferentialGeometry.Geometry.Operator.CovariantTensor
import DifferentialGeometry.Geometry.Connection.TensorNabla.Regularity.Tensor0S

/-! The covariant derivative of a covariant tensor field in a chart.

For a covariant tensor field `A` of any rank `s` on a three-manifold and a chart `α`,
`chartSlots α A vs y` is the value of `A` at the point with coordinates `y` on the coordinate
vectors with the constant model components `vs a` — the component functions of `A` in the
chart, written multilinearly in the model vectors.

`chartSlots_nabla`: on the chart target the components of the covariant derivative are

    (∇A)(u; vs) = ∂_u (A(vs)) - Σ_a A(vs with the slot a replaced by Γ(u, vs a)),

`Γ = localConnectionForm g α` being the accepted connection form of the chart. This is the
Leibniz rule of the library (`nabla0SFun_eval_C1_slots`) on the coordinate frame of the fixed
chart `α` at an arbitrary point of the chart, together with the accepted formula for the
covariant derivative of the coordinate frame (`localCoordinateFrame_covariant`). Since the
rank is arbitrary, the formula applies again to `∇A` and gives the second covariant
derivative.

`chartSlots_contDiffOn`: the component functions are smooth on the chart target. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.PDE.RicciFlow
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

/-- The value of a covariant tensor field at the point with the coordinates `y` of the chart
`α` on the coordinate vectors with the constant model components `vs`. -/
def chartSlots {s : ℕ} (α : M) (A : Tensor0SField (I := model 3) (M := M) (n := ∞) s)
    (vs : Fin s → Model 3) (y : Model 3) : ℝ :=
  A ((extChartAt (model 3) α).symm y)
    (fun a => trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (vs a))

/-- The tensor field evaluated on the coordinate frame fields, as a function on the
manifold. -/
def frameEval {s : ℕ} (α : M) (A : Tensor0SField (I := model 3) (M := M) (n := ∞) s)
    (vs : Fin s → Model 3) (p : M) : ℝ :=
  A p (fun a => localCoordinateFrame α (vs a) p)

omit [T2Space M] in
theorem chartSlots_eq_frameEval {s : ℕ} (α : M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) s) (vs : Fin s → Model 3) :
    chartSlots α A vs = frameEval α A vs ∘ (extChartAt (model 3) α).symm := rfl

omit [T2Space M] in
/-- The evaluation on the coordinate frame is smooth on the domain of the chart. -/
theorem frameEval_contMDiffAt {s : ℕ} (α : M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) s) (vs : Fin s → Model 3) {x : M}
    (hb : x ∈ (trivializationAt (Model 3) (TangentSpace (model 3)) α).baseSet) :
    ContMDiffAt (model 3) 𝓘(ℝ, ℝ) ∞ (frameEval α A vs) x :=
  TensorMultilinear.contMDiffAt_section_apply (fun p => A p) (A.contMDiff x)
    (fun a => localCoordinateFrame α (vs a))
    (fun a => localCoordinateFrame_smoothAt α (vs a) hb)

omit [T2Space M] in
/-- The component functions of a tensor field are smooth on the target of the chart. -/
theorem chartSlots_contDiffOn {s : ℕ} (α : M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) s) (vs : Fin s → Model 3) :
    ContDiffOn ℝ ∞ (chartSlots α A vs) (extChartAt (model 3) α).target := by
  intro y hy
  have hxs := (extChartAt (model 3) α).map_target hy
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α _).mpr hxs
  have hb := chartLeviCivitaGoodSet_mem_baseSet hx
  have hsymm : ContMDiffAt 𝓘(ℝ, Model 3) (model 3) ∞ (extChartAt (model 3) α).symm y :=
    (contMDiffOn_extChartAt_symm (I := model 3) α).contMDiffAt
      ((isOpen_extChartAt_target (I := model 3) α).mem_nhds hy)
  have hc : ContMDiffAt 𝓘(ℝ, Model 3) 𝓘(ℝ, ℝ) ∞ (chartSlots α A vs) y :=
    (frameEval_contMDiffAt α A vs hb).comp y hsymm
  exact hc.contDiffAt.contDiffWithinAt

/-- **The covariant derivative of a tensor field in the chart.** -/
theorem chartSlots_nabla {s : ℕ} (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) s) (u : Model 3)
    (vs : Fin s → Model 3) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    chartSlots α (metricNabla0S g A) (Fin.cons u vs) y =
      fderiv ℝ (chartSlots α A vs) y u -
        ∑ a, chartSlots α A (Function.update vs a (localConnectionForm g α y u (vs a))) y := by
  obtain ⟨x, hxdef⟩ : ∃ x : M, x = (extChartAt (model 3) α).symm y := ⟨_, rfl⟩
  have hxs : x ∈ (extChartAt (model 3) α).source := by
    rw [hxdef]
    exact (extChartAt (model 3) α).map_target hy
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α x).mpr hxs
  have hb := chartLeviCivitaGoodSet_mem_baseSet hx
  have he : extChartAt (model 3) α x = y := by
    rw [hxdef]
    exact (extChartAt (model 3) α).right_inv hy
  obtain ⟨X, hX⟩ := ContMDiffSection.exists_eq_at (I := model 3) (F := Model 3)
    (V := TangentSpace (model 3)) (n := (⊤ : ℕ∞)) x (trivFromE (model 3) α x u)
  obtain ⟨V, hVdef⟩ : ∃ V : Fin s → (p : M) → TangentSpace (model 3) p,
      V = fun a => localCoordinateFrame α (vs a) := ⟨_, rfl⟩
  have hV : ∀ a : Fin s, ContMDiffAt (model 3) ((model 3).prod 𝓘(ℝ, Model 3)) 1
      (fun p : M => (⟨p, V a p⟩ : TotalSpace (Model 3) (TangentSpace (model 3) : M → Type _)))
      x := by
    intro a
    rw [hVdef]
    exact (localCoordinateFrame_smoothAt α (vs a) hb).of_le (by decide)
  have h1 := totalNabla0SFun_apply_section s (LeviCivita g) X A x (fun a => V a x)
  have h2 := nabla0SFun_eval_C1_slots (LeviCivita g) X V A x hV
  have hcons : (fun i => trivFromE (model 3) α x ((Fin.cons u vs : Fin (s+1) → Model 3) i)) =
      (Fin.cons (X x) (fun a => V a x) : Fin (s+1) → TangentSpace (model 3) x) := by
    rw [hX, hVdef]
    funext i
    refine Fin.cases ?_ (fun a => ?_) i
    · rfl
    · rfl
  have hL : chartSlots α (metricNabla0S g A) (Fin.cons u vs) y =
      totalNabla0SFun s (LeviCivita g) A x (Fin.cons (X x) (fun a => V a x)) := by
    rw [← hcons, hxdef]
    rfl
  rw [hL, h1, h2]
  have hf : MDifferentiableAt (model 3) 𝓘(ℝ, ℝ) (fun p => A p (fun a => V a p)) x := by
    rw [hVdef]
    exact (frameEval_contMDiffAt α A vs hb).mdifferentiableAt (by simp)
  have hD : mvfderiv (I := model 3) (fun p => A p (fun a => V a p)) x (X x) =
      fderiv ℝ (chartSlots α A vs) y u := by
    rw [mfderiv_scalar_eq_chart_fderiv (model 3) α _
      (chartLeviCivitaGoodSet_mem_chartAt_source hx)
      (chartLeviCivitaGoodSet_extChartAt_mem_interior hx) hf, hX,
      trivToE_trivFromE (model 3) α hb, he, hVdef]
    rfl
  rw [hD]
  congr 1
  apply Finset.sum_congr rfl
  intro a _
  have hc := localCoordinateFrame_covariant g α hx u (vs a)
  have hcov : (LeviCivita g (V a) x) (X x) =
      trivFromE (model 3) α x (localConnectionForm g α y u (vs a)) := by
    rw [hX, hVdef, ← he, ← hc, trivFromE_trivToE (model 3) α hb]
  rw [hcov, hVdef, hxdef]
  change A _ _ = A _ _
  congr 1
  funext b
  by_cases hba : b = a
  · subst hba
    simp only [Function.update_self]
  · simp only [Function.update_of_ne hba]
    rfl

end BryantVerification.TensorChart
