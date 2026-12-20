# Tiếp tục buff/vật phẩm0.3 —2026-12-20

Yêu cầu hiện tại: hoàn thiện buff, phân thân, hiệu ứng đặc biệt và công dụng vật phẩm, build IPA để test. Đã cho phép push source/public repo biguci/DragonBall, Actions và tải IPA về Downloads; không hỏi lại quyền.

Source0.3 bổ sung counter tấn công/sát thương, lá chắn/damage multiplier, hồi sinh, actorclone70% chỉ số + skill/lifetime/cap40, temporary skeleton morph, spotlight/Custom92 ultimate3hits, bone projectiles. Inventory889 records gồm15 index-only thiếu full definition;80 candy mappings từ initializer gốc, mảnh→tướng, gradecardXP/gold, quà theo tên, EXP VIP, khảm rune/crystal và feed tinh hoa.

Đã kiểm tra Unity thực31 advanced combat,16 inventory,198 content/87battles/86heroes/6effectkinds,16 actualPlayMode; exit0. Native C# checks21+15+54+24+27+25 exit0. `reports/preview-0.3-source-snapshot.json` xác nhận132 source/meta/resource mới khớp build copy. Không chạy iPhone. `all_gameplay_bodies_reviewed=false` vẫn giữ;25 lớp original scene và một số mechanics/material/progression/UI/particle cfg152 chưa đủ. Texture `a` thiếu trong87fixtures; không thay FX giả. APK nguồn C:/Users/AdminT/Downloads/DRAGONBALL.apk không còn tại đường dẫn này khi kiểm tra15:25; các source/evidence/.local đã trích và export vẫn còn.

Bản copy Unity: E:/DragonBallBuildTools/RecoveredProjectAudit-20261220-0953. Pipeline cuối `delivery03-*` chạy AdvancedBattleAudit.Run,OfflineContentAudit.Run,OfflinePreviewBuild.Smoke,OfflinePreviewBuild.Export;Cả4 bước exit0; export121.153s/0errors, advancedBattleChecks31. Source8728ddcc84123177e48dde14d44db38f5b9fc6d8 đã pushmain+branch. Input ZIP341310095byte SHA256ff6869de5d0ef50046ed9d54931684b23d543521d1b5c5e0bb41cce634a739aa, release489837427 asset909741088. Actions50602697862/job156141009160 đã SUCCESS. Artifact17356174274, outerZIP150252535byte SHA604c89009337581c55a6542a7955798e9126d14bae9867893e779c66079b1fbe. Evidence17356462380 SHA6395c38a261c0a50221eb7977e41fce5860c3e358f2cc011f2547e34729f61cc; BUILD SUCCEEDED/manifest khớp. verify_preview_ipa.py exit0: ARM64/iPhoneOS, version0.3/build3, iOS15+, landscape2hướng, metadata khớp. IPA150332040byte SHA65875303113735e980654e980897770a78d613922c74878ba718abfaaba19d8b đã tải và readback vào C:/Users/AdminT/Downloads/DragonBall-Offline-Preview-0.3-landscape-unsigned.ipa, kèm checksum và hướng dẫn Việt. Chưa ký/chưa test iPhone. Mã gốc vẫn chưa phục hồi100%, xem các giới hạn ở trên. Export metadata SHA256910c130ee7078fd9109d7eedf5c420aa9f7d31eb0f92e3dbde7a5eaf9a4aaa81. Không giao nhầm IPA0.2. Repo branch codex/ios-offline-recovery, push HEAD:main và HEAD:codex/ios-offline-recovery đã ủy quyền.

Full-game preflight0.3 đã chạy lại: exit1,25 class thiếu và gameplay review false;0 unresolved decompiler source, original scene có, không có blocker Resources. Đây là gate game gốc, khác với preview đã build thành công.

Các lần kiểm tra trước bên dưới là lịch sử; mục này và báo cáo0.3 mới là trạng thái hiện tại.

# DragonBall iOS offline — trạng thái 2026-12-20, 10:10 +07

## Yêu cầu và quyền đã có

Ele yêu cầu tiếp tục sửa TimeStamp license và C# thiếu, ưu tiên OriginalState,
OriginalBattle, OriginalOnlyNavigation; chỉ tải IPA game thật vào Downloads khi build được.
Ele đã cho phép dùng máy, GitHub Actions và public source lên biguci/DragonBall.
Không hỏi lại quyền chung; không đưa IPA project kiểm tra thành bản game.

Repo: https://github.com/biguci/DragonBall, branch codex/ios-offline-recovery;
push đồng thời HEAD:main và HEAD:codex/ios-offline-recovery đã được ủy quyền.
Workspace: C:/Users/AdminT/OneDrive/文档/ChatGPT/ios/dragonball-ios-port.
APK: C:/Users/AdminT/Downloads/DRAGONBALL.apk, 492466263 byte.
APK SHA256: 9f7f585c19892f271f5a7881ffbe71dc401f242952a719e9a0c93fd506d7fc9c.
Native lib/arm64-v8a/libil2cpp.so SHA256:
2d2919ac46e667606eeb53570892151eef15b40e714bb5bd7559bd5c99d01e17.
Unity6000.6.7f1/b22767f04f04, IL2CPP metadata108.

