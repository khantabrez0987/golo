enum ContentType {
  meme,
  reel,
  tweet,
}

enum Niche {
  fitness,
  crypto,
  tech,
  business,
  entertainment,
  lifestyle,
  food,
  travel,
  fashion,
  gaming,
}

class GeneratedContent {
  final String id;
  final String text;
  final ContentType type;
  final Niche niche;
  final List<String> trendingTopics;
  final DateTime createdAt;
  final String? imageUrl;
  final Map<String, dynamic>? metadata;

  GeneratedContent({
    required this.id,
    required this.text,
    required this.type,
    required this.niche,
    required this.trendingTopics,
    required this.createdAt,
    this.imageUrl,
    this.metadata,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'type': type.toString(),
        'niche': niche.toString(),
        'trendingTopics': trendingTopics,
        'createdAt': createdAt.toIso8601String(),
        'imageUrl': imageUrl,
        'metadata': metadata,
      };

  factory GeneratedContent.fromJson(Map<String, dynamic> json) {
    return GeneratedContent(
      id: json['id'],
      text: json['text'],
      type: ContentType.values.firstWhere(
        (e) => e.toString() == json['type'],
        orElse: () => ContentType.tweet,
      ),
      niche: Niche.values.firstWhere(
        (e) => e.toString() == json['niche'],
        orElse: () => Niche.tech,
      ),
      trendingTopics: List<String>.from(json['trendingTopics']),
      createdAt: DateTime.parse(json['createdAt']),
      imageUrl: json['imageUrl'],
      metadata: json['metadata'],
    );
  }
}

class ScheduledPost {
  final String id;
  final GeneratedContent content;
  final List<SocialPlatform> platforms;
  final DateTime scheduledTime;
  final bool isPosted;
  final DateTime? postedAt;

  ScheduledPost({
    required this.id,
    required this.content,
    required this.platforms,
    required this.scheduledTime,
    this.isPosted = false,
    this.postedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content.toJson(),
        'platforms': platforms.map((p) => p.toString()).toList(),
        'scheduledTime': scheduledTime.toIso8601String(),
        'isPosted': isPosted,
        'postedAt': postedAt?.toIso8601String(),
      };

  factory ScheduledPost.fromJson(Map<String, dynamic> json) {
    return ScheduledPost(
      id: json['id'],
      content: GeneratedContent.fromJson(json['content']),
      platforms: (json['platforms'] as List)
          .map((p) => SocialPlatform.values.firstWhere(
                (e) => e.toString() == p,
                orElse: () => SocialPlatform.twitter,
              ))
          .toList(),
      scheduledTime: DateTime.parse(json['scheduledTime']),
      isPosted: json['isPosted'] ?? false,
      postedAt: json['postedAt'] != null ? DateTime.parse(json['postedAt']) : null,
    );
  }
}

enum SocialPlatform {
  twitter,
  instagram,
  tiktok,
}

extension SocialPlatformExtension on SocialPlatform {
  String get name {
    switch (this) {
      case SocialPlatform.twitter:
        return 'Twitter/X';
      case SocialPlatform.instagram:
        return 'Instagram';
      case SocialPlatform.tiktok:
        return 'TikTok';
    }
  }

  String get icon {
    switch (this) {
      case SocialPlatform.twitter:
        return '🐦';
      case SocialPlatform.instagram:
        return '📷';
      case SocialPlatform.tiktok:
        return '🎵';
    }
  }
}

