import 'package:better_player/better_player.dart';
import 'package:flutter/material.dart';
import 'package:flutter_client/services/upload_video_service.dart';

class VideoPlayerPage extends StatefulWidget {
  static route(Map<String, dynamic> video) =>
      MaterialPageRoute(builder: (context) => VideoPlayerPage(video: video));

  final Map<String, dynamic> video;

  const VideoPlayerPage({super.key, required this.video});

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  late BetterPlayerController betterPlayerController;
  bool _isSwitched = false; // State variable for the switch zz added
  final uploadVideoService = UploadVideoService();

  @override
  void initState() {
    super.initState();
    betterPlayerController = BetterPlayerController(
      BetterPlayerConfiguration(
        aspectRatio: 16 / 9,
        fit: BoxFit.contain,
        autoPlay: true,
        controlsConfiguration: BetterPlayerControlsConfiguration(
          enableFullscreen: true,
          enablePlayPause: true,
          enableProgressBar: true,
          enablePlaybackSpeed: true,
          enableQualities: true,
        ),
      ),
      betterPlayerDataSource: BetterPlayerDataSource.network(
        "https://d3iiasefxo4uf9.cloudfront.net/${widget.video['video_s3_key']}/manifest.mpd",
        videoFormat: BetterPlayerVideoFormat.dash,
      ),
    );
  }

  @override
  void dispose() {
    betterPlayerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _isSwitched = widget.video['is_favorite'] == "true" ? true : false;

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BetterPlayer(controller: betterPlayerController),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              widget.video['title'],
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Text(widget.video['description']),
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Switch(
              value: _isSwitched, // Current value of the switch
              onChanged: (newValue) {
                // Callback when the switch is toggled
                setState(() async {
                  await uploadVideoService.toggleFavorite(
                    video_id: widget.video['video_id'],
                  );
                  _isSwitched = newValue; // Update the state
                });
              },
              activeThumbColor: Colors.green, // Color when the switch is on
              inactiveThumbColor: Colors.grey, // Thumb color when off
              inactiveTrackColor: Colors.blueGrey, // Track color when off
            ),
          ),
        ],
      ),
    );
  }
}