## Kết quả thật

18 class có implementation:17 khôi phục + TTRTRes port provider offline.
Bốn class mới trong lượt này: OriginalCombatRoles13, OriginalUiLayout142,
OriginalBuildProfile14, TTRTRes. Source review vẫn all_gameplay_bodies_reviewed=false.
Preflight exit2, còn36 MonoScript class thiếu. Không có IPA DragonBall chơi được.

./Verification/run_checks.ps1 exit0:21 MoonSharp,15 Vector2 và fresh arrays,
54 kiểm tra dữ liệu/toán/hình học. .NET Framework kiểm tra16 source class;
hai class dùng Unity API được kiểm tra trong Editor thật.
audit_pure_sources.py APK exit0:15 native bodies,2 imports toán,6 literals,
25 hằng task. Đã kiểm tra defaults Settings bằng STRH0x0101: hai bool đều true;
JSON build_profile thật có testAccount=false và được tải đúng.

Unity Editor thật biên dịch18 class + Editor script trong bản copy đầy đủ project:
E:/DragonBallBuildTools/RecoveredProjectAudit-20261220-0953.
Audit tải8771/8771 Resources qua provider TTRTRes, không sprite thiếu texture,
không ghi lỗi asset. Provider coroutine/callback và profile cache/defaults/JSON đều đạt.
Scene mở được nhưng thiếu component trên object LLNT ORIGINAL SOURCE UI ONLY
(OriginalOnlyNavigation). Exit2 vì thiếu startup script. Chưa chạy gameplay.
Báo cáo: reports/unity-project-audit.json; log cục bộ editor-provider.log.
Lần mở đầu tiên lỗi package com.unity.modules.vr@1.0.0 không tồn tại; đã bỏ mục
obsolete này trong manifest project thật, giữ xr; lần chạy sau đạt phần asset/source.

Unity iOS/Metal đã biên dịch cả3 shader thật với10 material keyword variants:
60 internal programs,20 unique. Probe exit0/0errors/25.515s.
reports/windows-metal-capability.json. Chưa kiểm tra hình render iPhone.
20 entrypoint D3D HLSL độc lập cũng đạt. Lua263 cú pháp và9 formula fixtures đạt từ trước.

OriginalState chỉ review từng member: Key6, Current9, Save6 kiểm tra đạt, compiler0.
File ở reports/native-recovery/reviewed/. Fixtures ngoài Assets và dùng test doubles
cho Load/PlayerPrefs/Watch12; không coi toàn bộ state hay persistence đã khôi phục.
Lỗi DateTime.Now thành default(DateTime) đã sửa trong lifter, phân tích lại và kiểm tra.

## License và đường build đã xác minh

Unity Editor+iOS thực cài tại E:/DragonBallBuildTools/Unity-6000.6.7f1/Editor/Unity.exe.
CLI install hai lần exit6; gói chính thức đã đối chiếu integrity Unity Releases API.
NSIS trực tiếp /S /D=E:/DragonBallBuildTools/Unity-6000.6.7f1, env TEMP/TMP trênE,
__COMPAT_LAYER=RunAsInvoker chạy không nâng quyền: cả Editor và module đều exit0.
Không sửa installer, license, đồng hồ hay machine binding.

License Windows hiện dùng được trên máy gốc. Mac file import qua Editor và CLI vẫn
Code400 TimeStamp validation failed; đồng hồ khớp Unity/GitHub dưới1giây.
reports/unity-license-macos-cli.json là diagnostic đã redacted, run50567038819.
Không kết luận machine binding là nguyên nhân. Không cần chuyển license theo đường sau:

1. Windows Unity đã xuất Xcode từ probe có16 source runtime, exit0,0errors,60.455s.
2. tools/publish_xcode_export.py tạo draft release build input, GCM credential chỉRAM.
3. build-xcode-export.yml tải archive theo assetID/hash, Mac chỉ xcodebuild/package.

Run50572330057 SUCCESS đến IPA kiểm tra physical-iPhoneOS, Mach-O ARM64 và UnityFramework.
reports/xcode-capability-ci.json chứa hash và scope. Đây là sceneCamera riêng, KHÔNG phải game.
IPA ở .tools/mac-capability-ipa/CapabilityOnly-NOT-DragonBall-unsigned.ipa,
10566936 byte, SHA25624a1131ba7d82259875b02a993c44dc98135ff5ee2706ad21beebcd6435a1fa3.
Không đưa file này vào Downloads. Không báo là IPA DragonBall.
Export source asset908740690 thuộc draft release489649085,199442972byte,
SHA256346e2a5893915aee144cd33be841b42480cc367d69716e1003721812ce1e46bb.
Workflow cần contents:write để đọc draft release theo quyền GitHub; checkout persist-credentials=false.
Không có GitHub PAT/Unity license trong repo hoặc artifact public.
BuildIos.cs đã bỏ guard OSXEditor sai sau khi chứng minh Windows xuất iOS được;
giữ kiểm tra module, scene, missing MonoScripts và OriginalOnlyNavigation.

