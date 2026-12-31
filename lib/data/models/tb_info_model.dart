// lib/models/tb_info.dart

class TbInfo {
  final String id; // Document ID from Firestore
  final String title;
  final String type; // "paragraph" or "list"
  final dynamic content; // Can be a String or List<String>
  final String? imageUrl; // Nullable, as it might not always be present
  final String? category; // Optional category for filtering

  TbInfo({
    required this.id,
    required this.title,
    required this.type,
    required this.content,
    this.imageUrl,
    this.category,
  });

  // Factory constructor to create a TbInfo object from a Firestore DocumentSnapshot
  factory TbInfo.fromFirestore(Map<String, dynamic> data, String id) {
    return TbInfo(
      id: id,
      title:
          data['title'] as String? ?? 'No Title', // Provide a default if null
      type: data['type'] as String? ?? 'paragraph', // Default type
      content: data['content'], // This will be dynamic (String or List)
      imageUrl: (data['image_url'] ?? data['imageUrl']) as String?, // Nullable
      category: data['category'] as String?, // Optional category
    );
  }

  // Optional: A method to convert TbInfo back to a Map for writing to Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'type': type,
      'content': content,
      'image_url': imageUrl,
      'category': category,
    };
  }

  @override
  String toString() {
    return 'TbInfo(id: $id, title: $title, type: $type, content: $content, imageUrl: $imageUrl)';
  }
}
