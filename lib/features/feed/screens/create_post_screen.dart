import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';

import '../../../shared/widgets/custom_button.dart';
import '../../profile/providers/user_provider.dart';
import '../../../data/models/post_model.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _contentController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final List<XFile> _selectedMedia = [];
  final Map<String, Uint8List> _webImageCache = {};
  bool _isLoading = false;
  final PostType _selectedType = PostType.social;
  String _selectedStatus = 'Feeling Great';

  final List<String> _statuses = ['Feeling Great', 'Studying', 'At BIC', 'YDC Event', 'Library', 'Campus Life'];

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      if (source == ImageSource.gallery) {
        final List<XFile> images = await _picker.pickMultiImage();
        if (images.isNotEmpty) {
          for (var img in images) {
            final bytes = await img.readAsBytes();
            _webImageCache[img.path] = bytes;
          }
          setState(() {
            _selectedMedia.addAll(images);
          });
        }
      } else {
        final XFile? image = await _picker.pickImage(source: source);
        if (image != null) {
          final bytes = await image.readAsBytes();
          _webImageCache[image.path] = bytes;
          setState(() {
            _selectedMedia.add(image);
          });
        }
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  Future<void> _submitPost() async {
    final content = _contentController.text.trim();
    if (content.isEmpty && _selectedMedia.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add some content or an image!')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = ref.read(userProfileProvider).value;
      if (user == null) throw Exception('User not authenticated');

      final List<String> uploadedMediaUrls = [];

      if (_selectedMedia.isNotEmpty) {
        for (int i = 0; i < _selectedMedia.length; i++) {
          final file = _selectedMedia[i];
          final bytes = await file.readAsBytes();
          final fileName = '${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
          final ref = FirebaseStorage.instance
              .ref()
              .child('post_images')
              .child(user.uid)
              .child(fileName);

          await ref.putData(
            bytes,
            SettableMetadata(contentType: 'image/jpeg'),
          );
          final url = await ref.getDownloadURL();
          uploadedMediaUrls.add(url);
        }
      }

      final docRef = FirebaseFirestore.instance.collection('posts').doc();
      
      final post = PostModel(
        id: docRef.id,
        authorId: user.uid,
        authorName: user.name,
        authorProfileUrl: user.profileImageUrl,
        content: content,
        mediaUrls: uploadedMediaUrls,
        type: _selectedType,
        likes: [],
        commentsCount: 0,
        repostsCount: 0,
        tags: _extractTags(content),
        createdAt: DateTime.now(),
        isVerified: user.isVerified,
      );

      await docRef.set(post.toMap());
      
      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Post shared successfully!'),
            backgroundColor: Color(0xFF0B4F3A),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to share post: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<String> _extractTags(String text) {
    // Also extract @ mentions as tags for now
    final RegExp tagRegExp = RegExp(r'[#@]([a-zA-Z0-9_]+)');
    return tagRegExp.allMatches(text).map((m) => m.group(1)!).toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProfileProvider).value;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black87),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Create Post',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SizedBox(
              width: 80,
              child: CustomButton(
                text: 'Post',
                onPressed: _submitPost,
                isLoading: _isLoading,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_isLoading) const LinearProgressIndicator(color: Color(0xFF0B4F3A)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundImage: (user?.profileImageUrl ?? '').isNotEmpty
                            ? CachedNetworkImageProvider(user!.profileImageUrl)
                            : null,
                        backgroundColor: Colors.grey.shade200,
                        child: (user?.profileImageUrl ?? '').isEmpty
                            ? const Icon(Icons.person, color: Colors.grey)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.name ?? 'Anonymous Student',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            // STATUS DROPDOWN
                            GestureDetector(
                              onTap: () => _showStatusPicker(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0B4F3A).withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFF0B4F3A).withOpacity(0.1)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.emoji_emotions_outlined, size: 14, color: const Color(0xFF0B4F3A)),
                                    const SizedBox(width: 4),
                                    Text(
                                      _selectedStatus,
                                      style: const TextStyle(fontSize: 12, color: Color(0xFF0B4F3A), fontWeight: FontWeight.w600),
                                    ),
                                    const Icon(Icons.arrow_drop_down, size: 16, color: Color(0xFF0B4F3A)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _contentController,
                    maxLines: null,
                    style: const TextStyle(fontSize: 18),
                    onChanged: (text) {
                      // Basic mention trigger detection
                      if (text.endsWith('@')) {
                        // Logic for showing user suggestion overlay would go here
                      }
                    },
                    decoration: const InputDecoration(
                      hintText: "What's happening on campus?",
                      border: InputBorder.none,
                      hintStyle: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                    autofocus: true,
                  ),
                  
                  // SELECTED IMAGES PREVIEW
                  if (_selectedMedia.isNotEmpty)
                    Container(
                      height: 200,
                      margin: const EdgeInsets.symmetric(vertical: 16),
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _selectedMedia.length,
                        itemBuilder: (context, index) {
                          return Stack(
                            children: [
                              Container(
                                margin: const EdgeInsets.only(right: 12),
                                width: 150,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  image: DecorationImage(
                                    image: MemoryImage(_webImageCache[_selectedMedia[index].path]!),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 16,
                                top: 4,
                                child: GestureDetector(
                                  onTap: () => setState(() => _selectedMedia.removeAt(index)),
                                  child: CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Colors.black.withOpacity(0.6),
                                    child: const Icon(Icons.close, size: 14, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
          
          // Bottom Toolbar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade100)),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, -5)),
              ],
            ),
            child: Row(
              children: [
                _toolIcon(Icons.photo_library_outlined, Colors.green, () => _pickImage(ImageSource.gallery)),
                _toolIcon(Icons.camera_alt_outlined, Colors.blue, () => _pickImage(ImageSource.camera)),
                _toolIcon(Icons.videocam_outlined, Colors.red, () {}),
                _toolIcon(Icons.alternate_email, Colors.purple, () {
                  final text = _contentController.text;
                  _contentController.text = '$text@';
                  _contentController.selection = TextSelection.fromPosition(TextPosition(offset: _contentController.text.length));
                }),
                const Spacer(),
                const Text('#', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(width: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _toolIcon(IconData icon, Color color, VoidCallback onTap) {
    return IconButton(
      icon: Icon(icon, color: color),
      onPressed: onTap,
    );
  }

  void _showStatusPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('What are you up to?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _statuses.map((status) => ActionChip(
                label: Text(status),
                onPressed: () {
                  setState(() => _selectedStatus = status);
                  Navigator.pop(context);
                },
              )).toList(),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
