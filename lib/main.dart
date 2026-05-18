import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final url =
    'https://fastly.picsum.photos/id/237/200/300.jpg?hmac=TmmQSbShHz9CdQm0NkEjx1Dyh_Y984R9LpNrpvH2D_U';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      themeMode: ThemeMode.dark,

      theme: ThemeData.from(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
      ),
      debugShowCheckedModeBanner: false,
      title: 'TEST',
      home: const HomePage(),
    );
  }
}

@immutable
class State {
  final double rotationDeg;
  final double alpha;

  const State({required this.rotationDeg, required this.alpha});
  const State.zero() : rotationDeg = 0.0, alpha = 1.0;

  State rotateRight() => State(rotationDeg: rotationDeg + 10, alpha: alpha);
  State rotateLeft() => State(rotationDeg: rotationDeg - 10, alpha: alpha);
  State increaseOpacity() =>
      State(rotationDeg: rotationDeg, alpha: min(alpha + 0.1, 1.0));
  State decreaseOpacity() =>
      State(rotationDeg: rotationDeg, alpha: max(alpha - 0.1, 0.0));
}

enum Action { rotateRight, rotateLeft, incrementOpacity, decrementOpacity }

State reducer(State oldState, Action? action) {
  switch (action) {
    case Action.rotateRight:
      return oldState.rotateRight();
    case Action.rotateLeft:
      return oldState.rotateLeft();
    case Action.incrementOpacity:
      return oldState.increaseOpacity();
    case Action.decrementOpacity:
      return oldState.decreaseOpacity();
    case null:
      return oldState;
  }
}

class HomePage extends HookWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = useReducer<State, Action?>(
      reducer,
      initialState: const State.zero(),
      initialAction: null,
    );

    final appState = useAppLifecycleState();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hello'),
        backgroundColor: Colors.blue,
        centerTitle: true,
      ),
      body: Opacity(
        opacity : appState == AppLifecycleState.resumed ? 1.0 : 0.0,
        child: Column(
          children: [
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    store.dispatch(Action.rotateLeft);
                  },
                  child: Text("<-rotate"),
                ),
                TextButton(
                  onPressed: () {
                    store.dispatch(Action.rotateRight);
                  },
                  child: Text("rotate->"),
                ),
                TextButton(
                  onPressed: () {
                    store.dispatch(Action.incrementOpacity);
                  },
                  child: Text("+"),
                ),
                TextButton(
                  onPressed: () {
                    store.dispatch(Action.decrementOpacity);
                  },
                  child: Text("-"),
                ),
              ],
            ),
            Opacity(
              opacity: store.state.alpha,
              child: RotationTransition(
                turns: AlwaysStoppedAnimation(store.state.rotationDeg / 360.0),
                child: Image.network(url),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
