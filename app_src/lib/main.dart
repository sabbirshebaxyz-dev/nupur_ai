import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:webview_flutter/webview_flutter.dart';

const kBg = Color(0xFF07040F);
const kViolet = Color(0xFF8B5CF6);
const kCyan = Color(0xFF22D3EE);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  runApp(const NupurApp());
}

class NupurApp extends StatelessWidget {
  const NupurApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'NUPUR AI',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: kBg,
          colorScheme: const ColorScheme.dark(primary: kViolet, secondary: kCyan),
          useMaterial3: true,
        ),
        home: const Shell(),
      );
}

class Emo {
  final String key, label;
  final IconData icon;
  const Emo(this.key, this.label, this.icon);
}

const emos = [
  Emo('happy', 'Happy', Icons.sentiment_very_satisfied),
  Emo('sad', 'Sad', Icons.sentiment_dissatisfied),
  Emo('angry', 'Angry', Icons.whatshot),
  Emo('shy', 'Shy', Icons.face_retouching_natural),
  Emo('romantic', 'Romantic', Icons.favorite),
  Emo('surprised', 'Surprised', Icons.priority_high),
  Emo('worried', 'Worried', Icons.sentiment_neutral),
  Emo('excited', 'Excited', Icons.celebration),
  Emo('thinking', 'Thinking', Icons.psychology),
  Emo('listening', 'Listening', Icons.hearing),
  Emo('speaking', 'Speaking', Icons.record_voice_over),
  Emo('laughing', 'Laughing', Icons.emoji_emotions),
];

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  static const tabs = ['Home', 'Chat', 'Memory', 'Assistant', 'Settings'];
  static const phases = ['', 'Phase 5', 'Phase 6', 'Phase 7', 'Phase 10'];
  static const icons = [
    Icons.home_rounded,
    Icons.chat_bubble_rounded,
    Icons.memory_rounded,
    Icons.auto_awesome_rounded,
    Icons.settings_rounded
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: tab, children: [
          const Home(),
          for (var i = 1; i < 5; i++) _Soon(tabs[i], phases[i]),
        ]),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF0E0820),
        indicatorColor: kViolet.withOpacity(.35),
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          for (var i = 0; i < 5; i++)
            NavigationDestination(icon: Icon(icons[i]), label: tabs[i]),
        ],
      ),
    );
  }
}

class _Soon extends StatelessWidget {
  final String name, phase;
  const _Soon(this.name, this.phase);
  @override
  Widget build(BuildContext context) => Center(
        child: Text('$name\nNot built yet - planned for $phase',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white54, fontSize: 16)),
      );
}

