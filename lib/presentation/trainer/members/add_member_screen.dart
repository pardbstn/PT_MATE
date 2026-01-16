import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/enums.dart';
import '../../../providers/members/members_provider.dart';
import '../../router/app_routes.dart';

class AddMemberScreen extends ConsumerStatefulWidget {
  const AddMemberScreen({super.key});

  @override
  ConsumerState<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends ConsumerState<AddMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _membershipTypeController = TextEditingController();
  final _ageController = TextEditingController();
  final _totalSessionsController = TextEditingController();

  String? _gender;
  MemberGoal? _goal;
  DateTime _startDate = DateTime.now();
  DateTime? _expirationDate;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _membershipTypeController.dispose();
    _ageController.dispose();
    _totalSessionsController.dispose();
    super.dispose();
  }

  Future<void> _selectStartDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() => _startDate = date);
    }
  }

  Future<void> _selectExpirationDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _expirationDate ?? _startDate.add(const Duration(days: 90)),
      firstDate: _startDate,
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (date != null) {
      setState(() => _expirationDate = date);
    }
  }

  bool _isSaving = false;

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSaving) return;

    setState(() => _isSaving = true);

    try {
      // Provider에 회원 추가하고 새 회원 ID 받기
      final newMemberId = await ref.read(membersProvider.notifier).addMember(
        name: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim().isNotEmpty
            ? _phoneController.text.trim()
            : null,
        membershipType: _membershipTypeController.text.trim().isNotEmpty
            ? _membershipTypeController.text.trim()
            : null,
        goal: _goal!,
        totalSessions: int.parse(_totalSessionsController.text),
        startDate: _startDate,
        expirationDate: _expirationDate,
        gender: _gender,
        age: _ageController.text.isNotEmpty ? int.tryParse(_ageController.text) : null,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('회원이 추가되었습니다')),
        );

        // 회원 상세 화면으로 이동 (pop 후 push로 스택 관리)
        context.pop();
        context.push(AppRoutes.trainerMemberDetailPath(newMemberId));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('회원 추가 실패: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('회원 추가'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 기본 정보 섹션
              const _SectionTitle(title: '기본 정보'),
              const SizedBox(height: 16),

              // 이름
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: '이름 *',
                ),
                validator: Validators.name,
              ),
              const SizedBox(height: 16),

              // 전화번호
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: '전화번호',
                  hintText: '010-0000-0000',
                ),
              ),
              const SizedBox(height: 16),

              // 성별
              Row(
                children: [
                  const Text(
                    '성별 (선택)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'male', label: Text('남')),
                      ButtonSegment(value: 'female', label: Text('여')),
                    ],
                    selected: _gender != null ? {_gender!} : {},
                    onSelectionChanged: (selected) {
                      setState(() => _gender = selected.firstOrNull);
                    },
                    emptySelectionAllowed: true,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 나이
              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '나이 (선택)',
                ),
              ),
              const SizedBox(height: 32),

              // 회원권 정보 섹션
              const _SectionTitle(title: '회원권 정보'),
              const SizedBox(height: 16),

              // 회원권 종류
              TextFormField(
                controller: _membershipTypeController,
                decoration: const InputDecoration(
                  labelText: '회원권 종류',
                  hintText: '예: PT 20회, PT 30회',
                ),
              ),
              const SizedBox(height: 16),

              // 총 PT 횟수
              TextFormField(
                controller: _totalSessionsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '총 PT 횟수 *',
                ),
                validator: (v) => Validators.positiveNumber(v, '총 PT 횟수'),
              ),
              const SizedBox(height: 16),

              // 시작일
              InkWell(
                onTap: _selectStartDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: '시작일 *',
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_startDate.year}.${_startDate.month.toString().padLeft(2, '0')}.${_startDate.day.toString().padLeft(2, '0')}',
                      ),
                      const Icon(Icons.calendar_today, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 만료일
              InkWell(
                onTap: _selectExpirationDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: '만료일 (선택)',
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _expirationDate != null
                            ? '${_expirationDate!.year}.${_expirationDate!.month.toString().padLeft(2, '0')}.${_expirationDate!.day.toString().padLeft(2, '0')}'
                            : '선택하세요',
                        style: TextStyle(
                          color: _expirationDate != null
                              ? null
                              : AppColors.textSecondary,
                        ),
                      ),
                      const Icon(Icons.calendar_today, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // PT 정보 섹션
              const _SectionTitle(title: 'PT 정보'),
              const SizedBox(height: 16),

              // 목적
              DropdownButtonFormField<MemberGoal>(
                initialValue: _goal,
                decoration: const InputDecoration(
                  labelText: '목적 *',
                ),
                hint: const Text('목적을 선택해주세요'),
                items: MemberGoal.values.map((goal) {
                  return DropdownMenuItem(
                    value: goal,
                    child: Text(goal.label),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _goal = value);
                },
                validator: (value) {
                  if (value == null) {
                    return '목적을 선택해주세요';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // 저장 버튼
              ElevatedButton(
                onPressed: _isSaving ? null : _handleSave,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('저장하기'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }
}
