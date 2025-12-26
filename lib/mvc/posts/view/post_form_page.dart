import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../bloc/post_bloc.dart';
import '../data/post_model.dart';

class PostFormPage extends StatefulWidget {
  final PostModel? post;
  const PostFormPage({super.key, this.post});
  static const routeName = '/post-form';

  @override
  State<PostFormPage> createState() => _PostFormPageState();
}

class _PostFormPageState extends State<PostFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _authorController;
  late final TextEditingController _articleController;
  
  File? _imageFile;
  final _picker = ImagePicker();

  // Cek apakah mode edit (data post tidak null)
  bool get isEdit => widget.post != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.post?.title ?? '');
    _authorController = TextEditingController(text: widget.post?.author ?? '');
    _articleController = TextEditingController(text: widget.post?.article ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _articleController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  void _handleSubmit() {
    if (_formKey.currentState!.validate()) {
      if (isEdit) {
        context.read<PostBloc>().add(
              PostUpdated(
                id: widget.post!.id,
                title: _titleController.text.trim(),
                author: _authorController.text.trim(),
                article: _articleController.text.trim(),
                imageFile: _imageFile,
              ),
            );
      } else {
        context.read<PostBloc>().add(
              PostCreated(
                title: _titleController.text.trim(),
                author: _authorController.text.trim(),
                article: _articleController.text.trim(),
                imageFile: _imageFile,
              ),
            );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Post' : 'Tambah Post')),
      body: BlocConsumer<PostBloc, PostState>(
        listener: (context, state) {
          if (state.status == PostStatus.success) {
            Navigator.of(context).pop(); // Tutup form setelah sukses
          } else if (state.status == PostStatus.failure) {
             ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state.status == PostStatus.loading;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Judul', border: OutlineInputBorder()),
                    validator: (v) => v == null || v.isEmpty ? 'Judul harus diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _authorController,
                    decoration: const InputDecoration(labelText: 'Penulis', border: OutlineInputBorder()),
                    validator: (v) => v == null || v.isEmpty ? 'Penulis harus diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _articleController,
                    decoration: const InputDecoration(labelText: 'Artikel', border: OutlineInputBorder()),
                    maxLines: 5,
                    validator: (v) => v == null || v.isEmpty ? 'Artikel harus diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  
                  // Preview Gambar
                  if (_imageFile != null)
                    Image.file(_imageFile!, height: 200, fit: BoxFit.cover)
                  else if (widget.post?.imageUrl != null)
                    CachedNetworkImage(
                      imageUrl: widget.post!.imageUrl!,
                      height: 200, fit: BoxFit.cover,
                      placeholder: (_, __) => const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
                      errorWidget: (_, __, ___) => const Icon(Icons.broken_image, size: 50),
                    ),
                  
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.image),
                    label: Text(_imageFile == null && widget.post?.imageUrl == null ? 'Pilih Gambar' : 'Ganti Gambar'),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: isLoading ? null : _handleSubmit,
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
                    child: isLoading
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(isEdit ? 'Update' : 'Simpan'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}