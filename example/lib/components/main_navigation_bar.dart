
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/audiohandler_provider.dart';
import '../models/audiohandler_queue_state.dart';
import 'control_buttons.dart';


class MyNavBar extends StatefulWidget {
  const MyNavBar({
    super.key,
  });

  @override
  MyNavBarState createState() => MyNavBarState();
}

class MyNavBarState extends State<MyNavBar> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    return Consumer<AudiohandlerProvider>(
        builder: (context, _audioHandler, child) {
    return   StreamBuilder<QueueState>(
          stream: _audioHandler.audioHandler.queueState,
          builder: (context, snapshot) {
            final queueState = snapshot.data ?? QueueState.empty;
            final queue = queueState.queue;
            var currentIndex = queueState.queueIndex;
            // print(queueState.queueIndex);
            // print(queue);

              return SafeArea(
                child: Container(
                  height: 100,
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
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                       ControlButtons(_audioHandler.audioHandler)
                      ],
                    ),
                  ),
                ),
              );



          },
        );

    }
    );
  }
}
