import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/models/shift_status.dart';
import '../../domain/repositories/shifts_repository.dart';
import '../../domain/repositories/user_repository.dart';

class ShiftsState {
  final bool loading;
  final List<ShiftStatus> shifts;
  final String anexo;
  final String? error;

  const ShiftsState({
    this.loading = true,
    this.shifts = const [],
    this.anexo = 'Ingeniería',
    this.error,
  });
}

class ShiftsController extends StateNotifier<ShiftsState> {
  final ShiftsRepository shiftsRepository;
  final UserRepository userRepository;

  ShiftsController({
    required this.shiftsRepository,
    required this.userRepository,
  }) : super(const ShiftsState());

  Future<void> load() async {
    state = ShiftsState(
      loading: true,
      anexo: state.anexo,
    );

    try {
      final user = await userRepository.getCurrentUser();
      final selectedAnexo = user?.anexo ?? 'Ingeniería';

      final shifts = await shiftsRepository.getShifts(selectedAnexo);

      state = ShiftsState(
        loading: false,
        shifts: shifts,
        anexo: selectedAnexo,
      );
    } on AppException catch (e) {
      state = ShiftsState(
        loading: false,
        anexo: state.anexo,
        error: e.message,
      );
    } catch (_) {
      state = ShiftsState(
        loading: false,
        anexo: state.anexo,
        error: 'No se pudo cargar el estado de turnos.',
      );
    }
  }

  Future<void> refresh() async {
    await load();
  }
}