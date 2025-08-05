import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';
import 'package:http/http.dart' as http;
import 'dart:math' as math;
import 'dart:ui';
import 'dart:convert';

// NOTE: Assurez-vous d'avoir un fichier `circles.dart` avec un widget `CirclesBackground`.
// Si ce n'est pas le cas, vous pouvez utiliser le placeholder fourni à la fin du fichier.
import 'circles.dart';

/// Model class for social media posts
class SocialPost {
  final String id;
  final String username;
  final String avatar;
  final String content;
  final String imageUrl;
  final int likes;
  final int comments;
  final DateTime timestamp;
  final bool isLiked;

  SocialPost({
    required this.id,
    required this.username,
    required this.avatar,
    required this.content,
    required this.imageUrl,
    required this.likes,
    required this.comments,
    required this.timestamp,
    this.isLiked = false,
  });
}

/// The main social feed page widget
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final ScrollController _scrollController = ScrollController();
  final List<SocialPost> _posts = [];
  bool _isLoading = false;
  bool _hasMorePosts = true;
  int _currentPage = 1;
  int _selectedTab = 0; // 0 for Home, 1 for Favorites, 2 for Profile

  // Sample usernames and content for generating posts
  final List<String> _sampleUsernames = [
    'alex_photographer', 'sarah_travels', 'mike_foodie', 'lisa_art',
    'john_nature', 'emma_lifestyle', 'david_tech', 'sophie_fashion',
    'ryan_fitness', 'mia_creative', 'lucas_explorer', 'zoe_minimal'
  ];

  final List<String> _sampleContents = [
    'Just captured this amazing moment! 📸',
    'Beautiful sunset today ✨',
    'Coffee and good vibes ☕️',
    'Weekend adventures begin! 🌟',
    'Creating something new today 🎨',
    'Nature never fails to amaze me 🌿',
    'Perfect lighting for this shot 💫',
    'Feeling grateful for these moments 🙏',
    'New discoveries every day 🔍',
    'Art in everyday life 🖼️',
    'Chasing dreams and sunsets 🌅',
    'Simple pleasures in life 💝'
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadMorePosts();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Handle scroll events for infinite scrolling
  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoading && _hasMorePosts) {
        _loadMorePosts();
      }
    }
  }

  /// Load more posts from API
  Future<void> _loadMorePosts() async {
    if (_isLoading || !_hasMorePosts) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await Future.delayed(const Duration(seconds: 1));
      final List<SocialPost> newPosts = [];
      for (int i = 0; i < 10; i++) {
        final random = math.Random();
        final postId = '${_currentPage}_$i';
        final username = _sampleUsernames[random.nextInt(_sampleUsernames.length)];
        final content = _sampleContents[random.nextInt(_sampleContents.length)];
        final imageUrl = 'https://picsum.photos/400/600?random=${_currentPage * 10 + i}';
        final avatarUrl = 'https://i.pravatar.cc/50?u=$username';

        newPosts.add(SocialPost(
          id: postId,
          username: username,
          avatar: avatarUrl,
          content: content,
          imageUrl: imageUrl,
          likes: random.nextInt(1000) + 10,
          comments: random.nextInt(100) + 1,
          timestamp: DateTime.now().subtract(
              Duration(hours: random.nextInt(24), minutes: random.nextInt(60))),
          isLiked: random.nextBool(),
        ));
      }

      setState(() {
        _posts.addAll(newPosts);
        _currentPage++;
        _isLoading = false;
        if (_posts.length >= 50) _hasMorePosts = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Error loading posts: $e');
    }
  }

  /// Format timestamp for display
  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h';
    } else {
      return '${difference.inDays}d';
    }
  }

  /// Handle tab selection
  void _onTabSelected(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  /// Build post widget
  Widget _buildPost(SocialPost post, int index) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.black.withOpacity(0.1),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            color: Colors.white.withOpacity(0.05),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Post image with overlay
                SizedBox(
                  height: 450,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Background Image
                      Image.network(
                        post.imageUrl,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CupertinoActivityIndicator(
                              color: Colors.white60,
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[700],
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    CupertinoIcons.photo,
                                    color: Colors.white60,
                                    size: 48,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Image not available',
                                    style: TextStyle(color: Colors.white60),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      // Gradient overlay for better text readability
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                            begin: Alignment.topCenter,
                            end: Alignment.center,
                          ),
                        ),
                      ),

                      // LiquidGlass overlay with content
                      Positioned(
                        top: 10,
                        left: 10,
                        right: 10,
                        child: LiquidGlassLayer(
                          settings: LiquidGlassSettings(
                            ambientStrength: 0.6,
                            lightAngle: 0.1 * math.pi,
                            glassColor: Colors.white.withOpacity(0.1),
                            blur: 6.0,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Post header
                                Row(
                                  children: [
                                    ClipOval(
                                      child: Image.network(
                                        post.avatar,
                                        width: 44,
                                        height: 44,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) => Container(
                                          width: 44, height: 44, color: Colors.grey[600],
                                          child: Icon(CupertinoIcons.person_fill, color: Colors.white, size: 24),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            post.username,
                                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, shadows: [Shadow(blurRadius: 2, color: Colors.black54)]),
                                          ),
                                          Text(
                                            _formatTimestamp(post.timestamp),
                                            style: TextStyle(color: Colors.white70, fontSize: 12, shadows: [Shadow(blurRadius: 2, color: Colors.black54)]),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(CupertinoIcons.ellipsis, color: Colors.white, size: 24),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                // Post content text
                                Text(
                                  post.content,
                                  style: TextStyle(color: Colors.white, fontSize: 15, height: 1.4, shadows: [Shadow(blurRadius: 3, color: Colors.black87)]),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Post actions
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                  child: Row(
                    children: [
                      Icon(
                        post.isLiked ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                        color: post.isLiked ? Colors.red : Colors.white,
                        size: 28,
                      ),
                      const SizedBox(width: 22),
                      Icon(CupertinoIcons.chat_bubble, color: Colors.white, size: 26),
                      const SizedBox(width: 22),
                      Icon(CupertinoIcons.share, color: Colors.white, size: 26),
                      const Spacer(),
                      Icon(CupertinoIcons.bookmark, color: Colors.white, size: 26),
                    ],
                  ),
                ),

                // Likes and comments count
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${post.likes} likes',
                        style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'View all ${post.comments} comments',
                        style: TextStyle(color: Colors.white60, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build bottom navigation bar
  Widget _buildBottomNavigation() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: LiquidGlassLayer(
            settings: LiquidGlassSettings(
              ambientStrength: 0.8,
              lightAngle: 0.2 * math.pi,
              glassColor: Colors.white12,
              blur: 8,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                LiquidGlass(
                  shape: LiquidRoundedSuperellipse(borderRadius: const Radius.circular(40)),
                  settings: LiquidGlassSettings(blur: 5, thickness: 15),
                  glassContainsChild: false,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildNavIcon(icon: CupertinoIcons.home, label: 'Home', index: 0),
                        const SizedBox(width: 12),
                        _buildNavIcon(icon: CupertinoIcons.heart, label: 'Liked', index: 1),
                        const SizedBox(width: 12),
                        _buildNavIcon(icon: CupertinoIcons.person, label: 'Profile', index: 2),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Helper widget for building a navigation icon
  Widget _buildNavIcon({required IconData icon, required String label, required int index}) {
    final isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () => _onTabSelected(index),
      child: LiquidGlass(
        settings: LiquidGlassSettings(
          ambientStrength: 0.5,
          blur: 3,
          lightAngle: 0.2 * math.pi,
          glassColor: isSelected ? Colors.black26 : Colors.transparent,
          thickness: isSelected ? 15 : 0,
        ),
        shape: LiquidRoundedSuperellipse(borderRadius: const Radius.circular(40)),
        glassContainsChild: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 28),
              if (isSelected) ...[
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarBrightness: Brightness.dark,
      statusBarIconBrightness: Brightness.dark,
    ));

    return Scaffold(
      backgroundColor: const Color(0xFF032343),
      body: Stack(
        children: [
          // This widget needs to be defined in your project.
          const CirclesBackground(),

          // Main content
          RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _posts.clear();
                _currentPage = 1;
                _hasMorePosts = true;
              });
              await _loadMorePosts();
            },
            child: ListView.separated(
              controller: _scrollController,
              itemCount: _posts.length + (_isLoading ? 1 : 0),
              separatorBuilder: (context, index) => const SizedBox(height: 20),
              padding: const EdgeInsets.only(top: 60, left: 16, right: 16, bottom: 180),
              itemBuilder: (context, index) {
                if (index >= _posts.length) {
                  return _hasMorePosts
                      ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40.0),
                      child: CupertinoActivityIndicator(radius: 14, color: Colors.white60),
                    ),
                  )
                      : Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text("You've reached the end!", style: TextStyle(color: Colors.white54)),
                    ),
                  );
                }
                return _buildPost(_posts[index], index);
              },
            ),
          ),
          // Bottom navigation
          _buildBottomNavigation(),
        ],
      ),
    );
  }
}

// NOTE: You need to have a `circles.dart` file with a `CirclesBackground` widget defined.
// Example placeholder:
//
// import 'package:flutter/material.dart';
//
// class CirclesBackground extends StatelessWidget {
//   const CirclesBackground({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: const Color(0xFF032343),
//     );
//   }
// }