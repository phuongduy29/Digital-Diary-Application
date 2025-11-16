import 'dart:io';
import 'dart:typed_data';            // <-- Đã có để lưu ảnh cũ
import 'dart:convert';               // <-- Đã có để decode base64
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:memorygarden/providers/diary_provider.dart';
import 'package:memorygarden/providers/auth_provider.dart';
import 'package:memorygarden/widgets/custom_app_bar.dart';
import 'package:memorygarden/widgets/custom_dialogs.dart';
import 'package:memorygarden/widgets/loading_animation.dart';
import 'package:memorygarden/utils/constants.dart';
import 'package:memorygarden/utils/app_utils.dart';
import 'package:memorygarden/models/diary_entry.dart';
import 'package:memorygarden/models/diary_log.dart'; // <-- Mới: model log
import 'package:intl/intl.dart';                   // <-- Mới: format ngày giờ

class DiaryEntryScreen extends StatefulWidget {
  final DiaryEntry? diaryEntry;   // <-- Thêm để phân biệt view/edit vs create

  const DiaryEntryScreen({super.key, this.diaryEntry});

  @override
  State<DiaryEntryScreen> createState() => _DiaryEntryScreenState();
}

class _DiaryEntryScreenState extends State<DiaryEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _contentController = TextEditingController();
  final _locationController = TextEditingController();
  
  String? _selectedEmotion;
  File? _imageFile;
  Uint8List? _existingImageBytes;
  bool _isSaving = false;
  bool _isEditing = false;        // <-- Mới: chế độ edit

  @override
  void initState() {
    super.initState();
// Debug: xem initState có chạy không, diaryEntry hiện tại là gì
  print('🖼️ DiaryEntryScreen.initState, diaryEntry=${widget.diaryEntry}');
    // Nếu có diaryEntry thì vào chế độ xem chi tiết (read-only) trước
    if (widget.diaryEntry != null) {
      print('🔍 Đang prefill detail cho diary id=${widget.diaryEntry!.id}');
      _isEditing = false;
      _contentController.text = widget.diaryEntry!.content;
      _locationController.text = widget.diaryEntry!.location ?? '';
      if (widget.diaryEntry!.imageUrl != null) {
        try {
          print('🖼️ Đã có imageUrl, bắt đầu decode base64...');
          _existingImageBytes = base64Decode(widget.diaryEntry!.imageUrl!);
          print('✅ Decode thành công, bytes.length=${_existingImageBytes!.length}');
          } catch (e) {
        print('❌ Lỗi decode image: $e');
      }
    } else {
      print('📭 Không có imageUrl trong diary này');
    }
      _selectedEmotion = widget.diaryEntry!.emotion;
    } else {
      // Nếu không có diaryEntry → tạo mới
      _isEditing = true;
    }
  }

  @override
  void dispose() {
    _contentController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (!_isEditing) return; // chỉ pick khi editable
    final source = await CustomDialogs.showImageSourceDialog(context);
    if (source == null) return;
    try {
      final pickedFile = await AppUtils.pickImage(
        context: context,
        source: source,
        maxWidth: AppConstants.maxImageWidth,
        maxHeight: AppConstants.maxImageHeight,
        imageQuality: AppConstants.imageQuality,
      );
      if (pickedFile != null) {
        setState(() {
          _imageFile = pickedFile;
          _existingImageBytes = null;
        });
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showErrorSnackBar(context, 'Failed to pick image: $e');
      }
    }
  }

  Future<void> _selectEmotion() async {
    if (!_isEditing) return; // chỉ chọn khi editable
    final emotion = await CustomDialogs.showEmotionSelectionDialog(context);
    if (emotion != null) setState(() => _selectedEmotion = emotion);
  }

  Future<void> _saveDiaryEntry() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!authProvider.isAuthenticated) {
      AppUtils.showErrorSnackBar(context, 'Please login to save your memory');
      return;
    }
    if (_selectedEmotion == null) {
      AppUtils.showErrorSnackBar(context, 'Please select an emotion');
      return;
    }
    if (!_formKey.currentState!.validate()) {
      AppUtils.showErrorSnackBar(context, 'Please fill in all required fields');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final diaryProvider = Provider.of<DiaryProvider>(context, listen: false);
      // map tên cảm xúc sang id
      final emotionMap = {
        'vui': 1, 'buồn': 2, 'giận dữ': 3,
        'happy': 1, 'sad': 2, 'angry': 3,
        'excited': 4, 'relaxed': 5,
      };
      final keyLower = _selectedEmotion!.toLowerCase();
      final selectedId = emotionMap[keyLower];
      if (selectedId == null) {
        AppUtils.showErrorSnackBar(context, 'Invalid emotion selected');
        setState(() => _isSaving = false);
        return;
      }

      if (widget.diaryEntry != null && !_isEditing) {
        // view mode → không save
      } else if (widget.diaryEntry != null && _isEditing) {
        // bấm Edit xong Save → cập nhật
        final updated = widget.diaryEntry!.copyWith(
          content: _contentController.text,
          emotion: _selectedEmotion,
          location: _locationController.text.isNotEmpty
              ? _locationController.text
              : null,
        );
        await diaryProvider.updateEntry(
          updated,
          newImageFile: _imageFile,  // truyền file ảnh mới (nếu có)
        );
        if (mounted) AppUtils.showSuccessSnackBar(context, 'Memory updated successfully!');
      } else {
        // Tạo mới
        await diaryProvider.addEntry(
          userId: '',
          content: _contentController.text,
          emotionId: selectedId.toString(),
          imageFile: _imageFile,
          location: _locationController.text.isNotEmpty
              ? _locationController.text
              : null,
        );
        if (mounted) AppUtils.showSuccessSnackBar(context, 'Memory planted successfully! 🌱');
      }

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) AppUtils.showErrorSnackBar(context, 'Failed to save memory: $e');
    }
  }

  Future<void> _deleteDiary() async {
    final confirm = await CustomDialogs.showDeleteConfirmationDialog(context);
    if (!confirm) return;
    final diaryProvider = Provider.of<DiaryProvider>(context, listen: false);
    try {
      await diaryProvider.deleteEntry(widget.diaryEntry!);
      if (mounted) {
        AppUtils.showSuccessSnackBar(context, 'Memory deleted successfully');
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) AppUtils.showErrorSnackBar(context, 'Failed to delete memory: $e');
    }
  }

  Future<void> _viewLog() async {
  setState(() => _isSaving = true);
  try {
    final diaryProvider = Provider.of<DiaryProvider>(context, listen: false);
    // Gọi method mới
    final logs = await diaryProvider.getDiaryLogs(widget.diaryEntry!.id);

    // Hiển thị dialog với danh sách logs
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('History Logs'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: logs.length,
            itemBuilder: (c, i) {
              final log = logs[i];
              return ListTile(
                title: Text(log.valueDiary),
                subtitle: Text(
                  DateFormat.yMMMd().add_jm().format(log.dateUpdate),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  } catch (e) {
    AppUtils.showErrorSnackBar(context, 'Failed to load logs: $e');
  } finally {
    setState(() => _isSaving = false);
  }
}

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (!authProvider.isAuthenticated) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Please login to add memories'),
                  ElevatedButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                    child: const Text('Login'),
                  ),
                ],
              ),
            ),
          );
        }

        // Chọn AppBar tùy chế độ
        final appBar = (widget.diaryEntry != null && !_isEditing)
            ? CustomAppBar(
                title: 'Memory Details',
                showBackButton: true,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    color: Colors.green.shade700,
                    onPressed: () => setState(() => _isEditing = true),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    color: Colors.red,
                    onPressed: _deleteDiary,
                  ),
                  IconButton(
                    icon: const Icon(Icons.history),
                    color: Colors.blue,
                    onPressed: _viewLog,
                  ),
                ],
              )
            : DiaryEntryAppBar(
                onSave: _saveDiaryEntry,
                isSaving: _isSaving,
              );

        return Scaffold(
          appBar: appBar,
          body: _isSaving
              ? const LoadingAnimation(
                  message: AppConstants.savingMessage,
                )
              : _buildForm(),
        );
      },
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildEmotionSelector(),
            const SizedBox(height: 24),
            _buildImagePicker(),
            const SizedBox(height: 24),
            _buildContentField(),
            const SizedBox(height: 24),
            _buildLocationField(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmotionSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'How are you feeling?',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: _isEditing ? _selectEmotion : null, // chỉ cho chọn khi edit/create
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                if (_selectedEmotion != null) ...[
                  Text(
                    AppConstants.emotions[_selectedEmotion]?.emoji ?? '😊',
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: 12),
                  Flexible(   // <-- thêm Flexible
                    child: Text(
                    AppConstants.emotions[_selectedEmotion]?.name ?? 'Select Emotion',
                    style: Theme.of(context).textTheme.titleMedium,
                    overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ] else ...[
                  const Icon(Icons.emoji_emotions_outlined),
                  const SizedBox(width: 12),
                  Flexible(
                child: Text(
                  'Select your emotion',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey.shade600,
                      ),
                  overflow: TextOverflow.ellipsis,
                    ),
                   ),
                ],
                const Spacer(),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey.shade600,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _isEditing ? _pickImage : null, // chỉ pick khi edit/create
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: _imageFile != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(_imageFile!, fit: BoxFit.cover),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: IconButton(
                        icon: const Icon(Icons.close),
                        color: Colors.white,
                        onPressed: _isEditing
                            ? () => setState(() {
                                _imageFile = null;
                                _existingImageBytes = null;
                              })
                            : null,
                      ),
                    ),
                  ],
                ),
              )
            : (_existingImageBytes != null
                ? ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(
          _existingImageBytes!,
          fit: BoxFit.cover,
        ),
      )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_photo_alternate_outlined, size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 8),
                      Text('Add a photo', style: TextStyle(color: Colors.grey.shade600)),
                    ],
                  )),
      ),
    );
  }

  Widget _buildContentField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Write your memory',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _contentController,
          enabled: _isEditing, // chỉ cho sửa khi edit/create
          maxLines: 5,
          decoration: InputDecoration(
            hintText: 'What\'s on your mind?',
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
          validator: (value) => AppUtils.validateDiaryContent(value),
        ),
      ],
    );
  }

  Widget _buildLocationField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Location (Optional)',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _locationController,
          enabled: _isEditing, // chỉ cho sửa khi edit/create
          decoration: InputDecoration(
            hintText: 'Where are you?',
            prefixIcon: const Icon(Icons.location_on_outlined),
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
        ),
      ],
    );
  }
}
