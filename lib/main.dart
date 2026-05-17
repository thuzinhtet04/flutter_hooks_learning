import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/legacy.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class CounterNotifier extends StateNotifier<int?> {
  CounterNotifier() : super(null);
  void increment() {
    state = state == null ? 1 : (state as int) + 1;
  }
}

final counterProvider = StateNotifierProvider<CounterNotifier, int?>(
  (ref) => CounterNotifier(),
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      themeMode: ThemeMode.dark,
      debugShowCheckedModeBanner: false,
      title: '',
      home: const HomePage(),
    );
  }
}

class HomePage extends ConsumerWidget {
  const HomePage({super.key});  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('')),
      body: Column(
        children: [
          TextButton(
            onPressed: () {
              ref.read(counterProvider.notifier).increment();
            },
            child: Text("Add"),
          ),
          Center(
            child: Consumer(
              builder: (context, ref, child) {
                final counter = ref.watch(counterProvider);
                return Text((counter ?? 0).toString());
              },
            ),
          ),
        ],
      ),
    );
  }
}
