import BryantSymmetry.EuclideanModelCoordinates

noncomputable section
set_option autoImplicit false
open Filter
open scoped Topology ContDiff
namespace BryantVerification.ParabolicLp
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "D3" => ℝ × Model 3

def complexCoordinateLift (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3)
    (u : D3 → Model 3) (k : Fin 3) (z : ST3) : ℂ :=
  complexModelComponent k (u (shiftedRealCoordinates b τ y₀ z))

theorem complexCoordinateLift_fderiv (b : OrthonormalBasis (Fin 3) ℝ E3)
    (τ : ℝ) (y₀ : Model 3) (u : D3 → Model 3) (k : Fin 3) (z v : ST3)
    (hu : DifferentiableAt ℝ u (shiftedRealCoordinates b τ y₀ z)) :
    fderiv ℝ (complexCoordinateLift b τ y₀ u k) z v =
      complexModelComponent k (fderiv ℝ u (shiftedRealCoordinates b τ y₀ z)
        (realSpaceTimeCoordinates b v)) := by
  have hh := ((complexModelComponent k).hasFDerivAt.comp _ hu.hasFDerivAt).comp z
    (shiftedRealCoordinates_hasFDerivAt b τ y₀ z)
  rw [show fderiv ℝ (complexCoordinateLift b τ y₀ u k) z =
      ((complexModelComponent k).comp (fderiv ℝ u (shiftedRealCoordinates b τ y₀ z))).comp
        (realSpaceTimeCoordinates b).toContinuousLinearMap from hh.fderiv]
  rfl

def realJointSpaceDerivative (u : D3 → Model 3) (j : Fin 3) (p : D3) : Model 3 :=
  fderiv ℝ u p (0,localModelBasis j)

theorem complexCoordinateLift_time (b : OrthonormalBasis (Fin 3) ℝ E3)
    (τ : ℝ) (y₀ : Model 3) (u : D3 → Model 3) (k : Fin 3) (z : ST3)
    (hu : DifferentiableAt ℝ u (shiftedRealCoordinates b τ y₀ z)) :
    rawHeatTime (complexCoordinateLift b τ y₀ u k) z =
      complexModelComponent k (fderiv ℝ u (shiftedRealCoordinates b τ y₀ z) (1,0)) := by
  rw [rawHeatTime, complexCoordinateLift_fderiv b τ y₀ u k z _ hu,
    realSpaceTimeCoordinates_time]

theorem complexCoordinateLift_first (b : OrthonormalBasis (Fin 3) ℝ E3)
    (τ : ℝ) (y₀ : Model 3) (u : D3 → Model 3) (k j : Fin 3) (z : ST3)
    (hu : DifferentiableAt ℝ u (shiftedRealCoordinates b τ y₀ z)) :
    rawHeatFirst (b j) (complexCoordinateLift b τ y₀ u k) z =
      complexCoordinateLift b τ y₀ (realJointSpaceDerivative u j) k z := by
  rw [rawHeatFirst, complexCoordinateLift_fderiv b τ y₀ u k z _ hu,
    realSpaceTimeCoordinates_space]
  rfl

theorem complexCoordinateLift_second (b : OrthonormalBasis (Fin 3) ℝ E3)
    (τ : ℝ) (y₀ : Model 3) (u : D3 → Model 3) (k i j : Fin 3) (z : ST3)
    (hu : ContDiffAt ℝ ∞ u (shiftedRealCoordinates b τ y₀ z)) :
    rawHeatSecond (b i) (b j) (complexCoordinateLift b τ y₀ u k) z =
      complexModelComponent k
        (fderiv ℝ (realJointSpaceDerivative u j) (shiftedRealCoordinates b τ y₀ z) (0,localModelBasis i)) := by
  have he : ∀ᶠ p in 𝓝 (shiftedRealCoordinates b τ y₀ z), DifferentiableAt ℝ u p := by
    filter_upwards [(hu.of_le (by decide : (1 : WithTop ℕ∞) ≤ ∞)).eventually (by decide)] with p hp
    exact hp.differentiableAt (by decide)
  have hg : rawHeatFirst (b j) (complexCoordinateLift b τ y₀ u k) =ᶠ[𝓝 z]
      complexCoordinateLift b τ y₀ (realJointSpaceDerivative u j) k := by
    filter_upwards [(shiftedRealCoordinates_hasFDerivAt b τ y₀ z).continuousAt.tendsto.eventually he] with w hw
    exact complexCoordinateLift_first b τ y₀ u k j w hw
  have hd : DifferentiableAt ℝ (realJointSpaceDerivative u j) (shiftedRealCoordinates b τ y₀ z) :=
    ((hu.fderiv_right (m := 1) (by decide)).clm_apply contDiffAt_const).differentiableAt (by decide)
  unfold rawHeatSecond
  rw [hg.fderiv_eq, complexCoordinateLift_fderiv b τ y₀ _ k z _ hd,
    realSpaceTimeCoordinates_space]

end BryantVerification.ParabolicLp
