/// A source book, optionally awaiting its database ID.
class Book {
  const Book({
    this.id,
    required this.title,
    this.author,
    this.isbn,
    this.coverUrl,
  });

  final String? id;
  final String title;
  final String? author;
  final String? isbn;
  final String? coverUrl;

  factory Book.fromJson(Map<String, dynamic> row) => Book(
    id: row['id'] as String,
    title: row['title'] as String,
    author: row['author'] as String?,
    isbn: row['isbn'] as String?,
    coverUrl: row['cover_url'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'author': author,
    'isbn': isbn,
    'cover_url': coverUrl,
  };
}

/// A tag owned by the current user.
class Tag {
  const Tag(this.id, this.name);

  final String id;
  final String name;
}

/// Both library queries return the same note with an optional embedded book.
class Note {
  const Note({
    required this.id,
    required this.type,
    required this.content,
    required this.createdAt,
    this.title,
    this.answer,
    this.book,
    this.page,
    this.imagePath,
  });

  final String id;
  final String type;
  final String content;
  final DateTime createdAt;
  final String? title;
  final String? answer;
  final Book? book;
  final String? page;
  final String? imagePath;

  String get preview => title?.trim().isNotEmpty == true ? title! : content;

  String get source => [
    book?.title,
    book?.author,
  ].whereType<String>().where((part) => part.trim().isNotEmpty).join(' — ');

  factory Note.fromJson(Map<String, dynamic> row) {
    final book = row['books'] as Map<String, dynamic>?;
    return Note(
      id: row['id'] as String,
      type: row['type'] as String,
      title: row['title'] as String?,
      content: row['content'] as String,
      answer: row['answer'] as String?,
      book: book == null ? null : Book.fromJson(book),
      page: row['page'] as String?,
      imagePath: row['image_path'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}
