# Tham chiếu decompile — không phải source build

`OriginalBattleLua15.cs.txt` là nguyên đầu ra ILSpy từ DLL do Cpp2IL tạo lại.
File chứa các lệnh chưa chuyển được, kiểu dữ liệu sai và tham chiếu native chưa resolve.
Nó được giữ để đối chiếu với `../battle-lua-native-literals.json`, không nằm trong `Assets`.

Chuỗi “100% successfully decompiled” của Cpp2IL chỉ là trạng thái xử lý nội bộ.
Không dùng nó làm tiêu chí code đúng hoặc game chơi được.
