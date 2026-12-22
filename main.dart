import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF09090D),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const NbTokApp());
}

class NbGlobalState extends ChangeNotifier {
  int myDiamonds = 0;
  double creatorEarningsUsd = 0.0;
  int followersCount = 12;
  int adViewsCount = 450;
  bool isProAccount = false;

  void addDiamonds(int count) {
    myDiamonds += count;
    notifyListeners();
  }

  bool sendDiamonds(int count) {
    if (myDiamonds >= count) {
      myDiamonds -= count;
      notifyListeners();
      return true;
    }
    return false;
  }

  void receiveDiamonds(int count) {
    myDiamonds += count;
    creatorEarningsUsd =
        double.parse((creatorEarningsUsd + (count * 0.014)).toStringAsFixed(2));
    notifyListeners();
  }
}

final NbGlobalState nbState = NbGlobalState();

class NbTokApp extends StatelessWidget {
  const NbTokApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NB TOK',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF08080C),
        primaryColor: const Color(0xFFD4AF37),
        fontFamily: 'Roboto',
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD4AF37),
          secondary: Color(0xFFFF8C00),
          surface: Color(0xFF13131A),
        ),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
            color: Colors.white,
          ),
          titleMedium: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
            color: Colors.white,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            height: 1.4,
            color: Colors.white70,
          ),
        ),
        useMaterial3: true,
      ),
      home: const NbMainNavigation(),
    );
  }
}

class NbMainNavigation extends StatefulWidget {
  const NbMainNavigation({super.key});

  @override
  State<NbMainNavigation> createState() => _NbMainNavigationState();
}

class _NbMainNavigationState extends State<NbMainNavigation> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: nbState,
      builder: (context, _) {
        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0A0A0F), Color(0xFF141118), Color(0xFF08080C)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: IndexedStack(
              index: _selectedIndex,
              children: const [
                _RoyalStageCard(
                  badge: 'FOR YOU • TRENDING',
                  title: 'NB TOK Super Fast Feed',
                  subtitle: 'HD Videos, Photos & Royal Shayari Engine Ready',
                  icon: Icons.play_circle_filled_rounded,
                ),
                _RoyalStageCard(
                  badge: 'GLOBAL DISCOVER',
                  title: 'Viral Sounds & Trends',
                  subtitle: 'Auto-Fetching Trending Music & Creators Worldwide',
                  icon: Icons.local_fire_department_rounded,
                ),
                _RoyalStageCard(
                  badge: 'PRO CREATOR STUDIO',
                  title: '15s / 30s / 60s Camera & Shayari',
                  subtitle: 'Effects, Song Trimmer & Copper-Gold Canvas',
                  icon: Icons.camera_enhance_rounded,
                ),
                _RoyalStageCard(
                  badge: 'DIAMOND ECONOMY',
                  title: 'My Diamond Wallet',
                  subtitle: 'Micro Packs \$0.02 to \$200 • Instant Gift Transfers',
                  icon: Icons.diamond_rounded,
                ),
                _RoyalStageCard(
                  badge: 'CREATOR MONETIZATION',
                  title: 'Creator Studio & Payouts',
                  subtitle: '50 Followers + 5,000 Ad Views + Pro Unlock',
                  icon: Icons.workspace_premium_rounded,
                ),
              ],
            ),
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0D0D12),
              border: Border(
                top: BorderSide(
                  color: const Color(0xFFD4AF37).withOpacity(0.25),
                  width: 0.8,
                ),
              ),
            ),
            child: SafeArea(
              child: SizedBox(
                height: 62,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _navItem(0, Icons.home_rounded, 'Home'),
                    _navItem(1, Icons.explore_rounded, 'Discover'),
                    _centerCreateButton(),
                    _navItem(3, Icons.diamond_rounded, 'Wallet'),
                    _navItem(4, Icons.person_rounded, 'Profile'),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 25,
            color: isSelected ? const Color(0xFFD4AF37) : Colors.white54,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? const Color(0xFFD4AF37) : Colors.white54,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _centerCreateButton() {
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = 2),
      child: Container(
        width: 50,
        height: 34,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(11),
          gradient: const LinearGradient(
            colors: [Color(0xFF00E5FF), Color(0xFFD4AF37), Color(0xFFFF6D00)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFD4AF37).withOpacity(0.45),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: const Color(0xFF121218),
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 26),
        ),
      ),
    );
  }
}

class _RoyalStageCard extends StatelessWidget {
  final String badge;
  final String title;
  final String subtitle;
  final IconData icon;

  const _RoyalStageCard({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
            colors: [Color(0xFF1C1824), Color(0xFF12121A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: const Color(0xFFD4AF37).withOpacity(0.45),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFD4AF37).withOpacity(0.12),
              blurRadius: 24,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFD4AF37).withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.5)),
              ),
              child: Text(
                badge,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: Color(0xFFD4AF37),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Icon(icon, size: 64, color: const Color(0xFFD4AF37)),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black38,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'Diamonds: ${nbState.myDiamonds} 💎  •  Earnings: \$${nbState.creatorEarningsUsd.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00E5FF),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
