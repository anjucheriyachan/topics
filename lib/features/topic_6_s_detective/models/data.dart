class SDetectiveChapterData {
  final String id;
  final String chapterType;
  final String activityType;
  final String title;
  final String subtitle;
  final List<String> targetWords;
  final List<String> introAudios;
  final List<String> successAudios;
  final List<String> failAudios;
  final List<String> roundPrompts;
  final List<String> finishAudios;
  final String buttonText;
  final List<dynamic> expectedWords;

  SDetectiveChapterData({
    required this.id,
    required this.chapterType,
    required this.activityType,
    required this.title,
    required this.subtitle,
    required this.targetWords,
    required this.introAudios,
    required this.successAudios,
    required this.failAudios,
    required this.roundPrompts,
    required this.finishAudios,
    required this.buttonText,
    required this.expectedWords,
  });

  factory SDetectiveChapterData.fromMap(Map<String, dynamic> map) {
    return SDetectiveChapterData(
      id: map['id'] as String,
      chapterType: map['chapterType'] as String,
      activityType: map['activityType'] as String,
      title: map['title'] as String,
      subtitle: map['subtitle'] as String,
      targetWords: List<String>.from(map['targetWords'] as List),
      introAudios: List<String>.from(map['introAudios'] as List),
      successAudios: List<String>.from(map['successAudios'] as List),
      failAudios: List<String>.from(map['failAudios'] as List),
      roundPrompts: List<String>.from(map['roundPrompts'] as List),
      finishAudios: List<String>.from(map['finishAudios'] as List),
      buttonText: map['buttonText'] as String,
      expectedWords: map['expectedWords'] as List,
    );
  }

  // Get target letter (first item in targetWords)
  String get targetLetter => targetWords.first;

  // Get all distractor letters (remaining items)
  List<String> get distractorLetters => targetWords.sublist(1);

  // Count of target letters (3 capital + 3 lowercase = 6)
  int get targetLetterCount => 6;
}

// Example data
const Map<String, dynamic> sDetectiveChapterData = {
  "id": "topic_6_s_detective",
  "chapterType": "activity",
  "activityType": "3",
  "title": "S Detective!",
  "subtitle": "",
  "targetWords": ["S"], // Changed from ["s"] to ["S"]
  "introAudios": ["find_all_big_s_and_small_s_letters.mp3"],
  "successAudios": [
    "yes.mp3",
    "great.mp3",
    "nice.mp3",
    "good.mp3",
    "one_more.mp3",
    "perfect.mp3",
  ],
  "failAudios": ["look_for_s.mp3", "find_the_curvy_s.mp3", "look_here.mp3"],
  "roundPrompts": [""],
  "finishAudios": [
    "you_found_them_all.mp3",
    "great_job_detective.mp3",
    "now_lets_learn_s_words.mp3",
  ],
  "buttonText": "Now lets learn S words",
  "expectedWords": [
    [
      "C", // Distractor capital 1
      "O", // Distractor capital 2
      "G", // Distractor capital 3
      "c", // Distractor lowercase 1
      "o", // Distractor lowercase 2
      "e",
    ],
  ],
};

// Topic 8 data for Letter T
const Map<String, dynamic> tDetectiveChapterData = {
  "id": "topic_8_t_detective",
  "chapterType": "activity",
  "activityType": "3",
  "title": "T Detective!",
  "subtitle": "",
  "targetWords": ["T"], // Target letter T
  "introAudios": ["find_all_big_t_and_small_t_letters.mp3"],
  "successAudios": [
    "yes.mp3",
    "great.mp3",
    "nice.mp3",
    "good.mp3",
    "one_more.mp3",
    "perfect.mp3",
  ],
  "failAudios": ["look_for_t.mp3", "find_the_straight_t.mp3", "look_here.mp3"],
  "roundPrompts": [""],
  "finishAudios": [
    "you_found_them_all.mp3",
    "great_job_detective.mp3",
    "now_lets_learn_t_words.mp3",
  ],
  "buttonText": "Now lets learn T words",
  "expectedWords": [
    [
      "H", // Distractor capital 1
      "L", // Distractor capital 2
      "I", // Distractor capital 3
      "h", // Distractor lowercase 1
      "l", // Distractor lowercase 2
      "i",
    ],
  ],
};
