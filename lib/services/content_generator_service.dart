import 'dart:math';
import '../models/content.dart';
import 'trending_topics_service.dart';
import 'trending_topics_api_service.dart';
import 'ai_service.dart';

class ContentGeneratorService {
  static final Random _random = Random();

  /// Generate content based on niche and trending topics
  static Future<GeneratedContent> generateContent({
    required Niche niche,
    required ContentType type,
    List<String>? trendingTopics,
    bool useRealAI = true,
  }) async {
    // Get trending topics - try real API first, fallback to mock
    List<String> topics;
    if (trendingTopics != null && trendingTopics.isNotEmpty) {
      topics = trendingTopics;
    } else {
      try {
        topics = await TrendingTopicsApiService.getTrendingTopicsForNiche(niche);
        if (topics.isEmpty) {
          topics = await TrendingTopicsService.getTrendingTopicsForNiche(niche);
        }
      } catch (e) {
        topics = await TrendingTopicsService.getTrendingTopicsForNiche(niche);
      }
    }

    // Generate content using AI service
    String content;
    if (useRealAI) {
      try {
        content = await AIService.generateContent(
          niche: niche,
          type: type,
          trendingTopics: topics,
        );
      } catch (e) {
        // Fallback to template-based generation
        content = _generateContentText(niche, type, topics);
      }
    } else {
      content = _generateContentText(niche, type, topics);
    }
    
    return GeneratedContent(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: content,
      type: type,
      niche: niche,
      trendingTopics: topics.take(3).toList(),
      createdAt: DateTime.now(),
      metadata: {
        'generationMethod': useRealAI ? 'ai_api' : 'template',
        'topicsCount': topics.length,
      },
    );
  }

  static String _generateContentText(Niche niche, ContentType type, List<String> topics) {
    final topic = topics.isNotEmpty ? topics[0] : 'trending topic';
    
    switch (type) {
      case ContentType.tweet:
        return _generateTweet(niche, topic);
      case ContentType.reel:
        return _generateReel(niche, topic);
      case ContentType.meme:
        return _generateMeme(niche, topic);
    }
  }

  static String _generateTweet(Niche niche, String topic) {
    final templates = _getTweetTemplates(niche);
    final template = templates[_random.nextInt(templates.length)];
    return template.replaceAll('{topic}', topic);
  }

  static String _generateReel(Niche niche, String topic) {
    final templates = _getReelTemplates(niche);
    final template = templates[_random.nextInt(templates.length)];
    return template.replaceAll('{topic}', topic);
  }

  static String _generateMeme(Niche niche, String topic) {
    final templates = _getMemeTemplates(niche);
    final template = templates[_random.nextInt(templates.length)];
    return template.replaceAll('{topic}', topic);
  }

  static List<String> _getTweetTemplates(Niche niche) {
    switch (niche) {
      case Niche.fitness:
        return [
          '💪 {topic} is changing the game! Who else is trying this?',
          'Just discovered {topic} and my workouts will never be the same 🔥',
          'POV: You realize {topic} is the missing piece in your routine',
          '{topic} = instant motivation. Drop a 💪 if you agree!',
        ];
      case Niche.crypto:
        return [
          '🚀 {topic} is the next big thing. Don\'t sleep on this!',
          'Hot take: {topic} will define crypto in 2024',
          'Just learned about {topic} and my mind is blown 🤯',
          '{topic} is why I\'m bullish on the future of crypto',
        ];
      case Niche.tech:
        return [
          '🤖 {topic} is revolutionizing how we think about technology',
          'The future is here: {topic} is changing everything',
          'Just tried {topic} and I can\'t go back to the old way',
          '{topic} is the innovation we didn\'t know we needed',
        ];
      default:
        return [
          '🔥 {topic} is trending for a reason!',
          'Can\'t stop thinking about {topic}',
          '{topic} is the content I needed today',
          'Hot take: {topic} is underrated',
        ];
    }
  }

  static List<String> _getReelTemplates(Niche niche) {
    switch (niche) {
      case Niche.fitness:
        return [
          'POV: You discover {topic} and your entire fitness journey changes',
          '3 things about {topic} that will blow your mind 💥',
          'Trying {topic} for 30 days - Day 1 results',
          'Why everyone is talking about {topic} (and you should too)',
        ];
      case Niche.crypto:
        return [
          '{topic} explained in 60 seconds ⏱️',
          'The {topic} trend you need to know about NOW',
          'Why {topic} is the next big opportunity',
          'Breaking down {topic} for beginners',
        ];
      default:
        return [
          'Everything you need to know about {topic}',
          'The {topic} trend explained',
          'Why {topic} is going viral',
          'My honest thoughts on {topic}',
        ];
    }
  }

  static List<String> _getMemeTemplates(Niche niche) {
    switch (niche) {
      case Niche.fitness:
        return [
          'Me before {topic} vs Me after {topic}',
          'When someone asks if {topic} actually works',
          'POV: You finally understand {topic}',
          'That one friend who won\'t stop talking about {topic}',
        ];
      case Niche.crypto:
        return [
          'Me explaining {topic} to my friends',
          'When {topic} pumps but you sold early',
          'POV: You discover {topic} before it goes mainstream',
          'That moment when {topic} makes sense',
        ];
      default:
        return [
          'Me trying to explain {topic}',
          'When {topic} becomes your personality',
          'POV: You finally get {topic}',
          'That one person who won\'t shut up about {topic}',
        ];
    }
  }

  /// Generate multiple content variations
  static Future<List<GeneratedContent>> generateMultiple({
    required Niche niche,
    required ContentType type,
    int count = 3,
  }) async {
    final topics = await TrendingTopicsService.getTrendingTopicsForNiche(niche);
    final contents = <GeneratedContent>[];
    
    for (int i = 0; i < count; i++) {
      final content = await generateContent(
        niche: niche,
        type: type,
        trendingTopics: topics,
      );
      contents.add(content);
    }
    
    return contents;
  }
}

