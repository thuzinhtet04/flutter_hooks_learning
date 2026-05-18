import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

extension CompactMap<T> on Iterable<T?> {
  //Add Extension type on Iterable
  Iterable<R> compactMap<R>([
    R? Function(T?)? transform,
  ]) => // return type and accept callback function
  map(transform ?? (e) => e)
      .where((e) => e != null)
      .cast<
        R
      >(); //default function and filter not null and make overwrite to trust the result
}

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

class CountDown extends ValueNotifier<int> {
  late StreamSubscription sub;
  CountDown({required int from}) : super(from) {
    sub = Stream.periodic(
      Duration(seconds: 1),
      (val) => from - val,
    ).takeWhile((val) => val >= 0).listen((value) => this.value = value);
  }
  @override
  void dispose() {
    sub.cancel();
    // TODO: implement dispose
    super.dispose();
  }
}

class HomePage extends HookWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final countDown = useMemoized(() => CountDown(from: 10));
    final notifier = useListenable(countDown);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hello'),
        backgroundColor: Colors.blue,
        centerTitle: true,
      ),
      body: Column(children: [Text(notifier.value.toString())]),
    );
  }
}
