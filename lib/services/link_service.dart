import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// 외부 연결. 전화, 지도, 판매처 검색, 공유.
class LinkService {
  static Future<void> call(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone.replaceAll('-', ''));
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  /// 지도 앱으로 길찾기. 카카오맵이 없으면 웹으로 연다.
  static Future<void> openMap({
    required String name,
    required double lat,
    required double lng,
    String? placeUrl,
  }) async {
    if (placeUrl != null && placeUrl.isNotEmpty) {
      final u = Uri.parse(placeUrl);
      if (await canLaunchUrl(u)) {
        await launchUrl(u, mode: LaunchMode.externalApplication);
        return;
      }
    }
    final scheme = Platform.isIOS
        ? Uri.parse('kakaomap://look?p=$lat,$lng')
        : Uri.parse('geo:$lat,$lng?q=${Uri.encodeComponent(name)}');
    if (await canLaunchUrl(scheme)) {
      await launchUrl(scheme, mode: LaunchMode.externalApplication);
    } else {
      await launchUrl(
        Uri.parse('https://map.kakao.com/link/map/$name,$lat,$lng'),
        mode: LaunchMode.externalApplication,
      );
    }
  }

  /// 판매처 검색 결과로 이동.
  /// 상품이 아니라 검색어를 넘기므로 링크가 깨지지 않는다.
  static const partners = {
    '펫프렌즈': 'https://m.pet-friends.co.kr/search?keyword={q}',
    '쿠팡': 'https://m.coupang.com/nm/search?q={q}',
    '네이버쇼핑': 'https://msearch.shopping.naver.com/search/all?query={q}',
  };

  static Future<void> search(String partner, String query) async {
    final tpl = partners[partner];
    if (tpl == null) return;
    final url = tpl.replaceAll('{q}', Uri.encodeComponent(query));
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  /// 진료 준비 카드를 텍스트로 공유.
  static Future<void> shareText(String text, {String? subject}) async {
    await Share.share(text, subject: subject);
  }

  /// 기록 내보내기.
  /// 웹에서는 파일 저장이 지원되지 않아 클립보드 복사로 대체한다.
  /// 성공 여부를 돌려줘 화면에서 안내 문구를 바꿀 수 있게 한다.
  static Future<String> shareExport(String content, String petName) async {
    if (kIsWeb) {
      await copy(content);
      return '내용을 복사했어요. 메모장에 붙여넣어 보관하세요.';
    }
    try {
      final dir = await getTemporaryDirectory();
      final f = File('${dir.path}/noev_${petName}_기록.txt');
      await f.writeAsString(content);
      await Share.shareXFiles([XFile(f.path)], subject: '$petName 건강 기록');
      return '';
    } catch (_) {
      await copy(content);
      return '파일로 내보내지 못해 내용을 복사했어요.';
    }
  }

  /// 일반 웹페이지 열기. 열었으면 true 를 돌려준다.
  ///
  /// canLaunchUrl 로 먼저 묻지 않는다. Android 11 이상에서는 매니페스트의
  /// queries 설정에 따라 열 수 있는데도 false 가 나오는 경우가 있어서,
  /// 바로 열어 보고 실패하면 기본 방식으로 한 번 더 시도한다.
  static Future<bool> openUrl(String url) async {
    final u = Uri.parse(url);
    try {
      if (await launchUrl(u, mode: LaunchMode.externalApplication)) return true;
    } catch (_) {}
    try {
      return await launchUrl(u);
    } catch (_) {
      return false;
    }
  }

  static Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));
}
