import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_providers.dart';
import '../../core/constants/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/lukeo_back_button.dart';
import '../../core/widgets/lukeo_gradient_button.dart';
import '../../core/widgets/lukeo_input.dart';

class StudentDataScreen extends ConsumerStatefulWidget {
  const StudentDataScreen({super.key});

  @override
  ConsumerState<StudentDataScreen> createState() => _StudentDataScreenState();
}

class _StudentDataScreenState extends ConsumerState<StudentDataScreen> {
  final formKey = GlobalKey<FormState>();
  final code = TextEditingController();
  final dni = TextEditingController();

  String? career;

  final List<String> careers = const [
    'Arquitectura',
    'Ingeniería Civil',
    'Ingeniería Industrial',
    'Ingeniería de Sistemas',
    'Ingeniería Agroindustrial',
    'Ingeniería de Transportes',
    'Ingeniería en Acuicultura',
    'Ingeniería Alimentaria',
    'Ingeniería Pesquera',
    'Ingeniería en Ecoturismo',
    'Ingeniería Ambiental',
    'Ingeniería Geográfica',
    'Ingeniería Electrónica',
    'Ingeniería Informática',
    'Ingeniería Mecatrónica',
    'Ingeniería de Telecomunicaciones',
    'Economía',
    'Matemática',
    'Biología',
    'Química',
    'Física',
    'Estadística',
    'Derecho',
    'Ciencia Política',
    'Sociología',
    'Trabajo Social',
    'Ciencias de la Comunicación',
    'Filosofía',
    'Lingüística',
    'Literatura',
    'Historia',
    'Antropología',
    'Arqueología',
    'Psicología',
    'Educación Inicial',
    'Educación Primaria',
    'Educación Secundaria Especialidad: Matemática y Física',
    'Educación Secundaria Especialidad: Filosofía y Ciencias Sociales',
    'Educación Secundaria Especialidad: Lengua y Literatura',
    'Educación Física',
    'Educación Secundaria Especialidad: Computación e Informática',
    'Educación Secundaria Especialidad: Inglés',
    'Educación Secundaria Especialidad: Ciencias Histórico Sociales',
    'Educación Secundaria Especialidad: Ciencias Naturales',
    'Administración de Empresas',
    'Administración de Turismo',
    'Negocios Internacionales',
    'Administración Pública',
    'Marketing',
    'Contabilidad',
    'Medicina',
    'Enfermería',
    'Nutrición',
    'Obstetricia',
    'Odontología',
    'Laboratorio Clínico y Anatomía Patológica',
    'Terapia Física y Rehabilitación',
    'Terapia de Lenguaje',
    'Radiología',
    'Optometría',
  ];

  @override
  void dispose() {
    code.dispose();
    dni.dispose();
    super.dispose();
  }

  Future<void> _saveStudentData() async {
    if (formKey.currentState?.validate() != true) {
      return;
    }

    final success = await ref
        .read(onboardingControllerProvider.notifier)
        .saveStudentData(
      code.text.trim(),
      dni.text.trim(),
      career!.trim(),
    );

    if (!mounted) return;

    if (success) {
      context.push(AppRoutes.profileSetup);
      return;
    }

    final currentState = ref.read(onboardingControllerProvider);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          currentState.error ?? 'No se pudo guardar los datos del estudiante.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF7),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 18, 0),
              child: Row(
                children: [
                  LukeoBackButton(
                    onPressed: () => context.go(AppRoutes.welcome),
                    fallbackRoute: AppRoutes.welcome,
                  ),
                  const Expanded(
                    child: Text(
                      'Tus datos',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Para ayudarte\ncon tu reserva',
                        style: TextStyle(
                          fontSize: 28,
                          height: 1.08,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF111827),
                          letterSpacing: -.3,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Ingresa tus datos para identificarte en el comedor universitario.',
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.45,
                          color: Color(0xFF6B7280),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 28),
                      LukeoInput(
                        controller: code,
                        label: 'Código de alumno',
                        hint: 'Ej: 2020123456',
                        icon: Icons.badge_outlined,
                        keyboardType: TextInputType.number,
                        validator: Validators.studentCode,
                      ),
                      const SizedBox(height: 16),
                      LukeoInput(
                        controller: dni,
                        label: 'DNI',
                        hint: 'Ej: 71234567',
                        icon: Icons.credit_card_rounded,
                        keyboardType: TextInputType.number,
                        validator: Validators.dni,
                      ),
                      const SizedBox(height: 16),
                      DropdownSearch<String>(
                        items: careers,
                        selectedItem: career,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Selecciona tu carrera';
                          }
                          return null;
                        },
                        onChanged: (value) {
                          setState(() {
                            career = value;
                          });
                        },
                        popupProps: PopupProps.bottomSheet(
                          showSearchBox: true,
                          searchFieldProps: TextFieldProps(
                            decoration: const InputDecoration(
                              hintText: 'Buscar carrera...',
                              prefixIcon: Icon(Icons.search),
                            ),
                          ),
                          bottomSheetProps: const BottomSheetProps(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(22),
                              ),
                            ),
                          ),
                        ),
                        dropdownDecoratorProps: const DropDownDecoratorProps(
                          dropdownSearchDecoration: InputDecoration(
                            labelText: 'Carrera',
                            hintText: 'Selecciona tu carrera',
                            prefixIcon: Icon(Icons.school_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF2E8),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color(0xFFFFE2C7),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.lock_rounded,
                                color: AppColors.primary,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Tus datos sensibles se guardan localmente en almacenamiento seguro.',
                                style: AppTextStyles.small,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      LukeoGradientButton(
                        text: 'Continuar',
                        icon: Icons.arrow_forward_rounded,
                        isLoading: state.loading,
                        onPressed: () {
                          if (state.loading) return;
                          _saveStudentData();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}