enum Difficulty { easy, normal, hard }

extension DifficultyExt on Difficulty {
  String get name => toString().split('.').last;

}

Difficulty parseDifficulty(String s) {
  return Difficulty.values.firstWhere(
      (e) => e.toString().split('.').last == s,
      orElse: () => Difficulty.normal);
}
 
