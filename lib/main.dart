import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Force landscape orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AlleyCat Game',
      home: const GameScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  double? imageAspectRatio;
  late AudioPlayer audioPlayer;
  bool isAudioLoaded = false;
  bool isPlaying = false;

  @override
  void initState() {
    super.initState();
    audioPlayer = AudioPlayer();
    _loadImageAspectRatio();
    _initializeAudio();
  }

  @override
  void dispose() {
    audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadImageAspectRatio() async {
    try {
      final image = AssetImage('images/mainscreen.png');
      final imageStream = image.resolve(const ImageConfiguration());
      imageStream.addListener(ImageStreamListener((info, _) {
        final aspectRatio = info.image.width / info.image.height;
        if (mounted) {
          setState(() {
            imageAspectRatio = aspectRatio;
          });
        }
      }));
    } catch (e) {
      // Fallback to 16:9 if image loading fails
      if (mounted) {
        setState(() {
          imageAspectRatio = 16 / 9;
        });
      }
    }
  }

  Future<void> _initializeAudio() async {
    try {
      // Set up the audio player for looping
      await audioPlayer.setReleaseMode(ReleaseMode.loop);
      await audioPlayer.setVolume(0.7);
      
      // Listen to player state changes
      audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
        if (mounted) {
          setState(() {
            isPlaying = (state == PlayerState.playing);
            isAudioLoaded = true;
          });
        }
      });
      
      // Start playing the background music
      await audioPlayer.play(AssetSource('sound/titlescreen.mp3'));
      
    } catch (e) {
      print('Error initializing audio: $e');
      if (mounted) {
        setState(() {
          isAudioLoaded = false;
          isPlaying = false;
        });
      }
    }
  }

  Future<void> _toggleMusic() async {
    try {
      if (isPlaying) {
        await audioPlayer.pause();
      } else {
        await audioPlayer.resume();
      }
    } catch (e) {
      print('Error toggling music: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Black letterboxing background
      body: imageAspectRatio == null
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          : Center(
              child: AspectRatio(
                aspectRatio: imageAspectRatio!,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.withOpacity(0.3), width: 1),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Background image with correct aspect ratio
                      Image.asset(
                        'images/mainscreen.png',
                        fit: BoxFit.contain,
                      ),
                      // Green rectangle - working sprite area
                      Positioned(
                        top: 50,
                        left: 50,
                        child: Container(
                          width: 100,
                          height: 100,
                          color: Colors.green.withOpacity(0.8),
                          child: const Center(
                            child: Text(
                              'SPRITE',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Bottom status with image info
                      Positioned(
                        bottom: 20,
                        left: 20,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Aspect Ratio: ${imageAspectRatio!.toStringAsFixed(2)} - Letterboxed',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Music: ${isPlaying ? "Playing" : (isAudioLoaded ? "Paused" : "Loading...")}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Orientation: Landscape Only',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Music control button
                      Positioned(
                        top: 20,
                        right: 20,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: IconButton(
                            onPressed: _toggleMusic,
                            icon: Icon(
                              isPlaying ? Icons.volume_up : Icons.volume_off,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
