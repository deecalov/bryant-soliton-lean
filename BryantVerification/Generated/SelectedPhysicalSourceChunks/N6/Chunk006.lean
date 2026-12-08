import BryantVerification.MPFISourceParserCore
import BryantVerification.Generated.PhysicalTubePayloadChunks.N6.Chunk006

/-! Exact decompressed CSV-token attachment for the selected dimension-6
tube payload chunk 006.  The literal records and their source indices
are generator output.  Lean checks parsing, rendering, and payload projections;
it does not perform file I/O, gzip decompression, CRC32, or SHA-256. -/

namespace BryantVerification.Generated.SelectedPhysicalSourceChunks.N6.Chunk006

open BryantVerification.MPFIKernel
open BryantVerification.MPFIKernel.MPFISource

abbrev payloadLinks : List PhysicalTubePayloadLink := BryantVerification.Generated.PhysicalTubePayloadChunks.N6.Chunk006.links

private def line000 : List String :=
  ["20377", "1", "407", "25", "48", "0x1.7f8p+2", "0x1.8p+2", "0x1.0695c4ca037bap+3", "0x1.07f2116a3b36p+3", "2", "-0x1.49ba766290b33p-5", "0x1.70a75c462a0c5p-6", "-0x1.4b9486410409dp-11", "0x1.7c2ff645b6d77p-11", "0x1.e07bbefc8a376p-4", "0x1.e3025c288884ap-4", "-0x1.c65e42e5a2b7fp-7", "-0x1.c114087e3386cp-7", "0x1.c10c188ecbe92p-11", "0x1.c82b56dbf09cdp-11", "0x1.b652fd0ff394dp-8", "0x1.ba0766f4455e9p-8"]
private def record000 : CSVRecord := ⟨⟨20377, 1, 2, 4618432621775421440, 4618441417868443648, 4620809062825605050, 4620832997772604256, 13809333500700592947, 4582142646795018437, 13782344480228130973, 4559827549892078967, 4593117173727667062, 4593161608700135498, 13802518988688337791, 13802425926839122028, 4561038946031419026, 4561164238361397709, 4574361102569126221, 4574426277058205161⟩, ⟨407, 25, some 48⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse000 :
    parseRecordTokens line000 = some record000 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render000 :
    renderRecordTokens line000 = "20377,1,407,25,48,0x1.7f8p+2,0x1.8p+2,0x1.0695c4ca037bap+3,0x1.07f2116a3b36p+3,2,-0x1.49ba766290b33p-5,0x1.70a75c462a0c5p-6,-0x1.4b9486410409dp-11,0x1.7c2ff645b6d77p-11,0x1.e07bbefc8a376p-4,0x1.e3025c288884ap-4,-0x1.c65e42e5a2b7fp-7,-0x1.c114087e3386cp-7,0x1.c10c188ecbe92p-11,0x1.c82b56dbf09cdp-11,0x1.b652fd0ff394dp-8,0x1.ba0766f4455e9p-8" := by
  rfl
private def line001 : List String :=
  ["20377", "1", "407", "25", "48", "0x1.7f8p+2", "0x1.8p+2", "0x1.07f2116a3b36p+3", "0x1.094e5e0a72f06p+3", "2", "-0x1.2c16c1a4a839bp-5", "0x1.c4295b2b16613p-6", "-0x1.5e5aa9102f93fp-11", "0x1.98f8a27decfb8p-11", "0x1.de1ad96ce7f11p-4", "0x1.e09c1ae8c140bp-4", "-0x1.c1e6834227b18p-7", "-0x1.bcadb594fd967p-7", "0x1.bca54eeb01e9fp-11", "0x1.c3af9ba8f2bcep-11", "0x1.b45ce0e92c67ap-8", "0x1.b80afbb0992c1p-8"]
private def record001 : CSVRecord := ⟨⟨20377, 1, 2, 4618432621775421440, 4618441417868443648, 4620832997772604256, 4620856932719603462, 13808812077513081755, 4583611731471853075, 13782674755377363263, 4560333921226510264, 4593075330663481105, 4593119397426238475, 13802440390883834648, 13802348526452070759, 4560961513773342367, 4561085366870682574, 4574326597834950266, 4574391338770469569⟩, ⟨407, 25, some 48⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse001 :
    parseRecordTokens line001 = some record001 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render001 :
    renderRecordTokens line001 = "20377,1,407,25,48,0x1.7f8p+2,0x1.8p+2,0x1.07f2116a3b36p+3,0x1.094e5e0a72f06p+3,2,-0x1.2c16c1a4a839bp-5,0x1.c4295b2b16613p-6,-0x1.5e5aa9102f93fp-11,0x1.98f8a27decfb8p-11,0x1.de1ad96ce7f11p-4,0x1.e09c1ae8c140bp-4,-0x1.c1e6834227b18p-7,-0x1.bcadb594fd967p-7,0x1.bca54eeb01e9fp-11,0x1.c3af9ba8f2bcep-11,0x1.b45ce0e92c67ap-8,0x1.b80afbb0992c1p-8" := by
  rfl
private def line002 : List String :=
  ["20377", "1", "407", "25", "48", "0x1.7f8p+2", "0x1.8p+2", "0x1.094e5e0a72f06p+3", "0x1.0aaaaaaaaaaabp+3", "2", "-0x1.05e23cc50eb8bp-5", "0x1.0fb17ec0ac2b2p-5", "-0x1.7377ec8d0c2dap-11", "0x1.b5ffdb69ebd24p-11", "0x1.dbbff15d6f9f2p-4", "0x1.de3bdcd4f47b6p-4", "-0x1.bd7a9b58573afp-7", "-0x1.b85299c11263dp-7", "0x1.b849b86b559dp-11", "0x1.bf3fc7e10a4ccp-11", "0x1.b26b2d5d6b4dap-8", "0x1.b6130bf7cbc15p-8"]
