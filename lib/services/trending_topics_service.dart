import 'dart:math';
import '../models/content.dart';

class TrendingTopicsService {
  // Mock trending topics - In production, this would fetch from Twitter/X API,
  // Google Trends, or other trending topic APIs
  static final Map<Niche, List<String>> _nicheTrendingTopics = {
    Niche.fitness: [
      'New Year fitness goals',
      'HIIT workouts',
      'Plant-based protein',
      'Recovery techniques',
      'Home gym setup',
      'Intermittent fasting',
      'Mental health and fitness',
    ],
    Niche.crypto: [
      'Bitcoin ETF approval',
      'Altcoin season',
      'DeFi protocols',
      'NFT marketplace',
      'Blockchain gaming',
      'Crypto regulations',
      'Web3 adoption',
    ],
    Niche.tech: [
      'AI breakthroughs',
      'New smartphone launch',
      'Cloud computing trends',
      'Cybersecurity threats',
      'Quantum computing',
      'AR/VR innovations',
      'Open source projects',
    ],
    Niche.business: [
      'Startup funding rounds',
      'Remote work trends',
      'E-commerce growth',
      'Marketing strategies',
      'Leadership insights',
      'Productivity hacks',
      'Entrepreneurship tips',
    ],
    Niche.entertainment: [
      'New movie releases',
      'Streaming platform wars',
      'Celebrity news',
      'Music industry trends',
      'Podcast recommendations',
      'Gaming tournaments',
      'TV show premieres',
    ],
    Niche.lifestyle: [
      'Minimalism movement',
      'Sustainable living',
      'Self-care routines',
      'Productivity systems',
      'Travel destinations',
      'Home organization',
      'Mindfulness practices',
    ],
    Niche.food: [
      'Viral recipes',
      'Food trends 2024',
      'Restaurant openings',
      'Cooking techniques',
      'Dietary preferences',
      'Food sustainability',
      'Culinary innovations',
    ],
    Niche.travel: [
      'Hidden destinations',
      'Travel hacks',
      'Sustainable tourism',
      'Digital nomad life',
      'Adventure travel',
      'Budget travel tips',
      'Cultural experiences',
    ],
    Niche.fashion: [
      'Fashion week trends',
      'Sustainable fashion',
      'Street style',
      'Vintage finds',
      'Fashion tech',
      'Influencer style',
      'Seasonal collections',
    ],
    Niche.gaming: [
      'New game releases',
      'Esports tournaments',
      'Gaming hardware',
      'Indie game highlights',
      'Gaming communities',
      'Streaming platforms',
      'Mobile gaming trends',
    ],
  };

  static final List<String> _generalTrendingTopics = [
    'Climate change solutions',
    'Remote work culture',
    'Mental health awareness',
    'Social media trends',
    'Innovation in education',
    'Healthcare technology',
    'Space exploration',
  ];

  /// Get trending topics for a specific niche
  static Future<List<String>> getTrendingTopicsForNiche(Niche niche) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    final nicheTopics = _nicheTrendingTopics[niche] ?? [];
    final random = Random();
    
    // Return 3-5 random topics from the niche
    final count = 3 + random.nextInt(3);
    final selectedTopics = <String>[];
    final availableTopics = List<String>.from(nicheTopics);
    
    for (int i = 0; i < count && availableTopics.isNotEmpty; i++) {
      final index = random.nextInt(availableTopics.length);
      selectedTopics.add(availableTopics.removeAt(index));
    }
    
    // Add 1-2 general trending topics
    final generalCount = 1 + random.nextInt(2);
    final generalTopics = List<String>.from(_generalTrendingTopics);
    for (int i = 0; i < generalCount && generalTopics.isNotEmpty; i++) {
      final index = random.nextInt(generalTopics.length);
      if (!selectedTopics.contains(generalTopics[index])) {
        selectedTopics.add(generalTopics[index]);
      }
    }
    
    return selectedTopics;
  }

  /// Get all trending topics (for discovery)
  static Future<List<String>> getAllTrendingTopics() async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final allTopics = <String>[];
    for (final topics in _nicheTrendingTopics.values) {
      allTopics.addAll(topics);
    }
    allTopics.addAll(_generalTrendingTopics);
    
    return allTopics.toSet().toList()..shuffle();
  }
}

