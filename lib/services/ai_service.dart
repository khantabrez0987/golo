import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../models/content.dart';

enum AIProvider {
  openai,
  anthropic,
  mock, // Fallback to templates
}

class AIService {
  static final Dio _dio = Dio();
  static AIProvider _currentProvider = AIProvider.mock;

  static Future<void> initialize() async {
    // AppConfig.load() is already called in main()
    // Determine which AI provider to use
    try {
      if (AppConfig.openAIApiKey != null && AppConfig.openAIApiKey!.isNotEmpty) {
        _currentProvider = AIProvider.openai;
      } else if (AppConfig.anthropicApiKey != null && 
                 AppConfig.anthropicApiKey!.isNotEmpty) {
        _currentProvider = AIProvider.anthropic;
      } else {
        _currentProvider = AIProvider.mock;
      }
    } catch (e) {
      // Default to mock if there's any error
      _currentProvider = AIProvider.mock;
    }
  }

  /// Generate content using AI
  static Future<String> generateContent({
    required Niche niche,
    required ContentType type,
    required List<String> trendingTopics,
  }) async {
    switch (_currentProvider) {
      case AIProvider.openai:
        return await _generateWithOpenAI(niche, type, trendingTopics);
      case AIProvider.anthropic:
        return await _generateWithAnthropic(niche, type, trendingTopics);
      case AIProvider.mock:
        return _generateMockContent(niche, type, trendingTopics);
    }
  }

  static Future<String> _generateWithOpenAI(
    Niche niche,
    ContentType type,
    List<String> topics,
  ) async {
    try {
      final prompt = _buildPrompt(niche, type, topics);
      
      final response = await _dio.post(
        '${AppConfig.openAIBaseUrl}/chat/completions',
        options: Options(
          headers: {
            'Authorization': 'Bearer ${AppConfig.openAIApiKey}',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'model': 'gpt-4-turbo-preview',
          'messages': [
            {
              'role': 'system',
              'content': 'You are a viral content creator expert. Generate engaging, trending content that resonates with audiences.',
            },
            {
              'role': 'user',
              'content': prompt,
            },
          ],
          'temperature': 0.9,
          'max_tokens': 500,
        },
      );

      final content = response.data['choices'][0]['message']['content'] as String;
      return content.trim();
    } catch (e) {
      // Fallback to mock if API fails
      return _generateMockContent(niche, type, topics);
    }
  }

  static Future<String> _generateWithAnthropic(
    Niche niche,
    ContentType type,
    List<String> topics,
  ) async {
    try {
      final prompt = _buildPrompt(niche, type, topics);
      
      final response = await _dio.post(
        '${AppConfig.anthropicBaseUrl}/messages',
        options: Options(
          headers: {
            'x-api-key': AppConfig.anthropicApiKey!,
            'anthropic-version': '2023-06-01',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'model': 'claude-3-opus-20240229',
          'max_tokens': 500,
          'messages': [
            {
              'role': 'user',
              'content': prompt,
            },
          ],
        },
      );

      final content = response.data['content'][0]['text'] as String;
      return content.trim();
    } catch (e) {
      // Fallback to mock if API fails
      return _generateMockContent(niche, type, topics);
    }
  }

  static String _buildPrompt(Niche niche, ContentType type, List<String> topics) {
    final topicList = topics.take(3).join(', ');
    final typeName = type.name.toUpperCase();
    final nicheName = niche.name;
    
    return '''
Generate a viral $typeName idea for the $nicheName niche.

Current trending topics: $topicList

Requirements:
- Must be engaging and shareable
- Should incorporate at least one trending topic naturally
- Should be optimized for $typeName format
- Should resonate with $nicheName audience
- Keep it concise and punchy

Generate only the content text, no explanations or meta information.
''';
  }

  static String _generateMockContent(Niche niche, ContentType type, List<String> topics) {
    // Fallback to template-based generation
    final topic = topics.isNotEmpty ? topics[0] : 'trending topic';
    
    switch (type) {
      case ContentType.tweet:
        return _generateTweetTemplate(niche, topic);
      case ContentType.reel:
        return _generateReelTemplate(niche, topic);
      case ContentType.meme:
        return _generateMemeTemplate(niche, topic);
    }
  }

  static String _generateTweetTemplate(Niche niche, String topic) {
    final templates = [
      '🔥 $topic is changing the game! Who else is on this?',
      'Just discovered $topic and my mind is blown 🤯',
      'POV: You realize $topic is the missing piece',
      '$topic = instant engagement. Drop a 💪 if you agree!',
    ];
    return templates[DateTime.now().millisecond % templates.length];
  }

  static String _generateReelTemplate(Niche niche, String topic) {
    final templates = [
      'POV: You discover $topic and everything changes',
      '3 things about $topic that will blow your mind 💥',
      'Trying $topic for 30 days - Day 1 results',
      'Why everyone is talking about $topic (and you should too)',
    ];
    return templates[DateTime.now().millisecond % templates.length];
  }

  static String _generateMemeTemplate(Niche niche, String topic) {
    final templates = [
      'Me before $topic vs Me after $topic',
      'When someone asks if $topic actually works',
      'POV: You finally understand $topic',
      'That one friend who won\'t stop talking about $topic',
    ];
    return templates[DateTime.now().millisecond % templates.length];
  }

  /// Generate multiple variations
  static Future<List<String>> generateMultiple({
    required Niche niche,
    required ContentType type,
    required List<String> topics,
    int count = 3,
  }) async {
    final results = <String>[];
    for (int i = 0; i < count; i++) {
      final content = await generateContent(
        niche: niche,
        type: type,
        trendingTopics: topics,
      );
      results.add(content);
    }
    return results;
  }
}

