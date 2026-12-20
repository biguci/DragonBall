# OriginalState: source đang chờ tích hợp

Đã viết lại toàn bộ 53 member có mã native của lớp gốc, hai lớp con `Count` và
`HeroState`, và giữ đủ 288 field theo metadata. Các file partial ở đây nằm ngoài
Unity Assets vì ba lớp phụ thuộc `OriginalGameData`, `OriginalLimitedPartner15`
và `TTRTSession` chưa có implementation hoàn chỉnh trong runtime.

Đây chưa phải lớp đã được xác minh hoạt động trong game. Không dùng DLL metadata
để thay implementation của ba lớp phụ thuộc khi build game.

## Phạm vi đã kiểm tra

`Verification/check_state_core.ps1` biên dịch source lõi và các DTO đã khôi phục
thật, rồi chạy 219 kiểm tra: bộ đếm, tràn số, vật phẩm, đối tác, trang bị, parser
phần thưởng, theo dõi tiền, migration, khởi tạo và quyền sở hữu từng mảng/list.
Các tình huống dữ liệu cũ thiếu field dùng instance không chạy constructor;
constructor thật được kiểm tra riêng với hai instance mới.

`Verification/check_state_contract.ps1` biên dịch tất cả file State với Unity và
API của DLL metadata. Bước này chỉ xác nhận cú pháp, kiểu và lời gọi API; không
chạy implementation phụ thuộc và không chứng minh gameplay/persistence.

`tools/audit_state_sources.py` đối chiếu tên/kiểu/visibility/static của 288 field,
53 tên member, bảy nhóm literal, đội mặc định lấy trực tiếp từ FieldRva metadata,
nhánh bắt `System.Exception` và prefix log. Hash từng native method và source
được ghi tại `reports/native-recovery/original-state-review.json`.

## Lệnh đã chạy trên Windows

```powershell
./Verification/check_state_core.ps1
./Verification/check_state_contract.ps1 -UnityEditorData E:/DragonBallBuildTools/Unity-6000.6.7f1/Editor/Data
python tools/audit_state_sources.py C:/Users/AdminT/Downloads/DRAGONBALL.apk
```

Cả ba lệnh exit 0. Kiểm tra lõi cũng được nối vào job `verify-managed` của
`ios-offline.yml`. Chưa kiểm tra save round-trip bằng Unity với đủ dependency;
chưa chạy game hoặc build IPA từ các file này.
