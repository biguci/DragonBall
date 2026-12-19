# DragonBall — khôi phục từ APK để port iOS offline

**Trạng thái: đã khôi phục dữ liệu và đối chiếu cầu nối Lua; chưa có project gameplay build được hoặc IPA.**

APK nguồn: `DRAGONBALL.apk`, 492.466.263 byte.
SHA-256: `9f7f585c19892f271f5a7881ffbe71dc401f242952a719e9a0c93fd506d7fc9c`.
Unity: `6000.6.7f1`; IL2CPP metadata: `108`; native: Android ARM64.

## Phần đã xác nhận

- `recovered-lua/`: 263 file Lua nguyên bản được trích xuất trước đó, tổng 3.127.126 byte.
- `RecoveredUnity/Assets/Resources/`: 48 TextAsset runtime, 16.854.213 byte,
  khôi phục theo đường dẫn ResourceManager, có hash từng file.
- `reports/managed-api.json`: 774 bản ghi type, 3.883 bản ghi method trong `Assembly-CSharp`;
  đây là metadata, không phải phần thân hàm đã khôi phục.
- Đã đọc 8.745 serialized file, gồm một file ghép từ ba `.split`;
  không có lỗi đọc trong lần quét. Có 192 MonoScript.
- Scene gốc: `Assets/Scenes/LLNT_ORIGINAL_CLEAN_V14_1.unity`.
  Component khởi động trỏ tới MonoScript `OriginalOnlyNavigation` tại path ID 9.
- Native có tham chiếu tới `OriginalBattleLua15` và các hàm Lua tính damage,
  hồi MP, begin/shooting/end của kỹ năng. Đã giải 38 tham chiếu chuỗi tĩnh từ ELF relocation + metadata.

## Phân biệt Lua nguyên bản và Lua runtime

`g.lua` có 62 vị trí đăng ký singleton, tương ứng 61 tên lớp. Không có tên lớp
singleton nào trong metadata `Assembly-CSharp`; điều này **không chứng minh**
chúng không được cung cấp dưới dạng Lua Table hoặc qua binding động.

TextAsset runtime `originalcombatlua/battle_skill` khác file trong `LLNTOriginal`:
nhánh tính hit rate có ngưỡng tối thiểu **60%**, còn file nguyên bản là **10%**.
Không thay bản runtime bằng file cũ khi port.

`OriginalBattleLua15` dùng MoonSharp. Các tên callback tìm được gồm:
`battle_formula_pk_C2L`, `battle_getAttackCritRatio_C2L`,
`battle_getAttackMpValue_C2L`, `battle_useSkillBegin_C2L`,
`battle_useSkillShooting_C2L`, `battle_useSkillEnd_C2L`.

## Các bước đã chạy

```powershell
python -m pip install --target .tools/python -r requirements.txt
python tools/inspect_sources.py C:/path/to/DRAGONBALL.apk
python tools/scan_unity.py C:/path/to/DRAGONBALL.apk
python tools/recover_resources.py C:/path/to/DRAGONBALL.apk
python tools/check_combat_lua.py
python tools/resolve_native_literals.py C:/path/to/DRAGONBALL.apk
```

Các lệnh kiểm tra và khôi phục trên đã chạy thành công, exit code `0`.
Kiểm tra cú pháp: 263/263 Lua không lỗi; chạy tách biệt: 9/9 kiểm tra công thức đạt.
Runtime kiểm tra là Lupa/Lua 5.5, **không phải** MoonSharp hoặc iPhone.

`inspect_sources.py` cần metadata DLL tạo bởi Cpp2IL, mặc định tại
`.local/metadata-dlls/Assembly-CSharp.dll`. DLL này không có trong Git.

Cpp2IL đã dùng: `2022.1.0-development.1772+e57e5d5`, commit
`e57e5d5f1ccf7e59ee8e6ef90c4d267a2ab84d5b`.
Lấy từ [Cpp2IL](https://github.com/SamboyCoding/Cpp2IL), bản Windows native của nhánh development.

```powershell
.tools/cpp2il/Cpp2IL.exe --game-path C:/path/to/DRAGONBALL.apk --output-as dummydll --output-to .local/metadata-dlls
.tools/cpp2il/Cpp2IL.exe --game-path C:/path/to/DRAGONBALL.apk --output-as dll_il_recovery --output-to .local/il-recovery
```

Lệnh thứ hai chỉ tạo đầu ra phục vụ phân tích. Không đưa DLL đó vào Unity làm gameplay.

## Phần đang chặn bản iOS

1. **Phần thân C# chưa khôi phục đúng.** Cpp2IL báo 6.483/6.483 phương thức
   được xử lý nhưng bỏ phân tích static constructor `OriginalOnlyNavigation::.cctor`
   dài 66.416 byte. Mã decompile còn các lệnh `NoteDecompilerIssue`, phép toán
   trên object và giá trị `0` thay cho tham chiếu native. Kết quả không thể dùng
   làm source build. Mẫu tham chiếu giữ riêng tại `reports/native-recovery/`.
2. **Xuất scene/project bị lỗi parser.** AssetRipper 2.0.0 báo
   `Unsupported file generation 23` khi đọc APK. Quá trình không tạo được scene Unity.
   `tools/export_reference.py` trả exit code `1` và dừng server sau thất bại.
   Công cụ này là bước thử nghiệm có ghi rõ lỗi, không phải bộ chuyển đổi đã hoạt động cho APK này.
3. **Chưa có môi trường iOS build.** Máy hiện tại không có Unity Editor và Xcode.
   Chưa biên dịch C#, chưa tạo Xcode project, chưa ký IPA, chưa kiểm tra trên iPhone.

Git bỏ qua APK, IPA, cache, công cụ tải về và dữ liệu native giải nén.
Không tự động đưa các dự án khác trong thư mục cha lên repo.

## Tệp bằng chứng

- `reports/summary.json`, `lua-bindings.json`, `lua-calls.json`, `lua-syntax.json`.
- `reports/unity-objects.json`, `resource-map.json`, `recovered-resources.json`.
- `reports/battle-lua-native-literals.json`, `combat-lua-checks.json`.
- `cpp2il-*.log`: đầu ra thật của các lần chạy; thành công của công cụ không chứng minh source dùng được.
- `HANDOFF.md`: điểm tiếp tục và các lệnh đã kiểm tra.