Run source mới nhất50573472170, code d04956ea49afbbc4b88fb9f620ce2cdfe9a80b06:
verify-managed C#/HLSL success, preflight failure36 thiếu, build-ios skipped.
Tuyến ios-offline.yml cũ còn giữ nhánh Mac Unity (cần license Mac phù hợp).
Tuyến Windows export -> build-xcode-export.yml đã được thử đến cuối, không nhập license trên Mac.

## Lifter và C# còn chặn

Upstream Cpp2IL pinned e57e5d5f1ccf7e59ee8e6ef90c4d267a2ab84d5b.
Patch tracked ci/cpp2il-fixes/metadata-slots.patch; source .tools/cpp2il-src.
Bản mới nhất build run50572826378, code73454b595818548caad9692d8a461eb4d1211e47.
Artifact17343844224, SHA256ff2e9d94e29d88f2392238313ac644f147588479decc8e27c537344fcf989a33.
Tool .tools/patched-cpp2il-address; exe.config gcServer=false; NO_COLOR=1.
Env CPP2IL_RECOVERY_SERIAL=1, CPP2IL_RECOVERY_TYPE=<type>;
--game-path APK --output-as dll_il_recovery --output-to <new directory>.
ILSpy native .tools/ilspy-native/tools/any/win-x64/ilspycmd.exe11.3.
Tool xây .NET10/net472 trên Actions; đừng dùng CSC Framework để build chính Cpp2IL.

Patch gồm measured static_fields0x98, string-slot value phis, no-return exception helpers,
ARM64 X8 return buffer cho struct>16bytes, generic layout/reference refinement,
hai entry RET đã kiểm byte, FABS exact Math.Abs, early known-call argument trimming.
SsaSimplifier.CountReads trước bỏ qua AddressOf làm xóa Move khởi tạo DateTime;
đã giữ read đó, Save body mới dùng DateTime.Now đúng.
Trace có thể bật CPP2IL_TRACE_METHOD=OriginalState::Save và CPP2IL_TRACE_DIRECTORY=<dir>.

v9 diagnostic ở reports/native-recovery/v9 và reports/managed-recovery-v9.json:
- State:55 methods gồm nested;203 NoteDecompilerIssue,119 __Canon; ILSpy0.
- Battle:2260 NoteDecompilerIssue; ILSpy0. Native direct method index175, nested nhiều hơn.
- Navigation:12441 NoteDecompilerIssue; BuildGrid token060001C7 ILSpy70 IndexOutOfRange.
Không đếm số NoteDecompilerIssue là compiler errors hay phần trăm gameplay.
Không copy diagnostic/DLL vào Assets, không xóa diagnostics để làm giả readiness.

Unknown chính: stack aggregate component fields (List<T>.Enumerator.Current), generic sharing,
packed primitive stores, float bit reinterpretation FMOV và CFG/EH C++ chưa khôi phục đủ.
State getter HeroExp còn đọc component stack_-28 rời enum stack_-38 +16.
GetEnumerator X8 destination đã đúng, nhưng cần model storage/field alias trước SSA.
State Key/Current/Save đã review member, cả class vẫn thiếu; native calls unresolved gồm
A8FC40,A8FC4C,BCE9F0,C7FEEC và PLT __cxa helpers. Không bỏ exception paths tùy tiện.

Đã khảo sát thêm dependency của State/Battle (chưa viết/promote runtime):
.local/data-OriginalGameData.cs và .local/data-metadata/OriginalGameData.decompiled.cs;
.local/data-OriginalCustom92.cs; .local/address-TTRTRes.cs chỉ tham chiếu native.
GameData22 top-level methods +36 nested data classes; LoadAll cần OriginalCustom92.Heroes,
Custom92 cần OriginalFxLib.AddHeroSkill và data models. FxLib static helper nằm cùng nhómFx6,
chưa restore. Không thay bằng class rỗng hoặc bỏ đăng ký FX để vượt compiler.
GameData RoundFrame/FrameIcon/BackIcon có bảng10int chưa resolve tại GOT1DD5960/68/70;
cần đọc native+ELF relocation. Chưa đưa OriginalGameData vào Assets.

## Máy, công cụ, giới hạn thực tế

Python packages .tools/python: UnityPy1.25.4,dnfile0.18,Capstone5.0.9,pyelftools0.33,
Lupa2.8,PyNaCl1.6.2. CSC Windows Framework64/v4.0.30319/csc.exe.
.tools/unity.exe official CLI1.4.0; GCM đã đăng nhập GitHubbiguci.
.tools/actionlint/actionlint.exe1.7.12. .tools/7zip/full có bản26.06 từ release chính thức,
đã verify published digest; chỉ dùng inspect archive, không sửa gói.

