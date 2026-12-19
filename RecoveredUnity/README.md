# Dữ liệu Unity đã khôi phục — chưa phải game chạy được

Editor gốc: **6000.6.7f1**, đọc từ `globalgamemanagers` trong APK.

`Assets/Resources` chứa 48 TextAsset khôi phục theo đúng `ResourceManager.m_Container`:
47 bảng dữ liệu và bản runtime của `originalcombatlua/battle_skill`.
Mỗi file có đường dẫn gốc và SHA-256 trong `../reports/recovered-resources.json`.

Thư mục này **chưa có scene thực thi và phần C# gameplay được khôi phục**.
Không có script giả thay thế `OriginalOnlyNavigation` và không có IPA để cài.
Scene gốc là `Assets/Scenes/LLNT_ORIGINAL_CLEAN_V14_1.unity`;
component khởi động là `OriginalOnlyNavigation`, được xác nhận từ liên kết MonoBehaviour → MonoScript.

Không chép DLL metadata hoặc mã tham chiếu trong `reports/native-recovery` vào `Assets`:
chúng không phải implementation có thể dùng để chạy game.

Khôi phục lại 48 TextAsset trực tiếp từ APK, từ thư mục gốc repo:

```powershell
python tools/recover_resources.py C:/path/to/DRAGONBALL.apk
```

`--all-text` khôi phục thêm TextAsset của layout, Spine và hiệu ứng. Nó không
khôi phục texture, audio, scene hoặc thân hàm C#; các phần này còn phải xử lý riêng.
