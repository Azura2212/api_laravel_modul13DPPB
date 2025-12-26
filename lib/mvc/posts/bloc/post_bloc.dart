import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../data/post_model.dart';
import '../data/post_repository.dart';

part 'post_event.dart';
part 'post_state.dart';

class PostBloc extends Bloc<PostEvent, PostState> {
  final PostRepository _repository;

  PostBloc(this._repository) : super(const PostState.initial()) {
    on<PostFetched>(_onFetched);
    on<PostRefreshed>(_onRefreshed);
    on<PostCreated>(_onCreated);
    on<PostUpdated>(_onUpdated);
    on<PostDeleted>(_onDeleted);
  }

  // 1. Ambil Data Posts
  Future<void> _onFetched(PostFetched event, Emitter<PostState> emit) async {
    // Jangan set loading jika sudah ada data (agar smooth saat refresh)
    if (state.status == PostStatus.initial) {
      emit(state.copyWith(status: PostStatus.loading));
    }
    
    try {
      final posts = await _repository.fetchPosts();
      emit(state.copyWith(
        status: PostStatus.success, 
        posts: posts,
        message: 'Data loaded'
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PostStatus.failure, 
        message: e.toString().replaceAll('Exception: ', '')
      ));
    }
  }

  // 2. Refresh Data (Pull to Refresh)
  Future<void> _onRefreshed(PostRefreshed event, Emitter<PostState> emit) async {
    emit(state.copyWith(status: PostStatus.loading));
    try {
      final posts = await _repository.fetchPosts();
      emit(state.copyWith(status: PostStatus.success, posts: posts));
    } catch (e) {
      emit(state.copyWith(
        status: PostStatus.failure, 
        message: e.toString().replaceAll('Exception: ', '')
      ));
    }
  }

  // 3. Create Post Baru
  Future<void> _onCreated(PostCreated event, Emitter<PostState> emit) async {
    emit(state.copyWith(status: PostStatus.loading));
    try {
      await _repository.createPost(
        title: event.title,
        author: event.author,
        article: event.article,
        imageFile: event.imageFile,
      );
      // Setelah sukses, ambil data terbaru
      final posts = await _repository.fetchPosts();
      emit(state.copyWith(
        status: PostStatus.success, 
        posts: posts, 
        message: 'Post berhasil dibuat'
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PostStatus.failure, 
        message: e.toString().replaceAll('Exception: ', '')
      ));
    }
  }

  // 4. Update Post
  Future<void> _onUpdated(PostUpdated event, Emitter<PostState> emit) async {
    emit(state.copyWith(status: PostStatus.loading));
    try {
      await _repository.updatePost(
        id: event.id,
        title: event.title,
        author: event.author,
        article: event.article,
        imageFile: event.imageFile,
      );
      final posts = await _repository.fetchPosts();
      emit(state.copyWith(
        status: PostStatus.success, 
        posts: posts, 
        message: 'Post berhasil diupdate'
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PostStatus.failure, 
        message: e.toString().replaceAll('Exception: ', '')
      ));
    }
  }

  // 5. Delete Post
  Future<void> _onDeleted(PostDeleted event, Emitter<PostState> emit) async {
    emit(state.copyWith(status: PostStatus.loading));
    try {
      await _repository.deletePost(event.id);
      final posts = await _repository.fetchPosts();
      emit(state.copyWith(
        status: PostStatus.success, 
        posts: posts, 
        message: 'Post berhasil dihapus'
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PostStatus.failure, 
        message: e.toString().replaceAll('Exception: ', '')
      ));
    }
  }
}