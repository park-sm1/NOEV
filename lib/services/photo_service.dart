import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// 사진 첨부.
///
/// v1 은 기기 내부 저장소에 보관한다.
/// 서버를 붙일 때는 반드시 오브젝트 스토리지를 쓴다.
/// 서버 로컬 디스크에 두면 인스턴스가 사라질 때
/// 사용자의 의료 기록 사진과 영수증이 함께 사라진다.
class PhotoService {
  static final _picker = ImagePicker();

  static Future<Directory> _dir() async {
    final base = await getApplicationDocumentsDirectory();
    final d = Directory('${base.path}/noev_photos');
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  /// 카메라 또는 갤러리에서 사진을 고르고 앱 폴더로 복사한다.
  /// 원본 경로를 그대로 저장하면 갤러리에서 지웠을 때 사진이 사라진다.
  static Future<String?> pick({required bool fromCamera}) async {
    // 웹에서는 앱 폴더에 파일을 복사할 수 없다.
    // 실제 사용 대상은 모바일이므로 여기서는 조용히 건너뛴다.
    if (kIsWeb) return null;
    final x = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 82,
    );
    if (x == null) return null;

    final d = await _dir();
    final name = 'p${DateTime.now().millisecondsSinceEpoch}.jpg';
    final saved = await File(x.path).copy('${d.path}/$name');
    return saved.path;
  }

  static Future<void> delete(String path) async {
    if (kIsWeb) return;
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }

  /// 계정 삭제 시 호출. 사진이 실제로 지워졌는지 검증까지 한다.
  /// DB 행만 지우고 파일을 남기면 저장소에 고아 파일이 쌓인다.
  static Future<int> deleteAll() async {
    if (kIsWeb) return 0;
    try {
      final d = await _dir();
      final files = d.listSync();
      for (final f in files) {
        await f.delete();
      }
      final left = d.listSync().length;
      return left; // 0 이어야 정상
    } catch (_) {
      return -1;
    }
  }

  static bool exists(String path) => kIsWeb ? false : File(path).existsSync();
}
