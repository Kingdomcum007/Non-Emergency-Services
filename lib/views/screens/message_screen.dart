// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/chat_controller.dart';
import '../../models/chat.dart';
import '../../models/login_info.dart';
import '../widgets/chat_bubble.dart';

class MessageScreen extends StatefulWidget {
  final int chatId;
  const MessageScreen({super.key, required this.chatId});
  @override
  State<MessageScreen> createState() => _MessageScreenState();
}

class _MessageScreenState extends State<MessageScreen> {
  final _ctrl = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<ChatController>().loadMessages(widget.chatId),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send() async {
    final t = _ctrl.text.trim();
    if (t.isEmpty) return;
    final s = context.read<AuthController>().currentUser?.loginId ?? 1;
    await context.read<ChatController>().sendMessage(s, t);
    _ctrl.clear();
    _scrollToBottom();
  }

  /// Nurse: show dialog to add a doctor and book the appointment.
  Future<void> _showAddDoctorDialog(BuildContext context) async {
    final auth = context.read<AuthController>();
    final chatCtrl = context.read<ChatController>();
    final isNurse = auth.currentUser?.userType == UserType.nurse;
    if (!isNurse) return;

    Map<String, dynamic>? selectedDoctor;
    DateTime? selectedDate;
    TimeOfDay? selectedTime;
    final reasonCtrl = TextEditingController();
    bool loaded = false;
    bool loadingDoctors = true;

    final result = await showDialog<_AddDoctorResult>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            if (!loaded) {
              loaded = true;
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                if (!dialogCtx.mounted) return;
                await chatCtrl.loadDoctors();
                if (dialogCtx.mounted) {
                  setDialogState(() => loadingDoctors = false);
                }
              });
            }

            final doctors = chatCtrl.doctors;

            Future<void> pickDate() async {
              final now = DateTime.now();
              final d = await showDatePicker(
                context: ctx,
                initialDate: selectedDate ?? now.add(const Duration(days: 1)),
                firstDate: DateTime(now.year, now.month, now.day),
                lastDate: DateTime(2030),
              );
              if (d != null && dialogCtx.mounted) {
                setDialogState(() => selectedDate = d);
              }
            }

            Future<void> pickTime() async {
              final t = await showTimePicker(
                context: ctx,
                initialTime:
                    selectedTime ?? const TimeOfDay(hour: 10, minute: 0),
              );
              if (t != null && dialogCtx.mounted) {
                setDialogState(() => selectedTime = t);
              }
            }

            final canSubmit =
                selectedDoctor != null &&
                selectedDate != null &&
                selectedTime != null &&
                reasonCtrl.text.trim().isNotEmpty;

            return AlertDialog(
              title: const Text('Add Doctor to Chat'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Select a doctor and book the appointment',
                        style: TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 200,
                        child: loadingDoctors
                            ? const Center(child: CircularProgressIndicator())
                            : doctors.isEmpty
                            ? const Center(child: Text('No doctors available'))
                            : ListView.builder(
                                itemCount: doctors.length,
                                itemBuilder: (_, i) {
                                  final d = doctors[i];
                                  final isSel =
                                      selectedDoctor != null &&
                                      d['Doctor_ID'] ==
                                          selectedDoctor!['Doctor_ID'];
                                  return ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: isSel
                                          ? AppColors.secondary
                                          : null,
                                      child: Icon(
                                        Icons.medical_services,
                                        color: isSel
                                            ? AppColors.white
                                            : AppColors.textGrey,
                                        size: 20,
                                      ),
                                    ),
                                    title: Text(
                                      d['Doctor_Fullname']?.toString() ??
                                          'Doctor',
                                      style: TextStyle(
                                        fontWeight: isSel
                                            ? FontWeight.w800
                                            : FontWeight.normal,
                                        color: isSel
                                            ? AppColors.primary
                                            : AppColors.textDark,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'Phone: ${d['Doctor_Phone'] ?? '-'}'
                                      '${d['On_Duty'] == true ? '  ·  On duty' : ''}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    trailing: isSel
                                        ? const Icon(
                                            Icons.check_circle,
                                            color: AppColors.primary,
                                          )
                                        : null,
                                    onTap: () => setDialogState(
                                      () => selectedDoctor = d,
                                    ),
                                  );
                                },
                              ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: pickDate,
                        icon: const Icon(Icons.calendar_today, size: 18),
                        label: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            selectedDate == null
                                ? 'Select appointment date *'
                                : DateFormat(
                                    'dd/MM/yyyy',
                                  ).format(selectedDate!),
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          alignment: Alignment.centerLeft,
                        ),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: pickTime,
                        icon: const Icon(Icons.access_time, size: 18),
                        label: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            selectedTime == null
                                ? 'Select appointment time *'
                                : selectedTime!.format(ctx),
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          alignment: Alignment.centerLeft,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: reasonCtrl,
                        maxLines: 2,
                        onChanged: (_) => setDialogState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Reason *',
                          hintText: 'Reason for visit',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: !canSubmit
                      ? null
                      : () {
                          final dateTime = DateTime(
                            selectedDate!.year,
                            selectedDate!.month,
                            selectedDate!.day,
                            selectedTime!.hour,
                            selectedTime!.minute,
                          );
                          Navigator.pop(
                            dialogCtx,
                            _AddDoctorResult(
                              doctorId: selectedDoctor!['Doctor_ID'] as int,
                              date: dateTime,
                              detail: reasonCtrl.text.trim(),
                            ),
                          );
                        },
                  child: const Text('Add Doctor'),
                ),
              ],
            );
          },
        );
      },
    );

    reasonCtrl.dispose();
    if (!context.mounted || result == null) return;

    final ok = await chatCtrl.addDoctorToChat(
      widget.chatId,
      result.doctorId,
      appointmentDate: result.date,
      detail: result.detail,
    );
    if (!context.mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Doctor added and appointment booked'),
          backgroundColor: Colors.green,
        ),
      );
      await context.read<ChatController>().refreshCurrent();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(chatCtrl.error ?? 'Failed to add doctor'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    }
  }

  void _showMessageOptions(BuildContext context, ChatMessage msg) {
    final message = msg;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderGrey,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.edit, color: AppColors.secondary),
              title: const Text('Edit message'),
              onTap: () {
                Navigator.pop(ctx);
                _showEditDialog(context, message);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: AppColors.dangerRed),
              title: const Text(
                'Delete message',
                style: TextStyle(color: AppColors.dangerRed),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _confirmDelete(context, message);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, ChatMessage msg) {
    final message = msg;
    final editCtrl = TextEditingController(text: message.content);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit message'),
        content: TextField(
          controller: editCtrl,
          maxLines: 4,
          minLines: 1,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Message',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newText = editCtrl.text.trim();
              if (newText.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Message cannot be empty')),
                );
                return;
              }
              if (newText == message.content) {
                Navigator.pop(ctx);
                return;
              }
              Navigator.pop(ctx);
              final ok = await context.read<ChatController>().editMessage(
                message.messageId,
                newText,
              );
              if (!context.mounted) return;
              if (!ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      context.read<ChatController>().error ?? 'Failed to edit',
                    ),
                    backgroundColor: AppColors.dangerRed,
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, ChatMessage msg) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete message?'),
        content: const Text(
          'This message will be deleted. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.dangerRed,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await context.read<ChatController>().deleteMessage(
                msg.messageId,
              );
              if (!context.mounted) return;
              if (!ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      context.read<ChatController>().error ??
                          'Failed to delete',
                    ),
                    backgroundColor: AppColors.dangerRed,
                  ),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  bool _showDateSeparator(List messages, int index) {
    if (index == 0) return true;
    final prev = messages[index - 1].timestamp as DateTime;
    final cur = messages[index].timestamp as DateTime;
    return prev.year != cur.year ||
        prev.month != cur.month ||
        prev.day != cur.day;
  }

  String _formatDate(DateTime dt) {
    return DateFormat('MMM d, yyyy').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ChatController>();
    final my = context.watch<AuthController>().currentUser?.loginId;
    final userType = context.watch<AuthController>().currentUser?.userType;
    final isNurse = userType == UserType.nurse;
    final chat = c.chats.isEmpty
        ? null
        : c.chats.firstWhere(
            (x) => x.chatId == widget.chatId,
            orElse: () => c.chats.first,
          );

    if (!c.isLoading && c.messages.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    }

    final actions = <Widget>[
      IconButton(
        onPressed: () {},
        icon: const Icon(Icons.call, color: AppColors.textDark),
      ),
    ];
    if (isNurse) {
      actions.add(
        IconButton(
          onPressed: () => _showAddDoctorDialog(context),
          icon: const Icon(Icons.person_add, color: AppColors.textDark),
          tooltip: 'Add Doctor',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.headerCyan,
        leading: InkWell(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Color(0xFFE3F2F5),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.chevron_left, color: AppColors.secondary),
          ),
        ),
        title: Row(
          children: [
            const CircleAvatar(radius: 16, child: Icon(Icons.person, size: 16)),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chat?.chatName ?? 'Chat',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                  const Text(
                    'Active',
                    style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: actions,
      ),
      body: Column(
        children: [
          Expanded(
            child: c.isLoading
                ? const Center(child: CircularProgressIndicator())
                : c.messages.isEmpty
                ? const Center(
                    child: Text(
                      'No messages',
                      style: TextStyle(color: AppColors.textGrey),
                    ),
                  )
                : ListView(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    children: [
                      for (int i = 0; i < c.messages.length; i++) ...[
                        if (_showDateSeparator(c.messages, i))
                          Center(
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.backgroundGrey,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _formatDate(c.messages[i].timestamp),
                                style: const TextStyle(
                                  color: AppColors.textGrey,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        GestureDetector(
                          onLongPress: c.messages[i].senderId == my
                              ? () =>
                                    _showMessageOptions(context, c.messages[i])
                              : null,
                          child: ChatBubble(
                            text: c.messages[i].content,
                            isMe: c.messages[i].senderId == my,
                            username: c.messages[i].senderId == my
                                ? 'You'
                                : (c.messages[i].senderName ??
                                      chat?.chatName ??
                                      'User'),
                            timestamp: c.messages[i].timestamp,
                            isEdited: c.messages[i].isEdited,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: AppColors.headerCyan,
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: TextField(
                      controller: _ctrl,
                      decoration: const InputDecoration(
                        hintText: 'Message',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        suffixIcon: Icon(Icons.emoji_emotions_outlined),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: _send,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppColors.secondary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.send,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddDoctorResult {
  final int doctorId;
  final DateTime date;
  final String detail;

  const _AddDoctorResult({
    required this.doctorId,
    required this.date,
    required this.detail,
  });
}
