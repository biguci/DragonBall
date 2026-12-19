# Yêu cầu và phạm vi

Port DRAGONBALL.apk sang iOS offline để Ele cài thử. Kiểm tra Lua và các hàm C#
được gọi, khôi phục project, đưa source lên https://github.com/biguci/DragonBall.
Ele đã cho phép push source và chỉ rõ repo; không cần hỏi lại quyền push phần source này.
Không đưa APK hoặc các dự án khác ở thư mục cha lên Git.

# Sự thật đã đo

- APK: C:/Users/AdminT/Downloads/DRAGONBALL.apk, 492466263 byte.
- SHA-256: 9f7f585c19892f271f5a7881ffbe71dc401f242952a719e9a0c93fd506d7fc9c.
- Unity 6000.6.7f1; IL2CPP metadata 108; Android ARM64.
- 263 Lua nguyên bản, tổng 3127126 byte. Toàn bộ compile-only bằng Lupa: 0 lỗi.
- 48 TextAsset runtime đã khôi phục, 16854213 byte, tại RecoveredUnity/Assets/Resources.
- 8745 serialized file đã đọc, gồm một file ghép từ ba split; 0 lỗi đọc.
- 192 MonoScript; startup scene Assets/Scenes/LLNT_ORIGINAL_CLEAN_V14_1.unity.
- MonoBehaviour trong level0 trỏ tới globalgamemanagers.assets path ID 9,
  class OriginalOnlyNavigation thuộc Assembly-CSharp.
- Assembly-CSharp metadata: 774 type record, 3883 method record; không phải source implementation.
- Có 62 vị trí singleton binding trong Lua, 61 tên lớp, không thấy lớp cùng tên
  trong metadata. Không suy ra binding động chắc chắn tồn tại hoặc không tồn tại.
- Runtime battle_skill khác Lua nguyên bản: hit floor 60%, không phải 10%.
- OriginalBattleLua15 dùng MoonSharp. 38 chuỗi callback/field được đối chiếu qua ELF
  R_AARCH64_RELATIVE relocation và bảng string literals metadata108.

# Đã làm và kiểm tra

Chạy từ thư mục dragonball-ios-port:

```
python tools/inspect_sources.py C:/Users/AdminT/Downloads/DRAGONBALL.apk
python tools/scan_unity.py C:/Users/AdminT/Downloads/DRAGONBALL.apk
python tools/recover_resources.py C:/Users/AdminT/Downloads/DRAGONBALL.apk
python tools/check_combat_lua.py
python tools/resolve_native_literals.py C:/Users/AdminT/Downloads/DRAGONBALL.apk
```

Các lệnh trên exit code 0. check_combat_lua: 9/9 kiểm tra đạt.
Đây chỉ là fixture Lua, không phải MoonSharp, Unity hoặc iOS test.

Cpp2IL 2022.1.0-development.1772+e57e5d5: dummydll, diffable-cs,
dll_il_recovery đều exit code 0. Log thật tại cpp2il-*.log.
Cpp2IL bỏ phân tích OriginalOnlyNavigation::.cctor dài 66416 byte.
ILSpy Native 11.3.0.10298 đã decompile OriginalBattleLua15 từ IL-recovery DLL,
exit code 0, nhưng output còn sai kiểu và NoteDecompilerIssue.
Mẫu chỉ dùng đối chiếu ở reports/native-recovery/OriginalBattleLua15.cs.txt.
Không coi con số 100% của Cpp2IL là source đã dùng được.

AssetRipper 2.0.0: chạy tools/export_reference.py với APK, exit code 1.
Lỗi thật: Unsupported file generation 23. Không xuất được scene/project.
Server headless đã được dừng trong finally; không có phiên phân tích game đang chạy.

# Git và công cụ điều khiển

Repo đích do Ele cung cấp: https://github.com/biguci/DragonBall.
Git ls-remote không truy cập được: thiếu username/password vì Git CLI chưa có credential;
GH_TOKEN và GITHUB_TOKEN đều không có. GitHub API không xác thực trả HTTP404;
không suy ra repo không tồn tại.
Git Credential Manager github list không liệt kê account.
Chrome có cửa sổ GitHub đang mở, nhưng node_repl và cua_repl đều không khởi tạo được:
failed to write kernel assets: The system cannot find the path specified. (os error 3).
Đã thử reset node_repl rồi khởi tạo lại, vẫn lỗi. Không đọc cookie hoặc lấy token từ Chrome.

# Phần còn thiếu

Chưa khôi phục đúng thân hàm gameplay C#, chưa xuất được scene dưới dạng project,
chưa có Unity Editor/Xcode ở máy này. Chưa build hoặc chạy iOS. Không có IPA.
RecoveredUnity là dữ liệu khôi phục, không phải ứng dụng chơi được; không có script gameplay giả.

Bước tiếp theo có thể kiểm chứng: giải quyết parser serialized version23 hoặc xuất scene
bằng serializer dựa trên type tree thực tế; đối chiếu native code của OriginalOnlyNavigation
và các lớp OriginalBattle/OriginalState, không nhập mã decompile lỗi vào Assets.
Muốn push cần Git CLI có credential hoặc khôi phục được công cụ điều khiển máy.

# Dung lượng

.tools và .local bị Git bỏ qua. AssetRipper đã giải nén 733231702 byte trong
.tools/assetripper/temp. Lệnh xóa cache này bị bộ xét duyệt tự động chặn;
chưa xóa, không được báo là đã dọn. Các archive công cụ tải về cũng vẫn còn.
