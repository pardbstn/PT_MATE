import '../models/curriculum.dart';

abstract class CurriculumRepository {
  Future<List<CurriculumPhase>> getPhases(String memberId);
  Future<List<SessionPlan>> getSessionPlans(String memberId);
  Future<SessionPlan?> getSessionPlan(String memberId, int sessionNumber);
  Future<SessionPlan> addSessionPlan(SessionPlan plan);
  Future<void> updateSessionPlan(SessionPlan plan);
  Future<List<Exercise>> getExercises();
}

class CurriculumRepositoryImpl implements CurriculumRepository {
  final List<CurriculumPhase> _phases = [];
  final List<SessionPlan> _sessionPlans = [];
  final List<Exercise> _exercises = [
    const Exercise(id: 'e1', name: '스쿼트', category: '하체'),
    const Exercise(id: 'e2', name: '레그프레스', category: '하체'),
    const Exercise(id: 'e3', name: '레그컬', category: '하체'),
    const Exercise(id: 'e4', name: '카프레이즈', category: '하체'),
    const Exercise(id: 'e5', name: '벤치프레스', category: '가슴'),
    const Exercise(id: 'e6', name: '덤벨 플라이', category: '가슴'),
    const Exercise(id: 'e7', name: '숄더프레스', category: '어깨'),
    const Exercise(id: 'e8', name: '사이드 레터럴 레이즈', category: '어깨'),
    const Exercise(id: 'e9', name: '데드리프트', category: '등'),
    const Exercise(id: 'e10', name: '랫풀다운', category: '등'),
    const Exercise(id: 'e11', name: '시티드 로우', category: '등'),
    const Exercise(id: 'e12', name: '플랭크', category: '코어'),
  ];

  CurriculumRepositoryImpl() {
    // 샘플 커리큘럼 구간 (회원 1)
    _phases.addAll([
      const CurriculumPhase(
        id: 'phase1',
        memberId: '1',
        name: '자세 습득',
        startSession: 1,
        endSession: 10,
        purpose: '정확한 자세와 운동 패턴 학습',
        orderIndex: 0,
      ),
      const CurriculumPhase(
        id: 'phase2',
        memberId: '1',
        name: '근비대',
        startSession: 11,
        endSession: 20,
        purpose: '근육량 증가 집중',
        orderIndex: 1,
      ),
      const CurriculumPhase(
        id: 'phase3',
        memberId: '1',
        name: '강도 상승',
        startSession: 21,
        endSession: 30,
        purpose: '고강도 트레이닝',
        orderIndex: 2,
      ),
    ]);

    // 샘플 회차별 계획 (회원 1)
    for (int i = 1; i <= 30; i++) {
      String title;
      List<ExerciseItem> exercises;

      if (i % 3 == 1) {
        title = '하체 운동';
        exercises = [
          ExerciseItem(id: 'ei${i}_1', exerciseId: 'e1', name: '스쿼트', weight: 40, reps: 12, sets: 4, orderIndex: 0),
          ExerciseItem(id: 'ei${i}_2', exerciseId: 'e2', name: '레그프레스', weight: 60, reps: 15, sets: 3, orderIndex: 1),
          ExerciseItem(id: 'ei${i}_3', exerciseId: 'e3', name: '레그컬', weight: 20, reps: 12, sets: 3, orderIndex: 2),
          ExerciseItem(id: 'ei${i}_4', exerciseId: 'e4', name: '카프레이즈', weight: 30, reps: 20, sets: 3, orderIndex: 3),
        ];
      } else if (i % 3 == 2) {
        title = '상체 운동';
        exercises = [
          ExerciseItem(id: 'ei${i}_1', exerciseId: 'e5', name: '벤치프레스', weight: 30, reps: 10, sets: 4, orderIndex: 0),
          ExerciseItem(id: 'ei${i}_2', exerciseId: 'e6', name: '덤벨 플라이', weight: 8, reps: 12, sets: 3, orderIndex: 1),
          ExerciseItem(id: 'ei${i}_3', exerciseId: 'e7', name: '숄더프레스', weight: 12, reps: 12, sets: 3, orderIndex: 2),
          ExerciseItem(id: 'ei${i}_4', exerciseId: 'e8', name: '사이드 레터럴 레이즈', weight: 4, reps: 15, sets: 3, orderIndex: 3),
        ];
      } else {
        title = '등/코어 운동';
        exercises = [
          ExerciseItem(id: 'ei${i}_1', exerciseId: 'e9', name: '데드리프트', weight: 50, reps: 8, sets: 4, orderIndex: 0),
          ExerciseItem(id: 'ei${i}_2', exerciseId: 'e10', name: '랫풀다운', weight: 30, reps: 12, sets: 3, orderIndex: 1),
          ExerciseItem(id: 'ei${i}_3', exerciseId: 'e11', name: '시티드 로우', weight: 25, reps: 12, sets: 3, orderIndex: 2),
          ExerciseItem(id: 'ei${i}_4', exerciseId: 'e12', name: '플랭크', weight: 0, reps: 60, sets: 3, orderIndex: 3),
        ];
      }

      _sessionPlans.add(SessionPlan(
        id: 'sp_1_$i',
        memberId: '1',
        sessionNumber: i,
        title: title,
        exercises: exercises,
        createdAt: DateTime.now().subtract(Duration(days: 30 - i)),
      ));
    }
  }

  @override
  Future<List<CurriculumPhase>> getPhases(String memberId) async {
    return _phases.where((p) => p.memberId == memberId).toList()
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
  }

  @override
  Future<List<SessionPlan>> getSessionPlans(String memberId) async {
    return _sessionPlans.where((s) => s.memberId == memberId).toList()
      ..sort((a, b) => a.sessionNumber.compareTo(b.sessionNumber));
  }

  @override
  Future<SessionPlan?> getSessionPlan(String memberId, int sessionNumber) async {
    try {
      return _sessionPlans.firstWhere(
        (s) => s.memberId == memberId && s.sessionNumber == sessionNumber,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<SessionPlan> addSessionPlan(SessionPlan plan) async {
    _sessionPlans.add(plan);
    return plan;
  }

  @override
  Future<void> updateSessionPlan(SessionPlan plan) async {
    final index = _sessionPlans.indexWhere((s) => s.id == plan.id);
    if (index != -1) {
      _sessionPlans[index] = plan;
    }
  }

  @override
  Future<List<Exercise>> getExercises() async {
    return _exercises;
  }
}
