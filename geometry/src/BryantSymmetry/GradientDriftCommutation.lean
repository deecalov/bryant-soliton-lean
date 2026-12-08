import BryantSymmetry.FlatRicciCommutation

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RicciIdentity
open DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

section OrthonormalBasis

variable {x : M} {Idx : Type*} [Fintype Idx] [DecidableEq Idx]

theorem sum_identityInvMetric (F : Idx → Idx → ℝ) :
    ∑ i, ∑ j, identityInvMetric (Idx := Idx) i j * F i j = ∑ i, F i i := by
  apply Finset.sum_congr rfl
  intro i _
  rw [Finset.sum_eq_single i]
  · simp [identityInvMetric, diagonalInvMetric]
  · intro j _ hji
    simp [identityInvMetric, diagonalInvMetric, Ne.symm hji]
  · simp

omit [T2Space M] in
theorem orthonormal_repr (g : SmoothRiemannianMetric (model 3) M)
    (basis : Module.Basis Idx ℝ (TangentSpace (model 3) x))
    (horth : ∀ i j, g.inner x (basis i) (basis j) = if i = j then (1 : ℝ) else 0)
    (V : TangentSpace (model 3) x) (j : Idx) :
    basis.repr V j = g.inner x V (basis j) := by
  have hinv := metricInverseInBasis_identity_of_orthonormal g basis horth
  rw [basis_repr_eq_sum_inv_inner g x basis identityInvMetric hinv, Finset.sum_eq_single j]
  · simp [identityInvMetric, diagonalInvMetric]
  · intro k _ hkj
    simp [identityInvMetric, diagonalInvMetric, Ne.symm hkj]
  · simp

omit [T2Space M] in
/-- Expansion of one slot of a covariant tensor in an orthonormal basis. -/
theorem slot_orthonormal_expand {s : ℕ} (g : SmoothRiemannianMetric (model 3) M)
    (basis : Module.Basis Idx ℝ (TangentSpace (model 3) x))
    (horth : ∀ i j, g.inner x (basis i) (basis j) = if i = j then (1 : ℝ) else 0)
    (T : Tensor0SSpace s (model 3) x) (m : Fin s → TangentSpace (model 3) x) (q : Fin s)
    (V : TangentSpace (model 3) x) :
    T (Function.update m q V) =
      ∑ k, g.inner x V (basis k) * T (Function.update m q (basis k)) := by
  have hV : V = ∑ k, g.inner x V (basis k) • basis k := by
    conv_lhs => rw [← basis.sum_repr V]
    exact Finset.sum_congr rfl (fun k _ => by rw [orthonormal_repr g basis horth V k])
  have hm := T.toMultilinearMap.map_update_sum Finset.univ q
    (fun k => g.inner x V (basis k) • basis k) m
  change T (Function.update m q (∑ k : Idx, g.inner x V (basis k) • basis k)) =
    ∑ k : Idx, T (Function.update m q (g.inner x V (basis k) • basis k)) at hm
  rw [← hV] at hm
  rw [hm]
  apply Finset.sum_congr rfl
  intro k _
  have hs := Tensor0SSpace.map_update_smul T m q (g.inner x V (basis k)) (basis k)
  simpa [smul_eq_mul] using hs

omit [T2Space M] in
theorem vec2_first_expand (g : SmoothRiemannianMetric (model 3) M)
    (basis : Module.Basis Idx ℝ (TangentSpace (model 3) x))
    (horth : ∀ i j, g.inner x (basis i) (basis j) = if i = j then (1 : ℝ) else 0)
    (T : Tensor0SSpace 2 (model 3) x) (V b : TangentSpace (model 3) x) :
    T (vec2 V b) = ∑ k, g.inner x V (basis k) * T (vec2 (basis k) b) := by
  have h := slot_orthonormal_expand g basis horth T (vec2 V b) 0 V
  have hu (U : TangentSpace (model 3) x) : Function.update (vec2 V b) 0 U = vec2 U b := by
    funext q
    fin_cases q <;> rfl
  simpa only [hu] using h

