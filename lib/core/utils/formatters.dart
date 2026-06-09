class Formatters {
  static String hideDni(String dni) => dni.length == 8 ? '****${dni.substring(4)}' : '********';
}
