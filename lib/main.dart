import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const RockyTvApp());
}

class RockyTvApp extends StatelessWidget {
  const RockyTvApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RockyTv',
      theme: ThemeData(
        primarySwatch: Colors.red,
      ),
      home: const ChannelsPage(),
    );
  }
}

class ChannelsPage extends StatelessWidget {
  const ChannelsPage({super.key});

  final List<Map<String, String>> channels = const [
    {
      'name': 'Test Stream (HLS)',
      'url': 'https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8',
    },
    {
      'name': 'Big Buck Bunny (HLS)',
      'url': 'https://test-streams.mux.dev/pts_shift/master.m3u8',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RockyTv - القنوات'),
      ),
      body: ListView.builder(
        itemCount: channels.length,
        itemBuilder: (context, index) {
          final ch = channels[index];
          return ListTile(
            title: Text(ch['name']!),
            subtitle: Text(ch['url']!),
            trailing: const Icon(Icons.play_arrow),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PlayerPage(
                    title: ch['name']!,
                    url: ch['url']!,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class PlayerPage extends StatefulWidget {
  final String title;
  final String url;

  const PlayerPage({super.key, required this.title, required this.url});

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  late VideoPlayerController _controller;
  bool _initialized = false;
  int _rating = 0; // 0..6

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.network(widget.url)
      ..initialize().then((_) {
        setState(() {
          _initialized = true;
        });
        _controller.play();
      });
    _loadRating();
  }

  Future<void> _loadRating() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _rating = prefs.getInt('rating_${widget.title}') ?? 0;
    });
  }

  Future<void> _saveRating(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('rating_${widget.title}', value);
    setState(() {
      _rating = value;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildRatingRow() {
    List<Widget> stars = [];
    for (int i = 1; i <= 6; i++) {
      stars.add(IconButton(
        icon: Icon(
          Icons.star,
          color: i <= _rating ? Colors.amber : Colors.grey,
        ),
        onPressed: () => _saveRating(i),
      ));
    }
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: stars);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          AspectRatio(
            aspectRatio: _initialized ? _controller.value.aspectRatio : 16 / 9,
            child: _initialized
                ? VideoPlayer(_controller)
                : Container(
                    color: Colors.black,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
          ),
          VideoProgressIndicator(_controller, allowScrubbing: true),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: _buildRatingRow(),
          ),
          Text('تقييمك: ${_rating == 0 ? 'لم تقم بالتقييم' : '$_rating/6'}'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(_controller.value.isPlaying ? Icons.pause : Icons.play_arrow),
        onPressed: () {
          setState(() {
            _controller.value.isPlaying ? _controller.pause() : _controller.play();
          });
        },
      ),
    );
  }
}
