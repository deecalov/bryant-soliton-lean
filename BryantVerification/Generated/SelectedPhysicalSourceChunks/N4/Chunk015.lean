import BryantVerification.MPFISourceParserCore
import BryantVerification.Generated.PhysicalTubePayloadChunks.N4.Chunk015

/-! Exact decompressed CSV-token attachment for the selected dimension-4
tube payload chunk 015.  The literal records and their source indices
are generator output.  Lean checks parsing, rendering, and payload projections;
it does not perform file I/O, gzip decompression, CRC32, or SHA-256. -/

namespace BryantVerification.Generated.SelectedPhysicalSourceChunks.N4.Chunk015

open BryantVerification.MPFIKernel
open BryantVerification.MPFIKernel.MPFISource

abbrev payloadLinks : List PhysicalTubePayloadLink := BryantVerification.Generated.PhysicalTubePayloadChunks.N4.Chunk015.links

private def line000 : List String :=
  ["25036", "2", "141", "11", "-1", "0x1p+2", "0x1.008p+2", "0x1.c28f5c28f5c29p-6", "0x1.eb851eb851eb8p-6", "0", "-0x1.bcf3248b38f01p-11", "-0x1.4f352019f453fp-11", "-0x1.3803767b992ddp-17", "-0x1.bd29bb6413ca2p-19", "0x1.c907f3b0ec92p-6", "0x1.f363acada3ddbp-6", "-0x1.e7825e528169bp-11", "-0x1.975c6866d26f7p-11", "0x1.93e05780bade9p-13", "0x1.e784a2379a201p-13", "0x1.b26efcc3fdf6ep-8", "0x1.dc90f9c804772p-8"]
private def record000 : CSVRecord := ⟨⟨25036, 2, 0, 4616189618054758400, 4616198414147780608, 4583583556752596009, 4584304132692975288, 13784338899372576513, 13782408293200643391, 13754978662371398365, 13748313853698063522, 4583697396882393376, 4584442571825757659, 13785087613581399707, 13783677630063388407, 4551237091644386793, 4552708533136237057, 4574292657890647918, 4575033865365636978⟩, ⟨141, 11, none⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse000 :
    parseRecordTokens line000 = some record000 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render000 :
    renderRecordTokens line000 = "25036,2,141,11,-1,0x1p+2,0x1.008p+2,0x1.c28f5c28f5c29p-6,0x1.eb851eb851eb8p-6,0,-0x1.bcf3248b38f01p-11,-0x1.4f352019f453fp-11,-0x1.3803767b992ddp-17,-0x1.bd29bb6413ca2p-19,0x1.c907f3b0ec92p-6,0x1.f363acada3ddbp-6,-0x1.e7825e528169bp-11,-0x1.975c6866d26f7p-11,0x1.93e05780bade9p-13,0x1.e784a2379a201p-13,0x1.b26efcc3fdf6ep-8,0x1.dc90f9c804772p-8" := by
  rfl
private def line001 : List String :=
  ["25035", "2", "141", "10", "-1", "0x1p+2", "0x1.008p+2", "0x1.999999999999ap-6", "0x1.c28f5c28f5c29p-6", "0", "-0x1.76f1ac782fd63p-11", "-0x1.11b61a2a71bafp-11", "-0x1.f428e0e50018dp-18", "-0x1.04ffcacfe0b8fp-19", "0x1.9eea06bc8c81dp-6", "0x1.c9223b6118fe2p-6", "-0x1.986ff30affb8bp-11", "-0x1.4f8c7013c43bap-11", "0x1.4ca69c4b5b8b4p-13", "0x1.987226d47cb62p-13", "0x1.8bf84256b7f16p-8", "0x1.b60445085001fp-8"]
private def record001 : CSVRecord := ⟨⟨25035, 2, 0, 4616189618054758400, 4616198414147780608, 4582862980812216730, 4583583556752596009, 13783107345397775715, 13781326440885066671, 13753784964905697677, 13745074009387436943, 4582956468596688925, 4583699202832437218, 13783696565135735691, 13782414293263467450, 4549984079171664052, 4551317480366656354, 4573615995879128854, 4574355693049806879⟩, ⟨141, 10, none⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse001 :
    parseRecordTokens line001 = some record001 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render001 :
    renderRecordTokens line001 = "25035,2,141,10,-1,0x1p+2,0x1.008p+2,0x1.999999999999ap-6,0x1.c28f5c28f5c29p-6,0,-0x1.76f1ac782fd63p-11,-0x1.11b61a2a71bafp-11,-0x1.f428e0e50018dp-18,-0x1.04ffcacfe0b8fp-19,0x1.9eea06bc8c81dp-6,0x1.c9223b6118fe2p-6,-0x1.986ff30affb8bp-11,-0x1.4f8c7013c43bap-11,0x1.4ca69c4b5b8b4p-13,0x1.987226d47cb62p-13,0x1.8bf84256b7f16p-8,0x1.b60445085001fp-8" := by
  rfl