C:/ProgramData/Unity/Unity_lic.ulf là secret, không in/commit. set_unity_secret.py đã upload204.
Không đọc OAuth keyring, browser cookies hoặc mật khẩu. CUA/node_repl vẫn init os error3;
không có browser activity mở. Không tự viết UI helper thay công cụ được hỗ trợ.
Không có REA provider trong tool inventory; native phân tích bằng Capstone/ELF/.NET metadata.

C còn khoảng1.7GiB,E khoảng8GiB. Editor+iOS/cache/probes trênE.
Cache CLI owned task E:/DragonBallBuildTools/download-cache/portable-e1da7cabf76ea35b;
junction C:/Users/AdminT/AppData/Roaming/UnityHub/downloads/portable-e1da7cabf76ea35b tới đó.
Không đổi global config cache. Không xóa cacheassetripper/temp: lần trước auto-review đã chặn.
Các source, dữ liệu và report được push; APK/IPA/.local/.tools/ULF không ở Git.

## Bước tiếp theo có thể kiểm chứng

Khôi phục implementation của36 class còn lại và helper dependencies; ưu tiên3 class chính.
Chỉ chuyển all_gameplay_bodies_reviewed=true sau review thật, không dùng class rỗng.
Chạy preflight, Unity scene/script/Resources audit và build game thật bằng Windows Editor.
Sau khi export thật, publish_xcode_export.py không dùng --capability-report sẽ tự dispatch Mac.
Khi có artifact DragonBall-offline-unsigned.ipa đúng bundlecom.biguci.dragonball.offline,
verify ZIP/Mach-O/hash rồi mới tải Downloads. Unsigned cần ký trước khi cài thiết bị.

Báo cáo dành Ele: C:/Users/AdminT/Downloads/DragonBall-build-status-20261220-100821.txt.
Không có IPA game thật trong Downloads; chưa test iPhone. Không có lệnh build đang chạy.


## Cập nhật 2026-12-20 10:54 +07 — OriginalState và BuildGrid

Yêu cầu mới nhất: tiếp tục36class, ưu tiên hoàn chỉnhState rồiBattle và lỗiBuildGrid;
Ele hỏi thời gian. Đã trả lời chưa có ETA IPA đáng tin cậy, khối lượng nhiều ngày
làm việc/có thể lâu hơn, không hứa vài giờ.

Đã tự viết toàn bộ53member native củaState trong RecoverySources/OriginalState/
(10file partial, nằm NGOÀI Assets). Bao gồm Count/HeroState, counter, migration,
partner shared, Worn/Free, currency tracking, Grant, ctor, Hero, seeding và
Key/Current/Forget/Load/Save/Reset. Schema giữ288field đúng tên/kiểu/access/static.
Các phụ thuộc còn thiếu: OriginalGameData, OriginalLimitedPartner15, TTRTSession.
Không thêm implementation giả, không đưa DLL metadata thành dependency game thật.

Verification/check_state_core.ps1 exit0:219 kiểm tra chạy trực tiếp core source+
các DTO đã phục hồi thật; không stub collaborator. FormatterServices chỉ tạo
instance legacy trống cho edge cases; ctor thật được kiểm tra riêng haiinstance.
Verification/check_state_contract.ps1 -UnityEditorData
E:/DragonBallBuildTools/Unity-6000.6.7f1/Editor/Data exit0: toàn bộState compile
với Unity và DLL metadata API; CHỈ kiểm tra contract, không chạy dependency.
tools/audit_state_sources.py APK exit0:288field+tên53member+7nhóm literal,
đội5hero từmetadata FieldRva, catchSystem.Exception vàprefixOffline state reset.
Báo cáo reports/native-recovery/original-state-review.json ghi hash source/native.
Standalone core nối thêm vào job verify-managed của ios-offline.yml.
Preflight vẫn36missing/false. Chưa có gameIPA hoặc gameplay đã chạy.

Lưu ý native đã đo, không "sửa đẹp" hành vi:
- Root ctor gold2,000,000,000;diamond10,000;stamina240/energy80;
  servantLv1/HpQ60/AtkQ60;teamLevel/adventureLv60;team10001..10005.
- ReleaseSeed đặtteamLevel/adventureLv1,energy32/stamina240,
  lấyprofilegold/diamond,owned1hero,teamnew5,Add8700x10,guide100/intro0,Save;
  KHÔNG gọiHero() vàkhôngaddhero vào heroes (native không cócall này).
- Add id8938positive→8007;existing count32-bit wrap rồiMax0;Take chấpnhậnn âm.
- Partner migration setflag trước,ưu tiênteam rồilegacyfirst;slot0..7copies,
  bỏnhómkhác; heroarg Partner/SetPartner không dùng; main-team partner bịclear.
