import BryantSymmetry.CylindricalAsymptotics
import BryantSymmetry.DirectClassification

noncomputable section
open scoped Matrix.Norms.Operator

namespace BryantVerification.GlobalRadialChart

/-- Reflections remain available after importing the actual R23 geometry environment. -/
theorem compatible_o3_reflection :
    Matrix.det (coordinateReflectionElement (0 : Fin 3) : Matrix (Fin 3) (Fin 3) ℝ) = -1 :=
  coordinateReflectionElement_det _

theorem compatible_o7_faithful :
    Function.Injective (normalOrthogonalHom (Equiv.refl (Fin 7 → ℝ))) :=
  normalOrthogonalHom_injective _

#check ordinary_rotational_solitons_direct_unique
#check ordinary_actions_and_direct_unique
#print axioms ordinary_actions_and_direct_unique

end BryantVerification.GlobalRadialChart