private def line002 : List String :=
  ["25034", "2", "141", "9", "-1", "0x1p+2", "0x1.008p+2", "0x1.70a3d70a3d70ap-6", "0x1.999999999999ap-6", "0", "-0x1.3378aa2b9ae06p-11", "-0x1.b03a796a76972p-12", "-0x1.8c876d19387a5p-18", "-0x1.c1494d2292a61p-21", "0x1.74eab49641e2bp-6", "0x1.9f0062c5b5c2p-6", "-0x1.5092f14261163p-11", "-0x1.0edd882a1bb2cp-11", "0x1.0c7fabdf1ffc7p-13", "0x1.50951578ea8dbp-13", "0x1.654b5bbc9c95fp-8", "0x1.8f40aff70a509p-8"]
private def record002 : CSVRecord := ⟨⟨25034, 2, 0, 4616189618054758400, 4616198414147780608, 4582142404871837450, 4582862980812216730, 13781920353258941958, 13779611503192140146, 13751961874823612325, 13739379192614169185, 4582217643450441259, 4582958005130845216, 13782432332443423075, 13781276373914073900, 4548855503386705863, 4550053243493722331, 4572935611157694815, 4573673749667161353⟩, ⟨141, 9, none⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse002 :
    parseRecordTokens line002 = some record002 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render002 :
    renderRecordTokens line002 = "25034,2,141,9,-1,0x1p+2,0x1.008p+2,0x1.70a3d70a3d70ap-6,0x1.999999999999ap-6,0,-0x1.3378aa2b9ae06p-11,-0x1.b03a796a76972p-12,-0x1.8c876d19387a5p-18,-0x1.c1494d2292a61p-21,0x1.74eab49641e2bp-6,0x1.9f0062c5b5c2p-6,-0x1.5092f14261163p-11,-0x1.0edd882a1bb2cp-11,0x1.0c7fabdf1ffc7p-13,0x1.50951578ea8dbp-13,0x1.654b5bbc9c95fp-8,0x1.8f40aff70a509p-8" := by
  rfl
private def line003 : List String :=
  ["25033", "2", "141", "8", "-1", "0x1p+2", "0x1.008p+2", "0x1.5c28f5c28f5c2p-6", "0x1.70a3d70a3d70ap-6", "1", "-0x1.c85667abedd9ep-7", "0x1.a87bb84ee66f7p-7", "-0x1.021391fd00467p-16", "0x1.c163ddbfca5e1p-17", "0x1.5ff9cedefd374p-6", "0x1.74fe198b413c1p-6", "-0x1.0fe51feac8c3ap-11", "-0x1.e3b273be0ef5dp-12", "0x1.dfb2e5727d77dp-14", "0x1.0fe5db46efc6bp-13", "0x1.51f43a5343241p-8", "0x1.6841401c02d1ep-8"]
private def record003 : CSVRecord := ⟨⟨25033, 2, 1, 4616189618054758400, 4616198414147780608, 4581782116901647810, 4582142404871837450, 13802553633176214942, 4578621210634381047, 13758533390847444071, 4534023379794830817, 4581849245391246196, 4582218976220943297, 13781294487872244794, 13780516949494656861, 4548067375163365245, 4548915302056787051, 4572595372059537985, 4572987693104901406⟩, ⟨141, 8, none⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse003 :
    parseRecordTokens line003 = some record003 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render003 :
    renderRecordTokens line003 = "25033,2,141,8,-1,0x1p+2,0x1.008p+2,0x1.5c28f5c28f5c2p-6,0x1.70a3d70a3d70ap-6,1,-0x1.c85667abedd9ep-7,0x1.a87bb84ee66f7p-7,-0x1.021391fd00467p-16,0x1.c163ddbfca5e1p-17,0x1.5ff9cedefd374p-6,0x1.74fe198b413c1p-6,-0x1.0fe51feac8c3ap-11,-0x1.e3b273be0ef5dp-12,0x1.dfb2e5727d77dp-14,0x1.0fe5db46efc6bp-13,0x1.51f43a5343241p-8,0x1.6841401c02d1ep-8" := by
  rfl
