import 'package:flutter/material.dart';
import 'theme.dart';
import 'store.dart';
import 'screens/onboarding.dart';
import 'screens/shell.dart';
import 'services/notification_service.dart';

final store = AppStore();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await store.load();
  await NotificationService.init();
  // 저장된 설정에 맞춰 예약 알림을 다시 건다.
  // 기기 재부팅이나 앱 업데이트 후에도 알림이 유지되게 하기 위해서다.
  await store.syncNotifications();
  runApp(const NoevApp());
}

class NoevApp extends StatelessWidget {
  const NoevApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NOEV',
      debugShowCheckedModeBanner: false,
      theme: T.theme(),
      home: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          if (!store.loaded) {
            return const Scaffold(
              backgroundColor: T.appBg,
              body: Center(child: CircularProgressIndicator(color: T.teal)),
            );
          }
          // 등록된 아이가 없으면 온보딩으로 보낸다.
          final child =
              store.pets.isEmpty ? const OnboardingScreen() : const AppShell();
          // 글자 크기 설정을 앱 전체에 적용한다.
          // 기기 설정의 배율과 곱해지지 않도록 앱 설정값만 쓴다.
          return MediaQuery.withClampedTextScaling(
            minScaleFactor: store.textScale,
            maxScaleFactor: store.textScale,
            child: child,
          );
        },
      ),
    );
  }
}