private def record002 : CSVRecord := ⟨⟨20377, 1, 2, 4618432621775421440, 4618441417868443648, 4620856932719603462, 4620880867666602667, 13808139965362662283, 4584940500826112690, 13783046202265223898, 4560844590937980196, 4593033899245238770, 4593077599320623030, 13802362606901883823, 13802271896765539901, 4560884851157588432, 4561007313415087308, 4574292396058522842, 4574356708523818005⟩, ⟨407, 25, some 48⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse002 :
    parseRecordTokens line002 = some record002 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render002 :
    renderRecordTokens line002 = "20377,1,407,25,48,0x1.7f8p+2,0x1.8p+2,0x1.094e5e0a72f06p+3,0x1.0aaaaaaaaaaabp+3,2,-0x1.05e23cc50eb8bp-5,0x1.0fb17ec0ac2b2p-5,-0x1.7377ec8d0c2dap-11,0x1.b5ffdb69ebd24p-11,0x1.dbbff15d6f9f2p-4,0x1.de3bdcd4f47b6p-4,-0x1.bd7a9b58573afp-7,-0x1.b85299c11263dp-7,0x1.b849b86b559dp-11,0x1.bf3fc7e10a4ccp-11,0x1.b26b2d5d6b4dap-8,0x1.b6130bf7cbc15p-8" := by
  rfl
private def line003 : List String :=
  ["20378", "1", "407", "25", "47", "0x1.7f8p+2", "0x1.8p+2", "0x1.0aaaaaaaaaaabp+3", "0x1.0c15c9882b932p+3", "2", "-0x1.f167d51fb0e0ap-6", "0x1.5bd97476dd051p-5", "-0x1.ccddb4a1b283p-11", "0x1.14085a032278ap-10", "0x1.d950f1889a20dp-4", "0x1.dbe23caa6688ep-4", "-0x1.b922fc80816aap-7", "-0x1.b3cad810be3b7p-7", "0x1.b3c0ce85098d6p-11", "0x1.bae4dec57f913p-11", "0x1.b068c7ad1737p-8", "0x1.b41fa6cd1c293p-8"]
private def record003 : CSVRecord := ⟨⟨20378, 1, 2, 4618432621775421440, 4618441417868443648, 4620880867666602667, 4620905821121984818, 13807779710043360778, 4586280252982808657, 13784618901199071280, 4562498840165492618, 4592991087056495117, 4593036255920810126, 13802286216924108458, 13802192198899065783, 4560805073777629398, 4560930697343662355, 4574257046950605680, 4574322390348186259⟩, ⟨407, 25, some 47⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse003 :
    parseRecordTokens line003 = some record003 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render003 :
    renderRecordTokens line003 = "20378,1,407,25,47,0x1.7f8p+2,0x1.8p+2,0x1.0aaaaaaaaaaabp+3,0x1.0c15c9882b932p+3,2,-0x1.f167d51fb0e0ap-6,0x1.5bd97476dd051p-5,-0x1.ccddb4a1b283p-11,0x1.14085a032278ap-10,0x1.d950f1889a20dp-4,0x1.dbe23caa6688ep-4,-0x1.b922fc80816aap-7,-0x1.b3cad810be3b7p-7,0x1.b3c0ce85098d6p-11,0x1.bae4dec57f913p-11,0x1.b068c7ad1737p-8,0x1.b41fa6cd1c293p-8" := by
  rfl
private def line004 : List String :=
  ["20378", "1", "407", "25", "47", "0x1.7f8p+2", "0x1.8p+2", "0x1.0c15c9882b932p+3", "0x1.0d80e865ac7b8p+3", "2", "-0x1.985dbd9c5dc14p-6", "0x1.833751e9c50ep-5", "-0x1.ee84f39b306cbp-11", "0x1.27ba71a7524eap-10", "0x1.d6e9064b04f3bp-4", "0x1.d974a1bc0f7bp-4", "-0x1.b49e4a6739c35p-7", "-0x1.af59d8325215bp-7", "0x1.af4f34b7a968ap-11", "0x1.b65c48d0f324p-11", "0x1.ae6b2f1332febp-8", "0x1.b21b876b65d89p-8"]
private def record004 : CSVRecord := ⟨⟨20378, 1, 2, 4618432621775421440, 4618441417868443648, 4620905821121984818, 4620930774577366968, 13806213311978920980, 4586972798594601184, 13785210936395761355, 4562845330113373418, 4592948761431396155, 4592993539536779184, 13802206729400982581, 13802114064889225563, 4560726898446603914, 4560850942497337920, 4574222027773390827, 4574286922674232713⟩, ⟨407, 25, some 47⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse004 :
    parseRecordTokens line004 = some record004 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render004 :
    renderRecordTokens line004 = "20378,1,407,25,47,0x1.7f8p+2,0x1.8p+2,0x1.0c15c9882b932p+3,0x1.0d80e865ac7b8p+3,2,-0x1.985dbd9c5dc14p-6,0x1.833751e9c50ep-5,-0x1.ee84f39b306cbp-11,0x1.27ba71a7524eap-10,0x1.d6e9064b04f3bp-4,0x1.d974a1bc0f7bp-4,-0x1.b49e4a6739c35p-7,-0x1.af59d8325215bp-7,0x1.af4f34b7a968ap-11,0x1.b65c48d0f324p-11,0x1.ae6b2f1332febp-8,0x1.b21b876b65d89p-8" := by
  rfl
