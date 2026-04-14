import 'dart:io';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';    
import 'package:path/path.dart' as path;
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import 'package:http/http.dart' as http;

Future<void> getDownloadUrlOffline(String videoId,String folder) async {
    var youtube = YoutubeExplode();
    var video = await youtube.videos.get(videoId);
    var thumbnail = video.thumbnails.maxResUrl;
    var songname = video.title;
    var author = video.author;
    var duration = video.duration;
    var location = folder;

    // // Get the stream manifest for the video
    // var streamManifest =
    //     await youtube.videos.streamsClient.getManifest(videoId);

    final streamManifest = await youtube.videos.streamsClient.getManifest(videoId, ytClients: [YoutubeApiClient.androidVr]);


// Get the audio-only streams from the manifest
    var audioOnlyStreams = streamManifest.audioOnly;

// Get the highest quality audio-only stream
    var audioStream = audioOnlyStreams.withHighestBitrate();

    songname = songname.replaceAll("/","");
    songname = songname.replaceAll(".","");
    songname = songname.replaceAll("|","");
    songname = songname.replaceAll('"',"");
    songname = songname.replaceAll("'","");

    var filePath =
        path.join(location, '${songname}.${audioStream.container.name}');

    // Open the file to write.
    var file = File(filePath);
    var fileStream = file.openWrite();



    // Pipe all the content of the stream into our file.
    await youtube.videos.streamsClient.get(audioStream).pipe(fileStream);

    // Close the file.
    await fileStream.flush();
    await fileStream.close();


    // Convert webm or mp4 format to mp3
    print("starting convertion");
    String arguments = "";
    String outputfile = filePath.replaceAll('.webm', '.mp3');
    print(outputfile);
    if (filePath.endsWith('.mp4')) {
      // arguments = ["-i", filePath,"-codec:a libmp3lame -qscale:a 2", filePath.replaceAll('.mp4', '.mp3')];
      arguments = "-i $filePath -codec:a libmp3lame -qscale:a 2 '$outputfile'";
    } else if (filePath.endsWith('.webm')) {
      // arguments = ["-i", filePath, "-codec:a",outputfile];
      arguments = "-i '$filePath' -codec:a libmp3lame -qscale:a 2 '$outputfile'";
    } else if (filePath.endsWith('.mp3')) {
      print('Already .mp3');

    } else {
      print('Unknown format to convert.');

    }

    await FFmpegKit.executeAsync(arguments).then((session) async {
    print(await session.getOutput());

    print(await session.getFailStackTrace());

    final logs = await session.getLogs();
    for (var log in logs){

    print(log.getMessage());
    }

    });

    //delete webm format
    if (filePath.endsWith('.webm') || filePath.endsWith('.mp4')) {
      file.delete();
    }

    var response = await http.get(Uri.parse(thumbnail));
    File thumbnail_file = new File(path.join(folder, '${songname}.jpg'));
    await thumbnail_file.writeAsBytes(response.bodyBytes);

    if (await File.fromUri(Uri.parse(outputfile)).exists()){

    }
    else{
      getDownloadUrlOffline(videoId,folder);
    }




}
