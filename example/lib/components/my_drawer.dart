import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:permission_handler/permission_handler.dart';

import '../pages/local_music_page.dart';
import '../pages/playlist_page.dart';
import '../pages/search_page.dart';
import '../pages/settings_page.dart';

class MyDrawer extends StatelessWidget {
  const MyDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          DrawerHeader(child: Center(
            child: IconButton(onPressed: () async {

            // var val = await Connectivity().checkConnectivity();
            // if (val[0] != ConnectivityResult.none) {
            //   Navigator.pop(context);
            //
            //   Navigator.push(
            //     context,
            //     MaterialPageRoute(
            //       builder: (context) =>  MPfour(),
            //     ),
            //   );
            // }
            // else{
            //   showDialog<void>(
            //     context: context,
            //     builder: (BuildContext context) {
            //       return AlertDialog(
            //         title: Text(
            //             "Online connection required!."),
            //         actions: <Widget>[
            //           TextButton(
            //             style: TextButton.styleFrom(
            //               textStyle: Theme.of(context)
            //                   .textTheme
            //                   .labelLarge,
            //               foregroundColor: Theme.of(context)
            //                   .colorScheme
            //                   .inversePrimary,
            //             ),
            //             child: const Text('OK'),
            //             onPressed: () async {
            //               Navigator.pop(context);
            //             },
            //           ),
            //         ],
            //       );
            //     },
            //   );
            // }

            }, icon: Icon(Icons.music_note,size: 50,)),
          )),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: Theme.of(context).colorScheme.secondary,width: 5))),
              child: ListTile(
                  title: const Text("PLAYLIST"),
                  leading: const Icon(Icons.playlist_play),
                  onTap: () {

                    Navigator.pop(context);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PlaylistPage(),
                      ),
                    );
                  }),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: Theme.of(context).colorScheme.secondary,width: 5))),
              child: ListTile(
                  title: const Text("LOCAL MUSIC FOLDER"),
                  leading: const Icon(Icons.playlist_remove),
                  onTap: () async {
                    List<File> musicpath = [];
                    var settings = await Hive.openBox('settings');
                    String? local_directory  = settings.get("local_folder");
                    if(local_directory != null) {
                      local_directory = local_directory + "/";
                      if (await Permission.manageExternalStorage
                          .request()
                          .isGranted) {
                        // Either the permission was already granted before or the user just granted it.
                        Directory dir = Directory(
                            local_directory);
                        Stream<File> search(Directory dir) {
                          return dir
                              .list(recursive: true)
                              .where((entity) =>
                          entity is File && entity.path.endsWith(".mp3"))
                              .cast<File>();
                        }
                        await search(dir).forEach((file) => musicpath.add(file));
                      }
                    }

                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LocalMusicPage(musicpath: musicpath,local_directory: local_directory ?? "",),
                      ),
                    );
                  }),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: Theme.of(context).colorScheme.secondary,width: 5))),
              child: ListTile(
                  title: const Text("SETTINGS"),
                  leading: const Icon(Icons.settings),
                  onTap: () async {
                    // var settings = await Hive.openBox('settings');
                    // String? local_directory  = settings.get("local_folder");

                    Navigator.pop(context);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SettingsPage(),
                      ),
                    );
                  }),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: Theme.of(context).colorScheme.secondary,width: 5))),
              child: ListTile(
                title: const Text("SEARCH"),
                leading: const Icon(Icons.search),
                onTap: () async {
                  // YoutubeDataApi youtubeDataApi = YoutubeDataApi();
                  // List<Video> trendingMusicVideos = await youtubeDataApi.fetchTrendingMusic();

                  Navigator.pop(context);
                  // Navigator.of(context).popUntil((route) => route.isFirst);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SearchPage(videoResult: [],),
                    ),
                  );

                },
              ),
            ),
          ),
          // Padding(
          //   padding: const EdgeInsets.all(8.0),
          //   child: Container(
          //     decoration: BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: Theme.of(context).colorScheme.secondary,width: 5))),
          //     child: ListTile(
          //         title: const Text("MP4"),
          //         leading: const Icon(Icons.playlist_play),
          //         onTap: () {
          //
          //           Navigator.pop(context);
          //
          //           Navigator.push(
          //             context,
          //             MaterialPageRoute(
          //               builder: (context) => MPfour(),
          //             ),
          //           );
          //         }),
          //   ),
          // ),
        ],
      ),
    );
  }
}
