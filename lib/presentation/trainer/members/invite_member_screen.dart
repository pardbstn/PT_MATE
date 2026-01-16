import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../data/services/firestore_service.dart';

class InviteMemberScreen extends StatefulWidget {
  final String memberId;

  const InviteMemberScreen({super.key, required this.memberId});

  @override
  State<InviteMemberScreen> createState() => _InviteMemberScreenState();
}

class _InviteMemberScreenState extends State<InviteMemberScreen> {
  String _inviteCode = '';
  String _status = '';
  bool _isLoading = true;
  final _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();
    _generateAndSaveCode();
  }

  String _generateRandomCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random();
    return List.generate(6, (_) => chars[random.nextInt(chars.length)]).join();
  }

  Future<void> _generateAndSaveCode() async {
    setState(() {
      _isLoading = true;
      _status = '코드 생성 중...';
    });

    final code = _generateRandomCode();

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() {
          _status = '로그인이 필요합니다';
          _isLoading = false;
        });
        return;
      }

      debugPrint('Firebase 저장 시도: trainerId=${user.uid}, memberId=${widget.memberId}, code=$code');

      // Firebase에 저장
      await _firestoreService.saveMemberInviteCode(
        user.uid,
        widget.memberId,
        code,
      );

      debugPrint('Firebase 저장 성공!');

      // 만료된 코드 정리 (백그라운드)
      _firestoreService.cleanupExpiredInviteCodes();

      setState(() {
        _inviteCode = code;
        _status = '저장 완료! (24시간 유효)';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _inviteCode = code;
        _status = '저장 실패: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('회원 초대', style: TextStyle(color: Colors.black)),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '회원님을 앱에 초대하세요',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 40),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text(
                      '초대 코드',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    _isLoading
                        ? const CircularProgressIndicator()
                        : Text(
                            _inviteCode,
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 8,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                    const SizedBox(height: 12),
                    Text(
                      _status,
                      style: TextStyle(
                        fontSize: 12,
                        color: _status.contains('실패') ? Colors.red : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 복사 버튼
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                  ),
                  onPressed: _inviteCode.isEmpty ? null : () {
                    Clipboard.setData(ClipboardData(text: _inviteCode));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('초대코드가 복사되었습니다')),
                    );
                  },
                  child: const Text('코드 복사', style: TextStyle(color: Colors.white)),
                ),
              ),
              const SizedBox(height: 12),

              // 재발급 버튼
              TextButton(
                onPressed: _isLoading ? null : _generateAndSaveCode,
                child: const Text('새 코드 발급'),
              ),

              const SizedBox(height: 24),
              const Text(
                '* 코드는 24시간 동안 유효합니다',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
