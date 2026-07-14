// Video controller untuk HP / emulator / desktop (punya dart:io).
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

VideoPlayerController buatVideoController(XFile file) =>
    VideoPlayerController.file(File(file.path));
