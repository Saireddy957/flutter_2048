import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import 'memory_match_game.dart';
import 'start_screen.dart';
import 'settings_screen.dart';

class GameHub extends StatefulWidget {
  const GameHub({super.key});

  @override
  State<GameHub> createState() => _GameHubState();
}

class _GameHubState extends State<GameHub>
    with TickerProviderStateMixin {

  late final AnimationController _fadeController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );

  late final Animation<double> _fadeAnimation = CurvedAnimation(
    parent: _fadeController,
    curve: Curves.easeInOut,
  );

  @override
  void initState() {
    super.initState();
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF667eea), // Vibrant blue-purple
              Color(0xFF764ba2), // Deep purple
              Color(0xFFf093fb), // Bright pink
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Settings button
              Positioned(
                top: 16,
                right: 16,
                child: IconButton(
                  icon: const Icon(Icons.settings, color: Colors.white, size: 28),
                  onPressed: () async {
                    Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SettingsScreen()));
                  },
                ),
              ),
              
              // Main content
              Center(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 400),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 20,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Title
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [Color(0xFFf093fb), Color(0xFF667eea), Color(0xFF764ba2)],
                            ).createShader(bounds),
                            child: const Text(
                              '🕹 Game Hub',
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 2.0,
                                shadows: [
                                  Shadow(
                                    color: Colors.black26,
                                    offset: Offset(2, 2),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 8),
                          
                          // Subtitle
                          const Text(
                            'Choose your game adventure!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF6B7280),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          
                          const SizedBox(height: 32),
                          
                          // Game Cards
                          _buildGameCard(
                            context,
                            title: '2048',
                            description: 'Join the tiles, reach 2048!',
                            emoji: '🔢',
                            gradient: const LinearGradient(
                              colors: [Color(0xFFf093fb), Color(0xFF667eea)],
                            ),
                            onTap: () => _navigateToGame(context, 'game2048'),
                          ),
                          
                          const SizedBox(height: 16),
                          
                          _buildGameCard(
                            context,
                            title: 'Memory Match',
                            description: 'Test your memory skills!',
                            emoji: '🧠',
                            gradient: const LinearGradient(
                              colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                            ),
                            onTap: () => _navigateToGame(context, 'memory'),
                          ),
                          
                          const SizedBox(height: 16),
                          
                          _buildGameCard(
                            context,
                            title: 'Sliding Puzzle',
                            description: 'Coming Soon!',
                            emoji: '🧩',
                            gradient: const LinearGradient(
                              colors: [Color(0xFF9CA3AF), Color(0xFF6B7280)],
                            ),
                            onTap: null, // Disabled for now
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameCard(
    BuildContext context, {
    required String title,
    required String description,
    required String emoji,
    required LinearGradient gradient,
    required VoidCallback? onTap,
  }) {
    final isEnabled = onTap != null;
    
    return GestureDetector(
      onTap: isEnabled ? () {
        HapticFeedback.selectionClick();
        onTap();
      } : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: isEnabled ? gradient : const LinearGradient(
            colors: [Color(0xFFE5E7EB), Color(0xFFD1D5DB)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: isEnabled ? [
            BoxShadow(
              color: gradient.colors.first.withValues(alpha: 0.3),
              blurRadius: 15,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          ] : [],
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: isEnabled ? 0.2 : 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  emoji,
                  style: TextStyle(
                    fontSize: 28,
                    color: isEnabled ? Colors.white : Colors.grey,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isEnabled ? Colors.white : Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14,
                      color: isEnabled ? Colors.white.withValues(alpha: 0.9) : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            if (isEnabled)
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.white.withValues(alpha: 0.8),
                size: 16,
              ),
          ],
        ),
      ),
    );
  }

  void _navigateToGame(BuildContext context, String gameType) {
    switch (gameType) {
      case 'game2048':
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const StartScreen()),
        );
        break;
      case 'memory':
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const MemoryMatchGame()),
        );
        break;
    }
  }
}