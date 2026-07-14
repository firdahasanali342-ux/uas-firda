// Video controller untuk Web (Edge/Chrome).
// Di web, XFile.path berupa blob URL, jadi dipakai networkUrl.
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

VideoPlayerController buatVideoController(XFile file) =>
    VideoPlayerController.networkUrl(Uri.parse(file.path));
