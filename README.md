# DragonBall — khôi phục project iOS offline

**Repo đã public; đủ Resources và 16 lớp C# đã khôi phục. Còn 38 lớp tham chiếu thiếu; chưa có game build được hoặc IPA.**

APK nguồn: `DRAGONBALL.apk`, 492.466.263 byte, Unity `6000.6.7f1`, IL2CPP metadata `108`.
SHA-256: `9f7f585c19892f271f5a7881ffbe71dc401f242952a719e9a0c93fd506d7fc9c`.

## Source đã khôi phục

- Scene thật: `RecoveredUnity/Assets/Scenes/LLNT_ORIGINAL_CLEAN_V14_1.unity`.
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
  20/20 entry point HLSL biên dịch bằng Windows D3DCompiler; chưa kiểm tra Unity/Metal.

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

- MS .NET Framework C# compiler: biên dịch 16 lớp C# trong các executable kiểm tra thành công.
- Hình học, xoay, tuần tra, thư và ghép nguyên liệu: **54/54** trường hợp đạt.
- `tools/audit_pure_sources.py`: so mã ARM64 của 13 hàm, hai import toán học, sáu literal và 25 hằng task với artifact gốc.
- MoonSharp 2.0.0.0: **21/21 kiểm tra đạt**, gồm công thức và begin/end của kỹ năng.
- Vị trí đội hình: đủ **15 Vector2** và hành vi tạo array mới mỗi lần đều đạt.
- Lua nguyên bản: **263/263** không lỗi cú pháp; kiểm tra công thức runtime bằng Lupa: **9/9** đạt.
- `actionlint v1.7.12`: workflow hợp lệ, exit code `0`.
- `preflight_ios.py`: exit code **2**, đúng với project chưa hoàn tất:
  **38 lớp MonoScript** chưa được khôi phục; **0 đường dẫn Resources còn thiếu**.

Kiểm tra C# là thực thi .NET/MoonSharp độc lập, chưa phải Unity Editor hoặc iPhone.
Vector2 fixture nằm ngoài `Assets` và chỉ mô hình hóa lưu trữ hai float.

## Trạng thái còn chặn game

`OriginalOnlyNavigation` là component khởi động thật, có **1.636 phương thức**;
implementation của nó chưa được khôi phục. `OriginalBattle`, `OriginalState` và các lớp
cần thiết khác cũng chưa đủ. Các lớp dữ liệu và bridge đã khôi phục không thay thế
những hệ thống này.

Cpp2IL tạo được IL phục vụ phân tích nhưng còn lệnh `NoteDecompilerIssue`, kiểu sai và
tham chiếu native chưa giải. Bản vá nâng giới hạn static constructor của
`OriginalOnlyNavigation` từ 30.000 lên 300.000 byte để phân tích hàm dài 66.416 byte.
Đầu ra giải mã chưa đủ đúng để dùng làm gameplay.

`ci/cpp2il-fixes/metadata-slots.patch` bổ sung indirect metadata, address folding,
GC barrier/boxing và static field offset chỉ cho SHA-256 native đã đo. Cpp2IL vá được
build thành công trên Actions. Chạy riêng `OriginalState` xử lý 53 hàm, exit 0, nhưng
ILSpy vẫn có 339 `NoteDecompilerIssue`: con số "100% decompiled" của Cpp2IL không
có nghĩa source hoàn chỉnh. Các DLL phân tích và stub không nằm trong Unity Assets.
`OriginalBattle` còn 2.454 lỗi đánh dấu; `OriginalOnlyNavigation` còn 10.946.
Đầu ra cả ba type được lưu tại `reports/native-recovery/*.diagnostic.cs.txt`.

Chỉ mục metadata dùng tên đầy đủ của type lồng nhau, tránh gộp các lớp compiler-generated:
**793 type / 3.959 method** trong `Assembly-CSharp`. Tất cả địa chỉ native hiện có
ở `reports/native-methods.json`.

## Build qua GitHub Actions

`.github/workflows/ios-offline.yml` có ba job:

1. Windows: biên dịch và chạy bộ kiểm tra C#.
2. Ubuntu: kiểm tra source, scene và Resources còn thiếu; xuất báo cáo trạng thái.
3. macOS: khi hai job trước đạt, cài Unity 6000.6.7f1 + iOS, kích hoạt license,
   xuất Xcode project, chạy `xcodebuild`, đóng gói và kiểm tra IPA unsigned.

Installer dùng Unity CLI **1.4.0**, kiểm tra SHA-256 binary theo manifest chính thức,
changeset Editor **b22767f04f04** và dung lượng đĩa trước khi cài.
Cài Unity Editor thật trên macOS runner đã thành công trong workflow kiểm tra license riêng.
Job build cần secret `UNITY_LICENSE` hợp lệ cho máy build. Hiện source preflight chưa đạt,
repo đã public và workflow đã được push/chạy. Run iOS `50524712125` dừng ở preflight;
chưa chạy Unity/Xcode cho game. Secret `UNITY_LICENSE` đã được cập nhật trực tiếp từ file license Windows, không đưa vào Git.
License cần được Unity cấp qua tài khoản và phương thức kích hoạt được hỗ trợ;
đăng nhập GitHub không tự tạo license Unity.
Unity Personal kích hoạt bằng đăng nhập Hub theo [hướng dẫn Unity](https://docs.unity.com/en-us/hub/manage-license).

[Lượt kiểm tra code đầy đủ mới nhất](https://github.com/biguci/DragonBall/actions/runs/50532979459):
Windows C#/HLSL đạt; preflight còn 40 lớp, nên job build game bị skip.
[Biên dịch công cụ khôi phục C# mới](https://github.com/biguci/DragonBall/actions/runs/50533255372) đạt.
[Kiểm tra license thực trên macOS](https://github.com/biguci/DragonBall/actions/runs/50533146498):
cài Editor đạt; Unity nhập license trả exit 1, `Code 400 — TimeStamp validation failed`.
Chưa có project probe chạy thành công. Đây là lỗi đo được; chưa kết luận nguyên nhân là machine binding.

Artifact IPA, khi build thật thành công, mang tên `DragonBall-offline-unsigned.ipa`;
cần ký trước khi cài lên iPhone. Chưa có artifact này trong repo hoặc trên máy.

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