omit [T2Space M] in
theorem vec4_last_expand (g : SmoothRiemannianMetric (model 3) M)
    (basis : Module.Basis Idx ℝ (TangentSpace (model 3) x))
    (horth : ∀ i j, g.inner x (basis i) (basis j) = if i = j then (1 : ℝ) else 0)
    (T : Tensor0SSpace 4 (model 3) x) (X Y Z V : TangentSpace (model 3) x) :
    T (vec4 X Y Z V) = ∑ k, g.inner x V (basis k) * T (vec4 X Y Z (basis k)) := by
  have h := slot_orthonormal_expand g basis horth T (vec4 X Y Z V) 3 V
  have hu (U : TangentSpace (model 3) x) :
      Function.update (vec4 X Y Z V) 3 U = vec4 X Y Z U := by
    funext q
    fin_cases q <;> rfl
  simpa only [hu] using h

/-- The Ricci identity for the covariant derivative of the metric dual of a vector field:
the commutator of the first two derivatives in the third covariant derivative. -/
theorem nabla_flat_third_first_comm (g : SmoothRiemannianMetric (model 3) M)
    (W : SmoothVectorField M) (x : M)
    (basis : Module.Basis Idx ℝ (TangentSpace (model 3) x))
    (horth : ∀ i j, g.inner x (basis i) (basis j) = if i = j then (1 : ℝ) else 0)
    (D X Y Z : TangentSpace (model 3) x) :
    metricNabla0S g (metricNabla0S g (metricNabla0S g (metricFlatTensor g W))) x
          (vec4 D X Y Z) -
        metricNabla0S g (metricNabla0S g (metricNabla0S g (metricFlatTensor g W))) x
          (vec4 X D Y Z) =
      -((∑ k, metricNabla0S g (metricFlatTensor g W) x (vec2 (basis k) Z) *
            metricRm04 g x (vec4 D X Y (basis k))) +
        ∑ k, metricNabla0S g (metricFlatTensor g W) x (vec2 Y (basis k)) *
            metricRm04 g x (vec4 D X Z (basis k))) := by
  let A1 := metricNabla0S g (metricFlatTensor g W)
  let A2 := metricNabla0S g A1
  let A3 := metricNabla0S g A2
  have hinv := metricInverseInBasis_identity_of_orthonormal g basis horth
  have h1 : TotalNabla0SRealizes 2 (metricCov g) A1 A2 := totalNabla0S_realizes _ _ _ _
  have h2 : TotalNabla0SRealizes 3 (metricCov g) A2 A3 := totalNabla0S_realizes _ _ _ _
  have hr : Nabla20SRealizesAt 2 (metricCov g) A1 A2 x (A3 x) :=
    ⟨fun y X slots => h1 X y slots, fun X slots => h2 X x slots⟩
  have hc := tensor0S_ricciIdentity_of_leviCivita g (metricRm13 g)
    A1 A2 (A1 x) (A2 x) (A3 x) (metricCurvatureSections g).rm13Realizes rfl rfl hr
  have hLower : Rm04LowersRm13At g x (metricRm13 g x) (metricRm04 g x) :=
    rm04LowersRm13At_of_realizes g (metricCov g) (metricRm13 g) (metricRm04 g)
      (metricCurvatureSections g).rm13Realizes (metricCurvatureSections g).rm04Realizes x
  have hform (β : Tensor0SSpace 1 (model 3) x) (P Q R : TangentSpace (model 3) x) :
      metricRm13 g x β (vec3 P Q R) =
        ∑ k, β (fun _ : Fin 1 => basis k) * metricRm04 g x (vec4 P Q R (basis k)) := by
    rw [rm13_oneForm_apply_eq_sum_inv_flat g basis identityInvMetric hinv
      (metricRm13 g x) β P Q R]
    apply Finset.sum_congr rfl
    intro p _
    rw [hLower P Q R (basis p)]
    congr 1
    rw [Finset.sum_eq_single p]
    · simp [identityInvMetric, diagonalInvMetric]
    · intro q _ hqp
      simp [identityInvMetric, diagonalInvMetric, Ne.symm hqp]
    · simp
  have hh := hc D X (vec2 Y Z)
  have hleft : metricTraceInput D X (vec2 Y Z) = vec4 D X Y Z := by
    funext q
    fin_cases q <;> rfl
  have hright : metricTraceInput X D (vec2 Y Z) = vec4 X D Y Z := by
    funext q
    fin_cases q <;> rfl
  rw [hleft, hright] at hh
  unfold curvatureAction0SAt at hh
  rw [Fin.sum_univ_two, hform, hform] at hh
  have hu0 (k : Idx) : oneFormAtSlot0S (A1 x) (vec2 Y Z) 0 (fun _ : Fin 1 => basis k) =
      A1 x (vec2 (basis k) Z) := by
    rw [oneFormAtSlot0S_apply]
    congr 1
    funext q
    fin_cases q <;> rfl
  have hu1 (k : Idx) : oneFormAtSlot0S (A1 x) (vec2 Y Z) 1 (fun _ : Fin 1 => basis k) =
      A1 x (vec2 Y (basis k)) := by
    rw [oneFormAtSlot0S_apply]
    congr 1
    funext q
    fin_cases q <;> rfl
  simp only [hu0, hu1] at hh
  exact hh

