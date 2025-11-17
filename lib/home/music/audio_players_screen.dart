import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';

class AudioPlayerScreen extends StatefulWidget {
  final String title;
  final String imageUrl;
  final String audioUrl;

  const AudioPlayerScreen({
    required this.title,
    required this.imageUrl,
    required this.audioUrl,
    super.key,
  });

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen>
    with SingleTickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool isPlaying = false;
  bool isLoading = false;

  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  late AnimationController _iconController;

  @override
  void initState() {
    super.initState();
    _setupAudioPlayer();
    _iconController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );
  }

  void _setupAudioPlayer() {
    _audioPlayer.onDurationChanged.listen((Duration d) {
      setState(() => _duration = d);
    });

    _audioPlayer.onPositionChanged.listen((Duration p) {
      setState(() => _position = p);
    });

    _audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
      if (state == PlayerState.playing) {
        setState(() {
          isLoading = false;
        });
      }
    });

    _audioPlayer.onPlayerComplete.listen((event) {
      setState(() {
        isPlaying = false;
        _position = Duration.zero;
        _iconController.reverse();
      });
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _iconController.dispose();
    super.dispose();
  }

  Future<void> togglePlayPause() async {
    if (isLoading) return;

    if (isPlaying) {
      await _audioPlayer.pause();
      _iconController.reverse();
      setState(() => isPlaying = false);
    } else {
      setState(() {
        isLoading = true;
        isPlaying = true;
      });

      await _audioPlayer.play(UrlSource(widget.audioUrl));
      _iconController.forward();
    }
  }


  String formatDuration(Duration d) {
    return d.toString().split('.').first.padLeft(8, "0");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          CachedNetworkImage(
            imageUrl: widget.imageUrl,
            fit: BoxFit.cover,
            height: double.infinity,
            width: double.infinity,
          ),
          Positioned(
            top: 40,
            right: 20,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: Icon(Icons.close, color: Colors.white),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 40.0, left: 24, right: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      shadows: [Shadow(blurRadius: 4, color: Colors.black)],
                    ),
                  ),
                  SizedBox(height: 20),

                  // Progress bar
                  Slider(
                    value: _position.inSeconds.toDouble(),
                    min: 0,
                    max: _duration.inSeconds.toDouble().clamp(1, double.infinity),
                    onChanged: (value) async {
                      final newPosition = Duration(seconds: value.toInt());
                      await _audioPlayer.seek(newPosition);
                    },
                    activeColor: Colors.white,
                    inactiveColor: Colors.white38,
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(formatDuration(_position),
                          style: TextStyle(color: Colors.white70, fontSize: 12)),
                      Text(formatDuration(_duration),
                          style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),

                  SizedBox(height: 30),

                  // Play / Loading Button
                  GestureDetector(
                    onTap: togglePlayPause,
                    child: CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.black54,
                      child: isLoading
                          ? SizedBox(
                        height: 25,
                        width: 25,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : AnimatedIcon(
                        icon: AnimatedIcons.play_pause,
                        progress: _iconController,
                        color: Colors.white,
                        size: 35,
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

