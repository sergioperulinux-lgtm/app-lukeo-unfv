import 'failure.dart';

class ErrorHandler {
  static Failure map(Object error) => const Failure(title: 'Algo salió mal', message: 'No pudimos completar la acción. Inténtalo nuevamente.');
}
