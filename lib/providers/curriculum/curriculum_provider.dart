import 'package:flutter_riverpod/flutter_riverpod.dart';

class Exercise {
  final String id;
  final String name;
  final double weight;
  final int reps;
  final int sets;
  final String? memo;

  Exercise({
    required this.id,
    required this.name,
    required this.weight,
    required this.reps,
    required this.sets,
    this.memo,
  });

  Exercise copyWith({
    String? id,
    String? name,
    double? weight,
    int? reps,
    int? sets,
    String? memo,
  }) {
    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      weight: weight ?? this.weight,
      reps: reps ?? this.reps,
      sets: sets ?? this.sets,
      memo: memo ?? this.memo,
    );
  }
}

class SessionPlan {
  final String memberId;
  final int sessionNumber;
  final String title;
  final String phase;
  final String purpose;
  final List<Exercise> exercises;

  SessionPlan({
    required this.memberId,
    required this.sessionNumber,
    required this.title,
    required this.phase,
    required this.purpose,
    required this.exercises,
  });

  SessionPlan copyWith({
    String? memberId,
    int? sessionNumber,
    String? title,
    String? phase,
    String? purpose,
    List<Exercise>? exercises,
  }) {
    return SessionPlan(
      memberId: memberId ?? this.memberId,
      sessionNumber: sessionNumber ?? this.sessionNumber,
      title: title ?? this.title,
      phase: phase ?? this.phase,
      purpose: purpose ?? this.purpose,
      exercises: exercises ?? this.exercises,
    );
  }
}

class CurriculumNotifier extends StateNotifier<Map<String, SessionPlan>> {
  CurriculumNotifier() : super({});

  // 기본 템플릿 데이터
  static final _lowerBodyExercises = [
    Exercise(id: 'l1', name: '스쿼트', weight: 40, reps: 12, sets: 4, memo: '무릎이 발끝을 넘지 않게'),
    Exercise(id: 'l2', name: '레그프레스', weight: 60, reps: 15, sets: 3, memo: null),
    Exercise(id: 'l3', name: '레그컬', weight: 20, reps: 12, sets: 3, memo: '햄스트링 집중'),
    Exercise(id: 'l4', name: '레그익스텐션', weight: 25, reps: 12, sets: 3, memo: null),
    Exercise(id: 'l5', name: '카프레이즈', weight: 30, reps: 20, sets: 3, memo: null),
  ];

  static final _upperBodyExercises = [
    Exercise(id: 'u1', name: '벤치프레스', weight: 30, reps: 10, sets: 4, memo: '가슴까지 내리기'),
    Exercise(id: 'u2', name: '덤벨 플라이', weight: 8, reps: 12, sets: 3, memo: '가슴 스트레칭'),
    Exercise(id: 'u3', name: '숄더프레스', weight: 12, reps: 12, sets: 3, memo: '어깨 중립 유지'),
    Exercise(id: 'u4', name: '사이드 레터럴 레이즈', weight: 4, reps: 15, sets: 3, memo: '반동 없이'),
    Exercise(id: 'u5', name: '트라이셉 푸시다운', weight: 15, reps: 12, sets: 3, memo: null),
  ];

  static final _backCoreExercises = [
    Exercise(id: 'b1', name: '데드리프트', weight: 50, reps: 8, sets: 4, memo: '허리 중립 유지'),
    Exercise(id: 'b2', name: '랫풀다운', weight: 30, reps: 12, sets: 3, memo: '견갑 하강 먼저'),
    Exercise(id: 'b3', name: '시티드 로우', weight: 25, reps: 12, sets: 3, memo: '등 수축 집중'),
    Exercise(id: 'b4', name: '플랭크', weight: 0, reps: 60, sets: 3, memo: '60초 유지'),
    Exercise(id: 'b5', name: '크런치', weight: 0, reps: 20, sets: 3, memo: '복근 수축'),
  ];

  // 회차별 기본 운동 가져오기
  static List<Exercise> _getDefaultExercises(int sessionNumber, String phase) {
    // 회차에 따른 운동 종류 결정 (1: 하체, 2: 상체, 3: 등/코어)
    final type = sessionNumber % 3;
    List<Exercise> baseExercises;

    if (type == 1) {
      baseExercises = _lowerBodyExercises;
    } else if (type == 2) {
      baseExercises = _upperBodyExercises;
    } else {
      baseExercises = _backCoreExercises;
    }

    // 단계에 따른 중량 조절
    double weightMultiplier = 1.0;
    if (phase == '근비대') {
      weightMultiplier = 1.2; // 20% 증량
    } else if (phase == '강도 상승') {
      weightMultiplier = 1.5; // 50% 증량
    }

    return baseExercises.map((e) => Exercise(
      id: '${sessionNumber}_${e.id}',
      name: e.name,
      weight: (e.weight * weightMultiplier).roundToDouble(),
      reps: e.reps,
      sets: e.sets,
      memo: e.memo,
    )).toList();
  }

