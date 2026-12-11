import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import 'location_service.dart';

/// 동물병원 정보.
/// source 가 map 이면 지도에서 온 것, registered 면 NOEV 에 등록한 병원이다.
/// 수의사 소개.
/// 국내에 법정 수의전문의 제도가 없으므로 "전문의" 라는 표현을 쓰지 않고
/// "주 진료 분야" 로 표기한다. 경력은 병원이 등록하고 면허를 확인한 내용이다.
class Vet {
  final String name;
  final String title;
  final List<String> fields;
  final List<String> career;
  final bool licenseVerified;
  const Vet({
    required this.name,
    required this.title,
    required this.fields,
    required this.career,
    this.licenseVerified = false,
  });
}

/// 항목별 평점.
/// 별 하나로 뭉치면 무엇이 좋았는지 알 수 없고 병원도 개선할 지점을 모른다.
class ClinicScore {
  final double explain;   // 설명이 충분한가
  final double service;   // 응대
  final double facility;  // 시설과 청결
  final double wait;      // 대기 시간
  final int count;
  const ClinicScore({
    required this.explain,
    required this.service,
    required this.facility,
    required this.wait,
    required this.count,
  });
  double get total => (explain + service + facility + wait) / 4;
}

/// 보호자 후기.
/// 진단이나 치료의 적절성은 다루지 않고 이용 경험만 담는다.
class ClinicReview {
  final String author;
  final String month;
  final double score;
  final String body;
  final String? reply;
  const ClinicReview({
    required this.author,
    required this.month,
    required this.score,
    required this.body,
    this.reply,
  });
}

class Clinic {
  final String id;
  final String name;
  final String address;
  final String? phone;
  final double lat;
  final double lng;
  final double distanceKm;
  final String? url;
  final bool registered;
  final List<String> fields;
  final String? hours;

  // 등록 병원만 갖는 정보
  final ClinicScore? score;
  final List<Vet> vets;
  final List<ClinicReview> reviews;
  final String? intro;
  final List<String> facilities;
  final double? externalRating;

  const Clinic({
    required this.id,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    required this.distanceKm,
    this.phone,
    this.url,
    this.registered = false,
    this.fields = const [],
    this.hours,
    this.score,
    this.vets = const [],
    this.reviews = const [],
    this.intro,
    this.facilities = const [],
    this.externalRating,
  });
}

/// 카카오 로컬 API 로 근처 동물병원을 검색한다.
///
/// 착수 전 확인할 것:
///  - 상업적 이용 조건
///  - 일일 무료 호출 한도
///  - 검색 결과를 자체 DB 에 저장해도 되는지
///    (저장이 금지되면 매번 호출해야 하고 비용 구조가 달라진다)
class ClinicService {
  static const _endpoint =
      'https://dapi.kakao.com/v2/local/search/keyword.json';

  /// 키가 없거나 호출이 실패하면 예시 데이터를 돌려준다.
  /// 화면은 [usedFallback] 을 보고 안내 문구를 띄운다.
  static bool usedFallback = false;

  static Future<List<Clinic>> nearby(
      {double? lat, double? lng, String keyword = '동물병원'}) async {
    final la = lat ?? LocationService.last?.latitude;
    final ln = lng ?? LocationService.last?.longitude;

    if (!Config.hasKakaoKey || la == null || ln == null) {
      usedFallback = true;
      return _sample();
    }

    try {
      final uri = Uri.parse('$_endpoint'
          '?query=${Uri.encodeComponent(keyword)}&x=$ln&y=$la'
          '&radius=${Config.searchRadius}&size=${Config.searchLimit}'
          '&sort=distance');
      final res = await http.get(uri, headers: {
        'Authorization': 'KakaoAK ${Config.kakaoRestApiKey}',
      }).timeout(const Duration(seconds: 8));

      if (res.statusCode != 200) {
        usedFallback = true;
        return _sample();
      }

      final body = jsonDecode(utf8.decode(res.bodyBytes));
      final docs = (body['documents'] as List?) ?? [];
      usedFallback = false;

      return docs.map((d) {
        final dLat = double.tryParse(d['y'] ?? '') ?? 0;
        final dLng = double.tryParse(d['x'] ?? '') ?? 0;
        final meters = double.tryParse(d['distance'] ?? '') ?? 0;
        return Clinic(
          id: d['id'] ?? '',
          name: d['place_name'] ?? '',
          address: d['road_address_name']?.isNotEmpty == true
              ? d['road_address_name']
              : (d['address_name'] ?? ''),
          phone: (d['phone'] as String?)?.isEmpty == true ? null : d['phone'],
          lat: dLat,
          lng: dLng,
          distanceKm: meters / 1000,
          url: d['place_url'],
        );
      }).toList();
    } catch (_) {
      usedFallback = true;
      return _sample();
    }
  }

