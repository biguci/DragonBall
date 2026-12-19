# Yêu cầu đang tiếp tục

Port DRAGONBALL.apk sang iOS offline, khôi phục đầy đủ project rồi build IPA cho Ele test.
Không dừng ở trích xuất dữ liệu. Đưa source lên https://github.com/biguci/DragonBall.
Ele đã cho phép push source. Khi hỏi máy Mac, Ele chỉ định dùng GitHub để cài/build.
Đường build được chọn: GitHub Actions macOS, không yêu cầu Ele có Mac riêng.

# Trạng thái đã kiểm chứng hiện tại

APK C:/Users/AdminT/Downloads/DRAGONBALL.apk, 492466263 byte.
SHA-256 9f7f585c19892f271f5a7881ffbe71dc401f242952a719e9a0c93fd506d7fc9c.
Unity 6000.6.7f1, changeset b22767f04f04 (Unity Releases API đã trả đúng phiên bản).
IL2CPP metadata 108, native Android ARM64.

ĐÃ GIẢI QUYẾT lỗi xuất scene. Không lặp lại kết luận cũ rằng generation23 còn chặn scene.
- tools/normalize_scene.py re-encode bốn serialized file 23 sang22 bằng UnityPy;
  đọc lại và so sánh payload từng object và tất cả external-reference paths.
- python tools/normalize_scene.py <APK> exit0, output .local/normalized-scene22.
- python tools/export_reference.py .local/normalized-scene22 --assetripper .tools/assetripper/AssetRipper.GUI.Free.exe --output .local/scene-export22 exit0.
- AssetRipper xuất đúng một scene, 10 object. Server đã đóng trong finally.
- tools/promote_scene.py <APK> exit0. Scene/settings/packages đã vào RecoveredUnity.

Source thật được khôi phục, không phải stub exporter:
1. OriginalBattleLua15: ctor, properties crit/MP, Formula, Begin/End, callback table MoonSharp.
2. OriginalCombatRules: StageSlots/PvpPlayerSlots/PvpEnemySlots từ ARM64 + rodata.
3-8. OriginalLayout, OriginalNode, OriginalMailAttachment14, OriginalSummon141,
     PetOwn15, RuneLv15. Constructor được so khớp từng lệnh native.
     star của PetOwn15 và lv của RuneLv15 phải khởi tạo1; stub exporter đã làm mất điều này.

MoonSharp assembly thực 2.0.0.0 từ NuGet MoonSharp2.0.0/net40-client, có license.
Không dùng metadata DLL làm dependency runtime. uGUI core package2.6.0 được xác nhận
bằng Unity-Technologies/uGUI branch6000.6, rồi thêm vào package manifest.

# Kiểm tra đã chạy

./Verification/run_checks.ps1 exit0:
- Microsoft .NET Framework csc.exe biên dịch source khôi phục trong hai executable kiểm tra.
- MoonSharp thật: 21/21 check đạt, gồm công thức, MP, flags, gián đoạn/end kỹ năng.
- 15 Vector2 slot khớp native và fresh-array behavior đạt.
- Vector2 fixture chỉ có trong Verification, ngoài Assets.
- Đã tách test slot khỏi test MoonSharp để không kích hoạt Unity loader giả trong runtime kiểm tra.

python tools/inspect_sources.py <APK> exit0: 263 Lua compile-only, 0 lỗi.
python tools/check_combat_lua.py exit0: 9/9 fixture Lua đạt.
Chỉ mục managed đã sửa khóa type có namespace/nested owner, không gộp các <>c:
793 TypeDef và3959 MethodDef thật, không phải số774/3883 của bản index trước.
reports/native-methods.json chứa3959 địa chỉ native từ Cpp2IL AddressAttribute.
Công cụ index tạo bằng Cpp2IL --use-processor attributeinjector; log cpp2il-addresses.log.

.tools/actionlint/actionlint.exe -no-color .github/workflows/ios-offline.yml exit0, actionlint1.7.12.
Python source mới đã compile() kiểm tra cú pháp. Không có Unity Editor compilation hoặc iOS execution.