private def line005 : List String :=
  ["20378", "1", "407", "25", "47", "0x1.7f8p+2", "0x1.8p+2", "0x1.0d80e865ac7b8p+3", "0x1.0e3677d46cefbp+3", "3", "0x1.f0dd07372c843p-8", "0x1.60bf5cb842592p-6", "-0x1.40b3b64fa60cep-13", "0x1.0a6db015c5cf7p-13", "0x1.d5bde1fd3712ap-4", "0x1.d707682382982p-4", "-0x1.afe5ba50bc9bep-7", "-0x1.ad6a2c7f256ffp-7", "0x1.ad661b46183f2p-11", "0x1.b199ce7bb1fe4p-11", "0x1.ad6f88a49a083p-8", "0x1.b01b0996987ebp-8"]
private def record005 : CSVRecord := ⟨⟨20378, 1, 3, 4618432621775421440, 4618441417868443648, 4620930774577366968, 4620943251305058043, 4575390935372974147, 4581862821205386642, 13773145910130925774, 4548819083195079927, 4592928204562592042, 4592950849280944514, 13802123677594798526, 13802080002657900287, 4560693287792509938, 4560767209336152036, 4574204734508474499, 4574251704524572651⟩, ⟨407, 25, some 47⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse005 :
    parseRecordTokens line005 = some record005 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render005 :
    renderRecordTokens line005 = "20378,1,407,25,47,0x1.7f8p+2,0x1.8p+2,0x1.0d80e865ac7b8p+3,0x1.0e3677d46cefbp+3,3,0x1.f0dd07372c843p-8,0x1.60bf5cb842592p-6,-0x1.40b3b64fa60cep-13,0x1.0a6db015c5cf7p-13,0x1.d5bde1fd3712ap-4,0x1.d707682382982p-4,-0x1.afe5ba50bc9bep-7,-0x1.ad6a2c7f256ffp-7,0x1.ad661b46183f2p-11,0x1.b199ce7bb1fe4p-11,0x1.ad6f88a49a083p-8,0x1.b01b0996987ebp-8" := by
  rfl
private def line006 : List String :=
  ["20378", "1", "407", "25", "47", "0x1.7f8p+2", "0x1.8p+2", "0x1.0e3677d46cefbp+3", "0x1.0eec07432d63ep+3", "3", "0x1.33a8cf0315a7dp-7", "0x1.742837672f9ddp-6", "-0x1.50575ccfc9a93p-13", "0x1.0953c6db35db6p-13", "0x1.d48e08cde8721p-4", "0x1.d5d5f4b7484bfp-4", "-0x1.adb0b1c08e98fp-7", "-0x1.ab39632b7322cp-7", "0x1.ab353077375c7p-11", "0x1.af62b2f87251p-11", "0x1.ac739fd4bb231p-8", "0x1.af1d060a540a2p-8"]
private def record006 : CSVRecord := ⟨⟨20378, 1, 3, 4618432621775421440, 4618441417868443648, 4620943251305058043, 4620955728032749118, 4576566023338154621, 4582204278268164573, 13773421038890949267, 4548799710415248822, 4592907324261041953, 4592929858856977599, 13802084848791775631, 13802041465707639340, 4560654741854713287, 4560728238007461136, 4574187423424819761, 4574234248825094306⟩, ⟨407, 25, some 47⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse006 :
    parseRecordTokens line006 = some record006 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render006 :
    renderRecordTokens line006 = "20378,1,407,25,47,0x1.7f8p+2,0x1.8p+2,0x1.0e3677d46cefbp+3,0x1.0eec07432d63ep+3,3,0x1.33a8cf0315a7dp-7,0x1.742837672f9ddp-6,-0x1.50575ccfc9a93p-13,0x1.0953c6db35db6p-13,0x1.d48e08cde8721p-4,0x1.d5d5f4b7484bfp-4,-0x1.adb0b1c08e98fp-7,-0x1.ab39632b7322cp-7,0x1.ab353077375c7p-11,0x1.af62b2f87251p-11,0x1.ac739fd4bb231p-8,0x1.af1d060a540a2p-8" := by
  rfl
private def line007 : List String :=
  ["20378", "1", "407", "25", "47", "0x1.7f8p+2", "0x1.8p+2", "0x1.0eec07432d63ep+3", "0x1.0fa196b1edd81p+3", "3", "0x1.5d458c00dff14p-7", "0x1.7b98198e314d7p-6", "-0x1.606a158fd101p-13", "0x1.07676afeac27bp-13", "0x1.d35fbc45e403dp-4", "0x1.d4a61048541dep-4", "-0x1.ab7f81b7cc6e6p-7", "-0x1.a90cc6d31cf81p-7", "0x1.a9087a07e4ee1p-11", "0x1.ad2f6c93ab91dp-11", "0x1.ab78d916a6723p-8", "0x1.ae2027985e0bdp-8"]
private def record007 : CSVRecord := ⟨⟨20378, 1, 3, 4618432621775421440, 4618441417868443648, 4620955728032749118, 4620968204760440193, 4577298073936330516, 4582335112139707607, 13773703800411721744, 4548765875773817467, 4592886550435348541, 4592908975535899102, 13802046284271240934, 13802003215710015361, 4560616484853665505, 4560689530045905181, 4574170190206101283, 4574216871804788925⟩, ⟨407, 25, some 47⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse007 :
    parseRecordTokens line007 = some record007 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render007 :
    renderRecordTokens line007 = "20378,1,407,25,47,0x1.7f8p+2,0x1.8p+2,0x1.0eec07432d63ep+3,0x1.0fa196b1edd81p+3,3,0x1.5d458c00dff14p-7,0x1.7b98198e314d7p-6,-0x1.606a158fd101p-13,0x1.07676afeac27bp-13,0x1.d35fbc45e403dp-4,0x1.d4a61048541dep-4,-0x1.ab7f81b7cc6e6p-7,-0x1.a90cc6d31cf81p-7,0x1.a9087a07e4ee1p-11,0x1.ad2f6c93ab91dp-11,0x1.ab78d916a6723p-8,0x1.ae2027985e0bdp-8" := by
  rfl
