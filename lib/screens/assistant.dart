import 'package:flutter/material.dart';
import '../main.dart';
import '../theme.dart';
import '../logic/assistant.dart';
import 'guide.dart';
import 'clinic.dart';
import 'walk.dart';
import 'allergy.dart';
import 'shop.dart';
import 'report.dart';
import 'fees.dart';
import 'insurance.dart';
import 'log_entry.dart';
import 'medical_history.dart';
import 'edit_pet.dart';
import 'grooming.dart';
import 'sitter.dart';
import 'farewell.dart';

class _Msg {
  final bool mine;
  final String text;
  final AssistantReply? reply;
  _Msg.user(this.text) : mine = true, reply = null;
  _Msg.bot(this.reply) : mine = false, text = '';
}

/// 도우미 대화 화면.
/// 앱 안의 자료로만 답하며, 답의 출처를 항상 함께 보여준다.
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});
  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final msgs = <_Msg>[];
  final ctrl = TextEditingController();
  final scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    final p = store.pet;
    msgs.add(_Msg.bot(AssistantReply(
      text: p == null
          ? '안녕하세요. 무엇이 궁금하신가요?'
          : '${p.name}에 대해 궁금한 걸 물어보세요. 앱 안에 있는 자료로 답해드려요.',
      warn: '진단은 하지 않아요. 아픈 것 같으면 병원에 가시는 게 먼저예요.',
      follow: Assistant.starters(p),
    )));
  }

  @override
  void dispose() {
    ctrl.dispose();
    scroll.dispose();
    super.dispose();
  }

  void _send(String q) {
    if (q.trim().isEmpty) return;
    setState(() {
      msgs.add(_Msg.user(q.trim()));
      msgs.add(_Msg.bot(Assistant.answer(q.trim(), store.pet)));
      ctrl.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) {
        scroll.animateTo(scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
      }
    });
  }

  void _go(String route) {
    Widget? w;
    switch (route) {
      case 'guide':
        w = const SubPage(title: '품종 가이드', child: GuideScreen());
        break;
      case 'allergy': w = const AllergyScreen(); break;
      case 'shop': w = const ShopScreen(); break;
      case 'report': w = const ReportScreen(); break;
      case 'fees': w = const FeesScreen(); break;
      case 'insurance': w = const InsuranceScreen(); break;
      case 'log': w = const LogEntryScreen(); break;
      case 'medical': w = const MedicalHistoryScreen(); break;
      case 'editPet': w = const EditPetScreen(); break;
      case 'grooming': w = const GroomingScreen(); break;
      case 'sitter': w = const SitterScreen(); break;
      case 'farewell': w = const FarewellScreen(); break;
      case 'walk': w = const WalkScreen(); break;
      case 'clinic':
        w = const SubPage(title: '동물병원', child: ClinicScreen());
        break;
    }
    if (w != null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => w!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: T.appBg,
      appBar: AppBar(
        backgroundColor: T.appBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: T.soft, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('도우미',
            style: TextStyle(
                fontFamily: T.body,
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
                color: T.ink)),
        titleSpacing: 0,
      ),
      body: Column(children: [
        Expanded(
          child: ListView.builder(
            controller: scroll,
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
            itemCount: msgs.length,
            itemBuilder: (ctx, i) =>
                msgs[i].mine ? _userBubble(msgs[i].text) : _botBubble(msgs[i].reply!),
          ),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(
              14, 10, 14, MediaQuery.of(context).viewInsets.bottom + 12),
          decoration: const BoxDecoration(
            color: T.card,
            border: Border(top: BorderSide(color: T.rule)),
          ),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: ctrl,
                style: T.bodyM,
                textInputAction: TextInputAction.send,
                onSubmitted: _send,
                decoration: InputDecoration(
                  hintText: '궁금한 걸 물어보세요',
                  hintStyle: T.sub,
                  filled: true,
                  fillColor: T.appBg,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: () => _send(ctrl.text),
              borderRadius: BorderRadius.circular(21),
              child: Container(
                width: 42,
                height: 42,
                decoration:
                    const BoxDecoration(color: T.teal, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_upward,
                    size: 19, color: Colors.white),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _userBubble(String t) => Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12, left: 50),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: T.deep,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(14),
              topRight: Radius.circular(14),
              bottomLeft: Radius.circular(14),
              bottomRight: Radius.circular(3),
            ),
          ),
          child: Text(t,
              style: const TextStyle(
                  fontFamily: T.body,
                  fontWeight: FontWeight.w300,
                  fontSize: 14,
                  height: 1.6,
                  color: Color(0xFFFCFDFA))),
        ),
      );

  Widget _botBubble(AssistantReply r) => Container(
        margin: const EdgeInsets.only(bottom: 14, right: 30),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: T.card,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(3),
                topRight: Radius.circular(14),
                bottomLeft: Radius.circular(14),
                bottomRight: Radius.circular(14),
              ),
              border: Border.all(color: T.rule),
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.text, style: T.bodyM),
                  if (r.bullets.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    ...r.bullets.map((b) => Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 7, right: 8),
                                  child: SizedBox(
                                    width: 3,
                                    height: 3,
                                    child: DecoratedBox(
                                        decoration: BoxDecoration(
                                            color: T.teal,
                                            shape: BoxShape.circle)),
                                  ),
                                ),
                                Expanded(child: Text(b, style: T.bodyS)),
                              ]),
                        )),
                  ],
                  if (r.warn != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          color: T.stampWash,
                          borderRadius: BorderRadius.circular(6)),
                      child: Text(r.warn!,
                          style: const TextStyle(
                              fontFamily: T.body,
                              fontWeight: FontWeight.w300,
                              fontSize: 12,
                              height: 1.6,
                              color: T.stampInk)),
                    ),
                  ],
                  if (r.source != null || r.route != null) ...[
                    const SizedBox(height: 10),
                    Row(children: [
                      if (r.source != null)
                        Expanded(
                          child: Text('출처 · ${r.source}', style: T.fine),
                        )
                      else
                        const Spacer(),
                      if (r.route != null)
                        InkWell(
                          onTap: () => _go(r.route!),
                          child: Text('자세히 보기 →',
                              style: T.label.copyWith(color: T.teal)),
                        ),
                    ]),
                  ],
                ]),
          ),
          if (r.follow.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              children: r.follow
                  .map((f) => NPill(f, onTap: () => _send(f)))
                  .toList(),
            ),
          ],
        ]),
      );
}