class Glass extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const Glass({super.key, required this.child, this.padding = const EdgeInsets.all(12)});
  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.06),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(.12)),
        ),
        child: child,
      );
}
2KA OKcat

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late final WebViewController web;
  final tts = FlutterTts();
  final input = TextEditingController();
  String status = 'Idle';
  String emotion = 'Neutral';
  String lang = 'en-US';
  double rate = 0.5;
  bool speaking = false;

  @override
  void initState() {
    super.initState();
    web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..setNavigationDelegate(NavigationDelegate(onPageFinished: (_) => _loadGlb()))
      ..loadFlutterAsset('assets/avatar/index.html');
    _initTts();
  }

  Future<void> _loadGlb() async {
    try {
      final data = await rootBundle.load('assets/avatar/nupur.glb');
      final b64 = base64Encode(data.buffer.asUint8List());
      await _js('loadGLB("$b64")');
    } catch (_) {}
  }

  Future<void> _js(String code) async {
    try {
      await web.runJavaScript(code);
    } catch (_) {}
  }

  Future<void> _initTts() async {
    await tts.setLanguage(lang);
    await tts.setSpeechRate(rate);
    await tts.setPitch(1.2);
    await tts.setVolume(1.0);
    await _pickFemaleVoice();
    tts.setStartHandler(() {
      speaking = true;
      _js('startSpeech()');
      _setEmotion('speaking', 'Speaking');
      if (mounted) setState(() => status = 'Speaking');
    });
    tts.setProgressHandler((text, start, end, word) {
      final ms = (word.length * 85 * (0.5 / rate)).round();
      _js('word(${jsonEncode(word)},$ms)');
    });
    tts.setCompletionHandler(_endSpeech);
    tts.setCancelHandler(_endSpeech);
    tts.setErrorHandler((_) => _endSpeech());
  }

  Future<void> _pickFemaleVoice() async {
    try {
      final voices = await tts.getVoices as List;
      for (final v in voices) {
        final m = Map<String, dynamic>.from(v as Map);
        final name = (m['name'] ?? '').toString().toLowerCase();
        final loc = (m['locale'] ?? '').toString().toLowerCase().replaceAll('_', '-');
        if (loc.startsWith(lang.toLowerCase()) && name.contains('female')) {
          await tts.setVoice({'name': m['name'], 'locale': m['locale']});
          return;
        }
      }
    } catch (_) {}
  }

  void _endSpeech() {
    speaking = false;
    _js('stopSpeech()');
    _setEmotion('neutral', 'Neutral');
    if (mounted) setState(() => status = 'Idle');
  }

  void _setEmotion(String key, String label) {
    _js("setEmotion('$key')");
    if (mounted) setState(() => emotion = label);
  }

  Future<void> _speak() async {
    var text = input.text.trim();
    if (text.isEmpty) {
      text = lang == 'bn-BD'
          ? 'নমস্কার, আমি নূপুর। আপনার সাথে কথা বলতে পেরে ভালো লাগছে।'
          : 'Hello, I am Nupur. It is lovely to talk with you.';
    }
    setState(() => status = 'Processing');
    await tts.stop();
    await tts.setLanguage(lang);
    await tts.setSpeechRate(rate);
    await _pickFemaleVoice();
    await tts.speak(text);
  }

  Future<void> _stop() async {
    await tts.stop();
    _endSpeech();
  }

  Color get statusColor => switch (status) {
        'Speaking' => kCyan,
        'Processing' => Colors.amber,
        'Listening' => Colors.greenAccent,
        _ => kViolet,
      };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      child: Column(children: [
        Row(children: [
          ShaderMask(
            shaderCallback: (r) => const LinearGradient(colors: [kViolet, kCyan]).createShader(r),
            child: const Text('NUPUR AI',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 2)),
          ),
          const SizedBox(width: 10),
          const Icon(Icons.circle, size: 9, color: Colors.greenAccent),
          const SizedBox(width: 4),
          const Text('Online', style: TextStyle(color: Colors.white60, fontSize: 12)),
          const Spacer(),
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.settings_outlined)),
        ]),
        Expanded(
          child: Stack(children: [
            Glass(
              padding: EdgeInsets.zero,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: WebViewWidget(controller: web),
              ),
            ),
            Positioned(
              left: 14,
              top: 12,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('NUPUR', style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 3)),
                const SizedBox(height: 4),
                Text('Emotion: $emotion',
                    style: const TextStyle(color: Colors.white60, fontSize: 12)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(status, style: TextStyle(color: statusColor, fontSize: 12)),
                ),
              ]),
            ),
            Positioned(
              right: 6,
              top: 4,
              child: IconButton(
                tooltip: 'Reset view',
                onPressed: () => _js('resetView()'),
                icon: const Icon(Icons.center_focus_strong, color: kCyan),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 66,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: emos.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final e = emos[i];
              final sel = emotion == e.label;
              return GestureDetector(
                onTap: () => _setEmotion(e.key, e.label),
                child: Container(
                  width: 68,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: sel ? kViolet.withOpacity(.35) : Colors.white.withOpacity(.06),
                    border: Border.all(color: sel ? kCyan : Colors.white12),
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(e.icon, size: 22, color: sel ? kCyan : Colors.white70),
                    const SizedBox(height: 3),
                    Text(e.label, style: const TextStyle(fontSize: 10)),
                  ]),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Glass(
          child: Column(children: [
            Row(children: [
              Expanded(
                child: TextField(
                  controller: input,
                  minLines: 1,
                  maxLines: 2,
                  decoration: const InputDecoration(
                      hintText: 'Type what NUPUR should say...', border: InputBorder.none),
                ),
              ),
              ChoiceChip(
                label: const Text('EN'),
                selected: lang == 'en-US',
                onSelected: (_) => setState(() => lang = 'en-US'),
              ),
              const SizedBox(width: 4),
              ChoiceChip(
                label: const Text('বাং'),
                selected: lang == 'bn-BD',
                onSelected: (_) => setState(() => lang = 'bn-BD'),
              ),
            ]),
            Row(children: [
              IconButton.filled(
                style: IconButton.styleFrom(backgroundColor: kViolet),
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Speech recognition arrives in Phase 4b'))),
                icon: const Icon(Icons.mic),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _speak,
                  icon: const Icon(Icons.volume_up),
                  label: const Text('SPEAK'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _stop,
                icon: const Icon(Icons.stop),
                label: const Text('STOP'),
              ),
            ]),
            Row(children: [
              const Icon(Icons.speed, size: 16, color: Colors.white54),
              Expanded(
                child: Slider(
                  value: rate,
                  min: 0.25,
                  max: 0.9,
                  onChanged: (v) {
                    setState(() => rate = v);
                    tts.setSpeechRate(v);
                  },
                ),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }

  @override
  void dispose() {
    tts.stop();
    input.dispose();
    super.dispose();
  }
}
