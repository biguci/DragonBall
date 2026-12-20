# Phần Battle đã viết lại

`OriginalBattle.State.cs` phục hồi 14 member native: accessor phase/failure và
kết quả, nhận diện PvP, điều kiện input/kỹ năng/đơn vị còn sống, cộng thời gian,
kiểm tra tầm đánh. `OriginalBattle.Unit.cs` giữ schema Unit và toàn bộ giá trị
constructor đối chiếu với native `0xE502B4`.

Đây là partial source đang chờ tích hợp, không phải toàn bộ Battle. Constructor
đầy đủ của Battle, vòng cập nhật, sát thương, kỹ năng, animation và FX chưa hoàn
chỉnh; chỉ hai initializer phục vụ phần đã viết được giữ ở đây.

Source biên dịch theo API metadata và Unity, exit 0, bằng
`Verification/check_battle_ui_contract.ps1`; chưa thực thi gameplay. Không dùng
DLL metadata để thay runtime dependency.

Riêng `OriginalBattleSettlement` đã khôi phục trọn lớp và có trong runtime Assets.
24 kiểm tra lifecycle đạt trên .NET và Unity Editor 6000.6.7f1 thật, process exit 0.
Điều này chưa chứng minh trận đấu của game chạy được.
