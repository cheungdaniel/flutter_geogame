import 'package:video_player/video_player.dart';

VideoPlayerController mediaControllerFor(String path) {
  return VideoPlayerController.networkUrl(Uri.parse(path));
}