python tools/preflight_ios.py exit2 (lỗi đúng):
- scene_present=true;
- 46 lớp MonoScript tham chiếu còn thiếu;
- 8723 đường dẫn Resources còn thiếu;
- gameplay body restoration chưa hoàn tất.
Không đổi ready flag để đi qua gate. Không tạo ứng dụng camera trống và gọi là game.

# C# còn thiếu thật

OriginalOnlyNavigation là component khởi động của scene, script guid8e26a2326dbad96286467ead552fd161.
Nó có1636 phương thức, chưa khôi phục implementation. OriginalBattle vàOriginalState cũng chưa đủ.
Cpp2IL IL-recovery còn NoteDecompilerIssue, kiểu sai và mất tham chiếu native;
OriginalOnlyNavigation::.cctor dài66416 byte bị bỏ qua.
Không copy các .cs rỗng trong .local/scene-export22/ExportedProject/Assets/Scripts vào Assets.
Các .cs.txt decompile chỉ là evidence.

Đã tìm tên source/project liên quan trong workspace và Downloads: không tìm thấy project gốc.
rg workspace có4 lỗi access denied trong dependency dirs của project khác; không được tuyên bố
đã quét toàn bộ máy. Web search hai tên exact OriginalOnlyNavigation/LLNT_ORIGINAL_CLEAN_V14_1 không có kết quả.

# GitHub Actions và quyền truy cập

.github/workflows/ios-offline.yml:
- windows-latest chạy các check C#;
- ubuntu-latest chạy source preflight;
- macos-15 chỉ chạy khi source sẵn sàng, cài Unity+iOS, activate license, exportXcode,
  xcodebuild physical iPhone unsigned, ci/package_ipa.py kiểm tra Mach-O và UnityFramework rồi zipIPA.
Installer ci/install_unity_macos.py dùng UnityCLI1.4.0 official checksum, fixed Editor/changeset.
Cần secret UNITY_LICENSE hợp lệ cho host build. Chưa truy cập được repo để biết secret có tồn tại không.
Cú pháp UnityCLI đã đọc từ binary thật. Trên Windows, thử crossOS dry-run trả2
CROSS_OS_INSTALL_UNSUPPORTED dù help ghi dry-run hỗ trợ. Không coi đó là cài macOS thành công.
ci/install_unity_macos.py --plan exit0 chỉ in config; chưa cài Editor.
Workflow chưa push/chạy; chưa có Xcode build và IPA.

Origin https://github.com/biguci/DragonBall.git, local branch codex/ios-offline-recovery.
Git CLI không có credential, GH_TOKEN/GITHUB_TOKEN không có. GCM github list không có account.
ls-remote với URL thường và usernamebiguci đều lỗi thiếu credentials khi tắt prompt.
GitHub API unauthenticated trả404; không kết luận repo không tồn tại.
Node_repl/CUA lỗi kernel assets os error3; reset node_repl rồi thử lại vẫn lỗi.
Phiên GCM device login trước không xuất code, đã dừng đúng PID của phiên do agent tạo.
Không đọc cookie/token Chrome. Ele đã mở Chrome/GitHub nhưng công cụ điều khiển chưa dùng được.

# Dung lượng và artifact

APK, IPA, .tools, .local không vào Git. Source bundle ở .local/dragonball-ios-recovery.bundle;
chỉ coi hash/commit trong .local/publication.json là hiện tại sau lần cập nhật cuối.
Cache .tools/assetripper/temp733231702 byte từ lần giải nén APK cũ vẫn còn:
lệnh xóa đã bị automatic approval review chặn ở lượt trước. Không báo đã dọn và không lách lệnh chặn.

# Điểm tiếp tục

Cần tiếp tục khôi phục implementation của46 lớp và Resources còn thiếu, đặc biệt
OriginalOnlyNavigation/OriginalBattle/OriginalState. Native address index, raw decompile và
source runtime Lua/data đã sẵn. Để kiểm tra bằng Unity và build theo đường GitHub được Ele chọn,
cần có xác thực GitHub cho repo và license build hợp lệ; không yêu cầu lại máy Mac riêng.
