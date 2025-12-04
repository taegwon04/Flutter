import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:math';

void main() {
  runApp(const BottleApp());
}

class BottleApp extends StatelessWidget {
  const BottleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const BottleHomePage(),
    );
  }
}

class BottleHomePage extends StatefulWidget {
  const BottleHomePage({super.key});

  @override
  State<BottleHomePage> createState() => _BottleHomePageState();
}

class _BottleHomePageState extends State<BottleHomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late AudioPlayer bgmPlayer;
  final AudioPlayer clickPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    AudioPlayer.global.setAudioContext(
      AudioContext(
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playback,
          options: {
            AVAudioSessionOptions.mixWithOthers,
          },
        ),
        android: AudioContextAndroid(
          stayAwake: false,
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.media,
        ),
      ),
    );

  // 배경음 루프 설정
  bgmPlayer = AudioPlayer();
  bgmPlayer.setReleaseMode(ReleaseMode.loop);

  // 🔥 앱 시작 후 약간 늦게 재생해야 정상적으로 작동함
  Future.delayed(const Duration(milliseconds: 300), () {
    bgmPlayer.play(AssetSource('bgm.mp3'));
  });

    // 애니메이션 컨트롤러 (병 둥실 애니메이션)
    _controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    bgmPlayer.dispose();
    clickPlayer.dispose();
    super.dispose();
  }

  // 클릭 소리 재생
  void playClickSound() async {
    await clickPlayer.play(AssetSource('뿅.mp3'));
  }

  // 병 클릭 → 소리 → 편지 페이지 이동
  void _openBottle() {
    playClickSound();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LetterPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bottleSize = width * 0.55;

    return Scaffold(
      body: Stack(
        children: [
          Container(color: const Color(0xFFBEE3F8)), // 배경색

          // 둥실 떠다니는 구름
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              double t = _controller.value * 2 * pi;
              return Positioned(
                top: 100 + sin(t) * 20,
                left: 50 + cos(t) * 30,
                child: Opacity(
                  opacity: 0.15,
                  child: Container(
                    width: 120,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              );
            },
          ),

          // 둥실 떠다니는 유리병
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                double t = _controller.value * 2 * pi;
                double dx = sin(t) * 20;
                double dy = cos(t) * 10;

                return Transform.translate(
                  offset: Offset(dx, dy),
                  child: GestureDetector(
                    onTap: _openBottle,
                    child: SizedBox(
                      width: bottleSize,
                      child: Image.asset('assets/유리병.png'),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class LetterPage extends StatelessWidget {
  const LetterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFECB3),
        title: const Text("유리병 편지"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3CD),
            borderRadius: BorderRadius.circular(15),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                offset: Offset(2, 2),
                blurRadius: 6,
              ),
            ],
          ),
          child: const TextField(
            maxLines: null,
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: "당신의 고민을 적어보세요...",
            ),
          ),
        ),
      ),
    );
  }
}
