# DragonBall — khôi phục project iOS offline

**Chưa có IPA DragonBall chơi được. Project có 18 lớp đã có implementation, còn 36 lớp tham chiếu thiếu. Unity đã tải được đủ Resources; đường Windows → Mac → IPA đã kiểm chứng bằng project thử riêng.**

APK nguồn: `DRAGONBALL.apk`, 492.466.263 byte, Unity `6000.6.7f1`, IL2CPP metadata `108`.
SHA-256: `9f7f585c19892f271f5a7881ffbe71dc401f242952a719e9a0c93fd506d7fc9c`.

## Source đã khôi phục

- Scene thật: `RecoveredUnity/Assets/Scenes/LLNT_ORIGINAL_CLEAN_V14_1.unity`.
- `OriginalBuildProfile14`: đọc/cached JSON cấu hình, defaults đã so với getter và constructor ARM64.
- `TTRTRes`: provider iOS offline giữ API công khai, đọc Resources đã đóng gói; không tải bản vá mạng.
- `OriginalBattleLua15`: cầu nối MoonSharp, công thức, hồi MP và vòng đời kỹ năng.
- `OriginalCombatRules`: ba mảng vị trí đội hình, đọc trực tiếp từ native.
- `OriginalLayout`, `OriginalNode`, `OriginalMailAttachment14`, `OriginalSummon141`,
  `PetOwn15`, `RuneLv15`: khai báo dữ liệu và constructor đã đối chiếu native.
- `OriginalCombatGeometry`, `OriginalCocosTransform`: vùng tác động, góc xoay và phản chiếu từ ARM64.
- `OriginalCombatRoles13`: xác định đánh xa, tầm đánh và vị trí xuất hiện theo ARM64.
- `OriginalUiLayout142`: pivot, tỉ lệ hình và kích thước/vị trí danh sách lịch sử.
- `OriginalFusionRules14`: kiểm tra đủ năm nguyên liệu, cùng phẩm chất và số lượng khả dụng.
- `PatrolTask15`, `OriginalMail14`, `OriginalTasks12`: dữ liệu tuần tra, thư và 25 hằng task.
- MoonSharp DLL thật **2.0.0.0**, cùng phiên bản assembly quan sát trong APK.
- 48 TextAsset runtime, 16.854.213 byte, giữ byte gốc; 263 Lua nguyên bản được giữ riêng.
- Project có đủ 8.771/8.771 đường dẫn Resources từ 8.777 serialized file; container phiên bản 23
  được chuyển sang 22 sau khi so sánh payload, type ID và external-reference paths.
- Ba shader UI được dựng lại từ các variant GLES gốc, không dùng shader rỗng của exporter.
  Cả ba đã qua Unity iOS/Metal với 20 chương trình unique trong project kiểm tra.
  HLSL riêng cũng đạt 20/20 entry point bằng Windows D3DCompiler; chưa kiểm tra hình render iPhone.

Các script gameplay rỗng do AssetRipper sinh ra không được đưa vào project.
`reports/native-recovery/*.cs.txt` chỉ là tham chiếu decompile lỗi, không phải source build.

## Đã sửa lỗi xuất scene

AssetRipper 2.0.0 không đọc được serialized-file generation 23. `tools/normalize_scene.py`
đọc bốn file bằng UnityPy rồi ghi lại metadata container generation 22. Công cụ đọc lại
và so sánh **toàn bộ payload object và đường dẫn external reference**, không đổi engine version
hoặc dữ liệu gameplay. Sau chuyển đổi, AssetRipper xuất thành công scene gồm 10 object.

```powershell
python tools/normalize_scene.py C:/path/to/DRAGONBALL.apk
python tools/export_reference.py .local/normalized-scene22 --assetripper .tools/assetripper/AssetRipper.GUI.Free.exe --output .local/scene-export22
python tools/promote_scene.py C:/path/to/DRAGONBALL.apk
```

