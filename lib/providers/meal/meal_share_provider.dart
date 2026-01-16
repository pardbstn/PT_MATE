import 'package:flutter_riverpod/flutter_riverpod.dart';

class MealShare {
  final String id;
  final String memberId;
  final String memberName;
  final String mealType; // '아침', '점심', '저녁', '간식'
  final String? description;
  final DateTime createdAt;
  final String? trainerComment;
  final DateTime? commentedAt;

  MealShare({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.mealType,
    this.description,
    required this.createdAt,
    this.trainerComment,
    this.commentedAt,
  });

  MealShare copyWith({
    String? id,
    String? memberId,
    String? memberName,
    String? mealType,
    String? description,
    DateTime? createdAt,
    String? trainerComment,
    DateTime? commentedAt,
  }) {
    return MealShare(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      memberName: memberName ?? this.memberName,
      mealType: mealType ?? this.mealType,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      trainerComment: trainerComment ?? this.trainerComment,
      commentedAt: commentedAt ?? this.commentedAt,
    );
  }

  bool get hasComment => trainerComment != null && trainerComment!.isNotEmpty;
}

class MealShareNotifier extends StateNotifier<List<MealShare>> {
  MealShareNotifier() : super(_initialMeals);

  static final _initialMeals = [
    MealShare(
      id: '1',
      memberId: '1',
      memberName: '홍길동',
      mealType: '아침',
      description: '현미밥, 닭가슴살, 샐러드',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      trainerComment: '좋은 식단이에요! 단백질 섭취 잘하고 있네요.',
      commentedAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    MealShare(
      id: '2',
      memberId: '2',
      memberName: '김철수',
      mealType: '점심',
      description: '김치찌개, 밥, 계란후라이',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    MealShare(
      id: '3',
      memberId: '1',
      memberName: '홍길동',
      mealType: '저녁',
      description: '샐러드, 닭가슴살',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      trainerComment: '저녁은 탄수화물을 조금 줄이면 좋겠어요.',
      commentedAt: DateTime.now().subtract(const Duration(hours: 20)),
    ),
  ];

  void addMeal(MealShare meal) {
    state = [meal, ...state];
  }

  void addComment(String mealId, String comment) {
    state = state.map((meal) {
      if (meal.id == mealId) {
        return meal.copyWith(
          trainerComment: comment,
          commentedAt: DateTime.now(),
        );
      }
      return meal;
    }).toList();
  }

  List<MealShare> getMealsByMemberId(String memberId) {
    return state.where((meal) => meal.memberId == memberId).toList();
  }

  List<MealShare> getUncommentedMeals() {
    return state.where((meal) => !meal.hasComment).toList();
  }
}

final mealShareProvider =
    StateNotifierProvider<MealShareNotifier, List<MealShare>>((ref) {
  return MealShareNotifier();
});

final uncommentedMealsProvider = Provider<List<MealShare>>((ref) {
  final meals = ref.watch(mealShareProvider);
  return meals.where((meal) => !meal.hasComment).toList();
});

final mealsByMemberProvider =
    Provider.family<List<MealShare>, String>((ref, memberId) {
  final meals = ref.watch(mealShareProvider);
  return meals.where((meal) => meal.memberId == memberId).toList();
});
