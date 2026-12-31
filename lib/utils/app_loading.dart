const shimmerMinDuration = Duration(milliseconds: 300);

Future<void> shimmerMinDelay() => Future<void>.delayed(shimmerMinDuration);

Future<T> withMinLoading<T>(Future<T> Function() task) async {
  final minimum = shimmerMinDelay();
  try {
    return await task();
  } finally {
    await minimum;
  }
}
