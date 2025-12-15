import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

// Sliding Puzzle Models
class SlidingPuzzleState {
  final List<int> tiles;
  final int moves;
  final bool isSolved;
  final DateTime startTime;
  final String timeElapsed;
  final int gridSize;

  SlidingPuzzleState({
    required this.tiles,
    this.moves = 0,
    this.isSolved = false,
    DateTime? startTime,
    this.timeElapsed = '00:00',
    this.gridSize = 4,
  }) : startTime = startTime ?? DateTime.now();

  SlidingPuzzleState copyWith({
    List<int>? tiles,
    int? moves,
    bool? isSolved,
    DateTime? startTime,
    String? timeElapsed,
    int? gridSize,
  }) {
    return SlidingPuzzleState(
      tiles: tiles ?? this.tiles,
      moves: moves ?? this.moves,
      isSolved: isSolved ?? this.isSolved,
      startTime: startTime ?? this.startTime,
      timeElapsed: timeElapsed ?? this.timeElapsed,
      gridSize: gridSize ?? this.gridSize,
    );
  }
}

// Sliding Puzzle Controller
class SlidingPuzzleController extends StateNotifier<SlidingPuzzleState> {
  late Timer _timer;
  final Random _random = Random();

  SlidingPuzzleController({int gridSize = 4}) : super(_initialState(gridSize)) {
    _startTimer();
  }

