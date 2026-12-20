# Grid và vị trí cuộn

Đã viết lại `BuildGrid`, `KeepScroll113`, năm callback và schema `Layer` từ ARM64.
Source biên dịch theo contract Unity/API gốc; chưa chạy renderer trong game.
Các member còn lại của `OriginalOnlyNavigation` chưa khôi phục nên phần này nằm
ngoài runtime Assets.

Grid tạo slot trước, chỉ render ô gần vùng nhìn thấy, giữ danh sách `views` để
callback cuộn thêm vào, và chỉ phục hồi vị trí khi layout/count/cols không đổi.
Giữ alpha slot `0.004f`, ưu tiên callback `buttons` rồi `pick`, hàng dự phòng trên
và dưới viewport, cùng cách tính chiều cao có khoảng cách sau hàng cuối.

`KeepScroll113` xóa key Unity đã bị hủy khi cache có ít nhất 301 entry; không xóa
key còn sống theo một giới hạn tự đặt. Field cache được đối chiếu với native
static store `0xDE64F0`.

```powershell
./Verification/check_battle_ui_contract.ps1 -UnityEditorData E:/DragonBallBuildTools/Unity-6000.6.7f1/Editor/Data
```

Exit 0. Bốn cảnh báo `Layer` chưa được gán là do các hàm tạo layer còn thiếu.
DLL metadata chỉ phục vụ kiểm tra kiểu; không phải implementation để đưa vào game.
Evidence: `reports/native-recovery/grid-native-evidence.json` và
`delegate-grid-review.json`. Lỗi ILSpy `IndexOutOfRangeException` đã hết sau khi
sửa delegate tail call; 35 diagnostic còn lại trong bản tự dịch không phải source
đã phục hồi. File `.cs` ở đây được viết thủ công từ native, không chứa diagnostic.