private def line004 : List String :=
  ["25033", "2", "141", "8", "-1", "0x1p+2", "0x1.008p+2", "0x1.47ae147ae147bp-6", "0x1.5c28f5c28f5c2p-6", "1", "-0x1.299c401a776d5p-7", "0x1.11d1196a0ff7bp-7", "-0x1.aaa02280ff6b6p-18", "0x1.45c4794ef708dp-18", "0x1.4b0cc614e61b3p-6", "0x1.6007a4ddac11ep-6", "-0x1.e45596609c4e4p-12", "-0x1.abce5e4b947c6p-12", "0x1.a8419e4752925p-14", "0x1.e456df7ec4753p-14", "0x1.3e7c26030676dp-8", "0x1.54afc06c2d5b4p-8"]
private def record004 : CSVRecord := ⟨⟨25033, 2, 1, 4616189618054758400, 4616198414147780608, 4581421828931458171, 4581782116901647810, 13799761275337012949, 4575970657763917691, 13752491338368022198, 4527344987925344397, 4581481112794980787, 4581850196188250398, 13780528160066618596, 13779533705464334278, 4547092020525869349, 4548149012303988563, 4572252868734642029, 4572643442970252724⟩, ⟨141, 8, none⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse004 :
    parseRecordTokens line004 = some record004 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render004 :
    renderRecordTokens line004 = "25033,2,141,8,-1,0x1p+2,0x1.008p+2,0x1.47ae147ae147bp-6,0x1.5c28f5c28f5c2p-6,1,-0x1.299c401a776d5p-7,0x1.11d1196a0ff7bp-7,-0x1.aaa02280ff6b6p-18,0x1.45c4794ef708dp-18,0x1.4b0cc614e61b3p-6,0x1.6007a4ddac11ep-6,-0x1.e45596609c4e4p-12,-0x1.abce5e4b947c6p-12,0x1.a8419e4752925p-14,0x1.e456df7ec4753p-14,0x1.3e7c26030676dp-8,0x1.54afc06c2d5b4p-8" := by
  rfl
private def line005 : List String :=
  ["25032", "2", "141", "7", "-1", "0x1p+2", "0x1.008p+2", "0x1.1eb851eb851ecp-6", "0x1.47ae147ae147bp-6", "0", "-0x1.51d8f34107bdap-18", "0x1.516636f619fbdp-18", "-0x1.d53f3d138becbp-20", "0x1.d6ee30496b867p-20", "0x1.214590494c548p-6", "0x1.4b18f66633b6ap-6", "-0x1.ac60d072d62bp-12", "-0x1.453c78c7d47a8p-12", "0x1.424c153fc1953p-14", "0x1.ac64dd80ea8fbp-14", "0x1.174ffd864f3cp-8", "0x1.4115e45bfec13p-8"]
private def record005 : CSVRecord := ⟨⟨25032, 2, 0, 4616189618054758400, 4616198414147780608, 4580701252991078892, 4581421828931458171, 13750929538136701914, 4527549616717143997, 13744233944456937163, 4520891522263464039, 4580746143550719304, 4581481950398856042, 13779543769150743216, 13777729276553807784, 4545298336679991635, 4547164811423557883, 4571563738953741248, 4572298618282699795⟩, ⟨141, 7, none⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse005 :
    parseRecordTokens line005 = some record005 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render005 :
    renderRecordTokens line005 = "25032,2,141,7,-1,0x1p+2,0x1.008p+2,0x1.1eb851eb851ecp-6,0x1.47ae147ae147bp-6,0,-0x1.51d8f34107bdap-18,0x1.516636f619fbdp-18,-0x1.d53f3d138becbp-20,0x1.d6ee30496b867p-20,0x1.214590494c548p-6,0x1.4b18f66633b6ap-6,-0x1.ac60d072d62bp-12,-0x1.453c78c7d47a8p-12,0x1.424c153fc1953p-14,0x1.ac64dd80ea8fbp-14,0x1.174ffd864f3cp-8,0x1.4115e45bfec13p-8" := by
  rfl
private def line006 : List String :=
  ["25031", "2", "141", "6", "-1", "0x1p+2", "0x1.008p+2", "0x1.eb851eb851eb8p-7", "0x1.1eb851eb851ecp-6", "0", "-0x1.3bac79f53a5fbp-18", "0x1.3b422416bc2b5p-18", "-0x1.d0b2778f5a661p-20", "0x1.d2608bfa055f2p-20", "0x1.ef3dab8a1b004p-7", "0x1.215281da9975bp-6", "-0x1.47127f2cc753p-12", "-0x1.dbb68bbcd796fp-13", "0x1.d74d9610a765dp-15", "0x1.47166ffe19945p-14", "0x1.e003f60017287p-9", "0x1.19af27e1a96e9p-8"]