/-- The divergence of the curvature tensor on a steady gradient soliton. -/
theorem steady_trace_nablaRm04 {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} (hs : gradientRicciSoliton g f 0) (x : M)
    (basis : Module.Basis Idx ℝ (TangentSpace (model 3) x))
    (horth : ∀ i j, g.inner x (basis i) (basis j) = if i = j then (1 : ℝ) else 0)
    (v w Z : TangentSpace (model 3) x) :
    ∑ i, metricNabla0S g (metricRm04 g) x (vec5 (basis i) (basis i) v w Z) =
      metricRm04 g x (vec4 Z w v (gradFun g f x)) := by
  classical
  let nablaRm04 := metricNabla0S g (metricRm04 g)
  let nablaRic := metricNabla0S g (metricRicci g)
  have hinv := metricInverseInBasis_identity_of_orthonormal g basis horth
  have hsymm' : NablaRmSymmAt (nablaRm04 x) :=
    levi_civita_covariant_riemann_symmetries g (x := x)
  have hbianchi' : SecondBianchiAt (nablaRm04 x) := levi_civita_second_bianchi g (x := x)
  have htrace' : NablaRicTraceAt basis identityInvMetric (nablaRm04 x) (nablaRic x) :=
    levi_civita_covariant_ricci_eq_riemann_trace g basis identityInvMetric hinv
  have htrace_apply (A B C : TangentSpace (model 3) x) :
      nablaRic x (vec3 A B C) = ∑ i, nablaRm04 x (vec5 A (basis i) B C (basis i)) := by
    rw [htrace' A B C]
    exact sum_identityInvMetric _
  have hterm (i : Idx) :
      nablaRm04 x (vec5 (basis i) (basis i) v w Z) +
          nablaRm04 x (vec5 w (basis i) Z v (basis i)) -
        nablaRm04 x (vec5 Z (basis i) w v (basis i)) = 0 := by
    have hb := hbianchi' (basis i) w Z (basis i) v
    have hfirst := hsymm'.2.2 (basis i) (basis i) v w Z
    have hsecondIn := hsymm'.2.1 w (basis i) Z (basis i) v
    have hsecondOut := hsymm'.1 w (basis i) Z (basis i) v
    have hthird := hsymm'.1 Z (basis i) w (basis i) v
    rw [← hfirst] at hb
    rw [hsecondIn, hsecondOut] at hb
    rw [hthird] at hb
    linarith
  have hsum : (∑ i, (nablaRm04 x (vec5 (basis i) (basis i) v w Z) +
        nablaRm04 x (vec5 w (basis i) Z v (basis i)) -
      nablaRm04 x (vec5 Z (basis i) w v (basis i)))) = ∑ _i : Idx, (0 : ℝ) :=
    Finset.sum_congr rfl (fun i _ => hterm i)
  simp only [Finset.sum_add_distrib, Finset.sum_sub_distrib, Finset.sum_const_zero] at hsum
  rw [← htrace_apply w Z v, ← htrace_apply Z w v] at hsum
  have hcodazzi := gradientRicciSoliton_nablaRic_comm hs x Z w v
  have hdu : duSec f f.contMDiff x =
      dualToCotangent ((tangentFlatLinearGen g x) (gradFun g f x)) := by
    change differential1FormFun f x = _
    exact differential1FormFun_eq_metric_dual_gradientFun g f x
  rw [hdu] at hcodazzi
  have hLower : Rm04LowersRm13At g x (metricRm13 g x) (metricRm04 g x) :=
    rm04LowersRm13At_of_realizes g (metricCov g) (metricRm13 g) (metricRm04 g)
      (metricCurvatureSections g).rm13Realizes (metricCurvatureSections g).rm04Realizes x
  have hlower := hLower Z w v (gradFun g f x)
  have hcurv : nablaRic x (vec3 Z w v) - nablaRic x (vec3 w Z v) =
      metricRm04 g x (vec4 Z w v (gradFun g f x)) :=
    hcodazzi.trans hlower.symm
  change (∑ i, nablaRm04 x (vec5 (basis i) (basis i) v w Z)) = _
  linarith

/-- The covariant derivative commutes with the metric trace of the second derivative. -/
theorem nabla_roughLap_apply (g : SmoothRiemannianMetric (model 3) M)
    (T : Tensor0SField (I := model 3) (M := M) (n := ∞) 1) (x : M)
    (basis : Module.Basis Idx ℝ (TangentSpace (model 3) x))
    (horth : ∀ i j, g.inner x (basis i) (basis j) = if i = j then (1 : ℝ) else 0)
    (a b : TangentSpace (model 3) x) :
    metricNabla0S g (roughLap0SField g T) x (vec2 a b) =
      ∑ i, metricNabla0S g (metricNabla0S g (metricNabla0S g T)) x
        (vec4 a (basis i) (basis i) b) := by
  have hinv := metricInverseInBasis_identity_of_orthonormal g basis horth
  have hmc : IsMetricCompatible (metricCov g) g :=
    leviCivitaConnectionOfMetric_isMetricCompatible g
  have h := nabla_metricTraceFirstTwo0S (metricCov g) g hmc
    (metricNabla0S g (metricNabla0S g T)) basis identityInvMetric hinv a
    (fun _ : Fin 1 => b)
  have hcons : (Fin.cons a (fun _ : Fin 1 => b) : Fin 2 → TangentSpace (model 3) x) =
      vec2 a b := by
    funext q
    fin_cases q <;> rfl
  rw [hcons] at h
  change totalNabla0SFun 1 (metricCov g)
    (metricTraceFirstTwoField g (metricNabla0S g (metricNabla0S g T))) x (vec2 a b) = _
  rw [h, sum_identityInvMetric]
  apply Finset.sum_congr rfl
  intro i _
  change totalNabla0SFun 3 (metricCov g) (metricNabla0S g (metricNabla0S g T)) x _ =
    totalNabla0SFun 3 (metricCov g) (metricNabla0S g (metricNabla0S g T)) x _
  congr 1
  funext q
  fin_cases q <;> rfl

end OrthonormalBasis

/-- The covariant derivative of a tensor with a vector field inserted in its first slot. -/
theorem nabla_tensorInsert_apply (g : SmoothRiemannianMetric (model 3) M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (Y : SmoothVectorField M)
    (x : M) (a b : TangentSpace (model 3) x) :
    metricNabla0S g (tensorInsertField A Y) x (vec2 a b) =
      metricNabla0S g A x (vec3 a (Y x) b) + A x (vec2 (LeviCivita g Y x a) b) := by
  obtain ⟨asec, hasec⟩ := ContMDiffSection.exists_eq_at
    (I := model 3) (F := Model 3) (V := TangentSpace (model 3)) (n := (⊤ : ℕ∞)) x a
  have hA : TotalNabla0SRealizes 2 (metricCov g) A (metricNabla0S g A) :=
    totalNabla0S_realizes _ _ _ _
  have hI : TotalNabla0SRealizes 1 (metricCov g) (tensorInsertField A Y)
      (metricNabla0S g (tensorInsertField A Y)) := totalNabla0S_realizes _ _ _ _
  have hleft := hI asec x (fun _ : Fin 1 => b)
  rw [hasec] at hleft
  have hcons : (Fin.cons a (fun _ : Fin 1 => b) : Fin 2 → TangentSpace (model 3) x) =
      vec2 a b := by
    funext q
    fin_cases q <;> rfl
  rw [hcons] at hleft
  have hfield : tensorInsertField A Y = partialEval0SField A Y := rfl
  have hright := congrArg (fun T => T (fun _ : Fin 1 => b))
    (nabla_partialEval0S (metricCov g) A (metricNabla0S g A) hA asec Y x)
  rw [Tensor0SSpace.add_apply, freezeFirstTwoArgs0S_apply, tensor0S_curry_apply_cons,
    hasec] at hright
  have hfirst : metricTraceInput a (Y x) (fun _ : Fin 1 => b) = vec3 a (Y x) b := by
    funext q
    fin_cases q <;> rfl
  have hsecond : (Fin.cons ((metricCov g (fun y : M => Y y) x) a) (fun _ : Fin 1 => b) :
      Fin 2 → TangentSpace (model 3) x) = vec2 ((metricCov g (fun y : M => Y y) x) a) b := by
    funext q
    fin_cases q <;> rfl
  rw [hfirst, hsecond] at hright
  rw [hleft, hfield]
  exact hright

/-- On a steady gradient soliton the weighted rough Laplacian of the covariant derivative of
the metric dual of a vector field, minus twice the curvature action, is the covariant
derivative of the weighted rough Laplacian. Components in an orthonormal basis. -/
theorem steady_nabla_flat_drift_component {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} (hs : gradientRicciSoliton g f 0) (W : SmoothVectorField M)
    (x : M) {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (basis : Module.Basis Idx ℝ (TangentSpace (model 3) x))
    (horth : ∀ i j, g.inner x (basis i) (basis j) = if i = j then (1 : ℝ) else 0)
    (α β : Idx) :
    weightedRoughLaplacian0S g f (metricNabla0S g (metricFlatTensor g W)) x
          (vec2 (basis α) (basis β)) -
        2 * ∑ i, ∑ j, metricRm04 g x (vec4 (basis α) (basis j) (basis β) (basis i)) *
          metricNabla0S g (metricFlatTensor g W) x (vec2 (basis j) (basis i)) =
      metricNabla0S g (weightedRoughLaplacianField g f (metricFlatTensor g W)) x
        (vec2 (basis α) (basis β)) := by
  classical
  let wflat := metricFlatTensor g W
  let A1 := metricNabla0S g wflat
  let A2 := metricNabla0S g A1
  let A3 := metricNabla0S g A2
  let Rm := metricRm04 g x
  let a := basis α
  let b := basis β
  let G := gradFun g f x
  have hinv := metricInverseInBasis_identity_of_orthonormal g basis horth
  have hRm04 : rm04RealizesConnection g (leviCivitaConnectionOfMetric g) (metricRm04 g) :=
    (metricCurvatureSections g).rm04Realizes
  have hPair := rm04PairSymmAt_of_leviCivita_realizes g (metricRm04 g) hRm04 (x := x)
  have hOutput := rm04OutputSkewAt_of_leviCivita_realizes g (metricRm04 g) hRm04 (x := x)
  have hInput := rm04InputSkewAt_of_leviCivita_realizes g (metricRm04 g) hRm04 (x := x)
  have hLower : Rm04LowersRm13At g x (metricRm13 g x) (metricRm04 g x) :=
    rm04LowersRm13At_of_realizes g (metricCov g) (metricRm13 g) (metricRm04 g)
      (metricCurvatureSections g).rm13Realizes (metricCurvatureSections g).rm04Realizes x
  have hTrace : RicciRealizesRm04FirstTraceAt (metricRicci g x) (metricRm04 g x)
      identityInvMetric basis :=
    ricciFirstTraceAt_of_rm13_section g basis identityInvMetric hinv (metricRicci g)
      (metricRm13 g) (metricRm04 g) (metricCurvatureSections g).ricciRealizes hLower
  have hRicTrace (k : Idx) : metricRicci g x (vec2 a (basis k)) =
      ∑ i, Rm (vec4 (basis i) a (basis k) (basis i)) := by
    rw [hTrace α k]
    exact sum_identityInvMetric _
  -- the two sides in the basis
  have hLHS : weightedRoughLaplacian0S g f A1 x (vec2 a b) =
      (∑ i, A3 x (vec4 (basis i) (basis i) a b)) - A2 x (vec3 G a b) := by
    change metricTraceFirstTwo0STensor g (A3 x) (vec2 a b) -
      A2 x (Fin.cons (gradFun g f x) (vec2 a b)) = _
    rw [metricTrace_orthonormal g x basis horth]
    have hc1 (i : Idx) : (Fin.cons (basis i) (Fin.cons (basis i) (vec2 a b)) :
        Fin 4 → TangentSpace (model 3) x) = vec4 (basis i) (basis i) a b := by
      funext q
      fin_cases q <;> rfl
    have hc2 : (Fin.cons (gradFun g f x) (vec2 a b) : Fin 3 → TangentSpace (model 3) x) =
        vec3 G a b := by
      funext q
      fin_cases q <;> rfl
    simp_rw [hc1]
    rw [hc2]
  have hRHS : metricNabla0S g (weightedRoughLaplacianField g f wflat) x (vec2 a b) =
      (∑ i, A3 x (vec4 a (basis i) (basis i) b)) -
        (A2 x (vec3 a G b) + A1 x (vec2 (LeviCivita g (gradG g f) x a) b)) := by
    have hdef : weightedRoughLaplacianField g f wflat =
        roughLap0SField g wflat - tensorInsertField A1 (gradG g f) := rfl
    rw [hdef, metricNabla0S_sub]
    change metricNabla0S g (roughLap0SField g wflat) x (vec2 a b) -
      metricNabla0S g (tensorInsertField A1 (gradG g f)) x (vec2 a b) = _
    rw [nabla_roughLap_apply g wflat x basis horth a b,
      nabla_tensorInsert_apply g A1 (gradG g f) x a b]
    rfl
  -- commutation of the third derivatives
  have hS3 (i : Idx) : A3 x (vec4 (basis i) (basis i) a b) - A3 x (vec4 (basis i) a (basis i) b) =
      -(metricNabla0S g (metricRm04 g) x (vec5 (basis i) (basis i) a b (W x)) +
        Rm (vec4 (basis i) a b (LeviCivita g W x (basis i)))) :=
    flat_third_nabla_comm g W x (basis i) (basis i) a b
  have hS4 (i : Idx) : A3 x (vec4 (basis i) a (basis i) b) - A3 x (vec4 a (basis i) (basis i) b) =
      -((∑ k, A1 x (vec2 (basis k) b) * Rm (vec4 (basis i) a (basis i) (basis k))) +
        ∑ k, A1 x (vec2 (basis i) (basis k)) * Rm (vec4 (basis i) a b (basis k))) :=
    nabla_flat_third_first_comm g W x basis horth (basis i) a (basis i) b
  have hT5 (i : Idx) : Rm (vec4 (basis i) a b (LeviCivita g W x (basis i))) =
      ∑ k, A1 x (vec2 (basis i) (basis k)) * Rm (vec4 (basis i) a b (basis k)) := by
    rw [vec4_last_expand g basis horth Rm (basis i) a b (LeviCivita g W x (basis i))]
    apply Finset.sum_congr rfl
    intro k _
    rw [← metricNabla_flat_apply g W x (basis i) (basis k)]
  have hT4 : ∑ i, metricNabla0S g (metricRm04 g) x (vec5 (basis i) (basis i) a b (W x)) =
      Rm (vec4 (W x) b a G) :=
    steady_trace_nablaRm04 hs x basis horth a b (W x)
  have hT2 : ∑ i, ∑ k, A1 x (vec2 (basis k) b) * Rm (vec4 (basis i) a (basis i) (basis k)) =
      -∑ k, A1 x (vec2 (basis k) b) * metricRicci g x (vec2 a (basis k)) := by
    rw [Finset.sum_comm, ← Finset.sum_neg_distrib]
    apply Finset.sum_congr rfl
    intro k _
    rw [← Finset.mul_sum, hRicTrace k, ← mul_neg, ← Finset.sum_neg_distrib]
    congr 1
    apply Finset.sum_congr rfl
    intro i _
    exact hOutput (basis i) a (basis i) (basis k)
  have hR1 : A2 x (vec3 a G b) - A2 x (vec3 G a b) = -Rm (vec4 a G b (W x)) :=
    flat_second_nabla_comm g W x a G b
  have hP : Rm (vec4 (W x) b a G) = -Rm (vec4 a G b (W x)) := by
    rw [hPair (W x) b a G]
    exact hOutput a G (W x) b
  have hHess : A1 x (vec2 (LeviCivita g (gradG g f) x a) b) =
      -∑ k, A1 x (vec2 (basis k) b) * metricRicci g x (vec2 a (basis k)) := by
    rw [vec2_first_expand g basis horth (A1 x) (LeviCivita g (gradG g f) x a) b,
      ← Finset.sum_neg_distrib]
    apply Finset.sum_congr rfl
    intro k _
    have hsol := hs x a (basis k)
    rw [hessFun_eq_cov_grad g f.contMDiff x a (basis k)] at hsol
    have hric : metricRicci g x (vec2 a (basis k)) = ricciTensor g x a (basis k) := by
      rw [metricRicci_apply, metricRicciAt_apply_eq_ricciTensor]
    have hcov : g.inner x (LeviCivita g (gradG g f) x a) (basis k) =
        g.inner x ((LeviCivita g).toFun (fun y => gradFun g f y) x a) (basis k) := rfl
    rw [hcov, hric]
    have hz : g.inner x ((LeviCivita g).toFun (fun y => gradFun g f y) x a) (basis k) =
        -ricciTensor g x a (basis k) := by
      simp only [zero_div, zero_mul] at hsol
      linarith
    rw [hz]
    ring
  have hC : ∑ i, ∑ j, Rm (vec4 a (basis j) b (basis i)) * A1 x (vec2 (basis j) (basis i)) =
      -∑ i, ∑ k, A1 x (vec2 (basis i) (basis k)) * Rm (vec4 (basis i) a b (basis k)) := by
    rw [Finset.sum_comm, ← Finset.sum_neg_distrib]
    apply Finset.sum_congr rfl
    intro i _
    rw [← Finset.sum_neg_distrib]
    apply Finset.sum_congr rfl
    intro k _
    rw [hInput (basis i) a b (basis k)]
    ring
  have hsum3 : (∑ i, A3 x (vec4 (basis i) (basis i) a b)) -
      (∑ i, A3 x (vec4 (basis i) a (basis i) b)) =
      -((∑ i, metricNabla0S g (metricRm04 g) x (vec5 (basis i) (basis i) a b (W x))) +
        ∑ i, ∑ k, A1 x (vec2 (basis i) (basis k)) * Rm (vec4 (basis i) a b (basis k))) := by
    rw [← Finset.sum_sub_distrib, ← Finset.sum_add_distrib, ← Finset.sum_neg_distrib]
    apply Finset.sum_congr rfl
    intro i _
    rw [hS3 i, hT5 i]
  have hsum4 : (∑ i, A3 x (vec4 (basis i) a (basis i) b)) -
      (∑ i, A3 x (vec4 a (basis i) (basis i) b)) =
      -((∑ i, ∑ k, A1 x (vec2 (basis k) b) * Rm (vec4 (basis i) a (basis i) (basis k))) +
        ∑ i, ∑ k, A1 x (vec2 (basis i) (basis k)) * Rm (vec4 (basis i) a b (basis k))) := by
    rw [← Finset.sum_sub_distrib, ← Finset.sum_add_distrib, ← Finset.sum_neg_distrib]
    apply Finset.sum_congr rfl
    intro i _
    rw [hS4 i]
  change weightedRoughLaplacian0S g f A1 x (vec2 a b) -
      2 * ∑ i, ∑ j, Rm (vec4 a (basis j) b (basis i)) * A1 x (vec2 (basis j) (basis i)) =
    metricNabla0S g (weightedRoughLaplacianField g f wflat) x (vec2 a b)
  rw [hLHS, hRHS, hC, hHess]
  rw [hT4, hP] at hsum3
  rw [hT2] at hsum4
  linarith

/-- On a steady gradient soliton the operator `T` applied to the covariant derivative of the
metric dual of a vector field is the covariant derivative of the weighted rough Laplacian of
the dual. -/
theorem steady_tensorDrift_nabla_flat {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} (hs : gradientRicciSoliton g f 0) (W : SmoothVectorField M) :
    tensorDriftField g f (metricNabla0S g (metricFlatTensor g W)) =
      metricNabla0S g (weightedRoughLaplacianField g f (metricFlatTensor g W)) := by
  apply DFunLike.ext
  intro x
  apply sub_eq_zero.mp
  apply tensor02_eq_zero_of_basis (smoothOrthoFrameBasis g x)
  intro a b
  have hB : ∀ i j, g.inner x (smoothOrthoFrameBasis g x i) (smoothOrthoFrameBasis g x j) =
      if i = j then (1 : ℝ) else 0 := by
    intro i j
    simp only [smoothOrthoFrameBasis_apply]
    exact smoothOrthoFrame_orthonormal_at_center g x i j
  have hc := steady_nabla_flat_drift_component hs W x (smoothOrthoFrameBasis g x) hB a b
  rw [Tensor0SSpace.sub_apply, sub_eq_zero]
  change weightedRoughLaplacian0S g f (metricNabla0S g (metricFlatTensor g W)) x _ -
    2 * curvatureActionField g (metricNabla0S g (metricFlatTensor g W)) x _ = _
  rw [curvatureActionField_apply g _ x _ hB]
  exact hc

end BryantVerification.Killing
