import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/common.dart';
import '../models/audiohandler_provider.dart';
import '../models/audiohandler_queue_state.dart';
import '../pages/mainpage.dart';
import 'control_buttons.dart';
import 'seekbar.dart' hide SeekBar;

class MyNavBar2 extends StatefulWidget {
  const MyNavBar2({
    super.key,
  });

  @override
  MyNavBar2State createState() => MyNavBar2State();
}

class MyNavBar2State extends State<MyNavBar2> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AudiohandlerProvider>(
        builder: (context, _audioHandler, child) {
      return StreamBuilder<QueueState>(
        stream: _audioHandler.audioHandler.queueState,
        builder: (context, snapshot) {
          final queueState = snapshot.data ?? QueueState.empty;
          final queue = queueState.queue;
          // var currentIndex = queueState.queueIndex;
          // print(queueState.queueIndex);
          // print(queue);

          if (queue.isEmpty) {
            return SafeArea(
              child: Container(
                height: 100,
                color: Theme.of(context).colorScheme.surface,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ControlButtons(_audioHandler.audioHandler)
                  ],
                ),
              ),
            );
          } else {
            return SafeArea(
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary,
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).colorScheme.inversePrimary,
                      blurRadius: 15,
                      offset: const Offset(4, 4),
                    ),
                    BoxShadow(
                      color: Theme.of(context).colorScheme.inversePrimary,
                      blurRadius: 15,
                      offset: const Offset(-4, -4),
                    ),
                  ],
              
                ),
              
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MainScreen(),
                            ),
                          );
                          Navigator.of(context)
                              .popUntil((route) => route.isFirst);
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(left: 15.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Image.file(File.fromUri(queue[queueState.queueIndex!].artUri!),width: 50 , height: 50, errorBuilder:
                                  (context, error, stackTrace) {
                                return Icon(Icons.music_note);
                              }),
              
                              Padding(padding: EdgeInsets.fromLTRB(0, 0, 20, 0)),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(0, 0, 0, 10),
                                    child: Text(
                                      queue[queueState.queueIndex!].title.replaceAll('.mp3', ''),
                                      overflow: TextOverflow.fade,
                                      maxLines: 1,
                                      softWrap: false,
                                    ),
                                  ),
                                  Text(
                                    queue[queueState.queueIndex!].artist!,
                                    overflow: TextOverflow.fade,
                                    maxLines: 1,
                                    softWrap: false,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      //Seek bar.
                      StreamBuilder<PositionData>(
                        stream: _audioHandler.positionDataStream,
                        builder: (context, snapshot) {
                          final positionData = snapshot.data ??
                              PositionData(Duration.zero, Duration.zero,
                                  Duration.zero);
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
                        // crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          StreamBuilder<PositionData>(
                            stream: _audioHandler.positionDataStream,
                            builder: (context, snapshot) {
                              final positionData = snapshot.data ??
                                  PositionData(Duration.zero, Duration.zero,
                                      Duration.zero);
                              return Padding(
                                padding: const EdgeInsets.only(left:  15.0),
                                child: Text(
                                    RegExp(r'((^0*[1-9]\d*:)?\d{2}:\d{2})\.\d+$')
                                        .firstMatch(positionData.position.toString())
                                        ?.group(1) ??
                                        positionData.position.toString(),
                                    style: Theme.of(context).textTheme.bodyMedium),
                              );
                            },
                          ),
              
              
                          StreamBuilder<PositionData>(
                            stream: _audioHandler.positionDataStream,
                            builder: (context, snapshot) {
                              final positionData = snapshot.data ??
                                  PositionData(Duration.zero, Duration.zero,
                                      Duration.zero);
                              return Padding(
                                padding: const EdgeInsets.only(right: 25.0),
                                child: Text(
                                    RegExp(r'((^0*[1-9]\d*:)?\d{2}:\d{2})\.\d+$')
                                        .firstMatch(positionData.duration.toString())
                                        ?.group(1) ??
                                        positionData.duration.toString(),
                                    style: Theme.of(context).textTheme.bodyMedium),
                              );
                            },
                          ),
                        ],
                      ),
              
                      Padding(
                        padding: const EdgeInsets.only(right:10.0),
                        child: ControlButtons(_audioHandler.audioHandler),
                      )
                    ],
                  ),
                ),
              ),
            );
          }

        },

      );

    });
  }
}