private def record006 : CSVRecord := ⟨⟨25031, 2, 0, 4616189618054758400, 4616198414147780608, 4579800533065604792, 4580701252991078892, 13750539453826573819, 4527160109656949429, 13744153901965616737, 4520811419966395890, 4579865991808397316, 4580747033029744475, 13777761576424338736, 13775872893698013551, 4543416076071499357, 4545382611117250885, 4570590944021279367, 4571605463046199017⟩, ⟨141, 6, none⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse006 :
    parseRecordTokens line006 = some record006 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render006 :
    renderRecordTokens line006 = "25031,2,141,6,-1,0x1p+2,0x1.008p+2,0x1.eb851eb851eb8p-7,0x1.1eb851eb851ecp-6,0,-0x1.3bac79f53a5fbp-18,0x1.3b422416bc2b5p-18,-0x1.d0b2778f5a661p-20,0x1.d2608bfa055f2p-20,0x1.ef3dab8a1b004p-7,0x1.215281da9975bp-6,-0x1.47127f2cc753p-12,-0x1.dbb68bbcd796fp-13,0x1.d74d9610a765dp-15,0x1.47166ffe19945p-14,0x1.e003f60017287p-9,0x1.19af27e1a96e9p-8" := by
  rfl
private def line007 : List String :=
  ["25030", "2", "141", "5", "-1", "0x1p+2", "0x1.008p+2", "0x1.999999999999ap-7", "0x1.eb851eb851eb8p-7", "0", "-0x1.27b49b47799f2p-18", "0x1.27521b25c2d49p-18", "-0x1.cc63c48cfc36ap-20", "0x1.ce10dbbb8726ap-20", "0x1.9c2928ed6d568p-7", "0x1.ef52c2e51a344p-7", "-0x1.df4a3eeb3af9cp-13", "-0x1.4872fb8396022p-13", "0x1.454ad5ff239f2p-15", "0x1.df51e9d3c5a7dp-15", "0x1.90fd705cd1c0dp-9", "0x1.e425041d65a1dp-9"]
private def record007 : CSVRecord := ⟨⟨25030, 2, 0, 4616189618054758400, 4616198414147780608, 4578359381184846234, 4579800533065604792, 13750188168806111730, 4526809363047525705, 13744078125049824106, 4520735575073387114, 4578404430916277608, 4579867441186841412, 13775935820117815196, 13773282199429799970, 4540847427912088050, 4543557110922500733, 4569200713133792269, 4570663584297015837⟩, ⟨141, 5, none⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse007 :
    parseRecordTokens line007 = some record007 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render007 :
    renderRecordTokens line007 = "25030,2,141,5,-1,0x1p+2,0x1.008p+2,0x1.999999999999ap-7,0x1.eb851eb851eb8p-7,0,-0x1.27b49b47799f2p-18,0x1.27521b25c2d49p-18,-0x1.cc63c48cfc36ap-20,0x1.ce10dbbb8726ap-20,0x1.9c2928ed6d568p-7,0x1.ef52c2e51a344p-7,-0x1.df4a3eeb3af9cp-13,-0x1.4872fb8396022p-13,0x1.454ad5ff239f2p-15,0x1.df51e9d3c5a7dp-15,0x1.90fd705cd1c0dp-9,0x1.e425041d65a1dp-9" := by
  rfl
private def line008 : List String :=
  ["25029", "2", "141", "4", "-1", "0x1p+2", "0x1.008p+2", "0x1.47ae147ae147bp-7", "0x1.999999999999ap-7", "0", "-0x1.15a25b6c99b57p-18", "0x1.1546e0efda724p-18", "-0x1.c84da5884b52dp-20", "0x1.c9f9a5002ea17p-20", "0x1.494ca9aaf14f9p-7", "0x1.9c3a2d2fd1b8cp-7", "-0x1.4bf31c99ec2c4p-13", "-0x1.a0e5e55d48d01p-14", "0x1.9caa298c0cf17p-16", "0x1.4bfa9273be9eep-15", "0x1.418cd8fd208bap-9", "0x1.9480598b1c1d3p-9"]