Ba lệnh trên đã chạy thành công, exit code `0`. Output của bước normalize/export phải
là thư mục mới hoặc rỗng; công cụ không thay thế một project đã sửa.
`promote_scene.py` chỉ đưa scene/settings và sáu lớp có constructor đã kiểm tra vào project.

## Kiểm tra đã chạy

```powershell
./Verification/run_checks.ps1
python tools/inspect_sources.py C:/path/to/DRAGONBALL.apk
python tools/check_combat_lua.py
.tools/actionlint/actionlint.exe -no-color .github/workflows/ios-offline.yml
python tools/preflight_ios.py
```

- .NET Framework: 16 lớp không phụ thuộc API Unity được biên dịch trong các executable kiểm tra.
- MoonSharp: **21/21**; đội hình: **15 Vector2** và array mới; dữ liệu/toán/hình học: **54/54** đạt.
- Đối chiếu APK: **15 hàm native**, hai import toán, sáu literal và 25 hằng task.
- Unity `6000.6.7f1` thật: **18 lớp runtime** và Editor script biên dịch được; provider offline và build profile đã kiểm tra bằng dữ liệu thật.
- Unity tải được **8.771/8.771 Resources**, không sprite nào thiếu texture, không ghi nhận lỗi asset. Audit trả **2** vì scene thiếu script khởi động, không phải vì lỗi C# hoặc asset.
- `OriginalState.Key`: 6 kiểm tra; `Current`: 9 kiểm tra; `Save`: 6 kiểm tra. Đây là thân hàm/getter thực đã decompile, được biên dịch trong fixtures riêng. Các cộng tác viên như `Load`/`PlayerPrefs` là test double; chưa khôi phục toàn bộ `OriginalState`.
- Ba shader thật đã biên dịch cho **iOS/Metal**; báo cáo `reports/windows-metal-capability.json`.
- Lua: **263/263** không lỗi cú pháp; công thức Lupa: **9/9** đạt.
- `actionlint v1.7.12`: workflow hợp lệ.
- `preflight_ios.py`: exit **2**, còn **36 lớp MonoScript** và toàn bộ gameplay chưa review đủ.

`reports/unity-project-audit.json` ghi kết quả project thật, khác với project chỉ kiểm tra toolchain.
Chưa chạy gameplay hoặc kiểm tra trên iPhone.

## Trạng thái còn chặn game

`OriginalOnlyNavigation` là component khởi động thật, có **1.636 phương thức**;
implementation của nó chưa được khôi phục. `OriginalBattle`, `OriginalState` và các lớp
cần thiết khác cũng chưa đủ. Các lớp dữ liệu và bridge đã khôi phục không thay thế
những hệ thống này.

Cpp2IL còn generic sharing, stack aggregate, EH và lệnh native chưa chuyển đúng. Bản vá
được giới hạn theo SHA-256 binary đo được. Phiên bản v9 xử lý cả nested methods:
`OriginalState` còn 203 `NoteDecompilerIssue`, `OriginalBattle` 2.260 và
`OriginalOnlyNavigation` 12.441. Đây là số đánh dấu chẩn đoán, không phải số lỗi compiler
hoặc phần trăm gameplay hoàn tất. ILSpy vẫn trả **70** ở `OriginalOnlyNavigation.BuildGrid`.
DLL phân tích không được dùng làm dependency runtime.

Đã sửa shared string-slot loads, ARM64 return buffer, generic reference refinement,
no-return exception helpers, các entry RET đã kiểm chứng, FABS và lỗi SSA xóa khởi tạo
local được lấy địa chỉ. Getter `OriginalState.Current` hết cast chuỗi thành bool;
`Save` dùng đúng giá trị `DateTime.Now` thay vì `default(DateTime)`.
Các phần đã review ở `reports/native-recovery/reviewed/`; bản chẩn đoán đầy đủ ở `v9/`.

Chỉ mục metadata dùng tên đầy đủ của type lồng nhau, tránh gộp các lớp compiler-generated:
**793 type / 3.959 method** trong `Assembly-CSharp`. Tất cả địa chỉ native hiện có
ở `reports/native-methods.json`.

