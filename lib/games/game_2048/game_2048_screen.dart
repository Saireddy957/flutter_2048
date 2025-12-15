import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../../game.dart';
import '../../managers/settings.dart';
import '../../components/settings_screen.dart';

class Game2048Screen extends StatefulWidget {
  const Game2048Screen({super.key});

  @override
  State<Game2048Screen> createState() => _Game2048ScreenState();
}

class _Game2048ScreenState extends State<Game2048Screen>
  with TickerProviderStateMixin {
  String _gridSize = '';
  String _difficulty = '';
  String _gameMode = 'Classic';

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
    _loadSettings();
    _fadeController.forward();
  }

  Future<void> _loadSettings() async {
    // Remove difficulty loading since we're using dropdowns now
  }

  bool get _canStartGame => _gridSize.isNotEmpty && _difficulty.isNotEmpty;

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
              // Back button
              Positioned(
                top: 16,
                left: 16,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 24),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              
              // Settings button
              Positioned(
                top: 16,
                right: 16,
                child: IconButton(
                  icon: const Icon(Icons.settings, color: Colors.white, size: 28),
                  onPressed: () async {
                    final changed = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(builder: (_) => const SettingsScreen()));
                    if (changed == true) _loadSettings();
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
                              '2048',
                              style: TextStyle(
                                fontSize: 72,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 3.0,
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
                            'Join the tiles, reach 2048!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF6B7280),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          
                          const SizedBox(height: 32),
                          
                          // Grid Size Dropdown
                          _buildDropdown(
                            label: 'Grid Size',
                            value: _gridSize,
                            hint: 'Select Grid Size',
                            items: const ['4×4', '5×5'],
                            onChanged: (value) => setState(() => _gridSize = value ?? ''),
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // Difficulty Dropdown  
                          _buildDropdown(
                            label: 'Difficulty',
                            value: _difficulty,
                            hint: 'Select Difficulty',
                            items: const ['Easy', 'Medium', 'Hard'],
                            onChanged: (value) => setState(() => _difficulty = value ?? ''),
                          ),
                          
                          const SizedBox(height: 32),
                          
                          // Game Mode
                          Column(
                            children: [
                              const Text(
                                'Game Mode',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF374151), // gray-700
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: ['Classic', 'Timed', 'Endless'].map((mode) {
                                  final isSelected = _gameMode == mode;
                                  return Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        right: mode == 'Endless' ? 0 : 4,
                                        left: mode == 'Classic' ? 0 : 4,
                                      ),
                                      child: GestureDetector(
                                        onTap: () => setState(() => _gameMode = mode),
                                        child: AnimatedContainer(
                                          duration: const Duration(milliseconds: 200),
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: isSelected 
                                                ? const Color(0xFFf093fb) // bright pink
                                                : const Color(0xFFF3F4F6), // gray-100
                                            borderRadius: BorderRadius.circular(20),
                                            boxShadow: isSelected ? [
                                              BoxShadow(
                                                color: Colors.black.withValues(alpha: 0.1),
                                                blurRadius: 4,
                                                spreadRadius: 1,
                                              ),
                                            ] : null,
                                          ),
                                          transform: Matrix4.identity()
                                            ..scale(isSelected ? 1.05 : 1.0),
                                          child: Text(
                                            mode,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: isSelected 
                                                  ? Colors.white 
                                                  : const Color(0xFF374151),
                                              fontWeight: FontWeight.w500,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 32),
                          
                          // Start Game Button
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _canStartGame ? _handleStartGame : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: EdgeInsets.zero,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: _canStartGame 
                                      ? const LinearGradient(
                                          colors: [Color(0xFFf093fb), Color(0xFF667eea)],
                                        )
                                      : const LinearGradient(
                                          colors: [Color(0xFFD1D5DB), Color(0xFF9CA3AF)],
                                        ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: _canStartGame ? [
                                    BoxShadow(
                                      color: const Color(0xFFf093fb).withValues(alpha: 0.5),
                                      blurRadius: 20,
                                      spreadRadius: 2,
                                    ),
                                  ] : null,
                                ),
                                child: const Center(
                                  child: Text(
                                    'Start Game',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 24),
                          
                          // Footer
                          const Text(
                            'Swipe or use arrow keys to move tiles',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF9CA3AF), // gray-500
                              fontStyle: FontStyle.italic,
                            ),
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

  Widget _buildDropdown({
    required String label,
    required String value,
    required String hint,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151), // gray-700
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFD1D5DB), // gray-300
              width: 2,
            ),
          ),
          child: DropdownButtonFormField<String>(
            value: value.isEmpty ? null : value,
            decoration: InputDecoration(
              hintText: hint,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            items: items.map((item) {
              return DropdownMenuItem(
                value: item,
                child: Text(item),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  void _handleStartGame() async {
    final navigator = Navigator.of(context);
    final soundOn = await SettingsService.getSoundEnabled();
    if (!mounted) return;
    if (soundOn) HapticFeedback.selectionClick();
    
    // Convert difficulty string to enum if needed
    final tiles = _getTilesForDifficulty(_difficulty);
    final fourChance = _getFourChanceForDifficulty(_difficulty);
    
    // Set time limit for timed mode
    int? timeLimit;
    if (_gameMode == 'Timed') {
      switch (_difficulty) {
        case 'Easy':
          timeLimit = 300; // 5 minutes
          break;
        case 'Medium':
          timeLimit = 180; // 3 minutes
          break;
        case 'Hard':
          timeLimit = 120; // 2 minutes
          break;
        default:
          timeLimit = 180;
      }
    }
    
    navigator.push(MaterialPageRoute(
        builder: (_) => Game(
          startingTiles: tiles, 
          startingFourChance: fourChance,
          gridSize: _gridSize,
          gameMode: _gameMode,
          timeLimit: timeLimit,
        )));
  }

  int _getTilesForDifficulty(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return 2;
      case 'Medium':
        return 1;
      case 'Hard':
        return 1;
      default:
        return 1;
    }
  }

  double _getFourChanceForDifficulty(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return 0.0;
      case 'Medium':
        return 0.05;
      case 'Hard':
        return 0.20;
      default:
        return 0.05;
    }
  }
}