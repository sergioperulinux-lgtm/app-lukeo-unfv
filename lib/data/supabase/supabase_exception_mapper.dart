import '../../core/errors/failure.dart';

class SupabaseExceptionMapper {
  static Failure map(Object error) => const Failure(title: 'Error de conexión', message: 'No pudimos conectar con la base de datos.');
}
