import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/content.dart';

class StorageService {
  static const String _scheduledPostsKey = 'scheduled_posts';
  static const String _generatedContentKey = 'generated_content';
  static const String _userNicheKey = 'user_niche';
  static const String _connectedPlatformsKey = 'connected_platforms';

  /// Save scheduled post
  static Future<void> saveScheduledPost(ScheduledPost post) async {
    final prefs = await SharedPreferences.getInstance();
    final posts = await getScheduledPosts();
    posts.add(post);
    
    final jsonList = posts.map((p) => p.toJson()).toList();
    await prefs.setString(_scheduledPostsKey, jsonEncode(jsonList));
  }

  /// Get all scheduled posts
  static Future<List<ScheduledPost>> getScheduledPosts() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_scheduledPostsKey);
    
    if (jsonString == null) return [];
    
    final jsonList = jsonDecode(jsonString) as List;
    return jsonList.map((json) => ScheduledPost.fromJson(json)).toList();
  }

  /// Delete scheduled post
  static Future<void> deleteScheduledPost(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final posts = await getScheduledPosts();
    posts.removeWhere((p) => p.id == id);
    
    final jsonList = posts.map((p) => p.toJson()).toList();
    await prefs.setString(_scheduledPostsKey, jsonEncode(jsonList));
  }

  /// Update scheduled post
  static Future<void> updateScheduledPost(ScheduledPost post) async {
    final prefs = await SharedPreferences.getInstance();
    final posts = await getScheduledPosts();
    final index = posts.indexWhere((p) => p.id == post.id);
    
    if (index != -1) {
      posts[index] = post;
      final jsonList = posts.map((p) => p.toJson()).toList();
      await prefs.setString(_scheduledPostsKey, jsonEncode(jsonList));
    }
  }

  /// Save generated content history
  static Future<void> saveGeneratedContent(GeneratedContent content) async {
    final prefs = await SharedPreferences.getInstance();
    final contents = await getGeneratedContentHistory();
    contents.insert(0, content); // Add to beginning
    
    // Keep only last 50 items
    if (contents.length > 50) {
      contents.removeRange(50, contents.length);
    }
    
    final jsonList = contents.map((c) => c.toJson()).toList();
    await prefs.setString(_generatedContentKey, jsonEncode(jsonList));
  }

  /// Get generated content history
  static Future<List<GeneratedContent>> getGeneratedContentHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_generatedContentKey);
    
    if (jsonString == null) return [];
    
    final jsonList = jsonDecode(jsonString) as List;
    return jsonList.map((json) => GeneratedContent.fromJson(json)).toList();
  }

  /// Save user niche preference
  static Future<void> saveUserNiche(Niche niche) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNicheKey, niche.toString());
  }

  /// Get user niche preference
  static Future<Niche?> getUserNiche() async {
    final prefs = await SharedPreferences.getInstance();
    final nicheString = prefs.getString(_userNicheKey);
    
    if (nicheString == null) return null;
    
    try {
      return Niche.values.firstWhere(
        (e) => e.toString() == nicheString,
        orElse: () => Niche.tech,
      );
    } catch (e) {
      return null;
    }
  }

  /// Save connected platforms
  static Future<void> saveConnectedPlatforms(List<SocialPlatform> platforms) async {
    final prefs = await SharedPreferences.getInstance();
    final platformStrings = platforms.map((p) => p.toString()).toList();
    await prefs.setStringList(_connectedPlatformsKey, platformStrings);
  }

  /// Get connected platforms
  static Future<List<SocialPlatform>> getConnectedPlatforms() async {
    final prefs = await SharedPreferences.getInstance();
    final platformStrings = prefs.getStringList(_connectedPlatformsKey);
    
    if (platformStrings == null) return [];
    
    return platformStrings.map((s) {
      return SocialPlatform.values.firstWhere(
        (e) => e.toString() == s,
        orElse: () => SocialPlatform.twitter,
      );
    }).toList();
  }
}

