# Tham chiếu decompile — không phải source build

`OriginalBattleLua15.cs.txt` là nguyên đầu ra ILSpy từ DLL do Cpp2IL tạo lại.
File chứa các lệnh chưa chuyển được, kiểu dữ liệu sai và tham chiếu native chưa resolve.
Nó được giữ để đối chiếu với `../battle-lua-native-literals.json`, không nằm trong `Assets`.

Chuỗi “100% successfully decompiled” của Cpp2IL chỉ là trạng thái xử lý nội bộ.
Không dùng nó làm tiêu chí code đúng hoặc game chơi được.

Các file `*.diagnostic.cs.txt` là lượt xử lý riêng từng type bằng bản vá Cpp2IL v3,
sau khi xác nhận hash native. ILSpy trả exit 0 cho cả ba file. Vẫn còn 339 lỗi đánh dấu
trong OriginalState, 2.454 trong OriginalBattle và 10.946 trong OriginalOnlyNavigation.
Chúng có kiểu sai, generic-sharing chưa giải và một số constructor nested là stub do
bộ lọc chẩn đoán. Không copy vào Assets. Số chi tiết và hash ở
`../managed-recovery-progress.json`.

Tái tạo: build workflow `build-recovery-tool.yml`; dùng artifact net472 trên Windows.
Đặt `CPP2IL_RECOVERY_SERIAL=1`, `CPP2IL_RECOVERY_TYPE=OriginalState` (hoặc hai type còn lại),
rồi chạy Cpp2IL với `--output-as dll_il_recovery`. Trên máy RAM hạn chế, cấu hình
`gcServer enabled="false"` trong Cpp2IL.exe.config. Dùng ILSpy `-t <type>` để xuất C#.
Không dùng DLL chẩn đoán làm dependency runtime. Bản patch mới nhất cũng chấp nhận
tên nested dạng `+`; source chẩn đoán v3 được tạo trước sửa bộ lọc này.

`../unresolved-native-thunks.json` đối chiếu 119 target với lệnh ARM64 và relocation ELF.
11 target đã xác nhận là PLT import, gồm `__cxa_begin_catch` và `__cxa_end_catch`.
Xóa lời gọi này không khôi phục được try/catch/finally: CFG/EH của IL2CPP vẫn cần giải.

## Lượt v9 và các member đã review

`../managed-recovery-v9.json` ghi hash và coverage của lượt mới: State203, Battle2260,
Navigation12441 dấu chẩn đoán; Navigation.BuildGrid vẫn ILSpy70. Các bộ đếm này
không đo phần trăm phục hồi vì coverage, dead code và suy luận kiểu thay đổi giữa các lượt.
Ba file `reviewed/OriginalState.Key.cs.txt`, `OriginalState.Current.cs.txt` và
`OriginalState.Save.cs.txt` là member riêng đã qua6/9/6 kiểm tra, không phải toàn bộ class.
Fixtures nằm ngoài Unity Assets.
