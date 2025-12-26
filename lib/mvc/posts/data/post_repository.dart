import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart'; // Import ini penting untuk upload file
import '../../../core/dio_client.dart';
import 'post_model.dart';

class PostRepository {
  final DioClient _client;

  PostRepository(this._client);

  // GET: Ambil semua posts
  Future<List<PostModel>> fetchPosts() async {
    try {
      final response = await _client.get<List<dynamic>>('/posts');
      final data = response.data ?? [];
      return data
          .map((e) => PostModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Gagal mengambil data post');
    }
  }

  // GET: Ambil detail post (opsional)
  Future<PostModel> getPost(int id) async {
    try {
      final response = await _client.get<Map<String, dynamic>>('/posts/$id');
      return PostModel.fromJson(response.data ?? {});
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Gagal mengambil detail post');
    }
  }

  // POST: Buat post baru (dengan upload gambar)
  Future<PostModel> createPost({
    required String title,
    required String author,
    required String article,
    File? imageFile,
  }) async {
    try {
      // Gunakan FormData untuk upload file
      FormData formData = FormData.fromMap({
        'title': title,
        'author': author,
        'article': article,
        if (imageFile != null)
          'image': await MultipartFile.fromFile(
            imageFile.path,
            filename: imageFile.path.split('/').last,
            contentType: MediaType('image', 'jpeg'), // Pastikan import http_parser
          ),
      });

      final response = await _client.post<Map<String, dynamic>>(
        '/posts',
        data: formData,
      );

      return PostModel.fromJson(response.data ?? {});
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Gagal membuat post');
    }
  }

  // POST: Update post (menggunakan POST ke /posts/{id} untuk support FormData di Laravel)
  Future<PostModel> updatePost({
    required int id,
    String? title,
    String? author,
    String? article,
    File? imageFile,
  }) async {
    try {
      Map<String, dynamic> mapData = {};
      if (title != null) mapData['title'] = title;
      if (author != null) mapData['author'] = author;
      if (article != null) mapData['article'] = article;
      
      // Trik Laravel: Gunakan _method PUT agar bisa upload file via POST
      // mapData['_method'] = 'PUT'; 

      FormData formData = FormData.fromMap(mapData);

      if (imageFile != null) {
        formData.files.add(MapEntry(
          'image',
          await MultipartFile.fromFile(
            imageFile.path,
            filename: imageFile.path.split('/').last,
            contentType: MediaType('image', 'jpeg'),
          ),
        ));
      }

      // Catatan: Laravel kadang sulit menerima PUT dengan Multipart.
      // Kita gunakan POST ke url ID. Pastikan route di Laravel support ini.
      final response = await _client.post<Map<String, dynamic>>(
        '/posts/$id', 
        data: formData,
      );

      return PostModel.fromJson(response.data ?? {});
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Gagal update post');
    }
  }

  // DELETE: Hapus post
  Future<String> deletePost(int id) async {
    try {
      final response = await _client.delete<Map<String, dynamic>>('/posts/$id');
      final data = response.data ?? {};
      return data['message'] as String? ?? 'Post deleted successfully';
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Gagal menghapus post');
    }
  }
}