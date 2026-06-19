class RewardResult {
  const RewardResult({
    required this.starsAwarded,
    required this.totalStars,
    required this.savedPath,
  });

  final int starsAwarded;
  final int totalStars;
  final String savedPath;
}
