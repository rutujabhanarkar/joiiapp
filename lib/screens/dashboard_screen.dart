import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:txting2025/providers/auth_provider.dart';
import 'package:txting2025/screens/login_screen.dart';
import 'package:video_player/video_player.dart';


class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final List<Particle> particles = List.generate(30, (index) => Particle());

  int currentDay = 12;
  int cycleLength = 28;

  final List<double> barHeights = List.generate(5, (index) => 50.0);

  late Timer _timer;
  late VideoPlayerController _videoController;

  // Calendar related
  DateTime _today = DateTime.now();
  int _selectedDay = 0;

  @override
  void initState() {
    super.initState();

    _animationController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _fadeAnimation =
        CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
    _animationController.forward();

    _animationController.addListener(() {
      setState(() {
        particles.forEach((p) => p.update());
      });
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        for (int i = 0; i < barHeights.length; i++) {
          barHeights[i] = Random().nextInt(150) + 50.0;
        }
      });
    });


    _videoController = VideoPlayerController.network(
        'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4')
      ..initialize().then((_) => setState(() {}));
    _videoController.setLooping(true);
    _videoController.play();
    _loadUsername();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _timer.cancel();
    _videoController.dispose();
    super.dispose();
  }
  String? _username;
  Future<void> _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUsername = prefs.getString('username');
    setState(() {
      _username = savedUsername ?? 'Guest';
    });
  }
  double get progress => currentDay / cycleLength;



  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          child: Stack(
            children: [
              // Gradient background
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      colors: [Color(0xFFFFA1C1), Color(0xFFFFD3E0)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                ),
              ),
              // Particles
              Positioned.fill(child: CustomPaint(painter: ParticlePainter(particles))),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "My Cycle",
                            style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                          IconButton(
                            icon: const Icon(Icons.logout_sharp, color: Colors.white),
                            onPressed: () {
                              _logout(context);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Welcome text
                      FadeTransition(
                        opacity: _fadeAnimation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                              begin: const Offset(0, -0.2), end: Offset.zero)
                              .animate(_fadeAnimation),
                          child: Text(
                            "Welcome, $_username 👋",
                            style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Cycle progress chart
                      SizedBox(
                        height: 150,
                        width: 150,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 14,
                              backgroundColor: Colors.white.withOpacity(0.3),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.pinkAccent),
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Day $currentDay",
                                  style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white),
                                ),
                                Text(
                                  "of $cycleLength",
                                  style: const TextStyle(
                                      fontSize: 14, color: Colors.white70),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Calendar view
                      SizedBox(
                        height: 120,
                        child: GridView.builder(
                          scrollDirection: Axis.horizontal,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 1,
                            childAspectRatio: 1,
                            mainAxisSpacing: 8,
                          ),
                          itemCount: 28, // days in month/cycle
                          itemBuilder: (context, index) {
                            bool isPeriod = index < 5; // example period days
                            bool isFertile = index >= 10 && index <= 16; // fertile window
                            bool isOvulation = index == 14; // ovulation day
          
                            Color bgColor = Colors.white.withOpacity(0.2);
                            if (isPeriod) bgColor = Colors.redAccent;
                            if (isFertile) bgColor = Colors.pinkAccent.withOpacity(0.6);
                            if (isOvulation) bgColor = Colors.orangeAccent;
          
                            bool isSelected = _selectedDay == index;
          
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedDay = index;
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        "Day ${index + 1} selected: ${isPeriod ? "Period" : isOvulation ? "Ovulation" : isFertile ? "Fertile" : "Normal"}"),
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isSelected ? Colors.white : bgColor,
                                  borderRadius: BorderRadius.circular(8),
                                  border: isSelected
                                      ? Border.all(color: Colors.yellow, width: 2)
                                      : null,
                                ),
                                child: Center(
                                  child: Text(
                                    "${index + 1}",
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Symptoms tracker
                      SizedBox(
                        height: 80,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _buildSymptomCard("Mood", Icons.sentiment_satisfied),
                            _buildSymptomCard("Cramps", Icons.favorite),
                            _buildSymptomCard("Energy", Icons.bolt),
                            _buildSymptomCard("Sleep", Icons.bedtime),
                            _buildSymptomCard("Hydration", Icons.local_drink),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Video tips
                      Card(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20)),
                        elevation: 10,
                        child: Container(
                          height: 160,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: Colors.pinkAccent.withOpacity(0.7),
                          ),
                          child: _videoController.value.isInitialized
                              ? ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: AspectRatio(
                              aspectRatio: _videoController.value.aspectRatio,
                              child: VideoPlayer(_videoController),
                            ),
                          )
                              : const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Future<void> _logout(BuildContext context) async {
    await context.read<AuthProvider>().logout();
    Fluttertoast.showToast(msg: 'Logged out successfully');
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }
  Widget _buildSymptomCard(String title, IconData icon) {
    return Container(
      width: 80,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}

// Particle Classes
class Particle {
  double x;
  double y;
  double radius;
  double dx;
  double dy;
  Color color;

  Particle()
      : x = Random().nextDouble(),
        y = Random().nextDouble(),
        radius = Random().nextDouble() * 3 + 2,
        dx = (Random().nextDouble() - 0.5) / 200,
        dy = (Random().nextDouble() - 0.5) / 200,
        color = Colors.white.withOpacity(0.5);

  void update() {
    x += dx;
    y += dy;
    if (x > 1 || x < 0) dx = -dx;
    if (y > 1 || y < 0) dy = -dy;
  }
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;

  ParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (var p in particles) {
      paint.color = p.color;
      canvas.drawCircle(
          Offset(p.x * size.width, p.y * size.height), p.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}