  // Create NxN puzzle grid (default 4x4)
  static SlidingPuzzleState _initialState(int gridSize) {
    final random = Random();
    List<int> tiles;
    
    // Keep generating until we get a solvable puzzle that's not already solved
    do {
      tiles = _generateSolvablePuzzleStatic(gridSize, random);
    } while (_checkPuzzleSolvedStatic(tiles, gridSize));
    
    return SlidingPuzzleState(
      tiles: tiles,
      gridSize: gridSize,
      isSolved: false, // Start in shuffled state
    );
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!state.isSolved) {
        final elapsed = DateTime.now().difference(state.startTime);
        final minutes = elapsed.inMinutes.toString().padLeft(2, '0');
        final seconds = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
        
        state = state.copyWith(timeElapsed: '$minutes:$seconds');
      }
    });
  }

  // Move tile if adjacent to empty space
  void moveTile(int index) {
    if (state.isSolved) return;

    final emptyIndex = state.tiles.indexOf(0);
    
    // Check if the clicked tile is adjacent to the empty space
    if (_isAdjacent(index, emptyIndex, state.gridSize)) {
      final newTiles = List<int>.from(state.tiles);
      
      // Swap the clicked tile with the empty space
      newTiles[emptyIndex] = newTiles[index];
      newTiles[index] = 0;
      
      final isSolved = _checkPuzzleSolved(newTiles, state.gridSize);
      
      state = state.copyWith(
        tiles: newTiles,
        moves: state.moves + 1,
        isSolved: isSolved,
      );

      if (isSolved) {
        _timer.cancel();
      }
    }
  }

  // Check if two positions are adjacent in the grid
  bool _isAdjacent(int index1, int index2, int gridSize) {
    final row1 = index1 ~/ gridSize;
    final col1 = index1 % gridSize;
    final row2 = index2 ~/ gridSize;
    final col2 = index2 % gridSize;
    
    // Check if tiles are horizontally or vertically adjacent
    return (row1 == row2 && (col1 - col2).abs() == 1) ||
           (col1 == col2 && (row1 - row2).abs() == 1);
  }

  // Check puzzle solved state
  bool _checkPuzzleSolved(List<int> tiles, int gridSize) {
    final totalTiles = gridSize * gridSize;
    
    // Check if tiles are in correct order (1, 2, 3, ..., n-1, 0)
    for (int i = 0; i < totalTiles - 1; i++) {
      if (tiles[i] != i + 1) return false;
    }
    return tiles[totalTiles - 1] == 0; // Empty space should be at the last position
  }

  // Generate solvable shuffled puzzle grid
  void shufflePuzzle() {
    _timer.cancel();
    
    List<int> newTiles;
    
    // Keep generating until we get a solvable puzzle
    do {
      newTiles = _generateSolvablePuzzle(state.gridSize);
    } while (_checkPuzzleSolved(newTiles, state.gridSize));
    
    state = SlidingPuzzleState(
      tiles: newTiles,
      moves: 0,
      isSolved: false,
      startTime: DateTime.now(),
      gridSize: state.gridSize,
    );
    
    _startTimer();
  }

  // Generate a solvable puzzle by making random valid moves from solved state
  List<int> _generateSolvablePuzzle(int gridSize) {
    final totalTiles = gridSize * gridSize;
    final tiles = List.generate(totalTiles - 1, (index) => index + 1)..add(0);
    
    // Make 1000 random valid moves to ensure solvability
    for (int i = 0; i < 1000; i++) {
      final emptyIndex = tiles.indexOf(0);
      final validMoves = _getValidMoves(emptyIndex, gridSize);
      
      if (validMoves.isNotEmpty) {
        final randomMove = validMoves[_random.nextInt(validMoves.length)];
        // Swap empty space with the selected tile
        tiles[emptyIndex] = tiles[randomMove];
        tiles[randomMove] = 0;
      }
    }
    
    return tiles;
  }

  // Get all valid moves for the empty space
  List<int> _getValidMoves(int emptyIndex, int gridSize) {
    final validMoves = <int>[];
    final totalTiles = gridSize * gridSize;
    
    // Check all positions to see which ones are adjacent to the empty space
    for (int i = 0; i < totalTiles; i++) {
      if (i != emptyIndex && _isAdjacent(i, emptyIndex, gridSize)) {
        validMoves.add(i);
      }
    }
    
    return validMoves;
  }

  // Alternative solvable check using inversion count (mathematical approach)
  bool _isSolvable(List<int> tiles, int gridSize) {
    int invCount = 0;
    final flatTiles = tiles.where((tile) => tile != 0).toList();
    
    // Count inversions
    for (int i = 0; i < flatTiles.length - 1; i++) {
      for (int j = i + 1; j < flatTiles.length; j++) {
        if (flatTiles[i] > flatTiles[j]) {
          invCount++;
        }
      }
    }
    
    // For odd grid width, puzzle is solvable if inversion count is even
    if (gridSize % 2 == 1) {
      return invCount % 2 == 0;
    } else {
      // For even grid width, consider blank position
      final emptyRow = tiles.indexOf(0) ~/ gridSize;
      if ((gridSize - emptyRow) % 2 == 1) {
        return invCount % 2 == 0;
      } else {
        return invCount % 2 == 1;
      }
    }
  }

  // Reset puzzle to solved state
  void resetPuzzle() {
    _timer.cancel();
    
    final totalTiles = state.gridSize * state.gridSize;
    final solvedTiles = List.generate(totalTiles - 1, (index) => index + 1)..add(0);
    
    state = SlidingPuzzleState(
      tiles: solvedTiles,
      moves: 0,
      isSolved: true,
      startTime: DateTime.now(),
      gridSize: state.gridSize,
    );
    
    _startTimer();
  }

  // Get hint for next move (optional feature)
  int? getHint() {
    if (state.isSolved) return null;
    
    // Simple hint: suggest moving a tile that's close to its target position
    final emptyIndex = state.tiles.indexOf(0);
    final validMoves = _getValidMoves(emptyIndex, state.gridSize);
    
    for (final move in validMoves) {
      final tile = state.tiles[move];
      final targetIndex = tile - 1;
      
      // If moving this tile gets it closer to target, suggest it
      if (_getDistance(move, targetIndex, state.gridSize) > 
          _getDistance(emptyIndex, targetIndex, state.gridSize)) {
        return move;
      }
    }
    
    return validMoves.isNotEmpty ? validMoves.first : null;
  }

  // Calculate Manhattan distance between two positions
  int _getDistance(int index1, int index2, int gridSize) {
    final row1 = index1 ~/ gridSize;
    final col1 = index1 % gridSize;
    final row2 = index2 ~/ gridSize;
    final col2 = index2 % gridSize;
    
    return (row1 - row2).abs() + (col1 - col2).abs();
  }

  // Get current game statistics
  Map<String, dynamic> getGameStats() {
    return {
      'moves': state.moves,
      'timeElapsed': state.timeElapsed,
      'isSolved': state.isSolved,
      'gridSize': state.gridSize,
    };
  }

  // Static helper methods for initial state generation
  static List<int> _generateSolvablePuzzleStatic(int gridSize, Random random) {
    final totalTiles = gridSize * gridSize;
    final tiles = List.generate(totalTiles - 1, (index) => index + 1)..add(0);
    
    // Make 1000 random valid moves to ensure solvability
    for (int i = 0; i < 1000; i++) {
      final emptyIndex = tiles.indexOf(0);
      final validMoves = _getValidMovesStatic(emptyIndex, gridSize, totalTiles);
      
      if (validMoves.isNotEmpty) {
        final randomMove = validMoves[random.nextInt(validMoves.length)];
        // Swap empty space with the selected tile
        tiles[emptyIndex] = tiles[randomMove];
        tiles[randomMove] = 0;
      }
    }
    
    return tiles;
  }

  static List<int> _getValidMovesStatic(int emptyIndex, int gridSize, int totalTiles) {
    final validMoves = <int>[];
    
    // Check all positions to see which ones are adjacent to the empty space
    for (int i = 0; i < totalTiles; i++) {
      if (i != emptyIndex && _isAdjacentStatic(i, emptyIndex, gridSize)) {
        validMoves.add(i);
      }
    }
    
    return validMoves;
  }

  static bool _isAdjacentStatic(int index1, int index2, int gridSize) {
    final row1 = index1 ~/ gridSize;
    final col1 = index1 % gridSize;
    final row2 = index2 ~/ gridSize;
    final col2 = index2 % gridSize;
    
    // Adjacent means same row with column difference of 1, or same column with row difference of 1
    return (row1 == row2 && (col1 - col2).abs() == 1) ||
           (col1 == col2 && (row1 - row2).abs() == 1);
  }

  static bool _checkPuzzleSolvedStatic(List<int> tiles, int gridSize) {
    final totalTiles = gridSize * gridSize;
    
    // Check if all tiles except the last one (empty space) are in correct positions
    for (int i = 0; i < totalTiles - 1; i++) {
      if (tiles[i] != i + 1) return false;
    }
    
    // Check if the empty space (0) is at the last position
    return tiles[totalTiles - 1] == 0;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
}

// Provider
final slidingPuzzleControllerProvider = StateNotifierProvider<SlidingPuzzleController, SlidingPuzzleState>(
  (ref) => SlidingPuzzleController(),
);