## Build qua GitHub Actions

License hiện tại hoạt động trên Windows. Nhập cùng file trên macOS qua Editor hoặc CLI
vẫn bị Unity từ chối `Code 400: TimeStamp validation failed`; đồng hồ khớp máy chủ
trong một giây. Không sửa file license hoặc đồng hồ. Kết quả được lưu trong
`reports/unity-license-macos-cli.json`.

Đã kiểm chứng đường build không cần chuyển license:

1. Unity Windows `6000.6.7f1` + iOS xuất Xcode bằng license đang hoạt động trên máy.
2. `.github/workflows/build-xcode-export.yml` tải Xcode export theo asset ID và SHA-256.
3. Mac chạy `xcodebuild`, kiểm tra Mach-O/iPhoneOS/UnityFramework và đóng gói IPA unsigned.

[Run kiểm tra toolchain thành công](https://github.com/biguci/DragonBall/actions/runs/50572330057)
đã tạo `CapabilityOnly-NOT-DragonBall-unsigned.ipa` từ scene camera riêng, **không phải game**.
File đó không đưa vào Downloads. `reports/xcode-capability-ci.json` ghi rõ scope và hash.
Ba shader thật được kiểm tra riêng sau đó bằng Unity/Metal.

Khi source game hoàn chỉnh, chạy `tools/preflight_ios.py` trước khi gọi
`BuildIos.Perform` trên Windows. `tools/publish_xcode_export.py` đóng gói bản xuất
thành draft release input và tự dispatch workflow Mac; công cụ từ chối publish bản
`restored-game` khi preflight hoặc source review chưa đạt. Workflow cần `contents:write`
để đọc draft release asset theo quyền GitHub; checkout không lưu credential.

Tuyến cũ `.github/workflows/ios-offline.yml` vẫn kiểm tra C#/HLSL và readiness trước
khi build bằng Unity trên Mac (tuyến này cần license Mac phù hợp).
[Run source mới nhất](https://github.com/biguci/DragonBall/actions/runs/50573472170):
C#/HLSL đạt, preflight còn36 lớp, build game bị skip.
[Build công cụ mới nhất](https://github.com/biguci/DragonBall/actions/runs/50572826378) đạt.

Chưa có `DragonBall-offline-unsigned.ipa`. IPA unsigned thật, khi có, vẫn cần ký để cài
lên iPhone; hiện chưa có kiểm tra gameplay trên thiết bị.

Nguồn API/công cụ: [Unity CLI](https://docs.unity.com/en-us/unity-cli/use-unity-cli),
[Editor install commands](https://docs.unity.com/en-us/unity-cli/reference/editor-project-commands),
[Unity Releases API](https://docs.unity.com/en-us/oas-release/1.0.0).

## Bằng chứng và tái tạo dữ liệu

`requirements.txt` chứa các dependency phân tích. Cpp2IL đã dùng:
`2022.1.0-development.1772+e57e5d5`, commit `e57e5d5f1ccf7e59ee8e6ef90c4d267a2ab84d5b`.
ILSpy: `11.3.0.10298`; AssetRipper: `2.0.0`.

```powershell
python -m pip install --target .tools/python -r requirements.txt
.tools/cpp2il/Cpp2IL.exe --game-path C:/path/to/DRAGONBALL.apk --output-as dummydll --output-to .local/metadata-dlls
.tools/cpp2il/Cpp2IL.exe --game-path C:/path/to/DRAGONBALL.apk --use-processor attributeinjector --output-as dummydll --output-to .local/addressed-dlls
python tools/index_native_methods.py
python tools/scan_unity.py C:/path/to/DRAGONBALL.apk
python tools/recover_resources.py C:/path/to/DRAGONBALL.apk
python tools/resolve_native_literals.py C:/path/to/DRAGONBALL.apk
```

`reports/` lưu hash tài nguyên, ánh xạ callback, normalization, source review và preflight.
`THIRD_PARTY.md` ghi dependency MoonSharp. APK, IPA, công cụ và cache không nằm trong Git.
