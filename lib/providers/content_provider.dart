import 'package:flutter/foundation.dart';
import '../models/content.dart';
import '../services/content_generator_service.dart';
import '../services/storage_service.dart';
import '../services/social_media_service.dart';

class ContentProvider with ChangeNotifier {
  List<GeneratedContent> _generatedContent = [];
  List<ScheduledPost> _scheduledPosts = [];
  Niche? _selectedNiche;
  bool _isGenerating = false;

  List<GeneratedContent> get generatedContent => _generatedContent;
  List<ScheduledPost> get scheduledPosts => _scheduledPosts;
  Niche? get selectedNiche => _selectedNiche;
  bool get isGenerating => _isGenerating;

  ContentProvider() {
    _loadData();
  }

  Future<void> _loadData() async {
    _generatedContent = await StorageService.getGeneratedContentHistory();
    _scheduledPosts = await StorageService.getScheduledPosts();
    _selectedNiche = await StorageService.getUserNiche();
    notifyListeners();
  }

  Future<void> setNiche(Niche niche) async {
    _selectedNiche = niche;
    await StorageService.saveUserNiche(niche);
    notifyListeners();
  }

  Future<void> generateContent({
    required ContentType type,
    Niche? niche,
  }) async {
    final targetNiche = niche ?? _selectedNiche ?? Niche.tech;
    
    _isGenerating = true;
    notifyListeners();

    try {
      final content = await ContentGeneratorService.generateContent(
        niche: targetNiche,
        type: type,
      );

      _generatedContent.insert(0, content);
      await StorageService.saveGeneratedContent(content);
    } catch (e) {
      debugPrint('Error generating content: $e');
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  Future<void> generateMultipleContent({
    required ContentType type,
    Niche? niche,
    int count = 3,
  }) async {
    final targetNiche = niche ?? _selectedNiche ?? Niche.tech;
    
    _isGenerating = true;
    notifyListeners();

    try {
      final contents = await ContentGeneratorService.generateMultiple(
        niche: targetNiche,
        type: type,
        count: count,
      );

      for (final content in contents) {
        _generatedContent.insert(0, content);
        await StorageService.saveGeneratedContent(content);
      }
    } catch (e) {
      debugPrint('Error generating multiple content: $e');
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  Future<Map<SocialPlatform, bool>> postContent({
    required GeneratedContent content,
    required List<SocialPlatform> platforms,
  }) async {
    return await SocialMediaService.postToPlatforms(
      content: content,
      platforms: platforms,
    );
  }

  Future<void> schedulePost({
    required GeneratedContent content,
    required List<SocialPlatform> platforms,
    required DateTime scheduledTime,
  }) async {
    final post = ScheduledPost(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      platforms: platforms,
      scheduledTime: scheduledTime,
    );

    _scheduledPosts.add(post);
    await StorageService.saveScheduledPost(post);
    notifyListeners();
  }

  Future<void> deleteScheduledPost(String id) async {
    _scheduledPosts.removeWhere((p) => p.id == id);
    await StorageService.deleteScheduledPost(id);
    notifyListeners();
  }

  Future<void> markPostAsPosted(String id) async {
    final index = _scheduledPosts.indexWhere((p) => p.id == id);
    if (index != -1) {
      final post = _scheduledPosts[index];
      final updatedPost = ScheduledPost(
        id: post.id,
        content: post.content,
        platforms: post.platforms,
        scheduledTime: post.scheduledTime,
        isPosted: true,
        postedAt: DateTime.now(),
      );
      _scheduledPosts[index] = updatedPost;
      await StorageService.updateScheduledPost(updatedPost);
      notifyListeners();
    }
  }
}

