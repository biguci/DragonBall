# Python 3.11+, write_build_status.py, Windows; preserve measured CI outcomes without creating an IPA placeholder.
import argparse
from datetime import datetime
import json
from pathlib import Path
import shutil

ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser(description='Save the measured night-build status to reports and Downloads')
    parser.add_argument('--downloads', type=Path, default=Path.home() / 'Downloads')
    args = parser.parse_args()
    activation = json.loads((ROOT / '.tools/license-probe-diagnostics/unity-activation-ci.json').read_text())
    preflight = json.loads((ROOT / 'reports/ios-preflight.json').read_text())
    reviewed = json.loads((ROOT / 'reports/source-review.json').read_text())
    result = {'recorded_at': datetime.now().astimezone().isoformat(),
              'repository': 'https://github.com/biguci/DragonBall',
              'ipa_created': False, 'ipa_downloaded': False, 'device_tested': False,
              'unity_license_secret_uploaded': True,
              'license_ci_run': 'https://github.com/biguci/DragonBall/actions/runs/50533146498',
              'license_ci_artifact_sha256': 'bd48dc4ddae43d97ad4e1d3b0862e1595d2b57d20223ab81a4ac11d12a08b13a',
              'activation_result': activation,
              'game_ci_run': 'https://github.com/biguci/DragonBall/actions/runs/50532979459',
              'recovery_tool_ci_run': 'https://github.com/biguci/DragonBall/actions/runs/50533255372',
              'restored_classes': reviewed['restored_classes'],
              'preflight': preflight,
              'verified_framework_checks': {'bridge': 21, 'formation_positions': 15, 'geometry_data_fusion': 32},
              'verified_hlsl_entrypoints': 20,
              'remaining_core_types': ['OriginalState', 'OriginalBattle', 'OriginalOnlyNavigation'],
              'limitations': ['Framework checks do not establish Unity/device behavior.',
                              'TimeStamp validation failed is the observed licensing error; its root cause is not established.',
                              'Cpp2IL diagnostic files are incomplete and are excluded from Unity Assets.']}
    (ROOT / 'reports/night-build-status.json').write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding='utf-8')
    target = args.downloads / ('DragonBall-build-status-' + datetime.now().strftime('%Y%m%d-%H%M%S') + '.txt')
    text = f'''CHƯA CÓ IPA ĐỂ TEST
Ghi nhận: {result['recorded_at']}
Repo: {result['repository']}

Đã đưa file license lên GitHub Actions Secret UNITY_LICENSE.
macOS đã cài được Unity Editor thật, nhưng nhập license trả exit 1:
Code 400 — TimeStamp validation failed.
CI: {result['license_ci_run']}

Source hiện có {len(reviewed['restored_classes'])} lớp đã khôi phục, còn {len(preflight['missing_managed_script_classes'])} lớp tham chiếu thiếu.
Resources: 8.771/8.771 đường dẫn; scene đã khôi phục.
Ba lớp chính OriginalState, OriginalBattle, OriginalOnlyNavigation chưa hoàn chỉnh.
Kiểm tra C#/MoonSharp: 21 đạt; vị trí: 15 đạt; hình học/dữ liệu/ghép: 32 đạt.
HLSL: 20 entry point biên dịch đạt. Chưa kiểm tra Unity/Metal/iPhone.
CI source: {result['game_ci_run']}

Chưa có Unity game build, Xcode build hoặc IPA thành công.
Không có file IPA được tải về. File này chỉ là báo cáo kết quả thật.
Chi tiết và điểm tiếp tục: HANDOFF.md và reports/night-build-status.json trong repo.
'''
    with target.open('x', encoding='utf-8-sig') as stream:
        stream.write(text)
    output = ROOT / 'reports/native-recovery/v6'
    output.mkdir(exist_ok=True)
    shutil.copyfile(ROOT / '.local/patched-v6-OriginalState.cs', output / 'OriginalState.diagnostic.cs.txt')
    print(str(target))


if __name__ == '__main__':
    main()
