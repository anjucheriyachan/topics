import 'package:flutter/material.dart';
import 'dart:math';
import '../models/letter_item.dart';
import 'letter_tile_widget.dart';

class LetterGridWidget extends StatefulWidget {
  final List<LetterItem> letters;
  final Function(int row, int col) onLetterTap;
  final int? hintLetterIndex;
  final String targetLetter;

  const LetterGridWidget({
    super.key,
    required this.letters,
    required this.onLetterTap,
    this.hintLetterIndex,
    required this.targetLetter,
  });

  @override
  State<LetterGridWidget> createState() => _LetterGridWidgetState();
}

class _LetterGridWidgetState extends State<LetterGridWidget> {
  late List<int> shuffledIndices;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    // Create shuffled indices with constraint: no more than 2 target letters adjacent
    shuffledIndices = _generateValidShuffle();
    _isInitialized = true;
  }

  @override
  void didUpdateWidget(LetterGridWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // CRITICAL: Only reshuffle if the letters list itself has changed (new game)
    // Don't reshuffle just because letter states (isFound) changed
    if (widget.letters.length != oldWidget.letters.length || !_isInitialized) {
      shuffledIndices = _generateValidShuffle();
      _isInitialized = true;
    }
  }

  List<int> _generateValidShuffle() {
    const maxAttempts = 100;
    int attempts = 0;

    while (attempts < maxAttempts) {
      List<int> indices = List.generate(12, (index) => index);
      indices.shuffle(Random());

      if (_isValidArrangement(indices)) {
        return indices;
      }
      attempts++;
    }

    // Fallback: return any shuffle if max attempts reached
    List<int> indices = List.generate(12, (index) => index);
    indices.shuffle(Random());
    return indices;
  }

  bool _isValidArrangement(List<int> indices) {
    // Check all positions in the 3x4 grid
    for (int row = 0; row < 4; row++) {
      for (int col = 0; col < 3; col++) {
        int currentPos = row * 3 + col;
        int currentLetterIndex = indices[currentPos];
        String currentLetter = widget.letters[currentLetterIndex].letter;

        if (currentLetter == widget.targetLetter) {
          // Count adjacent target letters
          int adjacentTargetCount = 0;

          // Check right neighbor
          if (col < 2) {
            int rightPos = currentPos + 1;
            int rightLetterIndex = indices[rightPos];
            if (widget.letters[rightLetterIndex].letter ==
                widget.targetLetter) {
              adjacentTargetCount++;
            }
          }

          // Check bottom neighbor
          if (row < 3) {
            int bottomPos = currentPos + 3;
            int bottomLetterIndex = indices[bottomPos];
            if (widget.letters[bottomLetterIndex].letter ==
                widget.targetLetter) {
              adjacentTargetCount++;
            }
          }

          // Check left neighbor (to catch clusters)
          if (col > 0) {
            int leftPos = currentPos - 1;
            int leftLetterIndex = indices[leftPos];
            if (widget.letters[leftLetterIndex].letter == widget.targetLetter) {
              adjacentTargetCount++;
            }
          }

          // Check top neighbor (to catch clusters)
          if (row > 0) {
            int topPos = currentPos - 3;
            int topLetterIndex = indices[topPos];
            if (widget.letters[topLetterIndex].letter == widget.targetLetter) {
              adjacentTargetCount++;
            }
          }

          // If more than 2 target letters are adjacent, invalid
          if (adjacentTargetCount > 2) {
            return false;
          }
        }
      }
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (row) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (col) {
                  final gridPosition = row * 3 + col;
                  final letterIndex = shuffledIndices[gridPosition];
                  final letter = widget.letters[letterIndex];
                  final isHinted = widget.hintLetterIndex == letterIndex;

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: LetterTileWidget(
                      key: ValueKey(
                        'tile_${letter.row}_${letter.col}_${letter.isFound}',
                      ),
                      letter: letter,
                      onTap: () => widget.onLetterTap(letter.row, letter.col),
                      isHinted: isHinted,
                    ),
                  );
                }),
              ),
            );
          }),
        ),
      ),
    );
  }
}
