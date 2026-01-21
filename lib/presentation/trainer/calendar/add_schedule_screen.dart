import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../providers/members/members_provider.dart';

class AddScheduleScreen extends ConsumerStatefulWidget {
  const AddScheduleScreen({super.key});

  @override
  ConsumerState<AddScheduleScreen> createState() => _AddScheduleScreenState();
}

class _AddScheduleScreenState extends ConsumerState<AddScheduleScreen> {
  String? _selectedMemberId;
  DateTime _selectedDate = DateTime.now();
  late TimeOfDay _selectedTime;
  int _duration = 60;

  @override
  void initState() {
    super.initState();
    // 현재 시간을 5분 단위로 반올림
    final now = TimeOfDay.now();
    final roundedMinute = ((now.minute / 5).ceil() * 5) % 60;
    final adjustedHour = now.minute > 55 ? (now.hour + 1) % 24 : now.hour;
    _selectedTime = TimeOfDay(hour: adjustedHour, minute: roundedMinute);
  }
  String _repeatType = 'none';
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  Future<void> _selectTime() async {
    // 임시 변수로 선택된 시간 저장
    DateTime tempDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          height: 300,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // 상단 헤더
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppColors.border),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        '취소',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                    const Text(
                      '시간 선택',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedTime = TimeOfDay(
                            hour: tempDateTime.hour,
                            minute: tempDateTime.minute,
                          );
                        });
                        Navigator.pop(context);
                      },
                      child: const Text(
                        '확인',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // CupertinoDatePicker with 5-minute interval
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  initialDateTime: tempDateTime,
                  minuteInterval: 5,
                  use24hFormat: true,
                  onDateTimeChanged: (DateTime newDateTime) {
                    tempDateTime = newDateTime;
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleSave() {
    if (_selectedMemberId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('회원을 선택해주세요')),
      );
      return;
    }

    // 저장 로직
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('일정이 추가되었습니다')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final members = ref.watch(membersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('일정 추가'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 회원 선택
            _buildDropdown(
              label: '회원 선택 *',
              value: _selectedMemberId,
              items: members.map((member) {
                return DropdownMenuItem(
                  value: member.id,
                  child: Text(member.name),
                );
              }).toList(),
              onChanged: (value) => setState(() => _selectedMemberId = value),
            ),
            const SizedBox(height: 16),

            // 날짜 선택
            _buildSelector(
              label: '날짜 *',
              value: '${_selectedDate.year}.${_selectedDate.month.toString().padLeft(2, '0')}.${_selectedDate.day.toString().padLeft(2, '0')}',
              icon: Icons.calendar_today,
              onTap: _selectDate,
            ),
            const SizedBox(height: 16),

            // 시간 선택
            _buildSelector(
              label: '시간 *',
              value: '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
              icon: Icons.access_time,
              onTap: _selectTime,
            ),
            const SizedBox(height: 16),

            // 수업 시간
            _buildDropdown(
              label: '수업 시간',
              value: _duration,
              items: const [
                DropdownMenuItem(value: 30, child: Text('30분')),
                DropdownMenuItem(value: 60, child: Text('60분')),
                DropdownMenuItem(value: 90, child: Text('90분')),
              ],
              onChanged: (value) => setState(() => _duration = value ?? 60),
            ),
            const SizedBox(height: 24),

            // 반복 설정
            const Text(
              '반복 설정',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            RadioGroup<String>(
              groupValue: _repeatType,
              onChanged: (v) => setState(() => _repeatType = v ?? 'none'),
              child: Column(
                children: [
                  _buildRadioTile('none', '반복 없음'),
                  _buildRadioTile('weekly', '매주 반복'),
                  _buildRadioTile('biweekly', '격주 반복'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 메모
            TextFormField(
              controller: _noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: '메모 (선택)',
                hintText: '메모를 입력해주세요',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 32),

            // 저장 버튼
            ElevatedButton(
              onPressed: _handleSave,
              child: const Text('저장하기'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required Function(T?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<T>(
          initialValue: value,
          items: items,
          onChanged: onChanged,
          decoration: const InputDecoration(
            hintText: '선택해주세요',
          ),
        ),
      ],
    );
  }

  Widget _buildSelector({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(value),
                Icon(icon, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRadioTile(String value, String label) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Radio<String>(value: value),
      title: Text(label),
      onTap: () => setState(() => _repeatType = value),
    );
  }
}