private def record008 : CSVRecord := ⟨⟨25029, 2, 0, 4616189618054758400, 4616198414147780608, 4576918229304087675, 4578359381184846234, 13749870255365790551, 4526491932158699300, 13744006236150740269, 4520663611089283607, 4576946719214736633, 4578405600290741132, 13773343780962747076, 13770334608968420609, 4537880899248770839, 4540965057524918766, 4567803193220794554, 4569262485817901523⟩, ⟨141, 4, none⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse008 :
    parseRecordTokens line008 = some record008 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render008 :
    renderRecordTokens line008 = "25029,2,141,4,-1,0x1p+2,0x1.008p+2,0x1.47ae147ae147bp-7,0x1.999999999999ap-7,0,-0x1.15a25b6c99b57p-18,0x1.1546e0efda724p-18,-0x1.c84da5884b52dp-20,0x1.c9f9a5002ea17p-20,0x1.494ca9aaf14f9p-7,0x1.9c3a2d2fd1b8cp-7,-0x1.4bf31c99ec2c4p-13,-0x1.a0e5e55d48d01p-14,0x1.9caa298c0cf17p-16,0x1.4bfa9273be9eep-15,0x1.418cd8fd208bap-9,0x1.9480598b1c1d3p-9" := by
  rfl
private def line009 : List String :=
  ["25028", "2", "141", "3", "-1", "0x1p+2", "0x1.008p+2", "0x1.eb851eb851eb8p-8", "0x1.47ae147ae147bp-7", "0", "-0x1.05354af7e7bcbp-18", "0x1.04e017a231b63p-18", "-0x1.c46b522f35954p-20", "0x1.c61623286f773p-20", "0x1.ed4e8e853d676p-8", "0x1.495a4eccd37bbp-7", "-0x1.a7c6f4dbf4976p-14", "-0x1.cdf47a86a2d23p-15", "0x1.c8cdd176a46d8p-17", "0x1.a7d579a42f7e3p-16", "0x1.e36538976c0fdp-10", "0x1.4470c1318df19p-9"]
private def record009 : CSVRecord := ⟨⟨25028, 2, 0, 4616189618054758400, 4616198414147780608, 4575296933438234296, 4576918229304087675, 13749581285548784587, 4526203393758403427, 13743937906617309524, 4520595200355530611, 4575328368250312310, 4576947656895313851, 13770455628126308726, 13766623659825966371, 4534153806063748824, 4538077389732902883, 4566146804616708349, 4567854039246102297⟩, ⟨141, 3, none⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse009 :
    parseRecordTokens line009 = some record009 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render009 :
    renderRecordTokens line009 = "25028,2,141,3,-1,0x1p+2,0x1.008p+2,0x1.eb851eb851eb8p-8,0x1.47ae147ae147bp-7,0,-0x1.05354af7e7bcbp-18,0x1.04e017a231b63p-18,-0x1.c46b522f35954p-20,0x1.c61623286f773p-20,0x1.ed4e8e853d676p-8,0x1.495a4eccd37bbp-7,-0x1.a7c6f4dbf4976p-14,-0x1.cdf47a86a2d23p-15,0x1.c8cdd176a46d8p-17,0x1.a7d579a42f7e3p-16,0x1.e36538976c0fdp-10,0x1.4470c1318df19p-9" := by
  rfl
private def line010 : List String :=
  ["25027", "2", "141", "2", "-1", "0x1p+2", "0x1.008p+2", "0x1.47ae147ae147bp-8", "0x1.eb851eb851eb8p-8", "0", "-0x1.ec7068f96a046p-19", "0x1.ebd148473e23fp-19", "-0x1.c0bcd4bebd0d4p-20", "0x1.c267c5b12b19ap-20", "0x1.48704682e5ee6p-8", "0x1.ed64798008598p-8", "-0x1.db85075e38ee8p-15", "-0x1.8ad04f13a964cp-16", "0x1.8577802b9cc97p-18", "0x1.dba149384825ap-17", "0x1.42de48bf0c4b2p-10", "0x1.e7ed536a51019p-10"]
private def record010 : CSVRecord := ⟨⟨25027, 2, 0, 4616189618054758400, 4616198414147780608, 4572414629676717179, 4575296933438234296, 13749145543401447494, 4525762571373109823, 13743873139197858004, 4520530441518887322, 4572427974685384422, 4575329874436195736, 13766862291656216296, 13760938898169173580, 4528465598274456727, 4534484997369004634, 4563322782056760498, 4566226526410182681⟩, ⟨141, 2, none⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse010 :
    parseRecordTokens line010 = some record010 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render010 :
    renderRecordTokens line010 = "25027,2,141,2,-1,0x1p+2,0x1.008p+2,0x1.47ae147ae147bp-8,0x1.eb851eb851eb8p-8,0,-0x1.ec7068f96a046p-19,0x1.ebd148473e23fp-19,-0x1.c0bcd4bebd0d4p-20,0x1.c267c5b12b19ap-20,0x1.48704682e5ee6p-8,0x1.ed64798008598p-8,-0x1.db85075e38ee8p-15,-0x1.8ad04f13a964cp-16,0x1.8577802b9cc97p-18,0x1.dba149384825ap-17,0x1.42de48bf0c4b2p-10,0x1.e7ed536a51019p-10" := by
  rfl
