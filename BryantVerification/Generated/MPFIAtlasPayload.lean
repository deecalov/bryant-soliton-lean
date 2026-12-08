import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group000
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group001
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group002
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group003
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group004
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group005
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group006
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group007
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group008
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group009
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group010
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group011
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group012
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group013
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group014
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group015
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group016
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group017
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group018
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group019
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group020
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group021
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group022
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group023
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group024
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group025
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group026
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group027
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group028
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group029
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group030
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group031
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group032
import BryantVerification.Generated.MPFIAtlasPayloadSlices.Group033

namespace BryantVerification.Generated.MPFIAtlasPayload
open BryantVerification.MPFIKernel.MPFIFixedCentered
open BryantVerification.Generated.MPFIAtlasPayloadSlices

set_option maxRecDepth 100000
set_option maxHeartbeats 0

def frozenAtlas : CheckedAtlas MPFIEvaluatorData.knots where
  slices := ⟨#[
    Group000.slice000, Group000.slice001, Group000.slice002, Group000.slice003, Group000.slice004, Group000.slice005, Group000.slice006, Group000.slice007,
    Group000.slice008, Group000.slice009, Group000.slice010, Group000.slice011, Group001.slice012, Group001.slice013, Group001.slice014, Group001.slice015,
    Group001.slice016, Group001.slice017, Group001.slice018, Group001.slice019, Group001.slice020, Group001.slice021, Group001.slice022, Group001.slice023,
    Group002.slice024, Group002.slice025, Group002.slice026, Group002.slice027, Group002.slice028, Group002.slice029, Group002.slice030, Group002.slice031,
    Group002.slice032, Group002.slice033, Group002.slice034, Group002.slice035, Group003.slice036, Group003.slice037, Group003.slice038, Group003.slice039,
    Group003.slice040, Group003.slice041, Group003.slice042, Group003.slice043, Group003.slice044, Group003.slice045, Group003.slice046, Group003.slice047,
    Group004.slice048, Group004.slice049, Group004.slice050, Group004.slice051, Group004.slice052, Group004.slice053, Group004.slice054, Group004.slice055,
    Group004.slice056, Group004.slice057, Group004.slice058, Group004.slice059, Group005.slice060, Group005.slice061, Group005.slice062, Group005.slice063,
    Group005.slice064, Group005.slice065, Group005.slice066, Group005.slice067, Group005.slice068, Group005.slice069, Group005.slice070, Group005.slice071,
    Group006.slice072, Group006.slice073, Group006.slice074, Group006.slice075, Group006.slice076, Group006.slice077, Group006.slice078, Group006.slice079,
    Group006.slice080, Group006.slice081, Group006.slice082, Group006.slice083, Group007.slice084, Group007.slice085, Group007.slice086, Group007.slice087,
    Group007.slice088, Group007.slice089, Group007.slice090, Group007.slice091, Group007.slice092, Group007.slice093, Group007.slice094, Group007.slice095,
    Group008.slice096, Group008.slice097, Group008.slice098, Group008.slice099, Group008.slice100, Group008.slice101, Group008.slice102, Group008.slice103,
    Group008.slice104, Group008.slice105, Group008.slice106, Group008.slice107, Group009.slice108, Group009.slice109, Group009.slice110, Group009.slice111,
    Group009.slice112, Group009.slice113, Group009.slice114, Group009.slice115, Group009.slice116, Group009.slice117, Group009.slice118, Group009.slice119,
    Group010.slice120, Group010.slice121, Group010.slice122, Group010.slice123, Group010.slice124, Group010.slice125, Group010.slice126, Group010.slice127,
    Group010.slice128, Group010.slice129, Group010.slice130, Group010.slice131, Group011.slice132, Group011.slice133, Group011.slice134, Group011.slice135,
    Group011.slice136, Group011.slice137, Group011.slice138, Group011.slice139, Group011.slice140, Group011.slice141, Group011.slice142, Group011.slice143,
    Group012.slice144, Group012.slice145, Group012.slice146, Group012.slice147, Group012.slice148, Group012.slice149, Group012.slice150, Group012.slice151,
    Group012.slice152, Group012.slice153, Group012.slice154, Group012.slice155, Group013.slice156, Group013.slice157, Group013.slice158, Group013.slice159,
    Group013.slice160, Group013.slice161, Group013.slice162, Group013.slice163, Group013.slice164, Group013.slice165, Group013.slice166, Group013.slice167,
    Group014.slice168, Group014.slice169, Group014.slice170, Group014.slice171, Group014.slice172, Group014.slice173, Group014.slice174, Group014.slice175,
    Group014.slice176, Group014.slice177, Group014.slice178, Group014.slice179, Group015.slice180, Group015.slice181, Group015.slice182, Group015.slice183,
    Group015.slice184, Group015.slice185, Group015.slice186, Group015.slice187, Group015.slice188, Group015.slice189, Group015.slice190, Group015.slice191,
    Group016.slice192, Group016.slice193, Group016.slice194, Group016.slice195, Group016.slice196, Group016.slice197, Group016.slice198, Group016.slice199,
    Group016.slice200, Group016.slice201, Group016.slice202, Group016.slice203, Group017.slice204, Group017.slice205, Group017.slice206, Group017.slice207,
    Group017.slice208, Group017.slice209, Group017.slice210, Group017.slice211, Group017.slice212, Group017.slice213, Group017.slice214, Group017.slice215,
    Group018.slice216, Group018.slice217, Group018.slice218, Group018.slice219, Group018.slice220, Group018.slice221, Group018.slice222, Group018.slice223,
    Group018.slice224, Group018.slice225, Group018.slice226, Group018.slice227, Group019.slice228, Group019.slice229, Group019.slice230, Group019.slice231,
    Group019.slice232, Group019.slice233, Group019.slice234, Group019.slice235, Group019.slice236, Group019.slice237, Group019.slice238, Group019.slice239,
    Group020.slice240, Group020.slice241, Group020.slice242, Group020.slice243, Group020.slice244, Group020.slice245, Group020.slice246, Group020.slice247,
    Group020.slice248, Group020.slice249, Group020.slice250, Group020.slice251, Group021.slice252, Group021.slice253, Group021.slice254, Group021.slice255,
    Group021.slice256, Group021.slice257, Group021.slice258, Group021.slice259, Group021.slice260, Group021.slice261, Group021.slice262, Group021.slice263,
    Group022.slice264, Group022.slice265, Group022.slice266, Group022.slice267, Group022.slice268, Group022.slice269, Group022.slice270, Group022.slice271,
    Group022.slice272, Group022.slice273, Group022.slice274, Group022.slice275, Group023.slice276, Group023.slice277, Group023.slice278, Group023.slice279,
    Group023.slice280, Group023.slice281, Group023.slice282, Group023.slice283, Group023.slice284, Group023.slice285, Group023.slice286, Group023.slice287,
    Group024.slice288, Group024.slice289, Group024.slice290, Group024.slice291, Group024.slice292, Group024.slice293, Group024.slice294, Group024.slice295,
    Group024.slice296, Group024.slice297, Group024.slice298, Group024.slice299, Group025.slice300, Group025.slice301, Group025.slice302, Group025.slice303,
    Group025.slice304, Group025.slice305, Group025.slice306, Group025.slice307, Group025.slice308, Group025.slice309, Group025.slice310, Group025.slice311,
    Group026.slice312, Group026.slice313, Group026.slice314, Group026.slice315, Group026.slice316, Group026.slice317, Group026.slice318, Group026.slice319,
    Group026.slice320, Group026.slice321, Group026.slice322, Group026.slice323, Group027.slice324, Group027.slice325, Group027.slice326, Group027.slice327,
    Group027.slice328, Group027.slice329, Group027.slice330, Group027.slice331, Group027.slice332, Group027.slice333, Group027.slice334, Group027.slice335,
    Group028.slice336, Group028.slice337, Group028.slice338, Group028.slice339, Group028.slice340, Group028.slice341, Group028.slice342, Group028.slice343,
    Group028.slice344, Group028.slice345, Group028.slice346, Group028.slice347, Group029.slice348, Group029.slice349, Group029.slice350, Group029.slice351,
    Group029.slice352, Group029.slice353, Group029.slice354, Group029.slice355, Group029.slice356, Group029.slice357, Group029.slice358, Group029.slice359,
    Group030.slice360, Group030.slice361, Group030.slice362, Group030.slice363, Group030.slice364, Group030.slice365, Group030.slice366, Group030.slice367,
    Group030.slice368, Group030.slice369, Group030.slice370, Group030.slice371, Group031.slice372, Group031.slice373, Group031.slice374, Group031.slice375,
    Group031.slice376, Group031.slice377, Group031.slice378, Group031.slice379, Group031.slice380, Group031.slice381, Group031.slice382, Group031.slice383,
    Group032.slice384, Group032.slice385, Group032.slice386, Group032.slice387, Group032.slice388, Group032.slice389, Group032.slice390, Group032.slice391,
    Group032.slice392, Group032.slice393, Group032.slice394, Group032.slice395, Group033.slice396, Group033.slice397, Group033.slice398, Group033.slice399,
    Group033.slice400, Group033.slice401, Group033.slice402, Group033.slice403, Group033.slice404, Group033.slice405, Group033.slice406, Group033.slice407], rfl⟩
  aligned := by decide

/-- Exact rational knots and coefficients for every cell of the frozen, three-chart spline. -/
def frozenSplinePayload := frozenAtlas.payload

open BryantVerification.MPFIKernel.MPFIEvaluator

theorem frozen_coefficients_fixed (tail : Bool) (n : Fin nCellCount)
    (x : Fin (if tail then tailCellCount else tipCellCount)) (a : Fin 4) (k : Fin 6) :
    ∃ cell bits raw, frozenAtlas.cell? tail n.val x.val = some cell ∧
      cell.coefficientBits[a.val * 6 + k.val]? = some bits ∧ binary64Fixed? bits = some raw ∧
      (if tail then frozenSplinePayload.tailCoefficient else frozenSplinePayload.tipCoefficient)
        a.val n.val k.val x.val = (raw : ℚ) / 2 ^ precision := by
  cases tail <;> exact frozenAtlas.coefficient_fixed _ n x a k

end BryantVerification.Generated.MPFIAtlasPayload
