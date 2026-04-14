import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rxdart/rxdart.dart';


import '../components/main_navigation_bar.dart';
import '../components/my_drawer.dart';
import '../models/common.dart';
import '../components/control_buttons.dart';
import '../models/audiohandler_provider.dart';
import '../models/audiohandler_queue_state.dart';

/// The main screen.
class MainScreen extends StatelessWidget {
  const MainScreen({super.key});



  @override
  Widget build(BuildContext context) {
    return Consumer<AudiohandlerProvider>(builder: (context, _audioHandler, child) {

      _audioHandler.audioHandler.mediaItem.listen(
            (event) {
          _audioHandler.update_last_song_played();

          // if(_audioHandler.tempSong.)
          print(_audioHandler.audioHandler.mediaItem.value?.id);

          // if (_audioHandler.related_videos) {
          //   _audioHandler
          //       .getrelatedVideos(_audioHandler.last_played_song.album)
          //       .then((value) {
          //     videos = value;
          //   });
          // }
        },
      );

      return Scaffold(
        appBar: AppBar(
          title: const Text("Localify"),
          centerTitle: true,
        ),
        drawer: MyDrawer(),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // MediaItem display
              Expanded(
                child: StreamBuilder<MediaItem?>(
                  stream: _audioHandler.audioHandler.mediaItem,
                  builder: (context, snapshot) {
                    final mediaItem = snapshot.data;
                    if (mediaItem == null) return const SizedBox();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (mediaItem.artUri != null)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Center(
                                child: Image.file(File.fromUri(mediaItem.artUri!), errorBuilder:
                                    (context, error, stackTrace) {
                                  return Icon(Icons.music_note);
                                }),

                              ),
                            ),
                          ),
                        Text(mediaItem.title.replaceAll('.mp3', ''),style: Theme.of(context).textTheme.titleLarge),
                      ],
                    );
                  },
                ),
              ),
              // Playback controls
              // ControlButtons(_audioHandler.audioHandler),
              // A seek bar.
              StreamBuilder<PositionData>(
                stream: _audioHandler.positionDataStream,
                builder: (context, snapshot) {
                  final positionData = snapshot.data ??
                      PositionData(
                          Duration.zero, Duration.zero, Duration.zero);
                  return SeekBar(
                    bufferedPosition: positionData.bufferedPosition,
                    duration: positionData.duration,
                    position: positionData.position,
                    onChangeEnd: (newPosition) {
                      _audioHandler.audioHandler.seek(newPosition);
                    },
                  );
                },
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(50, 0, 0, 0),
                    child: StreamBuilder<PositionData>(
                      stream: _audioHandler.positionDataStream,
                      builder: (context, snapshot) {
                        final positionData = snapshot.data ??
                            PositionData(Duration.zero, Duration.zero,
                                Duration.zero);
                        return Text(
                            RegExp(r'((^0*[1-9]\d*:)?\d{2}:\d{2})\.\d+$')
                                .firstMatch(
                                positionData.position.toString())
                                ?.group(1) ??
                                positionData.position.toString(),
                            style: Theme
                                .of(context)
                                .textTheme
                                .bodyMedium);
                      },
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.volume_up),
                    onPressed: () {
                      showSliderDialog(
                        context: context,
                        title: "Adjust volume",
                        divisions: 10,
                        min: 0.0,
                        max: 1.0,
                        value: _audioHandler.audioHandler.volume.value,
                        stream: _audioHandler.audioHandler.volume,
                        onChanged: _audioHandler.audioHandler.setVolume,
                      );
                    },
                  ),
                  StreamBuilder<double>(
                    stream: _audioHandler.audioHandler.speed,
                    builder: (context, snapshot) =>
                        IconButton(
                          icon: Text(
                              "${snapshot.data?.toStringAsFixed(1)}x",
                              style:
                              const TextStyle(fontWeight: FontWeight.bold)),
                          onPressed: () {
                            showSliderDialog(
                              context: context,
                              title: "Adjust speed",
                              divisions: 10,
                              min: 0.5,
                              max: 1.5,
                              value: _audioHandler.audioHandler.speed.value,
                              stream: _audioHandler.audioHandler.speed,
                              onChanged: _audioHandler.audioHandler
                                  .setSpeed,
                            );
                          },
                        ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 0, 50, 0),
                    child: StreamBuilder<PositionData>(
                      stream: _audioHandler.positionDataStream,
                      builder: (context, snapshot) {
                        final positionData = snapshot.data ??
                            PositionData(Duration.zero, Duration.zero,
                                Duration.zero);
                        return Text(
                            RegExp(r'((^0*[1-9]\d*:)?\d{2}:\d{2})\.\d+$')
                                .firstMatch(
                                positionData.duration.toString())
                                ?.group(1) ??
                                positionData.duration.toString(),
                            style: Theme
                                .of(context)
                                .textTheme
                                .bodyMedium);
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20,)
            ],

          ),
        ),
        bottomNavigationBar: MyNavBar(),
      );
    });

  }
}

