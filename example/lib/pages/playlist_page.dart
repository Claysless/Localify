import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:audio_service_example/models/audiohandler_provider.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';

import '../components/secondary_navigation_bar2.dart';
import '../models/audiohandler_queue_state.dart';


late List<MediaItem> queue;

class PlaylistPage extends StatefulWidget {
  const PlaylistPage({super.key});

  @override
  State<PlaylistPage> createState() => _PlaylistPageState();
}

class _PlaylistPageState extends State<PlaylistPage> {
  @override
  Widget build(BuildContext context) {
    return Consumer<AudiohandlerProvider>(builder: (context, _audioHandler, child) {

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text("PLAYLIST"),
        centerTitle: true,
      ),
      body: SizedBox(
        // height: 240.0,
        child: StreamBuilder<QueueState>(
          stream: _audioHandler.audioHandler.queueState,
          builder: (context, snapshot) {
            final queueState = snapshot.data ?? QueueState.empty;
            queue = queueState.queue;
            return SingleChildScrollView(
              // controller: _scrollController,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  for (var i = 0; i < queue.length; i++) ...[
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                        decoration: BoxDecoration(
                         border: Border.symmetric(horizontal: BorderSide(color: i == queueState.queueIndex? Colors.green :Theme.of(context).colorScheme.secondary  ,width: 5)),
                        ),
                          child: ListTile(
                              title: Text(queue[i].title.replaceAll('.mp3', '')),
                              subtitle: Text(queue[i].artist!),
                              leading: Image.file(File.fromUri(queue[i].artUri!), errorBuilder:
                                  (context, error, stackTrace) {
                                return Icon(Icons.music_note);
                              }),
                              trailing: Container(
                                decoration: BoxDecoration(
                                    border: Border.symmetric(vertical: BorderSide( color: Theme.of(context).colorScheme.secondary,width: 5))),
                                child: IconButton(
                                  onPressed: () async {
                                    if (await File(queue[i].id).exists()) {
                                      var local_playlist_description =
                                      await Hive.openBox(
                                          'local_playlist_description');

                                      _audioHandler.audioHandler
                                          .removeQueueItemAt(i);
                                      local_playlist_description
                                          .delete(queue[i].album);
                                    }
                                  },
                                  icon: Icon(Icons.delete),
                                ),
                              ),
                              onTap: () {
                                _audioHandler.audioHandler
                                    .skipToQueueItem(i);
                              }),

                      ),
                    ),
                  ]
                  // ]
                ],
              ),
            );
          },
        ),
      ),
        bottomNavigationBar: const MyNavBar2(),
    );
    },);
  }
}