private def line011 : List String :=
  ["25026", "2", "141", "1", "-1", "0x1p+2", "0x1.008p+2", "0x1.47ae147ae147ap-9", "0x1.47ae147ae147bp-8", "0", "-0x1.d0fd5888d287dp-19", "0x1.d06862f4a486dp-19", "-0x1.bd3e72ee6e8b3p-20", "0x1.bee53d46d8fdap-20", "0x1.47f99b22f707ap-9", "0x1.488228a11d344p-8", "-0x1.a5a21aa0162d9p-16", "-0x1.3a800c1c26f52p-18", "0x1.324818c79de98p-20", "0x1.a5d91aab5af68p-18", "0x1.430b645698229p-11", "0x1.4624feacfb005p-10"]
private def record011 : CSVRecord := ⟨⟨25026, 2, 0, 4616189618054758400, 4616198414147780608, 4567911030049346682, 4572414629676717179, 13748662647225395325, 4525280373965998189, 13743811677728991411, 4520468694810071002, 4567916220156702842, 4572429203614585668, 13761410712016610009, 13750518808496467794, 4517994990008917656, 4529035255490129768, 4558822282212508201, 4563380417814573061⟩, ⟨141, 1, none⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse011 :
    parseRecordTokens line011 = some record011 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render011 :
    renderRecordTokens line011 = "25026,2,141,1,-1,0x1p+2,0x1.008p+2,0x1.47ae147ae147ap-9,0x1.47ae147ae147bp-8,0,-0x1.d0fd5888d287dp-19,0x1.d06862f4a486dp-19,-0x1.bd3e72ee6e8b3p-20,0x1.bee53d46d8fdap-20,0x1.47f99b22f707ap-9,0x1.488228a11d344p-8,-0x1.a5a21aa0162d9p-16,-0x1.3a800c1c26f52p-18,0x1.324818c79de98p-20,0x1.a5d91aab5af68p-18,0x1.430b645698229p-11,0x1.4624feacfb005p-10" := by
  rfl

set_option maxRecDepth 100000 in
def lines : List (List String) := [
  line000,
  line001,
  line002,
  line003,
  line004,
  line005,
  line006,
  line007,
  line008,
  line009,
  line010,
  line011
]

set_option maxRecDepth 100000 in
private def records : List CSVRecord := [
  record000,
  record001,
  record002,
  record003,
  record004,
  record005,
  record006,
  record007,
  record008,
  record009,
  record010,
  record011
]

