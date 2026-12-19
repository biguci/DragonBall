# DragonBall — khôi phục project iOS offline

**Đã xuất scene và khôi phục tám lớp C#; chưa có game build được hoặc IPA.**

APK nguồn: `DRAGONBALL.apk`, 492.466.263 byte, Unity `6000.6.7f1`, IL2CPP metadata `108`.
SHA-256: `9f7f585c19892f271f5a7881ffbe71dc401f242952a719e9a0c93fd506d7fc9c`.

## Source đã khôi phục

- Scene thật: `RecoveredUnity/Assets/Scenes/LLNT_ORIGINAL_CLEAN_V14_1.unity`.
- `OriginalBattleLua15`: cầu nối MoonSharp, công thức, hồi MP và vòng đời kỹ năng.
- `OriginalCombatRules`: ba mảng vị trí đội hình, đọc trực tiếp từ native.
- `OriginalLayout`, `OriginalNode`, `OriginalMailAttachment14`, `OriginalSummon141`,
  `PetOwn15`, `RuneLv15`: khai báo dữ liệu và constructor đã đối chiếu native.
- MoonSharp DLL thật **2.0.0.0**, cùng phiên bản assembly quan sát trong APK.
- 48 TextAsset runtime, 16.854.213 byte; 263 Lua nguyên bản được giữ riêng.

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

- MS .NET Framework C# compiler: biên dịch tám lớp C# trong bộ kiểm tra riêng thành công.
- MoonSharp 2.0.0.0: **21/21 kiểm tra đạt**, gồm công thức và begin/end của kỹ năng.
- Vị trí đội hình: đủ **15 Vector2** và hành vi tạo array mới mỗi lần đều đạt.
- Lua nguyên bản: **263/263** không lỗi cú pháp; kiểm tra công thức runtime bằng Lupa: **9/9** đạt.
- `actionlint v1.7.12`: workflow hợp lệ, exit code `0`.
- `preflight_ios.py`: exit code **2**, đúng với project chưa hoàn tất:
  **46 lớp MonoScript** và **8.723 đường dẫn Resources** còn thiếu.

Kiểm tra C# là thực thi .NET/MoonSharp độc lập, chưa phải Unity Editor hoặc iPhone.
Vector2 fixture nằm ngoài `Assets` và chỉ mô hình hóa lưu trữ hai float.

## Trạng thái còn chặn game

`OriginalOnlyNavigation` là component khởi động thật, có **1.636 phương thức**;
implementation của nó chưa được khôi phục. `OriginalBattle`, `OriginalState` và các lớp
cần thiết khác cũng chưa đủ. Các lớp dữ liệu và bridge đã khôi phục không thay thế
những hệ thống này.

Cpp2IL tạo được IL phục vụ phân tích nhưng còn lệnh `NoteDecompilerIssue`, kiểu sai và
tham chiếu native chưa giải; static constructor của `OriginalOnlyNavigation` dài
66.416 byte bị công cụ bỏ qua. Mã đó không được dùng làm gameplay.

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
Cú pháp CLI đã kiểm tra bằng executable thật; **chưa thực hiện cài Editor trên macOS**.
Job build cần secret `UNITY_LICENSE` hợp lệ cho máy build. Hiện source preflight chưa đạt,
và Git CLI chưa xác thực với repo nên workflow chưa được push hoặc chạy.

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
