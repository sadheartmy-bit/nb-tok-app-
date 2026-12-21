import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:share_plus/share_plus.dart';

class NbVideoFeedScreen extends StatefulWidget {
  final List<Map<String, dynamic>> videos;
  const NbVideoFeedScreen({super.key, required this.videos});

  @override
  State<NbVideoFeedScreen> createState() => _NbVideoFeedScreenState();
}

class _NbVideoFeedScreenState extends State<NbVideoFeedScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  final Set<String> _blockedUsers = {};
  final Set<String> _hiddenVideoIds = {};

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleVideos = widget.videos.where((v) {
      final id = v['id']?.toString() ?? '';
      final user = v['username']?.toString() ?? '';
      return !_hiddenVideoIds.contains(id) && !_blockedUsers.contains(user);
    }).toList();

    if (visibleVideos.isEmpty) {
      return const Center(
        child: Text(
          'कुनै भिडियो उपलब्ध छैन ✨',
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
      );
    }

    return PageView.builder(
      controller: _pageController,
      scrollDirection: Axis.vertical,
      itemCount: visibleVideos.length,
      onPageChanged: (index) => setState(() => _currentIndex = index),
      itemBuilder: (context, index) {
        final video = visibleVideos[index];
        return NbSingleVideoPlayer(
          key: ValueKey(video['id'] ?? index),
          videoData: video,
          isCurrentPage: index == _currentIndex,
          isUserBlocked: _blockedUsers.contains(video['username'] ?? ''),
          onToggleBlock: (username) {
            setState(() {
              if (_blockedUsers.contains(username)) {
                _blockedUsers.remove(username);
              } else {
                _blockedUsers.add(username);
              }
            });
          },
          onHideVideo: (videoId) {
            setState(() => _hiddenVideoIds.add(videoId));
          },
        );
      },
    );
  }
}

class NbSingleVideoPlayer extends StatefulWidget {
  final Map<String, dynamic> videoData;
  final bool isCurrentPage;
  final bool isUserBlocked;
  final Function(String) onToggleBlock;
  final Function(String) onHideVideo;

  const NbSingleVideoPlayer({
    super.key,
    required this.videoData,
    required this.isCurrentPage,
    required this.isUserBlocked,
    required this.onToggleBlock,
    required this.onHideVideo,
  });

  @override
  State<NbSingleVideoPlayer> createState() => _NbSingleVideoPlayerState();
}

