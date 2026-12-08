import BryantSymmetry.HeatEquationJetBounds
import BryantSymmetry.TensorJetOperator

/-! The algebra of coefficient sequences.

`CoefClass U c` (a sequence of functions smooth on `U` all of whose derivatives along the
frame are eventually bounded near every point) is closed under sums, products, finite sums
and equality on `U`. `RC` is the same class for real functions and `MC` for sequences of
fields of `3 × 3` matrices (entrywise); `MC` is closed under the matrix operations.

Hence the coefficients of the Lichnerowicz operator on jets — `jetFirst` and `lichZero`,
polynomials in the inverse metric matrix, the connection matrices, their derivatives and the
curvature matrices — are coefficient sequences whenever these matrix fields are
(`rc_jetFirst`, `rc_lichZero`). -/
noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open scoped Topology ContDiff BigOperators
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false

namespace BryantVerification.ParabolicJets
open BryantVerification.ParabolicLp
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ
variable {U : Set ST3}

theorem CoefClass.of_tb {c : ℕ → ST3 → ℂ} (h : ∀ j, TB U j c) : CoefClass U c :=
  ⟨(h 0).1, fun ℓ => (h (ℓ.count none)).2 ℓ le_rfl⟩

theorem CoefClass.congr (hU : IsOpen U) {c c' : ℕ → ST3 → ℂ} (h : CoefClass U c)
    (he : ∀ n, ∀ z ∈ U, c' n z = c n z) : CoefClass U c' :=
  ⟨fun n => (h.1 n).congr (he n), fun ℓ => (h.2 ℓ).congr hU fun n => Dl_congr hU (he n) _⟩

theorem CoefClass.add (hU : IsOpen U) {f g : ℕ → ST3 → ℂ} (hf : CoefClass U f)
    (hg : CoefClass U g) : CoefClass U (fun n z => f n z + g n z) :=
  CoefClass.of_tb fun j => TB.add hU (hf.tb j) (hg.tb j)

theorem CoefClass.mul (hU : IsOpen U) {f g : ℕ → ST3 → ℂ} (hf : CoefClass U f)
    (hg : CoefClass U g) : CoefClass U (fun n z => f n z * g n z) :=
  CoefClass.of_tb fun j => TB.coef_mul hU hf (hg.tb j)

theorem CoefClass.sum (hU : IsOpen U) {κ : Type*} (s : Finset κ) {F : κ → ℕ → ST3 → ℂ}
    (h : ∀ i ∈ s, CoefClass U (F i)) : CoefClass U (fun n z => ∑ i ∈ s, F i n z) :=
  CoefClass.of_tb fun j => TB.sum hU s fun i hi => (h i hi).tb j

/-- A sequence of real functions whose complexification is a coefficient sequence. -/
def RC (U : Set ST3) (f : ℕ → ST3 → ℝ) : Prop := CoefClass U (fun n z => ((f n z : ℝ) : ℂ))

/-- A sequence of matrix fields with entries in the real coefficient class. -/
def MC (U : Set ST3) (X : ℕ → ST3 → M3) : Prop := ∀ i j, RC U (fun n z => X n z i j)

section Real
variable {f g : ℕ → ST3 → ℝ}

theorem RC.const (U : Set ST3) (r : ℝ) : RC U (fun _ _ => r) := CoefClass.const U (r : ℂ)

theorem RC.congr (hU : IsOpen U) (hf : RC U f) (he : ∀ n, ∀ z ∈ U, g n z = f n z) : RC U g :=
  CoefClass.congr hU hf fun n z hz => by rw [he n z hz]

theorem RC.add (hU : IsOpen U) (hf : RC U f) (hg : RC U g) : RC U (fun n z => f n z + g n z) :=
  CoefClass.congr hU (CoefClass.add hU hf hg) fun _ _ _ => Complex.ofReal_add _ _

theorem RC.mul (hU : IsOpen U) (hf : RC U f) (hg : RC U g) : RC U (fun n z => f n z * g n z) :=
  CoefClass.congr hU (CoefClass.mul hU hf hg) fun _ _ _ => Complex.ofReal_mul _ _

theorem RC.neg (hU : IsOpen U) (hf : RC U f) : RC U (fun n z => -f n z) :=
  RC.congr hU (RC.mul hU (RC.const U (-1)) hf) fun _ _ _ => (neg_one_mul _).symm

theorem RC.sub (hU : IsOpen U) (hf : RC U f) (hg : RC U g) : RC U (fun n z => f n z - g n z) :=
  RC.congr hU (RC.add hU hf (RC.neg hU hg)) fun _ _ _ => sub_eq_add_neg _ _

theorem RC.sum (hU : IsOpen U) {κ : Type*} (s : Finset κ) {F : κ → ℕ → ST3 → ℝ}
    (h : ∀ i ∈ s, RC U (F i)) : RC U (fun n z => ∑ i ∈ s, F i n z) :=
  CoefClass.congr hU (CoefClass.sum hU s h) fun _ _ _ => Complex.ofReal_sum _ _

end Real

section Matrices
variable {X Y : ℕ → ST3 → M3}

theorem MC.const (U : Set ST3) (X : M3) : MC U (fun _ _ => X) := fun i j => RC.const U (X i j)

theorem MC.add (hU : IsOpen U) (hX : MC U X) (hY : MC U Y) : MC U (fun n z => X n z + Y n z) :=
  fun i j => RC.congr hU (RC.add hU (hX i j) (hY i j)) fun _ _ _ => Matrix.add_apply _ _ _ _

theorem MC.sub (hU : IsOpen U) (hX : MC U X) (hY : MC U Y) : MC U (fun n z => X n z - Y n z) :=
  fun i j => RC.congr hU (RC.sub hU (hX i j) (hY i j)) fun _ _ _ => Matrix.sub_apply _ _ _ _

theorem MC.mul (hU : IsOpen U) (hX : MC U X) (hY : MC U Y) : MC U (fun n z => X n z * Y n z) :=
  fun i j => RC.congr hU (RC.sum hU Finset.univ fun k _ => RC.mul hU (hX i k) (hY k j))
    fun _ _ _ => Matrix.mul_apply

theorem MC.transpose (hX : MC U X) : MC U (fun n z => (X n z).transpose) := fun i j => hX j i

theorem MC.smul (hU : IsOpen U) {r : ℕ → ST3 → ℝ} (hr : RC U r) (hX : MC U X) :
    MC U (fun n z => r n z • X n z) :=
  fun i j => RC.congr hU (RC.mul hU hr (hX i j)) fun n z _ =>
    show (r n z • X n z) i j = r n z * X n z i j by rw [Matrix.smul_apply, smul_eq_mul]

theorem MC.sum (hU : IsOpen U) {κ : Type*} (s : Finset κ) {F : κ → ℕ → ST3 → M3}
    (h : ∀ k ∈ s, MC U (F k)) : MC U (fun n z => ∑ k ∈ s, F k n z) :=
  fun i j => RC.congr hU (RC.sum hU s fun k hk => h k hk i j) fun n z _ =>
    show (∑ k ∈ s, F k n z) i j = ∑ k ∈ s, F k n z i j by rw [Matrix.sum_apply]

theorem RC.trace (hU : IsOpen U) (hX : MC U X) : RC U (fun n z => Matrix.trace (X n z)) :=
  RC.congr hU (RC.sum hU Finset.univ fun i _ => hX i i) fun _ _ _ => rfl

end Matrices

end BryantVerification.ParabolicJets

namespace BryantVerification.TensorChart
open BryantVerification.ParabolicJets BryantVerification.ParabolicLp
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ
local notation "J" => Fin 3 × Fin 3
variable {U : Set ST3} {P Ric K0 : ℕ → ST3 → M3} {Γ0 K1 : ℕ → ST3 → Fin 3 → M3}
  {Γ1 K2 Rm : ℕ → ST3 → Fin 3 → Fin 3 → M3}

theorem mc_conAct (hU : IsOpen U) {γ X : ℕ → ST3 → M3} (hγ : MC U γ) (hX : MC U X) :
    MC U (fun n z => conAct (γ n z) (X n z)) :=
  MC.add hU (MC.mul hU hγ hX) (MC.mul hU hX hγ.transpose)

theorem mc_jetNabla (hU : IsOpen U) (hΓ0 : ∀ l, MC U (fun n z => Γ0 n z l)) (hK0 : MC U K0)
    (hK1 : ∀ l, MC U (fun n z => K1 n z l)) (l : Fin 3) :
    MC U (fun n z => jetNabla (Γ0 n z) (K0 n z) (K1 n z) l) :=
  MC.sub hU (hK1 l) (mc_conAct hU (hΓ0 l) hK0)

theorem mc_jetHess (hU : IsOpen U) (hΓ0 : ∀ l, MC U (fun n z => Γ0 n z l))
    (hΓ1 : ∀ k l, MC U (fun n z => Γ1 n z k l)) (hK0 : MC U K0)
    (hK1 : ∀ l, MC U (fun n z => K1 n z l)) (hK2 : ∀ k l, MC U (fun n z => K2 n z k l))
    (k l : Fin 3) :
    MC U (fun n z => jetHess (Γ0 n z) (Γ1 n z) (K0 n z) (K1 n z) (K2 n z) k l) :=
  MC.sub hU
    (MC.sub hU
      (MC.sub hU (MC.sub hU (hK2 k l) (mc_conAct hU (hΓ1 k l) hK0))
        (mc_conAct hU (hΓ0 l) (hK1 k)))
      (MC.sum hU Finset.univ fun m _ =>
        MC.smul hU (hΓ0 k l m) (mc_jetNabla hU hΓ0 hK0 hK1 m)))
    (mc_conAct hU (hΓ0 k) (mc_jetNabla hU hΓ0 hK0 hK1 l))

theorem mc_jetLaplacian (hU : IsOpen U) (hP : MC U P) (hΓ0 : ∀ l, MC U (fun n z => Γ0 n z l))
    (hΓ1 : ∀ k l, MC U (fun n z => Γ1 n z k l)) (hK0 : MC U K0)
    (hK1 : ∀ l, MC U (fun n z => K1 n z l)) (hK2 : ∀ k l, MC U (fun n z => K2 n z k l)) :
    MC U (fun n z => jetLaplacian (P n z) (Γ0 n z) (Γ1 n z) (K0 n z) (K1 n z) (K2 n z)) :=
  MC.sum hU Finset.univ fun k _ => MC.sum hU Finset.univ fun l _ =>
    MC.smul hU (hP k l) (mc_jetHess hU hΓ0 hΓ1 hK0 hK1 hK2 k l)

/-- The first order coefficients of the Lichnerowicz operator are coefficient sequences. -/
theorem rc_jetFirst (hU : IsOpen U) (hP : MC U P) (hΓ0 : ∀ l, MC U (fun n z => Γ0 n z l))
    (hΓ1 : ∀ k l, MC U (fun n z => Γ1 n z k l)) (k : Fin 3) (ij pq : J) :
    RC U (fun n z => jetFirst (P n z) (Γ0 n z) (Γ1 n z) k ij pq) := by
  have hK0 : MC U (fun (_ : ℕ) (_ : ST3) => (0 : M3)) := fun i j => RC.const U ((0 : M3) i j)
  have hK1 : ∀ l, MC U (fun (_ : ℕ) (_ : ST3) =>
      (Pi.single k (unitMatrix pq) : Fin 3 → M3) l) :=
    fun l i j => RC.const U ((Pi.single k (unitMatrix pq) : Fin 3 → M3) l i j)
  have hK2 : ∀ k l : Fin 3, MC U (fun (_ : ℕ) (_ : ST3) =>
      (0 : Fin 3 → Fin 3 → M3) k l) :=
    fun k l i j => RC.const U ((0 : Fin 3 → Fin 3 → M3) k l i j)
  exact mc_jetLaplacian (K0 := fun _ _ => 0) (K1 := fun _ _ => Pi.single k (unitMatrix pq))
    (K2 := fun _ _ => 0) hU hP hΓ0 hΓ1 hK0 hK1 hK2 ij.1 ij.2

theorem rc_jetZero (hU : IsOpen U) (hP : MC U P) (hΓ0 : ∀ l, MC U (fun n z => Γ0 n z l))
    (hΓ1 : ∀ k l, MC U (fun n z => Γ1 n z k l)) (ij pq : J) :
    RC U (fun n z => jetZero (P n z) (Γ0 n z) (Γ1 n z) ij pq) := by
  have hK0 : MC U (fun (_ : ℕ) (_ : ST3) => unitMatrix pq) :=
    fun i j => RC.const U (unitMatrix pq i j)
  have hK1 : ∀ l : Fin 3, MC U (fun (_ : ℕ) (_ : ST3) => (0 : Fin 3 → M3) l) :=
    fun l i j => RC.const U ((0 : Fin 3 → M3) l i j)
  have hK2 : ∀ k l : Fin 3, MC U (fun (_ : ℕ) (_ : ST3) =>
      (0 : Fin 3 → Fin 3 → M3) k l) :=
    fun k l i j => RC.const U ((0 : Fin 3 → Fin 3 → M3) k l i j)
  exact mc_jetLaplacian (K0 := fun _ _ => unitMatrix pq) (K1 := fun _ _ => 0)
    (K2 := fun _ _ => 0) hU hP hΓ0 hΓ1 hK0 hK1 hK2 ij.1 ij.2

/-- The zeroth order coefficients of the Lichnerowicz operator are coefficient sequences. -/
theorem rc_lichZero (hU : IsOpen U) (hP : MC U P) (hΓ0 : ∀ l, MC U (fun n z => Γ0 n z l))
    (hΓ1 : ∀ k l, MC U (fun n z => Γ1 n z k l)) (hRm : ∀ a b, MC U (fun n z => Rm n z a b))
    (hRic : MC U Ric) (ab pq : J) :
    RC U (fun n z => lichZero (P n z) (Γ0 n z) (Γ1 n z) (Rm n z) (Ric n z) ab pq) := by
  have hu : MC U (fun (_ : ℕ) (_ : ST3) => unitMatrix pq) :=
    fun i j => RC.const U (unitMatrix pq i j)
  have hT : RC U (fun n z => Matrix.trace
      (Rm n z ab.1 ab.2 * P n z * (unitMatrix pq).transpose * P n z)) :=
    RC.trace hU (MC.mul hU (MC.mul hU (MC.mul hU (hRm ab.1 ab.2) hP) hu.transpose) hP)
  have hC : RC U (fun n z => conAct (Ric n z) (unitMatrix pq) ab.1 ab.2) :=
    mc_conAct hU hRic hu ab.1 ab.2
  exact RC.sub hU (rc_jetZero hU hP hΓ0 hΓ1 ab pq)
    (RC.add hU (RC.mul hU (RC.const U 2) hT) hC)

end BryantVerification.TensorChart
