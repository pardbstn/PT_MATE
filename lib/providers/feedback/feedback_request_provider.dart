import 'package:flutter_riverpod/flutter_riverpod.dart';

class FeedbackRequest {
  final String id;
  final String memberId;
  final String memberName;
  final String exerciseName;
  final String question;
  final String mediaType; // 'photo' or 'video'
  final String? mediaUrl;
  final DateTime createdAt;
  final String status; // 'pending', 'replied'
  final String? trainerReply;
  final DateTime? repliedAt;

  FeedbackRequest({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.exerciseName,
    required this.question,
    required this.mediaType,
    this.mediaUrl,
    required this.createdAt,
    required this.status,
    this.trainerReply,
    this.repliedAt,
  });

  FeedbackRequest copyWith({
    String? id,
    String? memberId,
    String? memberName,
    String? exerciseName,
    String? question,
    String? mediaType,
    String? mediaUrl,
    DateTime? createdAt,
    String? status,
    String? trainerReply,
    DateTime? repliedAt,
  }) {
    return FeedbackRequest(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      memberName: memberName ?? this.memberName,
      exerciseName: exerciseName ?? this.exerciseName,
      question: question ?? this.question,
      mediaType: mediaType ?? this.mediaType,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      trainerReply: trainerReply ?? this.trainerReply,
      repliedAt: repliedAt ?? this.repliedAt,
    );
  }
}

class FeedbackRequestNotifier extends StateNotifier<List<FeedbackRequest>> {
  FeedbackRequestNotifier() : super(_initialRequests);

  // 신규 사용자는 피드백 요청이 없음 - 빈 상태로 시작
  static final _initialRequests = <FeedbackRequest>[];

  void addRequest(FeedbackRequest request) {
    state = [request, ...state];
  }

  void replyToRequest(String requestId, String reply) {
    state = state.map((req) {
      if (req.id == requestId) {
        return req.copyWith(
          status: 'replied',
          trainerReply: reply,
          repliedAt: DateTime.now(),
        );
      }
      return req;
    }).toList();
  }

  List<FeedbackRequest> getPendingRequests() {
    return state.where((req) => req.status == 'pending').toList();
  }

  List<FeedbackRequest> getRequestsByMemberId(String memberId) {
    return state.where((req) => req.memberId == memberId).toList();
  }
}

final feedbackRequestProvider =
    StateNotifierProvider<FeedbackRequestNotifier, List<FeedbackRequest>>((ref) {
  return FeedbackRequestNotifier();
});

final pendingFeedbackRequestsProvider = Provider<List<FeedbackRequest>>((ref) {
  final requests = ref.watch(feedbackRequestProvider);
  return requests.where((req) => req.status == 'pending').toList();
});

final feedbackRequestsByMemberProvider =
    Provider.family<List<FeedbackRequest>, String>((ref, memberId) {
  final requests = ref.watch(feedbackRequestProvider);
  return requests.where((req) => req.memberId == memberId).toList();
});