class _NbSingleVideoPlayerState extends State<NbSingleVideoPlayer> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isPausedByUser = false;
  bool _hasError = false;
  bool _isDiamondLiked = false;
  bool _isReposted = false;
  bool _isFollowing = false;
  bool _isSaved = false;
  int _diamondCount = 0;

  @override
  void initState() {
    super.initState();
    _diamondCount = widget.videoData['diamonds'] ?? 0;
    _initVideoSafely();
  }

  Future<void> _initVideoSafely() async {
    final url = widget.videoData['video_url']?.toString() ?? '';
    if (url.isEmpty) {
      if (mounted) setState(() => _hasError = true);
      return;
    }
    try {
      final controller = VideoPlayerController.networkUrl(Uri.parse(url));
      _controller = controller;
      await controller.initialize();
      await controller.setLooping(true);
      if (!mounted) return;
      setState(() => _isInitialized = true);
      if (widget.isCurrentPage && !_isPausedByUser) {
        await controller.play();
      }
    } catch (_) {
      if (mounted) setState(() => _hasError = true);
    }
  }

  @override
  void didUpdateWidget(covariant NbSingleVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller != null && _isInitialized) {
      if (widget.isCurrentPage && !_isPausedByUser) {
        _controller!.play();
      } else {
        _controller!.pause();
      }
    }
  }

  void _togglePlayPause() {
    if (_controller == null || !_isInitialized) return;
    setState(() {
      if (_controller!.value.isPlaying) {
        _controller!.pause();
        _isPausedByUser = true;
      } else {
        _controller!.play();
        _isPausedByUser = false;
      }
    });
  }
  void _openMoreMenu(String videoId, String username) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF16181F),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(
                  _isSaved ? Icons.bookmark : Icons.bookmark_border,
                  color: const Color(0xFFD97736),
                ),
                title: Text(
                  _isSaved ? 'Saved (सेभ भयो)' : 'Save Video (भिडियो सेभ)',
                  style: const TextStyle(color: Colors.white),
                ),
                onTap: () {
                  setState(() => _isSaved = !_isSaved);
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                leading: const Icon(Icons.visibility_off_outlined, color: Colors.white70),
                title: const Text('Not Interested (मन परेन)', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(ctx);
                  widget.onHideVideo(videoId);
                },
              ),
              ListTile(
                leading: const Icon(Icons.block, color: Colors.redAccent),
                title: Text(
                  widget.isUserBlocked ? 'Unblock $username' : 'Block $username',
                  style: const TextStyle(color: Colors.redAccent),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  widget.onToggleBlock(username);
                },
              ),
              ListTile(
                leading: const Icon(Icons.flag_outlined, color: Colors.orangeAccent),
                title: const Text('Report Video (रिपोर्ट गर्नुहोस्)', style: TextStyle(color: Colors.orangeAccent)),
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('रिपोर्ट पठाइयो धन्यवाद ✓')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final videoId = widget.videoData['id']?.toString() ?? '1';
    final username = widget.videoData['username'] ?? '@nbtok_official';
    final caption = widget.videoData['caption'] ?? 'NB TOK Global Video ✨';
    final commentsCount = widget.videoData['comments'] ?? 0;
    final repostsCount = widget.videoData['reposts'] ?? 0;

    return GestureDetector(
      onTap: _togglePlayPause,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D0F14), Color(0xFF1A1412), Color(0xFF090A0D)],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_hasError)
              const Center(
                child: Text('भिडियो लोड हुन सकेन', style: TextStyle(color: Colors.white70)),
              )
            else if (_isInitialized && _controller != null)
              Center(
                child: AspectRatio(
                  aspectRatio: _controller!.value.aspectRatio,
                  child: VideoPlayer(_controller!),
                ),
              )
            else
              const Center(child: CircularProgressIndicator(color: Color(0xFFD97736))),

            if (_isInitialized && _isPausedByUser)
              Center(
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.55),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFD97736), width: 2.5),
                  ),
                  child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 54),
                ),
              ),

            Positioned(
              right: 14,
              bottom: 28,
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _isFollowing = !_isFollowing),
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.bottomCenter,
                      children: [
                        const CircleAvatar(
                          radius: 23,
                          backgroundColor: Color(0xFFD97736),
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                        if (!_isFollowing)
                          Positioned(
                            bottom: -8,
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Color(0xFFD97736),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.add, color: Colors.white, size: 18),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildBtn(
                    Icons.diamond_rounded,
                    '$_diamondCount',
                    _isDiamondLiked ? const Color(0xFF38BDF8) : Colors.white,
                    () => setState(() {
                      _isDiamondLiked = !_isDiamondLiked;
                      _diamondCount += _isDiamondLiked ? 1 : -1;
                    }),
                  ),
                  const SizedBox(height: 16),
                  _buildBtn(Icons.chat_bubble_rounded, '$commentsCount', Colors.white, () {}),
                  const SizedBox(height: 16),
                  _buildBtn(
                    Icons.repeat_rounded,
                    '$repostsCount',
                    _isReposted ? const Color(0xFFD97736) : Colors.white,
                    () => setState(() => _isReposted = !_isReposted),
                  ),
                  const SizedBox(height: 16),
                  _buildBtn(
                    Icons.share_rounded,
                    'Share',
                    Colors.white,
                    () => Share.share('NB TOK मा यो भिडियो हेर्नुहोस्: $caption'),
                  ),
                  const SizedBox(height: 14),
                  _buildBtn(Icons.more_horiz_rounded, 'More', Colors.white70, () => _openMoreMenu(videoId, username)),
                ],
              ),
            ),

            Positioned(
              left: 16,
              right: 85,
              bottom: 28,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    username,
                    style: const TextStyle(
                      color: Color(0xFFF3B178),
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      shadows: [Shadow(color: Colors.black, blurRadius: 8)],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      shadows: [Shadow(color: Colors.black, blurRadius: 6)],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBtn(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.45),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