private def line008 : List String :=
  ["20378", "1", "407", "25", "47", "0x1.7f8p+2", "0x1.8p+2", "0x1.0fa196b1edd81p+3", "0x1.10572620ae4c4p+3", "3", "0x1.6653963fffe4ap-7", "0x1.79e97ed06b2aep-6", "-0x1.7071089079552p-13", "0x1.05028ee42eb2p-13", "0x1.d232f94b301eep-4", "0x1.d377b807c0267p-4", "-0x1.a95270c7e44a8p-7", "-0x1.a6e4b449729bap-7", "0x1.a6e052bf64c3ap-11", "0x1.ab00443976207p-11", "0x1.aa7f3283b63fep-8", "0x1.ad246c49cc6c3p-8"]
private def record008 : CSVRecord := ⟨⟨20378, 1, 3, 4618432621775421440, 4618441417868443648, 4620968204760440193, 4620980681488131268, 4577457368433950282, 4582305521226658478, 13773985752935798098, 4548723760370477856, 4592865882252968430, 4592888198563889767, 13802008002976171176, 13801965277582666170, 4560578541157502010, 4560651105026400775, 4574153034342032382, 4574199572936312515⟩, ⟨407, 25, some 47⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse008 :
    parseRecordTokens line008 = some record008 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render008 :
    renderRecordTokens line008 = "20378,1,407,25,47,0x1.7f8p+2,0x1.8p+2,0x1.0fa196b1edd81p+3,0x1.10572620ae4c4p+3,3,0x1.6653963fffe4ap-7,0x1.79e97ed06b2aep-6,-0x1.7071089079552p-13,0x1.05028ee42eb2p-13,0x1.d232f94b301eep-4,0x1.d377b807c0267p-4,-0x1.a95270c7e44a8p-7,-0x1.a6e4b449729bap-7,0x1.a6e052bf64c3ap-11,0x1.ab00443976207p-11,0x1.aa7f3283b63fep-8,0x1.ad246c49cc6c3p-8" := by
  rfl
private def line009 : List String :=
  ["20379", "1", "407", "25", "46", "0x1.7f8p+2", "0x1.8p+2", "0x1.10572620ae4c4p+3", "0x1.10ccccccccccdp+3", "0", "0x1.c1e2b86424ba5p-7", "0x1.3b8bf729315bfp-6", "-0x1.adb7716b65afcp-14", "0x1.0a32b2f1d03fap-15", "0x1.d171cecaa05cfp-4", "0x1.d24a0d61d7471p-4", "-0x1.a721e9be7e537p-7", "-0x1.a589aa74d0a93p-7", "0x1.a5870c2273897p-11", "0x1.a8cc3227cabc2p-11", "0x1.a9de53f83f9f5p-8", "0x1.ac29aaaca12d3p-8"]
private def record009 : CSVRecord := ⟨⟨20379, 1, 0, 4618432621775421440, 4618441417868443648, 4620980681488131268, 4620988766407675085, 4579068093413870501, 4581208378366432703, 13770560115167353596, 4539807830258811898, 4592852607984862671, 4592867468193395825, 13801969483820557623, 13801941429285358227, 4560554813982980247, 4560612342391155650, 4574141979486845429, 4574182341094281939⟩, ⟨407, 25, some 46⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse009 :
    parseRecordTokens line009 = some record009 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render009 :
    renderRecordTokens line009 = "20379,1,407,25,46,0x1.7f8p+2,0x1.8p+2,0x1.10572620ae4c4p+3,0x1.10ccccccccccdp+3,0,0x1.c1e2b86424ba5p-7,0x1.3b8bf729315bfp-6,-0x1.adb7716b65afcp-14,0x1.0a32b2f1d03fap-15,0x1.d171cecaa05cfp-4,0x1.d24a0d61d7471p-4,-0x1.a721e9be7e537p-7,-0x1.a589aa74d0a93p-7,0x1.a5870c2273897p-11,0x1.a8cc3227cabc2p-11,0x1.a9de53f83f9f5p-8,0x1.ac29aaaca12d3p-8" := by
  rfl
private def line010 : List String :=
  ["20380", "1", "407", "26", "46", "0x1.7f8p+2", "0x1.8p+2", "0x1.10ccccccccccdp+3", "0x1.122a4bafdc62p+3", "2", "-0x1.0d041afa30525p-6", "0x1.6d59ba0f5beffp-5", "-0x1.f3efa50c2218cp-11", "0x1.1da60aa1d7ec8p-10", "0x1.cf2dcbb23b17dp-4", "0x1.d18e8043e3575p-4", "-0x1.a5f61e12e21ffp-7", "-0x1.a13ed26fd84f6p-7", "0x1.a1337893a80dfp-11", "0x1.a7a6675c161c5p-11", "0x1.a800a4e03da4bp-8", "0x1.ab8900b7f91f6p-8"]
private def record010 : CSVRecord := ⟨⟨20380, 1, 2, 4618432621775421440, 4618441417868443648, 4620988766407675085, 4621012783566013984, 13803761838428718373, 4586588134920535807, 13785306229222023564, 4562668006208798408, 4592812749857468797, 4592854579770439029, 13801948882024669695, 13801865917312632054, 4560478701912490207, 4560592153146909125, 4574109153295063627, 4574171300355871222⟩, ⟨407, 26, some 46⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse010 :
    parseRecordTokens line010 = some record010 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render010 :
    renderRecordTokens line010 = "20380,1,407,26,46,0x1.7f8p+2,0x1.8p+2,0x1.10ccccccccccdp+3,0x1.122a4bafdc62p+3,2,-0x1.0d041afa30525p-6,0x1.6d59ba0f5beffp-5,-0x1.f3efa50c2218cp-11,0x1.1da60aa1d7ec8p-10,0x1.cf2dcbb23b17dp-4,0x1.d18e8043e3575p-4,-0x1.a5f61e12e21ffp-7,-0x1.a13ed26fd84f6p-7,0x1.a1337893a80dfp-11,0x1.a7a6675c161c5p-11,0x1.a800a4e03da4bp-8,0x1.ab8900b7f91f6p-8" := by
  rfl
