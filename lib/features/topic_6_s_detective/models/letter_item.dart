class LetterItem {
  final String letter;
  final bool isTargetLetter; // true if it's 'S' or 's'
  final int row;
  final int col;
  bool isFound;
  bool isAnimating;

  LetterItem({
    required this.letter,
    required this.isTargetLetter,
    required this.row,
    required this.col,
    this.isFound = false,
    this.isAnimating = false,
  });

  LetterItem copyWith({
    String? letter,
    bool? isTargetLetter,
    int? row,
    int? col,
    bool? isFound,
    bool? isAnimating,
  }) {
    return LetterItem(
      letter: letter ?? this.letter,
      isTargetLetter: isTargetLetter ?? this.isTargetLetter,
      row: row ?? this.row,
      col: col ?? this.col,
      isFound: isFound ?? this.isFound,
      isAnimating: isAnimating ?? this.isAnimating,
    );
  }
}