set_option maxRecDepth 100000 in
def renderedLines : List String := [
  "25036,2,141,11,-1,0x1p+2,0x1.008p+2,0x1.c28f5c28f5c29p-6,0x1.eb851eb851eb8p-6,0,-0x1.bcf3248b38f01p-11,-0x1.4f352019f453fp-11,-0x1.3803767b992ddp-17,-0x1.bd29bb6413ca2p-19,0x1.c907f3b0ec92p-6,0x1.f363acada3ddbp-6,-0x1.e7825e528169bp-11,-0x1.975c6866d26f7p-11,0x1.93e05780bade9p-13,0x1.e784a2379a201p-13,0x1.b26efcc3fdf6ep-8,0x1.dc90f9c804772p-8",
  "25035,2,141,10,-1,0x1p+2,0x1.008p+2,0x1.999999999999ap-6,0x1.c28f5c28f5c29p-6,0,-0x1.76f1ac782fd63p-11,-0x1.11b61a2a71bafp-11,-0x1.f428e0e50018dp-18,-0x1.04ffcacfe0b8fp-19,0x1.9eea06bc8c81dp-6,0x1.c9223b6118fe2p-6,-0x1.986ff30affb8bp-11,-0x1.4f8c7013c43bap-11,0x1.4ca69c4b5b8b4p-13,0x1.987226d47cb62p-13,0x1.8bf84256b7f16p-8,0x1.b60445085001fp-8",
  "25034,2,141,9,-1,0x1p+2,0x1.008p+2,0x1.70a3d70a3d70ap-6,0x1.999999999999ap-6,0,-0x1.3378aa2b9ae06p-11,-0x1.b03a796a76972p-12,-0x1.8c876d19387a5p-18,-0x1.c1494d2292a61p-21,0x1.74eab49641e2bp-6,0x1.9f0062c5b5c2p-6,-0x1.5092f14261163p-11,-0x1.0edd882a1bb2cp-11,0x1.0c7fabdf1ffc7p-13,0x1.50951578ea8dbp-13,0x1.654b5bbc9c95fp-8,0x1.8f40aff70a509p-8",
  "25033,2,141,8,-1,0x1p+2,0x1.008p+2,0x1.5c28f5c28f5c2p-6,0x1.70a3d70a3d70ap-6,1,-0x1.c85667abedd9ep-7,0x1.a87bb84ee66f7p-7,-0x1.021391fd00467p-16,0x1.c163ddbfca5e1p-17,0x1.5ff9cedefd374p-6,0x1.74fe198b413c1p-6,-0x1.0fe51feac8c3ap-11,-0x1.e3b273be0ef5dp-12,0x1.dfb2e5727d77dp-14,0x1.0fe5db46efc6bp-13,0x1.51f43a5343241p-8,0x1.6841401c02d1ep-8",
  "25033,2,141,8,-1,0x1p+2,0x1.008p+2,0x1.47ae147ae147bp-6,0x1.5c28f5c28f5c2p-6,1,-0x1.299c401a776d5p-7,0x1.11d1196a0ff7bp-7,-0x1.aaa02280ff6b6p-18,0x1.45c4794ef708dp-18,0x1.4b0cc614e61b3p-6,0x1.6007a4ddac11ep-6,-0x1.e45596609c4e4p-12,-0x1.abce5e4b947c6p-12,0x1.a8419e4752925p-14,0x1.e456df7ec4753p-14,0x1.3e7c26030676dp-8,0x1.54afc06c2d5b4p-8",
  "25032,2,141,7,-1,0x1p+2,0x1.008p+2,0x1.1eb851eb851ecp-6,0x1.47ae147ae147bp-6,0,-0x1.51d8f34107bdap-18,0x1.516636f619fbdp-18,-0x1.d53f3d138becbp-20,0x1.d6ee30496b867p-20,0x1.214590494c548p-6,0x1.4b18f66633b6ap-6,-0x1.ac60d072d62bp-12,-0x1.453c78c7d47a8p-12,0x1.424c153fc1953p-14,0x1.ac64dd80ea8fbp-14,0x1.174ffd864f3cp-8,0x1.4115e45bfec13p-8",
  "25031,2,141,6,-1,0x1p+2,0x1.008p+2,0x1.eb851eb851eb8p-7,0x1.1eb851eb851ecp-6,0,-0x1.3bac79f53a5fbp-18,0x1.3b422416bc2b5p-18,-0x1.d0b2778f5a661p-20,0x1.d2608bfa055f2p-20,0x1.ef3dab8a1b004p-7,0x1.215281da9975bp-6,-0x1.47127f2cc753p-12,-0x1.dbb68bbcd796fp-13,0x1.d74d9610a765dp-15,0x1.47166ffe19945p-14,0x1.e003f60017287p-9,0x1.19af27e1a96e9p-8",
  "25030,2,141,5,-1,0x1p+2,0x1.008p+2,0x1.999999999999ap-7,0x1.eb851eb851eb8p-7,0,-0x1.27b49b47799f2p-18,0x1.27521b25c2d49p-18,-0x1.cc63c48cfc36ap-20,0x1.ce10dbbb8726ap-20,0x1.9c2928ed6d568p-7,0x1.ef52c2e51a344p-7,-0x1.df4a3eeb3af9cp-13,-0x1.4872fb8396022p-13,0x1.454ad5ff239f2p-15,0x1.df51e9d3c5a7dp-15,0x1.90fd705cd1c0dp-9,0x1.e425041d65a1dp-9",
  "25029,2,141,4,-1,0x1p+2,0x1.008p+2,0x1.47ae147ae147bp-7,0x1.999999999999ap-7,0,-0x1.15a25b6c99b57p-18,0x1.1546e0efda724p-18,-0x1.c84da5884b52dp-20,0x1.c9f9a5002ea17p-20,0x1.494ca9aaf14f9p-7,0x1.9c3a2d2fd1b8cp-7,-0x1.4bf31c99ec2c4p-13,-0x1.a0e5e55d48d01p-14,0x1.9caa298c0cf17p-16,0x1.4bfa9273be9eep-15,0x1.418cd8fd208bap-9,0x1.9480598b1c1d3p-9",
  "25028,2,141,3,-1,0x1p+2,0x1.008p+2,0x1.eb851eb851eb8p-8,0x1.47ae147ae147bp-7,0,-0x1.05354af7e7bcbp-18,0x1.04e017a231b63p-18,-0x1.c46b522f35954p-20,0x1.c61623286f773p-20,0x1.ed4e8e853d676p-8,0x1.495a4eccd37bbp-7,-0x1.a7c6f4dbf4976p-14,-0x1.cdf47a86a2d23p-15,0x1.c8cdd176a46d8p-17,0x1.a7d579a42f7e3p-16,0x1.e36538976c0fdp-10,0x1.4470c1318df19p-9",
  "25027,2,141,2,-1,0x1p+2,0x1.008p+2,0x1.47ae147ae147bp-8,0x1.eb851eb851eb8p-8,0,-0x1.ec7068f96a046p-19,0x1.ebd148473e23fp-19,-0x1.c0bcd4bebd0d4p-20,0x1.c267c5b12b19ap-20,0x1.48704682e5ee6p-8,0x1.ed64798008598p-8,-0x1.db85075e38ee8p-15,-0x1.8ad04f13a964cp-16,0x1.8577802b9cc97p-18,0x1.dba149384825ap-17,0x1.42de48bf0c4b2p-10,0x1.e7ed536a51019p-10",
  "25026,2,141,1,-1,0x1p+2,0x1.008p+2,0x1.47ae147ae147ap-9,0x1.47ae147ae147bp-8,0,-0x1.d0fd5888d287dp-19,0x1.d06862f4a486dp-19,-0x1.bd3e72ee6e8b3p-20,0x1.bee53d46d8fdap-20,0x1.47f99b22f707ap-9,0x1.488228a11d344p-8,-0x1.a5a21aa0162d9p-16,-0x1.3a800c1c26f52p-18,0x1.324818c79de98p-20,0x1.a5d91aab5af68p-18,0x1.430b645698229p-11,0x1.4624feacfb005p-10"
]

