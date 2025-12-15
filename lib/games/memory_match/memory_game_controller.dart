import 'dart:async';
import 'dart:math' as math;

// Card Model
class CardModel {
  final int id;
  final String value;
  bool isFlipped;
  bool isMatched;

  CardModel({
    required this.id,
    required this.value,
    this.isFlipped = false,
    this.isMatched = false,
  });

  CardModel copyWith({
    int? id,
    String? value,
    bool? isFlipped,
    bool? isMatched,
  }) {
    return CardModel(
      id: id ?? this.id,
      value: value ?? this.value,
      isFlipped: isFlipped ?? this.isFlipped,
      isMatched: isMatched ?? this.isMatched,
    );
  }
}

// Memory Match Game Controller
class MemoryMatchController {
  List<CardModel> cards = [];
  int moves = 0;
  int score = 0;
  int matchedPairs = 0;
  final int totalPairs = 8;
  bool isGameComplete = false;
  DateTime? startTime;
  String timeElapsed = '00:00';
  Timer? _timer;
  
  // Track currently flipped cards
  List<int> _flippedCardIndices = [];
  bool _isChecking = false;
  
  // Card symbols for pairs
  final List<String> _symbols = ['🎮', '🎲', '🎯', '🎸', '🎨', '🎭', '🎪', '🎊'];
  
  // Callback for UI updates
  Function()? onStateChanged;
  
  MemoryMatchController({this.onStateChanged}) {
    initializeGame();
  }
  
  // Initialize cards with pairs and shuffle them
  void initializeGame() {
    cards.clear();
    moves = 0;
    score = 0;
    matchedPairs = 0;
    isGameComplete = false;
    _flippedCardIndices.clear();
    _isChecking = false;
    startTime = DateTime.now();
    
    // Create pairs of cards
    List<String> cardValues = [];
    for (int i = 0; i < totalPairs; i++) {
      cardValues.add(_symbols[i]);
      cardValues.add(_symbols[i]); // Add pair
    }
    
    // Shuffle the cards
    cardValues.shuffle(math.Random());
    
    // Create CardModel objects
    for (int i = 0; i < cardValues.length; i++) {
      cards.add(CardModel(
        id: i,
        value: cardValues[i],
      ));
    }
    
    _startTimer();
    _notifyStateChanged();
  }
  
  // Start the game timer
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!isGameComplete && startTime != null) {
        final elapsed = DateTime.now().difference(startTime!);
        final minutes = elapsed.inMinutes.toString().padLeft(2, '0');
        final seconds = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
        timeElapsed = '$minutes:$seconds';
        _notifyStateChanged();
      }
    });
  }
  
  // Handle card flip logic and match checking
  void flipCard(int index) {
    // Prevent flipping if:
    // - Game is complete
    // - Card is already flipped or matched
    // - Currently checking for matches
    // - Already have 2 cards flipped
    if (isGameComplete || 
        cards[index].isFlipped || 
        cards[index].isMatched || 
        _isChecking ||
        _flippedCardIndices.length >= 2) {
      return;
    }
    
    // Flip the card
    cards[index].isFlipped = true;
    _flippedCardIndices.add(index);
    _notifyStateChanged();
    
    // Check for match when 2 cards are flipped
    if (_flippedCardIndices.length == 2) {
      moves++;
      _checkForMatch();
    }
  }
  
  // Check if the two flipped cards match
  void _checkForMatch() {
    _isChecking = true;
    
    final firstIndex = _flippedCardIndices[0];
    final secondIndex = _flippedCardIndices[1];
    final firstCard = cards[firstIndex];
    final secondCard = cards[secondIndex];
    
    if (firstCard.value == secondCard.value) {
      // Match found!
      Timer(const Duration(milliseconds: 500), () {
        cards[firstIndex].isMatched = true;
        cards[secondIndex].isMatched = true;
        matchedPairs++;
        score += 10; // Award points for match
        
        _flippedCardIndices.clear();
        _isChecking = false;
        
        // Check if game is complete
        _checkGameCompletion();
        _notifyStateChanged();
      });
    } else {
      // No match - flip cards back after delay
      Timer(const Duration(milliseconds: 1000), () {
        cards[firstIndex].isFlipped = false;
        cards[secondIndex].isFlipped = false;
        
        _flippedCardIndices.clear();
        _isChecking = false;
        _notifyStateChanged();
      });
    }
  }
  
  // Check if all cards are matched (game completion)
  void _checkGameCompletion() {
    if (matchedPairs == totalPairs) {
      isGameComplete = true;
      _timer?.cancel();
      
      // Bonus points for completing the game
      score += 50;
      
      // Time bonus (faster completion = more points)
      if (startTime != null) {
        final elapsed = DateTime.now().difference(startTime!);
        final timeBonus = math.max(0, 300 - elapsed.inSeconds); // Max 5 min bonus
        score += timeBonus;
      }
    }
  }
  
  // Reset game state
  void resetGame() {
    _timer?.cancel();
    initializeGame();
  }
  
  // Get current game statistics
  Map<String, dynamic> getGameStats() {
    return {
      'moves': moves,
      'score': score,
      'matchedPairs': matchedPairs,
      'totalPairs': totalPairs,
      'timeElapsed': timeElapsed,
      'isComplete': isGameComplete,
    };
  }
  
  // Notify UI of state changes
  void _notifyStateChanged() {
    onStateChanged?.call();
  }
  
  // Clean up resources
  void dispose() {
    _timer?.cancel();
  }
}