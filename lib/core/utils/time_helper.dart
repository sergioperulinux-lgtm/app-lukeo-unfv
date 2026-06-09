class TimeHelper {
  static String two(int value) => value.toString().padLeft(2, '0');
  static String duration(Duration d) => '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
}
