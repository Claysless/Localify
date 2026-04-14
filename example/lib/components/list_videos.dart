import 'package:audio_service_example/components/dialog_mp3_mp4.dart';
import 'package:audio_service_example/models/audiohandler_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

class ListVideos extends StatefulWidget {
  final Video obj;
  const ListVideos({required this.obj, super.key});

  @override
  State<ListVideos> createState() => _ListVideosState();
}

class _ListVideosState extends State<ListVideos> {
  @override
  Widget build(BuildContext context) {
    return Consumer<AudiohandlerProvider>(builder: (context, _audioHandler, child) {
      return listItem(widget.obj, _audioHandler);
    },);
  }

  Widget listItem(Video obj, AudiohandlerProvider _audioHandler) {
    return InkWell(
      onTap: () async {
      // late MediaItem song;
      //
      // try {
      //   await getDownloadUrl(obj.id.toString()).then((value) {
      //     song = value;
      //   });
      //   _audioHandler.tempSong = song;
      //   // _audioHandler.audioHandler.playMediaItem(song);
      // }
      // catch(e){
      //   print(e);
      // }

      },
      child: Card(
        // color: Theme.of(context).colorScheme.secondary,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          // mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Image.network(
              // scale: 0.7,
              obj.thumbnails.maxResUrl,
              width: 150.0,
            ),
            Text(
              obj.title,
              overflow: TextOverflow.fade,
              maxLines: 2,
              // softWrap: false,
              style: TextStyle(fontSize: 13.0),
            ),
            Text(
              obj.author,
              overflow: TextOverflow.fade,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10.0),
            ),
            IconButton(onPressed: () {
                dialog_mp3_mp4(context, obj.id.toString());
            }, icon: Icon(Icons.add)),
          ],
        ),
      ),
    );
  }
}
