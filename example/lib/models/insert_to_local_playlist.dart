import 'dart:io';
import 'package:audio_duration/audio_duration.dart';
import 'package:audio_service/audio_service.dart';
import 'package:audio_service_example/models/parse_duration.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart' as p;

String duration = "3:123";
String artwork = "https://cdn.7tv.app/emote/01FF3R5C30000FF5VVCKV49G6J/4x.png";

Future<MediaItem> InsertLocalPlaylist( File musicpath, String sdir, String? player_image) async {


  var durationInMilliSeconds = await AudioDuration.getAudioDuration(musicpath.path);
  if(durationInMilliSeconds == null){
    
  }
  else{
    duration = Duration(milliseconds: durationInMilliSeconds).toString();
  }

  // Supported image extensions
  const List<String> imageExtensions = ['.jpg', '.jpeg', '.png', '.gif'];


  String img = p.basenameWithoutExtension(musicpath.path);
  String sdir_music_name = sdir +  img;
  String? thumbnail;

  for (final ext in imageExtensions) {
    final String imagePath = '$sdir_music_name$ext';
    final File file = File(imagePath);

    if (await file.exists()) {
      thumbnail = imagePath;
    }
  }

  // thumbnail =  sdir_music_name + ".jpg";

  if (thumbnail == null){
    if (player_image != "none"){
      thumbnail = player_image;
    }
    else {
      thumbnail = "";
    }
  }

  print(thumbnail);
  print("\n");
  print("\n");
  print("\n");
  print("\n");

  MediaItem song = MediaItem(
      id: musicpath.path,
      title: musicpath.path.replaceAll(sdir, ''),
      artist: "Artist",
      duration: parseDuration(duration),
      album: musicpath.path,
      artUri: Uri.parse("file://"+thumbnail!));

//NEW VERSION

  var local_playlist_description =
      await Hive.openBox('local_playlist_description');
  List description = [
    musicpath.path.replaceAll(sdir, ''),
    "Artist",
    duration,
    "file://"+thumbnail,
    musicpath.path
  ];

  local_playlist_description.put(musicpath.path, description);



  return song;
}