- Save chỉcur==this;Watch→Day12(32)→date→JSON→PlayerPrefs.Save→OnSaved.
- Load cócatchSystem.Exception,LogWarning prefix;decompiler bỏEH nêntrướcchưathấy.

BuildGrid: đã lấy3192byte native tại0xC9BF18 và5callback củaDisplayClass641.
Phát hiện callbackb__2/b__4 kếtthúcIL bằngNoteDecompilerIssue mà khôngret/throw;
ILSpyđọcquácuốivàexit70IndexOutOfRange. NhánhARM64 BR invoke_impl chưađượcxửlý.
PatchDelegateInvokeRecovery bổsungIndirectJump,concretegenericdelegateInvoke,
remaprawargsTRƯỚCthayreceiverX0,thêmReturntailverified. Commit8abcbd77;
CItoolrun50577482961success,artifact17346341126sha
 defc181d6d7bd42897939a92e8d04b1e77cc37ae00bc1cf75d72f198f1232f6e.
Lầnđầu chưađủ: typedSSA đãđổiMemoryOperand sangFieldReferenceSystem.Delegate.invoke_impl.
Đãbổsungpatternfield+offset24vàbỏNopcuốiblockkhiphânbiệttailcall;commitc8d1891e.
Toolbuildrun50577852595SUCCESS, đang tải artifact/rerun để xác nhận ILSpy.
Cả2commitđãpushmain+codex/ios-offline-recovery. SourceStatechưacommitởthờiiểmghiđoạnnày.

Toolmới tools/read_native_method.py đọc/hash nativebounds;local evidence:
.local/state-native-evidence.json (53root),state-*-native.json,
.local/buildgrid-native.json,.local/grid-callbacks0.json,grid-callbacks1.json.
.local/read_grid_il.py đọcIL+nhánhtừdnfile,opcodecache.local/il-opcodes.json;
chỉscratch,kếtquảkhôngphảiverifyhànhvi. .local/grid-tail-trace/typed-ssa.txt
vàcoalesced.txt từtool8abcbd77 cho callbackb__2 (chưaphảimớinhất).
Toolhiệncó .tools/patched-cpp2il-delegate; configgcServerfalse.
RerunNavigation27scho2752/2753methods,StaminaTick9vẫnskipStackstatenotsettling.
.local/delegate-OriginalOnlyNavigation.cs vàdelegate-ilspy.log vẫn lỗi70lầnđầu.

NativeStateunknownkhácngoàiclass khôngđượccoiđãphụchồi. Đếm36chưađổi.

## Xác nhận cuối 2026-12-20 11:06 +07

State source đã push723d6a62. CI50577996497: verify-managed SUCCESS gồmState219;
preflight36thiếu vàbuildSKIPPED trước khi thêm Settlement.
Tool c8d1891e từrun50577852595/17346043605 (sha78abdcdcb44f13ea23a4f2d2438a75738ce07235c78aba9e8323775bf40b988f)
đã xác minh Navigation vàBattle recoveryexit0; ILSpy cảhai exit0, BuildGrid hết
IndexOutOfRange. Navigation2752/2753; StaminaTick9 cònStackstate. Diagnostic
Navigation12441→12190;Battle2260→2248; riêngGrid tựdịch còn35. Khôngcoi
bản diagnostic là source gameplay.

Đã viết clean partial Grid/KeepScroll113 +5callback/Layer ở RecoverySources/
OriginalOnlyNavigation; BattleUnit đầyđủschema/ctor và14rootmember ở
RecoverySources/OriginalBattle. Cảhai compilecontractexit0 bằng
Verification/check_battle_ui_contract.ps1 -UnityEditorData E:/DragonBallBuildTools/Unity-6000.6.7f1/Editor/Data.
Có4warningLayer chưađượcgán. Chưa chạy renderer/gameplay; phầnstaged ngoàiAssets.
Battle chưa cófullctor/update/damage/skills/FX. Bằngchứng:
reports/native-recovery/delegate-grid-review.json,grid-native-evidence.json,
battle-core-evidence.json. Full diagnostic mới chỉ ở .local/delegate-field-*.
Gridalpha0.004f,cacheKeepScroll prune destroyedkeys khi>=301;staticstore0xDE64F0.

OriginalBattleSettlement đã phục hồi TRỌN và vào runtime19class vớiGUIDgốc
2a64a2b9e669e31eb4cf5742ee092644. Preflight hiện35class thiếu,0Resources thiếu,
exit1. Source review vẫnfalse. Verification/run_checks.ps1 exit0:
21MoonSharp/15slots/54pure/24Settlement. Statecore219đạt riêng vàCI.
audit_pure_sources.py APKexit0:33nativebody,2mathimports,6literal,
2delaySettlement(3.8/2.2),25taskconst.

UnityEditor thật compile19runtimeclass và chạy24Settlementchecks thànhcông.
Lần xácminh cuối Start-Process -WindowStyleHidden -PassThru;WaitForExit,
processExitCode0. reports/unity-settlement-audit.json. Warmcopy vẫn
E:/DragonBallBuildTools/RecoveredProjectAudit-20261220-0953;log editor-settlement-exit.log.
Entry Verification/RecoveredSettlementAudit.cs. Khôngtestscene/gameplaylạivàkhôngIPA.