def sourceIndices : List Nat := [93994, 93993, 93992, 93991, 93990, 93989, 93988, 93987, 93986, 93985, 93984, 93983]

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem parsed_exact :
    lines.map parseRecordTokens = records.map (fun record => some record) := by
  simp only [lines, records, List.map_cons, List.map_nil, parse000, parse001, parse002, parse003, parse004, parse005, parse006, parse007, parse008, parse009, parse010, parse011]

set_option maxRecDepth 100000 in
theorem rendered_exact :
    lines.map renderRecordTokens = renderedLines := by
  simp only [lines, renderedLines, List.map_cons, List.map_nil,
    render000, render001, render002, render003, render004, render005, render006, render007, render008, render009, render010, render011]

set_option maxRecDepth 100000 in
theorem raw_rows_canonical :
    records.map CSVRecord.rawRow =
      payloadLinks.map PhysicalTubePayloadLink.row := by
  rfl

set_option maxRecDepth 100000 in
theorem csv_indices_canonical :
    records.map CSVRecord.indices =
      payloadLinks.map PhysicalTubePayloadLink.indices := by
  rfl

set_option maxRecDepth 100000 in
theorem source_indices_canonical :
    payloadLinks.map PhysicalTubePayloadLink.sourceIndex = sourceIndices := by
  rfl

theorem correspondence :
    SourceRowsMatch lines
      (payloadLinks.map PhysicalTubePayloadLink.row)
      (payloadLinks.map PhysicalTubePayloadLink.indices) := by
  exact ⟨records, parsed_exact, raw_rows_canonical, csv_indices_canonical⟩

set_option maxRecDepth 100000 in
theorem exact_parse_render_projections :
    SourceRowsMatch lines
        (payloadLinks.map PhysicalTubePayloadLink.row)
        (payloadLinks.map PhysicalTubePayloadLink.indices) ∧
      lines.map renderRecordTokens = renderedLines ∧
      payloadLinks.map PhysicalTubePayloadLink.sourceIndex = sourceIndices := by
  exact ⟨correspondence, rendered_exact, source_indices_canonical⟩

theorem link_count : payloadLinks.length = 12 := by
  rfl

set_option maxRecDepth 100000 in
theorem byte_count : recordBytes lines = 4120 := by
  rfl

end BryantVerification.Generated.SelectedPhysicalSourceChunks.N4.Chunk015
