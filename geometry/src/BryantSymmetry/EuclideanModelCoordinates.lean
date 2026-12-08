import BryantSymmetry.RawHeatSystem
import BryantSymmetry.LocalConnectionCoefficients

noncomputable section
set_option autoImplicit false
open scoped Topology
namespace BryantVerification.ParabolicLp
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

/-- The genuine change from Hilbert coordinates to the supnorm manifold
model, with the given orthonormal basis sent to standard coordinate vectors. -/
def euclideanModelCoordinates (b : OrthonormalBasis (Fin 3) ℝ E3) : E3 ≃L[ℝ] Model 3 :=
  b.repr.toContinuousLinearEquiv.trans (PiLp.continuousLinearEquiv 2 ℝ (fun _ : Fin 3 => ℝ))

theorem euclideanModelCoordinates_basis (b : OrthonormalBasis (Fin 3) ℝ E3) (i : Fin 3) :
    euclideanModelCoordinates b (b i) = localModelBasis i := by
  change (b.repr (b i)).ofLp = Pi.single i 1
  rw [b.repr_self]
  rfl

def realSpaceTimeCoordinates (b : OrthonormalBasis (Fin 3) ℝ E3) :
    ST3 ≃L[ℝ] (ℝ × Model 3) :=
  (WithLp.prodContinuousLinearEquiv 2 ℝ ℝ E3).trans
    ((ContinuousLinearEquiv.refl ℝ ℝ).prodCongr (euclideanModelCoordinates b))

theorem realSpaceTimeCoordinates_time (b : OrthonormalBasis (Fin 3) ℝ E3) :
    realSpaceTimeCoordinates b heatTimeDirection = (1,0) := by
  change (1, euclideanModelCoordinates b 0) = (1,0)
  rw [map_zero]

theorem realSpaceTimeCoordinates_space (b : OrthonormalBasis (Fin 3) ℝ E3) (i : Fin 3) :
    realSpaceTimeCoordinates b (heatSpaceDirection (b i)) = (0,localModelBasis i) := by
  change (0, euclideanModelCoordinates b (b i)) = (0,localModelBasis i)
  rw [euclideanModelCoordinates_basis]

def shiftedRealCoordinates (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3)
    (z : ST3) : ℝ × Model 3 := (τ,y₀)+realSpaceTimeCoordinates b z

theorem shiftedRealCoordinates_hasFDerivAt (b : OrthonormalBasis (Fin 3) ℝ E3)
    (τ : ℝ) (y₀ : Model 3) (z : ST3) :
    HasFDerivAt (shiftedRealCoordinates b τ y₀) (realSpaceTimeCoordinates b).toContinuousLinearMap z := by
  exact (realSpaceTimeCoordinates b).toContinuousLinearMap.hasFDerivAt.const_add (τ,y₀)

def complexModelComponent (k : Fin 3) : Model 3 →L[ℝ] ℂ :=
  Complex.ofRealCLM.comp (ContinuousLinearMap.proj k)

@[simp] theorem complexModelComponent_apply (k : Fin 3) (v : Model 3) :
    complexModelComponent k v = (v k : ℂ) := rfl

end BryantVerification.ParabolicLp
