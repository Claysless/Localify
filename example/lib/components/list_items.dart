import 'package:audio_service_example/components/dialog_mp3_mp4.dart';
import 'package:audio_service_example/models/audiohandler_provider.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:youtube_api_client/model/channel/youtube_channel.dart';
import 'package:youtube_api_client/model/playlist/youtube_playlist.dart';
import 'package:youtube_api_client/model/thumbnails/thumbnail_resolution.dart';
import 'package:youtube_api_client/model/video/youtube_video.dart';
import 'package:youtube_api_client/model/youtube_api_result.dart';
import '../models/youtube_api.dart';
import '../pages/search_page.dart';
class ListItems extends StatefulWidget {
  final ApiResult obj;
  const ListItems({required this.obj, super.key});

  @override
  State<ListItems> createState() => _ListItemsState();
}

class _ListItemsState extends State<ListItems> {
  @override
  Widget build(BuildContext context) {
    return Consumer<AudiohandlerProvider>(builder: (context, _audioHandler, child) {
    return listItem(widget.obj, _audioHandler);
    },);
  }

  Widget listItem(ApiResult obj,AudiohandlerProvider _audioHandler) {
    return InkWell(
      onTap: () async {
        if (obj is YoutubeVideo)
        {
          dialog_mp3_mp4(context,obj.id);
        }
        else if (obj is YoutubeChannel) {
          var yt_key = await Hive.openBox('yt_key');
          String key = yt_key.get("key");
          List<ApiResult> Result = [];
          await Getvideos_channel(key, obj.id).then((value) {
            Result = value;
          });

            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SearchPage(
                  videoResult: Result,
                ),
              ),
            );
        } else if (obj is YoutubePlaylist) {
          print("nada xdd");
        }
      },
      child: Card(
        // color: Theme.of(context).colorScheme.secondary,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          // mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            if (obj.snippet != null) ...[
              if (obj.snippet!.thumbnails != null)
                if (obj is YoutubeChannel)
                  Image.network(
                    // scale: 0.7,
                    obj.snippet!.thumbnails![ThumbnailResolution.high]?.url ??
                        '',
                    width: 100.0,
                  )
                else
                  Image.network(
                    // scale: 0.7,
                    obj.snippet!.thumbnails![ThumbnailResolution.high]?.url ??
                        '',
                    width: 180.0,
                  ),
            ],
            if (obj is YoutubeVideo)
              ..._buildVideoElements(obj)
            else if (obj is YoutubeChannel)
              ..._buildChannelElements(obj)
            else if (obj is YoutubePlaylist)
              ..._buildPlaylistElements(obj)
          ],
        ),
      ),
    );
  }

  List<Widget> _buildVideoElements(YoutubeVideo obj) => [
        if (obj.snippet != null) ...[
          Text(
            obj.snippet!.title ?? '',
            overflow: TextOverflow.fade,
            maxLines: 2,
            // softWrap: false,
            style: TextStyle(fontSize: 13.0),
          ),
          Text(
            obj.snippet!.channelTitle ?? '',
            overflow: TextOverflow.fade,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10.0),
          ),

        ],
      ];

  List<Widget> _buildChannelElements(YoutubeChannel obj) => [
        if (obj.snippet != null) ...[
          Text(
            obj.snippet!.title ?? '',
            style: TextStyle(fontSize: 15.0),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 8.0,
            ),
            child: Text(
              "${obj.snippet!.description}",
              overflow: TextOverflow.fade,
              style: TextStyle(fontSize: 10.0),
            ),
          ),
          // Column(
          //   mainAxisAlignment: MainAxisAlignment.end,
          //   crossAxisAlignment: CrossAxisAlignment.end,
          //   children: [
          //     IconButton(
          //         onPressed: () async {
          //           var channel = await Hive.openBox('mp4_channels');
          //           channel.put(obj.id, [
          //             obj.snippet!.thumbnails![ThumbnailResolution.high]?.url
          //                 .toString(),
          //             obj.snippet!.title.toString(),
          //             obj.snippet!.description.toString()
          //           ]);
          //           print(channel.keys);
          //           await showDialog<void>(
          //             context: context,
          //             builder: (BuildContext context) {
          //               return AlertDialog(
          //                 title: const Text('Thanks!'),
          //                 content: Text(
          //                     'You added "${obj.snippet!.title.toString()}" to your list! '),
          //                 actions: <Widget>[
          //                   TextButton(
          //                     onPressed: () {
          //                       // Navigator.pop(context);
          //                       Navigator.pop(context);
          //                     },
          //                     child: const Text('OK'),
          //                   ),
          //                 ],
          //               );
          //             },
          //           );
          //         },
          //         icon: Icon(Icons.add))
          //   ],
          // )
        ],
      ];

  List<Widget> _buildPlaylistElements(YoutubePlaylist obj) => [
        if (obj.snippet != null) ...[
          Text(
            obj.snippet!.title ?? '',
            style: TextStyle(fontSize: 18.0),
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 3.0),
            child: Text(
              obj.snippet!.channelTitle ?? '',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Text("publishedAt: ${obj.snippet!.publishedAt}"),
        ],
      ];
}
