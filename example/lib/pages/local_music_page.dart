import 'dart:io';
import 'package:audio_service/audio_service.dart';
import 'package:audio_service_example/models/settings_provider.dart';
import 'package:audio_service_example/pages/playlist_page.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import '../components/secondary_navigation_bar2.dart';
import '../models/audiohandler_provider.dart';
import '../models/insert_to_local_playlist.dart';
import 'package:path/path.dart' as p;


class LocalMusicPage extends StatefulWidget {
  final List<File> musicpath ;
  final String local_directory;
  LocalMusicPage({
    required this.local_directory,
    required this.musicpath,
    super.key
  });

  @override
  State<LocalMusicPage> createState() => _LocalMusicPageState();
}

class _LocalMusicPageState extends State<LocalMusicPage> {
  @override
  Widget build(BuildContext context) {
    // List file =[];
    print(widget.musicpath);

    String sdir = widget.local_directory;
    return Consumer2<AudiohandlerProvider,SettingsProvider>(
        builder: (context, _audioHandler,_settings, child) {
      return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          title: const Text("LOCAL MUSIC FOLDER"),
          centerTitle: true,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            if(widget.musicpath.length == 0) ...[
            Container(
              decoration: BoxDecoration(
                border: Border.symmetric(horizontal: BorderSide(color: Theme.of(context).colorScheme.secondary,width: 5), ),
              ),
              padding: EdgeInsets.all(16) ,
              margin: EdgeInsets.all(25),
              height: 100,

              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Looks like there is no music in this folder. Go to Settings and Change it!",
                    style: TextStyle(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            ]
            else ...[
              Container(
                decoration: BoxDecoration(
                  border: Border.symmetric(horizontal: BorderSide(color: Theme.of(context).colorScheme.secondary,width: 5), ),
                ),
                padding: EdgeInsets.all(16) ,
                margin: EdgeInsets.fromLTRB(25, 10, 25, 10),
                height: 70,

                child: Row(

                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Add all to the playlist",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    FloatingActionButton(
                      backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                      onPressed: () async {
                        var local_playlist_description =  await Hive.openBox('local_playlist_description');
                        List<MediaItem> songs =[];
                        if (local_playlist_description.keys.isNotEmpty) {
                          local_playlist_description.clear();
                        }

                        for (var i=0; i<widget.musicpath.length; i++){
                          songs.add(await InsertLocalPlaylist(widget.musicpath[i], sdir,_settings.player_image));
                        }

                        _audioHandler.audioHandler.updateQueue(songs);

                        Navigator.pop(context);

                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => PlaylistPage()),
                        );

                      },
                      child: Icon(Icons.play_arrow),
                    ),
                  ],
                ),
              ),


              Expanded(
                child: ListView.builder(
                    itemCount: widget.musicpath.length,
                    // key: UniqueKey(),
                    itemBuilder: (BuildContext context, int index) {
                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.symmetric(horizontal: BorderSide(color: Theme.of(context).colorScheme.secondary,width: 5), ),

                          ),
                          child: ListTile(
                              title: Text(widget.musicpath[index].path.replaceAll(sdir, '')),
                              leading: Image.file(
                                  File.fromUri(Uri.parse( sdir + p.basenameWithoutExtension(widget.musicpath[index].path) + ".jpg")),
                                  errorBuilder:
                                      (context, error, stackTrace) {
                                    return Icon(Icons.music_note);
                                  }),
                              trailing: IconButton(onPressed: () async {
                                MediaItem song =  await InsertLocalPlaylist(widget.musicpath[index], sdir,_settings.player_image);
                                _audioHandler.audioHandler.addQueueItem(song);
                                widget.musicpath.removeAt(index);
                                setState(() {});
                                // Navigator.pop(context);
                                // Navigator.push(
                                //   context,
                                //   MaterialPageRoute(builder: (context) => MainScreen()),
                                // );
                              }, icon: Icon(Icons.add)),
                          ),
                        ),
                      );
                    }),
              )

            ],




          ],
        ),
        bottomNavigationBar: MyNavBar2(),
      );
    });
  }
}