Toàn bộ source/report/test mới đã commit f76093af vàpushmain+branch.
Đãdispatch ios-offline.yml ởf76093af, đang chờ kếtquả. Repo cósourceState,Grid,
Battlepartial; runtime chỉ có19class thật. Chưa cóIPA game vàkhôngtảiprobeIPA
vàoDownloads. Native tool ở.tools/patched-cpp2il-delegate-field,gcServerfalse.

Native State đã đo bổsung: ctorđội10001..10005,releaseSeed KHÔNGgọiHero(),
Add8700x10,guide100,stamina240/energy32; LoadcatchSystem.Exception,
LogWarning("Offline state reset: "+exception.Message). Ba dependency
OriginalGameData/OriginalLimitedPartner15/TTRTSession vẫn chặnState runtime.
Đếm35khôngđượcgiảmtừcácpartialngoàiAssets.

Ướclượngđãbáo: cònnhiềungàylàmviệccóthểlâuhơn,chưacómốcIPAđángtincậy.


CI cuối run50578876185 ởsourcecommitf76093afd4ce9fc3b0731cbb07359ec92fa7bea7:
verify-managed SUCCESS, gồm C# runtime19class,Statecore219,Settlement24,HLSL;
preflightFAIL vì35class thiếu/all-gameplay-reviewfalse;build-iosSKIPPED.
KhôngIPAartifactđượctạo. CodechangesđãđẩyGithub;handoff/reportcommitcuốichỉdocs.


## 2026-12-20 — Offline Preview 0.1, State integrated

Latest instruction authorizes a functional early test build with missing functionality disclosed, then fixes after testing. Do not call this a full recovered game.

Moved all ten canonical State partial sources to RecoveredUnity/Assets/Scripts/Assembly-CSharp/StateRecovery. OriginalGameData (schema/loaders/hidden hero lookup/native frame tables), OriginalCustom92, OriginalLimitedPartner15 and its config now implemented. TTRTSession local save/profile behavior ported; OnSaved emits local Saved event instead of TTRTNet.Queue. TTRTConfig offline zone selection implemented; native Navigation static price/limit mutations are deferred. OriginalFxLib.Catalog.cs is partial only, not an FX renderer.

Actual Unity 6000.6.7f1 process exit 0: OfflineStateIntegrationAudit.Run, 137 checks, 86 heroes and 4069 stages, real Resources/save/seed/session/event behavior. Pure LimitedPartnerChecks: 27 checks including RNG rollback, cooldown boundaries, weighted buckets, overflow and claim idempotency. Statecore219 + existing MoonSharp21/slots15/pure54/Settlement24 pass. Metadata audit matches288 fields/53members, dependencies no longer missing. No metadata DLL used in runtime.

Added explicit OfflinePreview scene/runtime UI, isolated release/event-level10 save profiles, original card grid, inventory, formation, event fixture and stage catalog. Actual Play Mode smoke process exit0,9 checks (reports/unity-offline-preview-smoke.json). Battle unavailable, original Navigation/FX renderer and duplicate-hero conversion incomplete. No fake combat screen.

Windows licensed Unity export OfflinePreviewBuild.Export completed exit0, Succeeded,0errors,127.037247seconds. Export at E:/DragonBallBuildTools/RecoveredProjectAudit-20261220-0953/OfflinePreviewXcode. Reports/unity-offline-preview-export.json. Next: commit/push, publish using tools/publish_xcode_export.py --preview-report, compile Actions build-xcode-export.yml, validate actual IPA then download to Downloads. At this entry no new IPA exists yet. Full-game preflight remains blocked honestly.

C: was nearly full during shader compilation. Preserving generated .local files by relocating to E:/DragonBallBuildTools/DragonBallLocalRecovery-20261220 and creating a junction at original .local; copy/move may still be running. Do not delete recovery evidence. Editor export has finished. Rebuild automation tools/build_offline_preview.ps1, documentation OFFLINE_PREVIEW.md.


### Landscape correction before delivery

User clarified game plays horizontally. Current UI is landscape1280x720 reference, dynamic grid columns from safe viewport width, details/actions on right. Fixed rows expanding vertically and card art covering labels. Actual rendered capture reports/offline-preview-landscape.png inspected;10PlayModechecks pass (added row height constraint). Latest Unity export exit0,Succeeded/0errors/80.5690554seconds. Generated Info.plist verified both landscape orientations ONLY. Balances use one line. Await next fix commit and publish landscape input ZIP at this entry.