private def line011 : List String :=
  ["20380", "1", "407", "26", "46", "0x1.7f8p+2", "0x1.8p+2", "0x1.122a4bafdc62p+3", "0x1.1387ca92ebf72p+3", "2", "-0x1.55b8521ed55abp-6", "0x1.4d51505c121abp-5", "-0x1.074086c656f51p-10", "0x1.2d25436fca381p-10", "0x1.ccf645ca680ep-4", "0x1.cf51d4de33b44p-4", "-0x1.a1dfe848288c2p-7", "-0x1.9d43ada81e369p-7", "0x1.9d37fd646f7f5p-11", "0x1.a38c7ba5805efp-11", "0x1.a628a81655cb8p-8", "0x1.a9ab2d4f9f081p-8"]
private def record011 : CSVRecord := ⟨⟨20380, 1, 2, 4618432621775421440, 4618441417868443648, 4621012783566013984, 4621036800724352882, 13805040860132103595, 4586024606837580203, 13785646038908235601, 4562940631621346177, 4592773749969158368, 4592815226220657476, 13801876987012352194, 13801795882292732777, 4560408643698620405, 4560520003142026735, 4574076718564072632, 4574138464416166017⟩, ⟨407, 26, some 46⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse011 :
    parseRecordTokens line011 = some record011 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render011 :
    renderRecordTokens line011 = "20380,1,407,26,46,0x1.7f8p+2,0x1.8p+2,0x1.122a4bafdc62p+3,0x1.1387ca92ebf72p+3,2,-0x1.55b8521ed55abp-6,0x1.4d51505c121abp-5,-0x1.074086c656f51p-10,0x1.2d25436fca381p-10,0x1.ccf645ca680ep-4,0x1.cf51d4de33b44p-4,-0x1.a1dfe848288c2p-7,-0x1.9d43ada81e369p-7,0x1.9d37fd646f7f5p-11,0x1.a38c7ba5805efp-11,0x1.a628a81655cb8p-8,0x1.a9ab2d4f9f081p-8" := by
  rfl
private def line012 : List String :=
  ["20380", "1", "407", "26", "46", "0x1.7f8p+2", "0x1.8p+2", "0x1.1387ca92ebf72p+3", "0x1.14e54975fb8c4p+3", "2", "-0x1.a030721f92fb5p-6", "0x1.288fe358d0381p-5", "-0x1.13dc46afb3fe3p-10", "0x1.3d8865f7bc8dep-10", "0x1.cac42b869a279p-4", "0x1.cd1aa6f55168p-4", "-0x1.9ddd0c9c6c7d8p-7", "-0x1.995bc991b6e96p-7", "0x1.994fca39d401ap-11", "0x1.9f85f5e931e9ep-11", "0x1.a454b38b5e69ap-8", "0x1.a7d1711226db2p-8"]
private def record012 : CSVRecord := ⟨⟨20380, 1, 2, 4618432621775421440, 4618441417868443648, 4621036800724352882, 4621060817882691780, 13806350936827310005, 4585377996018090881, 13785867848175534051, 4563228919095609566, 4592735122572812921, 4592776249953556096, 13801806421861779416, 13801727170308697750, 4560339910486999066, 4560449186181619358, 4574044560924468890, 4574105909573348786⟩, ⟨407, 26, some 46⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse012 :
    parseRecordTokens line012 = some record012 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render012 :
    renderRecordTokens line012 = "20380,1,407,26,46,0x1.7f8p+2,0x1.8p+2,0x1.1387ca92ebf72p+3,0x1.14e54975fb8c4p+3,2,-0x1.a030721f92fb5p-6,0x1.288fe358d0381p-5,-0x1.13dc46afb3fe3p-10,0x1.3d8865f7bc8dep-10,0x1.cac42b869a279p-4,0x1.cd1aa6f55168p-4,-0x1.9ddd0c9c6c7d8p-7,-0x1.995bc991b6e96p-7,0x1.994fca39d401ap-11,0x1.9f85f5e931e9ep-11,0x1.a454b38b5e69ap-8,0x1.a7d1711226db2p-8" := by
  rfl
private def line013 : List String :=
  ["20380", "1", "407", "26", "46", "0x1.7f8p+2", "0x1.8p+2", "0x1.14e54975fb8c4p+3", "0x1.1642c8590b216p+3", "2", "-0x1.e8107a494ea75p-6", "0x1.00f4637b6b205p-5", "-0x1.1fb71946661b7p-10", "0x1.4ebf0011fc20dp-10", "0x1.c8976324bc732p-4", "0x1.cae8dc616634dp-4", "-0x1.99ed222494b86p-7", "-0x1.958656407d069p-7", "0x1.957a0f090776ep-11", "0x1.9b926cd53ddc3p-11", "0x1.a284bb06f17ecp-8", "0x1.a5fbbf887a908p-8"]
