import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/content.dart';

class TrendingTopicsApiService {
  static final Dio _dio = Dio();

  /// Get trending topics from Twitter/X API
  static Future<List<String>> getTwitterTrendingTopics({
    String? location,
  }) async {
    try {
      if (AppConfig.twitterBearerToken == null) {
        return [];
      }

      final response = await _dio.get(
        '${AppConfig.twitterApiBaseUrl}/trends/by/woeid/1', // 1 = Worldwide
        options: Options(
          headers: {
            'Authorization': 'Bearer ${AppConfig.twitterBearerToken}',
          },
        ),
      );

      final trends = response.data[0]['trends'] as List;
      return trends
          .take(10)
          .map((trend) => trend['name'] as String)
          .toList();
    } catch (e) {
      // Fallback to mock data
      return _getMockTrendingTopics();
    }
  }

  /// Get trending topics from Google Trends (using RSS feed)
  static Future<List<String>> getGoogleTrendingTopics({
    String? country,
  }) async {
    try {
      // Google Trends RSS feed (unofficial but works)
      final response = await http.get(
        Uri.parse('https://trends.google.com/trends/trendingsearches/daily/rss?geo=${country ?? 'US'}'),
      );

      if (response.statusCode == 200) {
        // Parse RSS XML (simplified)
        final xml = response.body;
        final topics = <String>[];
        
        // Extract title tags from RSS
        final regex = RegExp(r'<title><!\[CDATA\[(.*?)\]\]></title>');
        final matches = regex.allMatches(xml);
        
        for (final match in matches.skip(1).take(10)) { // Skip first (feed title)
          topics.add(match.group(1) ?? '');
        }
        
        return topics.where((t) => t.isNotEmpty).toList();
      }
      
      return _getMockTrendingTopics();
    } catch (e) {
      return _getMockTrendingTopics();
    }
  }

  /// Get trending topics filtered by niche
  static Future<List<String>> getTrendingTopicsForNiche(Niche niche) async {
    try {
      // Try to get real trending topics
      final twitterTopics = await getTwitterTrendingTopics();
      final googleTopics = await getGoogleTrendingTopics();
      
      // Combine and filter by niche keywords
      final allTopics = [...twitterTopics, ...googleTopics];
      final nicheKeywords = _getNicheKeywords(niche);
      
      // Filter topics that match niche
      final filteredTopics = allTopics.where((topic) {
        final lowerTopic = topic.toLowerCase();
        return nicheKeywords.any((keyword) => lowerTopic.contains(keyword));
      }).toList();
      
      // If we have filtered topics, return them
      if (filteredTopics.isNotEmpty) {
        return filteredTopics.take(5).toList();
      }
      
      // Otherwise return general trending topics
      return allTopics.take(5).toList();
    } catch (e) {
      return _getMockTrendingTopics();
    }
  }

  static List<String> _getNicheKeywords(Niche niche) {
    switch (niche) {
      case Niche.fitness:
        return ['fitness', 'workout', 'exercise', 'gym', 'health', 'diet', 'nutrition'];
      case Niche.crypto:
        return ['crypto', 'bitcoin', 'blockchain', 'nft', 'defi', 'ethereum', 'web3'];
      case Niche.tech:
        return ['tech', 'ai', 'software', 'app', 'startup', 'innovation', 'gadget'];
      case Niche.business:
        return ['business', 'startup', 'entrepreneur', 'marketing', 'sales', 'finance'];
      case Niche.entertainment:
        return ['movie', 'music', 'celebrity', 'tv', 'show', 'entertainment', 'streaming'];
      case Niche.lifestyle:
        return ['lifestyle', 'life', 'living', 'wellness', 'mindfulness', 'self-care'];
      case Niche.food:
        return ['food', 'recipe', 'cooking', 'restaurant', 'chef', 'cuisine', 'dining'];
      case Niche.travel:
        return ['travel', 'trip', 'destination', 'vacation', 'hotel', 'flight', 'adventure'];
      case Niche.fashion:
        return ['fashion', 'style', 'outfit', 'clothing', 'designer', 'trend', 'wear'];
      case Niche.gaming:
        return ['gaming', 'game', 'esports', 'gamer', 'console', 'stream', 'twitch'];
    }
  }

  static List<String> _getMockTrendingTopics() {
    return [
      'AI breakthroughs',
      'Remote work trends',
      'Sustainable living',
      'Mental health awareness',
      'Climate solutions',
    ];
  }

  /// Get real-time trending topics (combines multiple sources)
  static Future<List<String>> getRealTimeTrendingTopics() async {
    try {
      final twitterTopics = await getTwitterTrendingTopics();
      final googleTopics = await getGoogleTrendingTopics();
      
      // Combine and deduplicate
      final allTopics = <String>{...twitterTopics, ...googleTopics};
      return allTopics.take(10).toList();
    } catch (e) {
      return _getMockTrendingTopics();
    }
  }
}