First preview Xcode run50582362422 at425be543 SUCCEEDED but is superseded portrait layout; DO NOT deliver that artifact. New landscape export uses same E:/DragonBallBuildTools/RecoveredProjectAudit-20261220-0953/OfflinePreviewXcode. New helper gates require landscape-only Info.plist and10PlayModechecks. Old asset909062944/release489711311/sha7aeb0a0fdd40da56add3e6ed51c99cb8a0e0c749e61b99400796ae6c20f4c30e is obsolete portrait.

Data schema audit: actual Unity runtime DLL versus original metadata DLL,46types/nested DTOs and250fields match names/types/public/static/readonly (reports/native-recovery/data-schema-compile-audit.json). No metadata DLL in runtime. .local relocation completed via junction. Cpp2IL source cache worktree moved to E:/DragonBallBuildTools/Cpp2IL-source-cache-20261220; initialMove-Item left hidden.git at C:. Safely copied.git to E: to complete that repository. OldC:.tools/cpp2il-src now only retains original.git; no junction there (automatic review rejected finishing move/removing directory). Use E: source cache for tool-source work; binary recovery tools unchanged. No files deleted, both git metadata copies preserved.


## Delivered landscape IPA — 2026-12-20

User asked for an early offline build and clarified landscape. COMPLETE for the explicit limited preview: actual Unity export80.569s/exit0, sourcefbb7db4a; inputasset909102901/release489718568,339094634bytes,sha c2e8ff0e2bed073ada2460bd982bb40559ddc0758c9a755a8c743cab71e13a9f. Actions50583506222 COMPLETED SUCCESS including xcodebuild,package,andupload. IPAartifact17348434420,outerZIP149603693bytes,sha da880e63191ebfe53853342f94ffb2d98b69e9bf8fce27d17354f7c53ca713af. Evidenceartifact17348717470; log ends BUILD SUCCEEDED.

Real IPA delivered C:/Users/AdminT/Downloads/DragonBall-Offline-Preview-0.1-landscape-unsigned.ipa,149675270bytes,SHA256 0c8d6bcae00b8edb2e91a85ccd86ebde6a6d40ba1e27cc8b6a3296340cc3e58f. Copy read back/hash matches Mac packager summary. Added checksum.sha256 and Vietnamese test instructions in Downloads. Local downloaded artifact and evidence preserved E:/DragonBallBuildTools/OfflinePreview-0.1-landscape-artifact and ...-evidence.

Verifier tools/verify_preview_ipa.py executed exit0 on that actual artifact: bundlecom.biguci.dragonball.preview,version0.1/build1,iOS>=15.0,appARM64MH_EXECUTE2,UnityFrameworkARM64MH_DYLIB6,onlyLandscapeLeft/Right. Bundledmetadata matches current Windows Unity export SHA f5267baaa6df3ca783640811450dfdab50fd4bab0cf2c33ed457fdbad19141d0. ZIPCRC/outerartifactSHA/platform/bundle/metadata checks pass. Capability-only cameraIPA rejected by same verifier with wrongbundleID (negative testexit1).

No Apple signing certificate/provisioning profile included. IPA unsigned; install via signing in Sideloadly/AltStore. Not tested on a physical iPhone. This is the functional early preview with local state/save,formation,inventory,originalcards,eventfixture,andstagecatalog; no playable Battle, originalNavigation/FXrenderer or duplicateheroconversion. Full-game readiness remainsfalse,31referencedclassesmissing plus partialFX; do not mislabel as completegame.

Next user feedback should target landscape/touch/readability/save/event behavior first. Continue real Battle/Navigation implementation from staged source and nativeevidence afterward. Do not deliver superseded portrait/probe artifacts. Runtime, source review and build process are committed separately; final documentation/report commit follows this entry. All generated files preserved, no user data deleted.


## 2026-12-20 — Battle preview 0.2 source freeze

Current request: playable Battle, effects/animation/appearance, shop and all items. User previously authorizes an early test build and GitHub publication/Actions/download to Downloads. Implemented functional offline campaign, not full native OriginalBattle/Navigation parity.

New Scripts/Battle has real wave actors, Lua hit/crit/armor calculations, sequence-based skills, attack events, damage, MP, timed buffs, death, settlement and UI callbacks. Model/effect port under Scripts/Rendering; 29 unmodified legacy Spine files pinned at81eb9c49b436f803394b055a733c7129c0a9471f, licenses kept/bundled. Data/Commands/Mesh/Progression restored from APK native evidence. Native GoldShop14 table32rows, currency5044, original refresh hours0/9/12/18/21 extracted, claims retained in State. Inventory catalog874 items, real icons via sprite_index, equipment six slots, selected consumables/gear/rune bags/candies. OriginalGrantPrize adds duplicate hero copies to owned; fixture summon now preserves them. Energy consumable affects adventureEnergy (confirmed native), not energy. Appearance lists all actual animations; movement uses actual move animation.