private def record013 : CSVRecord := ⟨⟨20380, 1, 2, 4618432621775421440, 4618441417868443648, 4621060817882691780, 4621084835041030678, 13807615377390496373, 4584681214920012293, 13786076399597412791, 4563531738476691981, 4592696860754036530, 4592737643948041037, 13801737158409145222, 13801659725546770537, 4560272446431721326, 4560379673994059203, 4574012677095888876, 4574073632481323272⟩, ⟨407, 26, some 46⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse013 :
    parseRecordTokens line013 = some record013 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render013 :
    renderRecordTokens line013 = "20380,1,407,26,46,0x1.7f8p+2,0x1.8p+2,0x1.14e54975fb8c4p+3,0x1.1642c8590b216p+3,2,-0x1.e8107a494ea75p-6,0x1.00f4637b6b205p-5,-0x1.1fb71946661b7p-10,0x1.4ebf0011fc20dp-10,0x1.c8976324bc732p-4,0x1.cae8dc616634dp-4,-0x1.99ed222494b86p-7,-0x1.958656407d069p-7,0x1.957a0f090776ep-11,0x1.9b926cd53ddc3p-11,0x1.a284bb06f17ecp-8,0x1.a5fbbf887a908p-8" := by
  rfl
private def line014 : List String :=
  ["20381", "1", "407", "26", "45", "0x1.7f8p+2", "0x1.8p+2", "0x1.1642c8590b216p+3", "0x1.17ce8809e4cadp+3", "2", "-0x1.7782b045af2e4p-5", "0x1.376044b7a14cep-5", "-0x1.e0b048df1e1dfp-10", "0x1.330a0df1440fp-9", "0x1.c623ac82a5acfp-4", "0x1.c8bf84c5c1a5dp-4", "-0x1.9621a9e70819fp-7", "-0x1.9130cc3ccc543p-7", "0x1.91217fa634a15p-11", "0x1.97c5e5fa17145p-11", "0x1.a07b83c484907p-8", "0x1.a42a920329abdp-8"]
private def record014 : CSVRecord := ⟨⟨20381, 1, 2, 4618432621775421440, 4618441417868443648, 4621084835041030678, 4621112030690954413, 13810138908506911460, 4585638606411535566, 13789471223244251615, 4567547914579362032, 4592653724616907471, 4592699618560318045, 13801670399520440735, 13801583478599107907, 4560195991883696661, 4560312842462523717, 4573976859414907143, 4574041665705253565⟩, ⟨407, 26, some 45⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse014 :
    parseRecordTokens line014 = some record014 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render014 :
    renderRecordTokens line014 = "20381,1,407,26,45,0x1.7f8p+2,0x1.8p+2,0x1.1642c8590b216p+3,0x1.17ce8809e4cadp+3,2,-0x1.7782b045af2e4p-5,0x1.376044b7a14cep-5,-0x1.e0b048df1e1dfp-10,0x1.330a0df1440fp-9,0x1.c623ac82a5acfp-4,0x1.c8bf84c5c1a5dp-4,-0x1.9621a9e70819fp-7,-0x1.9130cc3ccc543p-7,0x1.91217fa634a15p-11,0x1.97c5e5fa17145p-11,0x1.a07b83c484907p-8,0x1.a42a920329abdp-8" := by
  rfl
private def line015 : List String :=
  ["20381", "1", "407", "26", "45", "0x1.7f8p+2", "0x1.8p+2", "0x1.17ce8809e4cadp+3", "0x1.195a47babe744p+3", "2", "-0x1.9296780c63daep-5", "0x1.0bd9b63081295p-5", "-0x1.f672840cedb3dp-10", "0x1.46c5cb9c1dc63p-9", "0x1.c3b9fb568aedfp-4", "0x1.c64fb6de2dd84p-4", "-0x1.91d4a8bdc3bd7p-7", "-0x1.8d04997b80ab8p-7", "0x1.8cf4feb856cp-11", "0x1.9374f2406b17bp-11", "0x1.9e77dc8062212p-8", "0x1.a22002e2a7b29p-8"]
private def record015 : CSVRecord := ⟨⟨20381, 1, 2, 4618432621775421440, 4618441417868443648, 4621112030690954413, 4621139226340878148, 13810615256827182510, 4584872895742218901, 13789854006615399229, 4567895067569806435, 4592611277140438751, 4592656751054216580, 13801594739064847319, 13801510072573495992, 4560122564873382912, 4560236910735700347, 4573941423984222738, 4574005755718040361⟩, ⟨407, 26, some 45⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse015 :
    parseRecordTokens line015 = some record015 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render015 :
    renderRecordTokens line015 = "20381,1,407,26,45,0x1.7f8p+2,0x1.8p+2,0x1.17ce8809e4cadp+3,0x1.195a47babe744p+3,2,-0x1.9296780c63daep-5,0x1.0bd9b63081295p-5,-0x1.f672840cedb3dp-10,0x1.46c5cb9c1dc63p-9,0x1.c3b9fb568aedfp-4,0x1.c64fb6de2dd84p-4,-0x1.91d4a8bdc3bd7p-7,-0x1.8d04997b80ab8p-7,0x1.8cf4feb856cp-11,0x1.9374f2406b17bp-11,0x1.9e77dc8062212p-8,0x1.a22002e2a7b29p-8" := by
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
  line011,
  line012,
  line013,
  line014,
  line015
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
  record011,
  record012,
  record013,
  record014,
  record015
]

