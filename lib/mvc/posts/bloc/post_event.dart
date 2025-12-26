part of 'post_bloc.dart';

abstract class PostEvent extends Equatable {
  const PostEvent();

  @override
  List<Object?> get props => [];
}

// Event saat aplikasi pertama kali mengambil data post
class PostFetched extends PostEvent {
  const PostFetched();
}

// Event saat user melakukan pull-to-refresh
class PostRefreshed extends PostEvent {
  const PostRefreshed();
}

// Event saat user membuat post baru
class PostCreated extends PostEvent {
  final String title;
  final String author;
  final String article;
  final File? imageFile;

  const PostCreated({
    required this.title,
    required this.author,
    required this.article,
    this.imageFile,
  });

  @override
  List<Object?> get props => [title, author, article, imageFile];
}

// Event saat user mengupdate post
class PostUpdated extends PostEvent {
  final int id;
  final String? title;
  final String? author;
  final String? article;
  final File? imageFile;

  const PostUpdated({
    required this.id,
    this.title,
    this.author,
    this.article,
    this.imageFile,
  });

  @override
  List<Object?> get props => [id, title, author, article, imageFile];
}

// Event saat user menghapus post
class PostDeleted extends PostEvent {
  final int id;

  const PostDeleted(this.id);

  @override
  List<Object?> get props => [id];
}