  static String _getSessionTitle(int sessionNumber) {
    final type = sessionNumber % 3;
    if (type == 1) return '하체 운동';
    if (type == 2) return '상체 운동';
    return '등/코어 운동';
  }

  static String _getPhase(int sessionNumber) {
    if (sessionNumber <= 6) return '자세 습득';
    if (sessionNumber <= 18) return '근비대';
    return '강도 상승';
  }

  static String _getPurpose(int sessionNumber) {
    if (sessionNumber <= 6) return '운동 동작 이해 및 기본 패턴 습득';
    if (sessionNumber <= 18) return '근육량 증가 및 점진적 중량 증가';
    return '고중량 훈련 및 퍼포먼스 향상';
  }

  String _getKey(String memberId, int sessionNumber) => '${memberId}_$sessionNumber';

  // 세션 플랜 가져오기 (없으면 기본 템플릿 반환)
  SessionPlan? getSessionPlan(String memberId, int sessionNumber) {
    final key = _getKey(memberId, sessionNumber);
    if (state.containsKey(key)) {
      return state[key];
    }
    // 기본 템플릿 반환
    final phase = _getPhase(sessionNumber);
    return SessionPlan(
      memberId: memberId,
      sessionNumber: sessionNumber,
      title: _getSessionTitle(sessionNumber),
      phase: phase,
      purpose: _getPurpose(sessionNumber),
      exercises: _getDefaultExercises(sessionNumber, phase),
    );
  }

  // 회원에게 기본 템플릿 적용
  void applyTemplateForMember(String memberId, int totalSessions) {
    for (int i = 1; i <= totalSessions; i++) {
      final key = _getKey(memberId, i);
      if (!state.containsKey(key)) {
        final phase = _getPhase(i);
        state = {
          ...state,
          key: SessionPlan(
            memberId: memberId,
            sessionNumber: i,
            title: _getSessionTitle(i),
            phase: phase,
            purpose: _getPurpose(i),
            exercises: _getDefaultExercises(i, phase),
          ),
        };
      }
    }
  }

  void addExercise(String memberId, int sessionNumber, Exercise exercise) {
    final key = _getKey(memberId, sessionNumber);
    final current = state[key] ?? getSessionPlan(memberId, sessionNumber);

    if (current != null) {
      state = {
        ...state,
        key: current.copyWith(
          exercises: [...current.exercises, exercise],
        ),
      };
    }
  }

  void updateExercise(String memberId, int sessionNumber, int index, Exercise exercise) {
    final key = _getKey(memberId, sessionNumber);
    final current = state[key];

    if (current != null) {
      final newExercises = List<Exercise>.from(current.exercises);
      newExercises[index] = exercise;
      state = {
        ...state,
        key: current.copyWith(exercises: newExercises),
      };
    }
  }

  void deleteExercise(String memberId, int sessionNumber, int index) {
    final key = _getKey(memberId, sessionNumber);
    final current = state[key];

    if (current != null) {
      final newExercises = List<Exercise>.from(current.exercises);
      newExercises.removeAt(index);
      state = {
        ...state,
        key: current.copyWith(exercises: newExercises),
      };
    }
  }

  void reorderExercises(String memberId, int sessionNumber, int oldIndex, int newIndex) {
    final key = _getKey(memberId, sessionNumber);
    final current = state[key];

    if (current != null) {
      final newExercises = List<Exercise>.from(current.exercises);
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final item = newExercises.removeAt(oldIndex);
      newExercises.insert(newIndex, item);
      state = {
        ...state,
        key: current.copyWith(exercises: newExercises),
      };
    }
  }
}

final curriculumProvider = StateNotifierProvider<CurriculumNotifier, Map<String, SessionPlan>>((ref) {
  return CurriculumNotifier();
});

final sessionPlanProvider = Provider.family<SessionPlan?, (String, int)>((ref, params) {
  final (memberId, sessionNumber) = params;
  final notifier = ref.read(curriculumProvider.notifier);
  // state 변화 감지를 위해 watch
  ref.watch(curriculumProvider);
  // getSessionPlan을 통해 기본 템플릿도 반환
  return notifier.getSessionPlan(memberId, sessionNumber);
});