set_option maxRecDepth 100000 in
def renderedLines : List String := [
  "20377,1,407,25,48,0x1.7f8p+2,0x1.8p+2,0x1.0695c4ca037bap+3,0x1.07f2116a3b36p+3,2,-0x1.49ba766290b33p-5,0x1.70a75c462a0c5p-6,-0x1.4b9486410409dp-11,0x1.7c2ff645b6d77p-11,0x1.e07bbefc8a376p-4,0x1.e3025c288884ap-4,-0x1.c65e42e5a2b7fp-7,-0x1.c114087e3386cp-7,0x1.c10c188ecbe92p-11,0x1.c82b56dbf09cdp-11,0x1.b652fd0ff394dp-8,0x1.ba0766f4455e9p-8",
  "20377,1,407,25,48,0x1.7f8p+2,0x1.8p+2,0x1.07f2116a3b36p+3,0x1.094e5e0a72f06p+3,2,-0x1.2c16c1a4a839bp-5,0x1.c4295b2b16613p-6,-0x1.5e5aa9102f93fp-11,0x1.98f8a27decfb8p-11,0x1.de1ad96ce7f11p-4,0x1.e09c1ae8c140bp-4,-0x1.c1e6834227b18p-7,-0x1.bcadb594fd967p-7,0x1.bca54eeb01e9fp-11,0x1.c3af9ba8f2bcep-11,0x1.b45ce0e92c67ap-8,0x1.b80afbb0992c1p-8",
  "20377,1,407,25,48,0x1.7f8p+2,0x1.8p+2,0x1.094e5e0a72f06p+3,0x1.0aaaaaaaaaaabp+3,2,-0x1.05e23cc50eb8bp-5,0x1.0fb17ec0ac2b2p-5,-0x1.7377ec8d0c2dap-11,0x1.b5ffdb69ebd24p-11,0x1.dbbff15d6f9f2p-4,0x1.de3bdcd4f47b6p-4,-0x1.bd7a9b58573afp-7,-0x1.b85299c11263dp-7,0x1.b849b86b559dp-11,0x1.bf3fc7e10a4ccp-11,0x1.b26b2d5d6b4dap-8,0x1.b6130bf7cbc15p-8",
  "20378,1,407,25,47,0x1.7f8p+2,0x1.8p+2,0x1.0aaaaaaaaaaabp+3,0x1.0c15c9882b932p+3,2,-0x1.f167d51fb0e0ap-6,0x1.5bd97476dd051p-5,-0x1.ccddb4a1b283p-11,0x1.14085a032278ap-10,0x1.d950f1889a20dp-4,0x1.dbe23caa6688ep-4,-0x1.b922fc80816aap-7,-0x1.b3cad810be3b7p-7,0x1.b3c0ce85098d6p-11,0x1.bae4dec57f913p-11,0x1.b068c7ad1737p-8,0x1.b41fa6cd1c293p-8",
  "20378,1,407,25,47,0x1.7f8p+2,0x1.8p+2,0x1.0c15c9882b932p+3,0x1.0d80e865ac7b8p+3,2,-0x1.985dbd9c5dc14p-6,0x1.833751e9c50ep-5,-0x1.ee84f39b306cbp-11,0x1.27ba71a7524eap-10,0x1.d6e9064b04f3bp-4,0x1.d974a1bc0f7bp-4,-0x1.b49e4a6739c35p-7,-0x1.af59d8325215bp-7,0x1.af4f34b7a968ap-11,0x1.b65c48d0f324p-11,0x1.ae6b2f1332febp-8,0x1.b21b876b65d89p-8",
  "20378,1,407,25,47,0x1.7f8p+2,0x1.8p+2,0x1.0d80e865ac7b8p+3,0x1.0e3677d46cefbp+3,3,0x1.f0dd07372c843p-8,0x1.60bf5cb842592p-6,-0x1.40b3b64fa60cep-13,0x1.0a6db015c5cf7p-13,0x1.d5bde1fd3712ap-4,0x1.d707682382982p-4,-0x1.afe5ba50bc9bep-7,-0x1.ad6a2c7f256ffp-7,0x1.ad661b46183f2p-11,0x1.b199ce7bb1fe4p-11,0x1.ad6f88a49a083p-8,0x1.b01b0996987ebp-8",
  "20378,1,407,25,47,0x1.7f8p+2,0x1.8p+2,0x1.0e3677d46cefbp+3,0x1.0eec07432d63ep+3,3,0x1.33a8cf0315a7dp-7,0x1.742837672f9ddp-6,-0x1.50575ccfc9a93p-13,0x1.0953c6db35db6p-13,0x1.d48e08cde8721p-4,0x1.d5d5f4b7484bfp-4,-0x1.adb0b1c08e98fp-7,-0x1.ab39632b7322cp-7,0x1.ab353077375c7p-11,0x1.af62b2f87251p-11,0x1.ac739fd4bb231p-8,0x1.af1d060a540a2p-8",
  "20378,1,407,25,47,0x1.7f8p+2,0x1.8p+2,0x1.0eec07432d63ep+3,0x1.0fa196b1edd81p+3,3,0x1.5d458c00dff14p-7,0x1.7b98198e314d7p-6,-0x1.606a158fd101p-13,0x1.07676afeac27bp-13,0x1.d35fbc45e403dp-4,0x1.d4a61048541dep-4,-0x1.ab7f81b7cc6e6p-7,-0x1.a90cc6d31cf81p-7,0x1.a9087a07e4ee1p-11,0x1.ad2f6c93ab91dp-11,0x1.ab78d916a6723p-8,0x1.ae2027985e0bdp-8",
  "20378,1,407,25,47,0x1.7f8p+2,0x1.8p+2,0x1.0fa196b1edd81p+3,0x1.10572620ae4c4p+3,3,0x1.6653963fffe4ap-7,0x1.79e97ed06b2aep-6,-0x1.7071089079552p-13,0x1.05028ee42eb2p-13,0x1.d232f94b301eep-4,0x1.d377b807c0267p-4,-0x1.a95270c7e44a8p-7,-0x1.a6e4b449729bap-7,0x1.a6e052bf64c3ap-11,0x1.ab00443976207p-11,0x1.aa7f3283b63fep-8,0x1.ad246c49cc6c3p-8",
  "20379,1,407,25,46,0x1.7f8p+2,0x1.8p+2,0x1.10572620ae4c4p+3,0x1.10ccccccccccdp+3,0,0x1.c1e2b86424ba5p-7,0x1.3b8bf729315bfp-6,-0x1.adb7716b65afcp-14,0x1.0a32b2f1d03fap-15,0x1.d171cecaa05cfp-4,0x1.d24a0d61d7471p-4,-0x1.a721e9be7e537p-7,-0x1.a589aa74d0a93p-7,0x1.a5870c2273897p-11,0x1.a8cc3227cabc2p-11,0x1.a9de53f83f9f5p-8,0x1.ac29aaaca12d3p-8",
  "20380,1,407,26,46,0x1.7f8p+2,0x1.8p+2,0x1.10ccccccccccdp+3,0x1.122a4bafdc62p+3,2,-0x1.0d041afa30525p-6,0x1.6d59ba0f5beffp-5,-0x1.f3efa50c2218cp-11,0x1.1da60aa1d7ec8p-10,0x1.cf2dcbb23b17dp-4,0x1.d18e8043e3575p-4,-0x1.a5f61e12e21ffp-7,-0x1.a13ed26fd84f6p-7,0x1.a1337893a80dfp-11,0x1.a7a6675c161c5p-11,0x1.a800a4e03da4bp-8,0x1.ab8900b7f91f6p-8",
  "20380,1,407,26,46,0x1.7f8p+2,0x1.8p+2,0x1.122a4bafdc62p+3,0x1.1387ca92ebf72p+3,2,-0x1.55b8521ed55abp-6,0x1.4d51505c121abp-5,-0x1.074086c656f51p-10,0x1.2d25436fca381p-10,0x1.ccf645ca680ep-4,0x1.cf51d4de33b44p-4,-0x1.a1dfe848288c2p-7,-0x1.9d43ada81e369p-7,0x1.9d37fd646f7f5p-11,0x1.a38c7ba5805efp-11,0x1.a628a81655cb8p-8,0x1.a9ab2d4f9f081p-8",
  "20380,1,407,26,46,0x1.7f8p+2,0x1.8p+2,0x1.1387ca92ebf72p+3,0x1.14e54975fb8c4p+3,2,-0x1.a030721f92fb5p-6,0x1.288fe358d0381p-5,-0x1.13dc46afb3fe3p-10,0x1.3d8865f7bc8dep-10,0x1.cac42b869a279p-4,0x1.cd1aa6f55168p-4,-0x1.9ddd0c9c6c7d8p-7,-0x1.995bc991b6e96p-7,0x1.994fca39d401ap-11,0x1.9f85f5e931e9ep-11,0x1.a454b38b5e69ap-8,0x1.a7d1711226db2p-8",
  "20380,1,407,26,46,0x1.7f8p+2,0x1.8p+2,0x1.14e54975fb8c4p+3,0x1.1642c8590b216p+3,2,-0x1.e8107a494ea75p-6,0x1.00f4637b6b205p-5,-0x1.1fb71946661b7p-10,0x1.4ebf0011fc20dp-10,0x1.c8976324bc732p-4,0x1.cae8dc616634dp-4,-0x1.99ed222494b86p-7,-0x1.958656407d069p-7,0x1.957a0f090776ep-11,0x1.9b926cd53ddc3p-11,0x1.a284bb06f17ecp-8,0x1.a5fbbf887a908p-8",
  "20381,1,407,26,45,0x1.7f8p+2,0x1.8p+2,0x1.1642c8590b216p+3,0x1.17ce8809e4cadp+3,2,-0x1.7782b045af2e4p-5,0x1.376044b7a14cep-5,-0x1.e0b048df1e1dfp-10,0x1.330a0df1440fp-9,0x1.c623ac82a5acfp-4,0x1.c8bf84c5c1a5dp-4,-0x1.9621a9e70819fp-7,-0x1.9130cc3ccc543p-7,0x1.91217fa634a15p-11,0x1.97c5e5fa17145p-11,0x1.a07b83c484907p-8,0x1.a42a920329abdp-8",
  "20381,1,407,26,45,0x1.7f8p+2,0x1.8p+2,0x1.17ce8809e4cadp+3,0x1.195a47babe744p+3,2,-0x1.9296780c63daep-5,0x1.0bd9b63081295p-5,-0x1.f672840cedb3dp-10,0x1.46c5cb9c1dc63p-9,0x1.c3b9fb568aedfp-4,0x1.c64fb6de2dd84p-4,-0x1.91d4a8bdc3bd7p-7,-0x1.8d04997b80ab8p-7,0x1.8cf4feb856cp-11,0x1.9374f2406b17bp-11,0x1.9e77dc8062212p-8,0x1.a22002e2a7b29p-8"
]

def sourceIndices : List Nat := [89114, 89115, 89116, 89117, 89118, 89119, 89120, 89121, 89122, 89123, 89124, 89125, 89126, 89127, 89128, 89129]

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem parsed_exact :
    lines.map parseRecordTokens = records.map (fun record => some record) := by
  simp only [lines, records, List.map_cons, List.map_nil, parse000, parse001, parse002, parse003, parse004, parse005, parse006, parse007, parse008, parse009, parse010, parse011, parse012, parse013, parse014, parse015]

set_option maxRecDepth 100000 in
theorem rendered_exact :
    lines.map renderRecordTokens = renderedLines := by
  simp only [lines, renderedLines, List.map_cons, List.map_nil,
    render000, render001, render002, render003, render004, render005, render006, render007, render008, render009, render010, render011, render012, render013, render014, render015]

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

theorem link_count : payloadLinks.length = 16 := by
  rfl

set_option maxRecDepth 100000 in
theorem byte_count : recordBytes lines = 5447 := by
  rfl

end BryantVerification.Generated.SelectedPhysicalSourceChunks.N6.Chunk006
