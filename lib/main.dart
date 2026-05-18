import 'dart:async';
import 'dart:math';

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

extension Normalize on num {
  num normalized(
    num rangeMin,
    num rangeMax, [
    num normalizedRangeMin = 0.0,
    num normalizedRangeMax = 1.0,
  ]) {
    return (normalizedRangeMax - normalizedRangeMin) *
            ((this - rangeMin) / (rangeMax - rangeMin)) +
        normalizedRangeMin;
  }
}

final url =
    'https://fastly.picsum.photos/id/237/200/300.jpg?hmac=TmmQSbShHz9CdQm0NkEjx1Dyh_Y984R9LpNrpvH2D_U';
final imageHeight = 300.0;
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
    final opacity = useAnimationController(
      duration: const Duration(seconds: 1),
      initialValue: 1.0,
      upperBound: 1.0,
      lowerBound: 0.0,
    );
    final size = useAnimationController(
      duration: const Duration(seconds: 1),
      initialValue: 1.0,
      upperBound: 1.0,
      lowerBound: 0.0,
    );
    final controller = useScrollController();
    useEffect(() {
      controller.addListener(() {
        print('${controller.offset} - offset');
        final newOpacity = max(imageHeight - controller.offset, 0.0); //calculate the imageHight is lower than scroll , not lower image is not visible
        print('$newOpacity - newOppo');
        final normalized = newOpacity.normalized(0.0, imageHeight).toDouble(); //normalize the current stage with imageHeight, how much percent is hide by scroll
        opacity.value = normalized; //update for animation
        size.value = normalized;
      });

      return null;
    }, [controller]);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hello'),
        backgroundColor: Colors.blue,
        centerTitle: true,
      ),
      body: Column(
        children: [
          SizeTransition( 
            sizeFactor: size,
            axis: Axis.vertical,
            axisAlignment: -1.0,
            child: FadeTransition(
              opacity: opacity,
              child: Image.network(url, height: imageHeight, fit: BoxFit.cover),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: controller,
              itemCount: 100,
              itemBuilder: (context, index) {
                return ListTile(title: Text('Person - ${index + 1}'));
              },
            ),
          ),
        ],
      ),
    );
  }
}