  /// 키가 없을 때 보여줄 예시. 화면이 비어 보이지 않게 한다.
  /// 등록 병원은 지도에 없는 정보(진료 분야, 수의사, 항목별 평점)를 갖는다.
  static List<Clinic> _sample() => const [
        Clinic(
          id: 's1',
          name: '중앙동물의료센터',
          address: '예시 데이터입니다',
          lat: 35.1796,
          lng: 129.0756,
          distanceKm: 1.2,
          phone: '051-000-0000',
          registered: true,
          fields: ['고양이 내과', '신장·비뇨', '건강검진'],
          hours: '평일 09–21시 · 토 09–18시 · 일 휴진',
          intro: '고양이 진료를 중심으로 보는 병원입니다. 대기실을 분리해 개와 마주치지 않도록 했습니다.',
          facilities: ['고양이 전용 대기실', '초음파', '혈액검사 장비'],
          externalRating: 4.6,
          score: ClinicScore(
              explain: 4.9, service: 4.8, facility: 4.7, wait: 4.2, count: 312),
          vets: [
            Vet(
              name: '김○○',
              title: '원장',
              fields: ['고양이 내과', '신장·비뇨', '노령묘 관리'],
              career: [
                '○○대학교 수의과대학 졸업',
                '○○동물의료원 내과 진료 8년',
                '한국고양이수의사회 정회원',
              ],
              licenseVerified: true,
            ),
            Vet(
              name: '박○○',
              title: '진료수의사',
              fields: ['건강검진', '예방접종'],
              career: ['○○대학교 수의과대학 졸업', '○○동물병원 진료 3년'],
              licenseVerified: true,
            ),
          ],
          reviews: [
            ClinicReview(
              author: '고양이 보호자',
              month: '3월',
              score: 5.0,
              body: '체중이 줄어서 갔는데 검사 순서와 이유를 하나하나 설명해 주셔서 이해가 됐어요. 대기는 30분쯤 있었어요.',
              reply: '감사합니다. 대기 시간을 줄이기 위해 예약제를 확대하고 있습니다.',
            ),
            ClinicReview(
              author: '고양이 보호자',
              month: '2월',
              score: 4.0,
              body: '시설은 깨끗하고 고양이 대기실이 따로 있어 좋았어요. 주차가 조금 불편합니다.',
            ),
          ],
        ),
        Clinic(
          id: 's2',
          name: '밝은동물병원',
          address: '예시 데이터입니다',
          lat: 35.1806,
          lng: 129.0796,
          distanceKm: 2.4,
          phone: '051-000-0001',
          registered: true,
          fields: ['정형외과', '슬개골·관절', '재활'],
          hours: '평일 10–19시 · 토 10–15시',
          intro: '관절과 정형외과 진료를 주로 봅니다. 수술 후 재활 프로그램을 함께 운영합니다.',
          facilities: ['수술실', '엑스선', '재활 치료실'],
          externalRating: 4.5,
          score: ClinicScore(
              explain: 4.7, service: 4.6, facility: 4.8, wait: 4.4, count: 188),
          vets: [
            Vet(
              name: '이○○',
              title: '원장',
              fields: ['정형외과', '슬개골·관절', '재활'],
              career: [
                '○○대학교 수의과대학 졸업',
                '○○동물병원 외과 진료 11년',
                '한국수의외과학회 정회원',
              ],
              licenseVerified: true,
            ),
          ],
          reviews: [
            ClinicReview(
              author: '강아지 보호자',
              month: '3월',
              score: 5.0,
              body: '슬개골 등급을 사진으로 보여주면서 지금 수술이 필요한 단계인지 아닌지 차분히 설명해 주셨어요.',
              reply: '감사합니다. 재활 경과도 계속 확인해 드리겠습니다.',
            ),
          ],
        ),
        Clinic(
          id: 's3',
          name: '24시 응급의료센터',
          address: '예시 데이터입니다',
          lat: 35.1746,
          lng: 129.0716,
          distanceKm: 3.1,
          phone: '051-000-0002',
          registered: true,
          fields: ['응급', '중환자 관리', '영상 진단'],
          hours: '24시간 진료',
          intro: '야간과 휴일에도 응급 진료를 받습니다. 방문 전 전화로 상황을 알려주시면 준비가 빠릅니다.',
          facilities: ['CT', '초음파', '입원실', '산소실'],
          externalRating: 4.3,
          score: ClinicScore(
              explain: 4.4, service: 4.5, facility: 4.6, wait: 3.9, count: 431),
          vets: [
            Vet(
              name: '최○○',
              title: '응급의학 담당',
              fields: ['응급', '중환자 관리'],
              career: ['○○대학교 수의과대학 졸업', '24시 응급 진료 6년'],
              licenseVerified: true,
            ),
          ],
          reviews: [
            ClinicReview(
              author: '보호자',
              month: '1월',
              score: 4.0,
              body: '새벽에 갔는데 바로 봐주셨어요. 응급실 특성상 대기가 있을 수 있다고 미리 안내해 주셨습니다.',
            ),
          ],
        ),
        Clinic(
          id: 's4',
          name: '온동물병원',
          address: '예시 데이터입니다',
          lat: 35.1856,
          lng: 129.0686,
          distanceKm: 3.8,
          phone: '051-000-0003',
          registered: true,
          fields: ['치과', '구강 관리', '고양이 내과'],
          hours: '평일 09–20시',
          intro: '치과 진료를 중심으로 봅니다. 스케일링 전 치아별 엑스선 촬영을 기본으로 합니다.',
          facilities: ['치과 전용 장비', '치과 엑스선'],
          externalRating: 4.7,
          score: ClinicScore(
              explain: 4.8, service: 4.7, facility: 4.6, wait: 4.5, count: 96),
          vets: [
            Vet(
              name: '정○○',
              title: '원장',
              fields: ['치과', '구강 관리'],
              career: ['○○대학교 수의과대학 졸업', '치과 진료 9년'],
              licenseVerified: true,
            ),
          ],
          reviews: [],
        ),
        Clinic(
          id: 's5',
          name: '○○동물병원',
          address: '지도에서 가져온 정보만 있습니다',
          lat: 35.1886,
          lng: 129.0836,
          distanceKm: 4.4,
          registered: false,
          hours: '영업시간 미등록',
        ),
      ];
}