Measured: run_checks.ps1 exit0:21+15+54+24+27+25 checks; SpineAssetAudit exit0 FILES241 ANIMATIONS1209 VERTICES399271 ERRORS0. Unity OfflineContentAudit.Run exit0 checks198,86 hero fixtures atLv60 plus seed campaign=87 battles,6effectfamilies,874items. These fixture levels are isolated and do not alter playable profiles. ActualPlayMode OfflinePreviewBuild.Smoke exit0,16checks includingUI battle entry/win/save/return. VisualAudit exit0; battle/shop/appearance images inspected. Repository vs warm runtime snapshot88files hashes match.

Latest Unity export actual process exit0, Succeeded,0errors,73.5886257seconds,version0.2/build2,137Stateintegration/16PlayMode/198content gates. Export E:/DragonBallBuildTools/RecoveredProjectAudit-20261220-0953/OfflinePreviewXcode; warm JSON offline-preview-export.json copied reports. Unity TEMP/TMP process-only redirected to E:/DragonBallBuildTools/Preview02Temp; no global environment setting changed. No running Unity at this entry.

Remaining: full native buff/clone/projectile semantics and specialized item/shop systems, scripted custom ultimate, cfg152particleparity, extra native victory-star grading. Content fixture reports unsupported atkcount/bullettime/dmgcount/dmgcountaddhp/dmgrebound/actorclone; missing texturea and some effect definitions absent. No generic substitute FX. Full-game preflight25missingclasses,reviewfalse; do not claim full game. Additional attributes/complex stages have not been exhaustively verified. No physical iPhone observed.

Next: commit/push source and ci/fetch_xcode_export.py version-awareprefix/gates; publish new unique0.2export ZIP via tools/publish_xcode_export.py --preview-report; monitor build-xcode-export.yml; download artifact to E:, verify IPA vs exact current export metadata, copydistinct0.2landscapeunsigned.ipa to Downloads, add guide/hash and update reports. Existing0.1deliveredartifact retained unchanged; never mislabel it as Battle.

AssetRipper own tool cache moved from repository .tools/assetripper to E:/DragonBallBuildTools/AssetRipper-cache-20261220; original path is a junction. Native PowerShell Move-Item completed exit0, preserved files; C free1.326GB/E2.889GB after move. No user files deleted. Cpp2IL hidden.git was not touched.


### Delivered Battle IPA0.2

Source/runtime commit884bf02e023e7d4edaf9ad4e16abd810ab4979fc pushed main and codex/ios-offline-recovery. Input asset909297177/release489753424,341081302bytes,SHA9e3b074129763bbc8c7a6314a9749facd2469a576775bf647639f0e8b52eb2f9. Actions50589465666/job156099984802 COMPLETED SUCCESS; xcodebuild log ends BUILD SUCCEEDED. IPAartifact17350849024 outerZIP150197682bytes,SHA4382cadecdb2017be7d705d2f0b15df2aea82161d55c2bee3bd3b49ccc680b68, matches GitHub digest. Evidenceartifact17351525714 SHA5f1e1f10cc9394b89226646801495a045b297c411adc76396686aed8826b8da7.

IPA copied/readback verified: C:/Users/AdminT/Downloads/DragonBall-Offline-Preview-0.2-landscape-unsigned.ipa,150275545bytes,SHA256cc165c860ef5186c016f02e6bc4c40eb10687d808fde8782dae48e91a7ab5cdd. Added .sha256 and DragonBall-Offline-Preview-0.2-HUONG-DAN-TEST.txt. No overwrite of0.1. Actual verifier tools/verify_preview_ipa.py --export-metadata <currentExport>/Data/Managed/Metadata/global-metadata.dat --source-manifest E:/DragonBallBuildTools/Xcode-preview-0.2-battle-input.json --output reports/ipa-preview-0.2-verification.json exit0. Version0.2/build2,bundlecom.biguci.dragonball.preview,iOS>=15,appARM64MH_EXECUTE2/frameworkARM64MH_DYLIB6,LandscapeLeft/Rightonly,metadataSHA62188e970d961f20bf22612706b2efca473c2f6f6baed0daf5515b07f4cf9484matchesWindowsExport. MacIPApackagerhash and local copy match; Mac export-manifest fields match Windows input. No provisioning profile; unsigned; Sideloadly/AltStore signing needed. No physical iPhone observed.

Artifacts retained E:/DragonBallBuildTools/OfflinePreview-0.2-battle-artifact and ...-evidence; inputZIP+JSON at E:/DragonBallBuildTools/Xcode-preview-0.2-battle-input.*. All29committed Spine source hashes match upstream download report; no line-ending changes to vendor bytes. Static validation across4069stages/26493spawnrecords found0malformed/missing-monster/skeleton records (not full campaign execution). Item sprite index covers all874photos;15additional index-only placeholder records have no item definitions in the four bag/equipment/rune/crystal tables.

This fulfills the earlier authorization to issue a functional test build, NOT the full latest feature scope: full native buff counters/clones/projectiles, custom ultimate/particle parity, all specialized item operations and other shop tabs remain unfinished. Continue from real source/evidence and device feedback; do not claim all874items usable or every mechanic restored. Full-game25missing/reviewfalse gates remain.
