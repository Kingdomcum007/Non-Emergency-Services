// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/chat_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../models/chat.dart';
import '../../models/login_info.dart';
import '../widgets/app_header.dart';
import 'message_screen.dart';

class MessageListScreen extends StatefulWidget {
  const MessageListScreen({super.key});
  @override
  State<MessageListScreen> createState() => _MessageListScreenState();
}

class _MessageListScreenState extends State<MessageListScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final id = context.read<AuthController>().currentUser?.loginId;
      if (id != null) context.read<ChatController>().loadChats(id);
    });
  }

  @override
  bool get wantKeepAlive => true;

  /// Shows the "create new chat" dialog (patients only).
  Future<void> _showCreateChatDialog(BuildContext context) async {
    final auth = context.read<AuthController>();
    final isPatient =
        auth.currentUser?.userType == UserType.patient;
    if (!isPatient) return;

    final chatCtrl = context.read<ChatController>();

    showDialog<Chat>(
      context: context,
      builder: (dialogCtx) {
        // Dialog-local state
        String? selectedType; // 'doctor' | 'nurse'
        Map<String, dynamic>? selectedPerson;
        final nameCtrl = TextEditingController();
        bool listsLoaded = false;

        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            // Load doctors/nurses once when dialog opens
            if (!listsLoaded) {
              listsLoaded = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!dialogCtx.mounted) return;
                chatCtrl.loadDoctors();
                chatCtrl.loadNurses();
              });
            }

            final doctors = chatCtrl.doctors;
            final nurses = chatCtrl.nurses;
            final loading = doctors.isEmpty && nurses.isEmpty;

            return AlertDialog(
              title: const Text('New Chat'),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      autofocus: true,
                      decoration: const InputDecoration(
                        labelText: 'Topic',
                        hintText: 'What would you like to talk about?',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 1,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Select who to talk to',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ToggleButtons(
                      isSelected: [
                        selectedType == 'doctor',
                        selectedType == 'nurse',
                      ],
                      onPressed: (i) {
                        setDialogState(() {
                          selectedType = i == 0 ? 'doctor' : 'nurse';
                          selectedPerson = null;
                        });
                      },
                      children: const [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text('Doctor'),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text('Nurse'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 220,
                      child: loading
                          ? const Center(
                              child: CircularProgressIndicator(),
                            )
                          : (selectedType == 'doctor'
                              ? _DoctorList(
                                  doctors: doctors,
                                  selected: selectedPerson,
                                  onSelect: (p) =>
                                      setDialogState(() => selectedPerson = p),
                                )
                              : _NurseList(
                                  nurses: nurses,
                                  selected: selectedPerson,
                                  onSelect: (p) =>
                                      setDialogState(() => selectedPerson = p),
                                )),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: (selectedPerson == null ||
                          nameCtrl.text.trim().isEmpty)
                      ? null
                      : () async {
                          final loginId = auth.currentUser?.loginId;
                          final userType = auth.currentUser?.userType;
                          if (loginId == null) return;
                          final nurseId =
                              selectedType == 'nurse'
                                  ? (selectedPerson!['Nurse_ID'] as int)
                                  : null;
                          Navigator.pop(dialogCtx);
                          final created = await chatCtrl.createNewChat(
                            patientId: loginId,
                            nurseId: nurseId,
                            name: nameCtrl.text.trim(),
                            userType: userType ?? UserType.patient,
                            userLoginId: loginId,
                          );
                          if (!context.mounted) return;
                          if (created == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  chatCtrl.error ?? 'Failed to create chat',
                                ),
                                backgroundColor: AppColors.dangerRed,
                              ),
                            );
                            return;
                          }
                          // If a doctor was chosen, link them to the chat.
                          if (selectedType == 'doctor') {
                            final doctorId =
                                selectedPerson!['Doctor_ID'] as int;
                            final ok = await chatCtrl.addDoctorToChat(
                              created.chatId,
                              doctorId,
                            );
                            if (!context.mounted) return;
                            if (!ok) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Chat created but could not assign doctor: '
                                    '${chatCtrl.error}',
                                  ),
                                  backgroundColor: AppColors.dangerRed,
                                ),
                              );
                            }
                          }
                          if (!context.mounted) return;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  MessageScreen(chatId: created.chatId),
                            ),
                          );
                        },
                  child: const Text('Create'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final ctrl = context.watch<ChatController>();
    final auth = context.watch<AuthController>();
    final isPatient =
        auth.currentUser?.userType == UserType.patient;

    return Scaffold(
      appBar: const AppHeader(title: 'Message', showBack: false),
      body: ctrl.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ctrl.chats.isEmpty
          ? const Center(child: Text('No conversations'))
          : ListView.separated(
              itemCount: ctrl.chats.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (ctx, i) {
                final c = ctrl.chats[i];
                return ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(
                    c.chatName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    'Status: ${c.status}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MessageScreen(chatId: c.chatId),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: isPatient
          ? FloatingActionButton.extended(
              onPressed: () => _showCreateChatDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('New Chat'),
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
            )
          : null,
    );
  }
}

/// Doctor selection list inside the create-chat dialog.
class _DoctorList extends StatelessWidget {
  final List<Map<String, dynamic>> doctors;
  final Map<String, dynamic>? selected;
  final void Function(Map<String, dynamic>) onSelect;
  const _DoctorList({
    required this.doctors,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    if (doctors.isEmpty) {
      return const Center(child: Text('No doctors available'));
    }
    return ListView.builder(
      shrinkWrap: true,
      itemCount: doctors.length,
      itemBuilder: (_, i) {
        final d = doctors[i];
        final isSel = selected != null &&
            d['Doctor_ID'] == selected!['Doctor_ID'];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: isSel ? AppColors.secondary : null,
            child: Icon(
              Icons.medical_services,
              color: isSel ? AppColors.white : AppColors.textGrey,
              size: 20,
            ),
          ),
          title: Text(
            d['Doctor_Fullname']?.toString() ?? 'Doctor',
            style: TextStyle(
              fontWeight: isSel ? FontWeight.w800 : FontWeight.normal,
              color: isSel ? AppColors.primary : AppColors.textDark,
            ),
          ),
          subtitle: Text(
            'Phone: ${d['Doctor_Phone'] ?? '-'}'
            '${d['On_Duty'] == true ? '  ·  On duty' : ''}',
            style: const TextStyle(fontSize: 12),
          ),
          trailing: isSel
              ? const Icon(Icons.check_circle, color: AppColors.primary)
              : null,
          onTap: () => onSelect(d),
        );
      },
    );
  }
}

/// Nurse selection list inside the create-chat dialog.
class _NurseList extends StatelessWidget {
  final List<Map<String, dynamic>> nurses;
  final Map<String, dynamic>? selected;
  final void Function(Map<String, dynamic>) onSelect;
  const _NurseList({
    required this.nurses,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    if (nurses.isEmpty) {
      return const Center(child: Text('No nurses available'));
    }
    return ListView.builder(
      shrinkWrap: true,
      itemCount: nurses.length,
      itemBuilder: (_, i) {
        final n = nurses[i];
        final isSel = selected != null &&
            n['Nurse_ID'] == selected!['Nurse_ID'];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: isSel ? AppColors.secondary : null,
            child: Icon(
              Icons.person,
              color: isSel ? AppColors.white : AppColors.textGrey,
              size: 20,
            ),
          ),
          title: Text(
            n['Nurse_Fullname']?.toString() ?? 'Nurse',
            style: TextStyle(
              fontWeight: isSel ? FontWeight.w800 : FontWeight.normal,
              color: isSel ? AppColors.primary : AppColors.textDark,
            ),
          ),
          subtitle: Text(
            'Phone: ${n['Nurse_Phone'] ?? '-'}'
            '${n['On_Duty'] == true ? '  ·  On duty' : ''}',
            style: const TextStyle(fontSize: 12),
          ),
          trailing: isSel
              ? const Icon(Icons.check_circle, color: AppColors.primary)
              : null,
          onTap: () => onSelect(n),
        );
      },
    );
  }
}
