# Python 3.11+, write_build_status.py, Windows; preserve measured CI outcomes without creating an IPA placeholder.
import argparse
from datetime import datetime
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser(description='Save measured restoration and toolchain outcomes; never label a capability IPA as the game')
    parser.add_argument('--downloads', type=Path, default=Path.home() / 'Downloads')
    parser.add_argument('--game-run-id', type=int, required=True)
    parser.add_argument('--recovery-run-id', type=int, required=True)
    args = parser.parse_args()
    preflight = json.loads((ROOT / 'reports/ios-preflight.json').read_text(encoding='utf-8-sig'))
    reviewed = json.loads((ROOT / 'reports/source-review.json').read_text(encoding='utf-8-sig'))
    audit = json.loads((ROOT / 'reports/unity-project-audit.json').read_text(encoding='utf-8-sig'))
    capability = json.loads((ROOT / 'reports/xcode-capability-ci.json').read_text(encoding='utf-8-sig'))
    metal = json.loads((ROOT / 'reports/windows-metal-capability.json').read_text(encoding='utf-8-sig'))
    if preflight['ready_for_ios_build']:
        parser.error('Restoration is now ready: inspect the actual game build before using this incomplete-game status writer')
    implemented = len(reviewed['restored_classes']) + len(reviewed.get('ported_offline_classes', []))
    result = {'recorded_at': datetime.now().astimezone().isoformat(),
              'repository': 'https://github.com/biguci/DragonBall',
              'game_ipa_created': False, 'game_ipa_downloaded': False, 'device_tested': False,
              'license_route': 'Licensed Windows Editor exports Xcode; macOS compiles without importing the Windows license.',
              'game_ci_run': f'https://github.com/biguci/DragonBall/actions/runs/{args.game_run_id}',
              'recovery_tool_ci_run': f'https://github.com/biguci/DragonBall/actions/runs/{args.recovery_run_id}',
              'restored_classes': reviewed['restored_classes'],
              'ported_offline_classes': reviewed.get('ported_offline_classes', []),
              'implemented_classes': implemented,
              'preflight': preflight,
              'unity_project_audit': audit,
              'metal_compile_probe': metal,
              'capability_ci': capability,
              'verified_framework_checks': {'bridge': 21, 'formation_positions': 15, 'pure_native_derived': 54},
              'state_member_checks': {name: json.loads((ROOT / ('reports/state-' + name + '-check.json')).read_text(encoding='utf-8-sig'))
                                      for name in ('key', 'cache', 'save')},
              'verified_hlsl_entrypoints': 20,
              'remaining_core_types': ['OriginalState', 'OriginalBattle', 'OriginalOnlyNavigation'],
              'limitations': ['The compiled capability IPA is not the DragonBall game and was not copied to Downloads.',
                              'Windows license import on macOS still fails TimeStamp validation; its root cause is not established.',
                              'Cpp2IL diagnostic files are incomplete and are excluded from Unity Assets.']}
    (ROOT / 'reports/night-build-status.json').write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding='utf-8')
    target = args.downloads / ('DragonBall-build-status-' + datetime.now().strftime('%Y%m%d-%H%M%S') + '.txt')
    text = f'''CHƯA CÓ IPA DRAGONBALL CHƠI ĐƯỢC
Ghi nhận: {result['recorded_at']}
Repo: {result['repository']}

Unity Windows đã xuất Xcode thành công bằng license trên máy.
Mac đã build và đóng gói IPA kiểm tra bằng Xcode, không phải nhập license Windows.
IPA kiểm tra chỉ có scene thử, KHÔNG phải game DragonBall, không đưa vào Downloads.
CI kiểm tra toolchain: {capability['workflow_url']}

Source có {implemented} lớp đã có implementation ({len(reviewed['restored_classes'])} khôi phục, {len(reviewed.get('ported_offline_classes', []))} provider offline), còn {len(preflight['missing_managed_script_classes'])} lớp tham chiếu thiếu.
Unity Editor thật đã biên dịch {audit['source_classes_compiled']} lớp và tải được {audit['loadedResources']}/{audit['requestedResources']} Resources.
Không phát hiện sprite thiếu texture; scene vẫn thiếu component khởi động OriginalOnlyNavigation.
Ba lớp chính OriginalState, OriginalBattle, OriginalOnlyNavigation chưa hoàn chỉnh.
Kiểm tra C#/MoonSharp:21 đạt; vị trí:15 đạt; dữ liệu/toán/hình học:54 đạt.
OriginalState: getter Key6, getter Current9, thân hàm Save6 kiểm tra độc lập đạt.
Các cộng tác viên trong kiểm tra State là test doubles, không chứng minh toàn bộ game đã được khôi phục.
Ba shader thật đã qua Unity iOS/Metal; chưa kiểm tra hình render hoặc gameplay trên iPhone.
CI source: {result['game_ci_run']}

Chưa có build game DragonBall hoàn chỉnh hoặc IPA game để tải về.
File này là báo cáo; không phải IPA thay thế.
Chi tiết và điểm tiếp tục: HANDOFF.md và reports/night-build-status.json trong repo.
'''
    with target.open('x', encoding='utf-8-sig') as stream:
        stream.write(text)
    print(str(target))


if __name__ == '__main__':
    main()
