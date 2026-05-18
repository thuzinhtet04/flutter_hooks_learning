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

final url =
    'https://fastly.picsum.photos/id/1062/200/300.jpg?hmac=e6D9R3lyQ0AtilxM2LGviSrodxvroxcpCRm2FdfNwZg';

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

class HomePage extends HookWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final future = useMemoized(() {
      //get future data and store
      return NetworkAssetBundle(Uri.parse(url))
          .load(url)
          .then((data) => data.buffer.asUint8List())
          .then((data) => Image.memory(data));
    });

    final snapShot = useFuture(future); //resolve future that memorized

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hello'),
        backgroundColor: Colors.blue,
        centerTitle: true,
      ),
      body: Column(children: [snapShot.data!].compactMap<Image>().toList()),
    );
  }
}
