// lib/features/menu/weekly_menu_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/lukeo_app_bar.dart';
import '../../core/widgets/lukeo_bottom_nav.dart';
import '../../core/widgets/lukeo_empty_state.dart';
import '../../core/widgets/lukeo_loading.dart';
import '../../domain/models/menu_day.dart';
import '../../domain/models/menu_status.dart';

class WeeklyMenuScreen extends ConsumerStatefulWidget {
  const WeeklyMenuScreen({super.key});

  @override
  ConsumerState<WeeklyMenuScreen> createState() =>
      _WeeklyMenuScreenState();
}

class _WeeklyMenuScreenState extends ConsumerState<WeeklyMenuScreen>
    with SingleTickerProviderStateMixin {
  // 0 = Hoy, 1 = Semana, 2 = Servicios
  int _view = 0;
  int _selectedDay = 0;
  // 0 = Desayuno, 1 = Almuerzo, 2 = Cena
  int _selectedService = 0;

  late final TabController _serviceTab;

  @override
  void initState() {
    super.initState();
    _serviceTab = TabController(length: 3, vsync: this);
    _serviceTab.addListener(() {
      if (!_serviceTab.indexIsChanging) {
        setState(() => _selectedService = _serviceTab.index);
      }
    });
    // Fijar día seleccionado al día actual
    final dow = DateTime.now().weekday - 1; // 0=lun..4=vie
    _selectedDay = dow.clamp(0, 4);
  }

  @override
  void dispose() {
    _serviceTab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(menuControllerProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF111113) : const Color(0xFFFFFBF7),
      appBar: const LukeoAppBar(title: 'Menú del comedor'),
      bottomNavigationBar: const LukeoBottomNav(index: 2),
      body: Column(
        children: [
          _ViewToggle(
            selected: _view,
            onChanged: (v) => setState(() => _view = v),
          ),
          Expanded(
            child: state.status == MenuStatus.loading
                ? const LukeoLoading(text: 'Cargando menú...')
                : RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () =>
                  ref.read(menuControllerProvider.notifier).load(),
              child: _buildBody(state, isDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(dynamic state, bool isDark) {
    final days = (state.weeklyMenu?.days as List<MenuDay>?) ?? [];

    if (state.status == MenuStatus.error) {
      return LukeoEmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'Sin conexión',
        message: state.error ?? 'No se pudo cargar el menú.',
      );
    }

    if (days.isEmpty) {
      return const LukeoEmptyState(
        icon: Icons.restaurant_menu_rounded,
        title: 'Menú no publicado',
        message:
        'La concesionaria aún no publicó el menú de esta semana. Vuelve a revisar más tarde.',
      );
    }

    return switch (_view) {
      0 => _TodayView(days: days, isDark: isDark),
      1 => _WeekView(
        days: days,
        selectedDay: _selectedDay,
        onDaySelected: (i) => setState(() => _selectedDay = i),
        isDark: isDark,
      ),
      2 => _ServiceView(
        days: days,
        tabController: _serviceTab,
        selectedService: _selectedService,
        isDark: isDark,
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

// ─────────────────────────────────────────────────────────────
// TOGGLE DE VISTA
// ─────────────────────────────────────────────────────────────

class _ViewToggle extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;
  const _ViewToggle({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labels = ['Hoy', 'Semana', 'Servicios'];
    final icons = [
      Icons.today_rounded,
      Icons.calendar_view_week_rounded,
      Icons.restaurant_rounded,
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1F) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: isDark
                ? const Color(0xFF2A2A2D)
                : const Color(0xFFF3F4F6)),
      ),
      child: Row(
        children: List.generate(3, (i) {
          final active = selected == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: active ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icons[i],
                        size: 15,
                        color: active
                            ? Colors.white
                            : const Color(0xFF9CA3AF)),
                    const SizedBox(width: 4),
                    Text(
                      labels[i],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: active
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: active
                            ? Colors.white
                            : const Color(0xFF9CA3AF),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// VISTA HOY
// ─────────────────────────────────────────────────────────────

class _TodayView extends StatelessWidget {
  final List<MenuDay> days;
  final bool isDark;
  const _TodayView({required this.days, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = days.firstWhere(
          (d) =>
      d.date.year == now.year &&
          d.date.month == now.month &&
          d.date.day == now.day,
      orElse: () => days.first,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _ServiceCard(
          tipo: 'desayuno',
          comida: today.desayuno,
          isDark: isDark,
        ),
        const SizedBox(height: 10),
        _ServiceCard(
          tipo: 'almuerzo',
          comida: today.almuerzo,
          isDark: isDark,
        ),
        const SizedBox(height: 10),
        _ServiceCard(
          tipo: 'cena',
          comida: today.cena,
          isDark: isDark,
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// VISTA SEMANA
// ─────────────────────────────────────────────────────────────

class _WeekView extends StatelessWidget {
  final List<MenuDay> days;
  final int selectedDay;
  final ValueChanged<int> onDaySelected;
  final bool isDark;

  const _WeekView({
    required this.days,
    required this.selectedDay,
    required this.onDaySelected,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final safeIndex = selectedDay.clamp(0, days.length - 1);
    final day = days[safeIndex];

    return Column(
      children: [
        const SizedBox(height: 12),
        // Chips de días
        SizedBox(
          height: 36,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: days.length,
            itemBuilder: (context, i) {
              final active = i == safeIndex;
              final isToday = days[i].date.day == DateTime.now().day;
              return GestureDetector(
                onTap: () => onDaySelected(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.only(right: 8),
                  padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.primary
                        : isDark
                        ? const Color(0xFF1C1C1F)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: active
                          ? AppColors.primary
                          : isToday
                          ? AppColors.primary.withValues(alpha: .5)
                          : isDark
                          ? const Color(0xFF2A2A2D)
                          : const Color(0xFFF3F4F6),
                    ),
                  ),
                  child: Text(
                    days[i].dayName,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      color: active
                          ? Colors.white
                          : isToday
                          ? AppColors.primary
                          : const Color(0xFF9CA3AF),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              _ServiceCard(tipo: 'desayuno', comida: day.desayuno, isDark: isDark),
              const SizedBox(height: 10),
              _ServiceCard(tipo: 'almuerzo', comida: day.almuerzo, isDark: isDark),
              const SizedBox(height: 10),
              _ServiceCard(tipo: 'cena', comida: day.cena, isDark: isDark),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// VISTA SERVICIOS
// ─────────────────────────────────────────────────────────────

class _ServiceView extends StatelessWidget {
  final List<MenuDay> days;
  final TabController tabController;
  final int selectedService;
  final bool isDark;

  const _ServiceView({
    required this.days,
    required this.tabController,
    required this.selectedService,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1C1C1F) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: isDark
                      ? const Color(0xFF2A2A2D)
                      : const Color(0xFFF3F4F6)),
            ),
            child: TabBar(
              controller: tabController,
              indicator: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor: const Color(0xFF9CA3AF),
              labelStyle: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w700),
              unselectedLabelStyle: const TextStyle(fontSize: 12),
              tabs: const [
                Tab(text: '🌅 Desayuno'),
                Tab(text: '🍽️ Almuerzo'),
                Tab(text: '🌙 Cena'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: TabBarView(
            controller: tabController,
            children: [
              _ServiceList(days: days, tipo: 'desayuno', isDark: isDark),
              _ServiceList(days: days, tipo: 'almuerzo', isDark: isDark),
              _ServiceList(days: days, tipo: 'cena', isDark: isDark),
            ],
          ),
        ),
      ],
    );
  }
}

class _ServiceList extends StatelessWidget {
  final List<MenuDay> days;
  final String tipo;
  final bool isDark;
  const _ServiceList(
      {required this.days, required this.tipo, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: days.length,
      itemBuilder: (context, i) {
        final day = days[i];
        final comida = tipo == 'desayuno'
            ? day.desayuno
            : tipo == 'almuerzo'
            ? day.almuerzo
            : day.cena;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _ServiceCard(
            tipo: tipo,
            comida: comida,
            isDark: isDark,
            label: day.dayName,
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────
// TARJETA DE SERVICIO — Desayuno / Almuerzo / Cena
// ─────────────────────────────────────────────────────────────

class _ServiceCard extends StatelessWidget {
  final String tipo;
  final MenuComida comida;
  final bool isDark;
  final String? label;

  const _ServiceCard({
    required this.tipo,
    required this.comida,
    required this.isDark,
    this.label,
  });

  _ServiceTheme get _theme {
    return switch (tipo) {
      'desayuno' => _ServiceTheme(
        emoji: '🌅',
        titulo: 'Desayuno',
        subtitulo: '07:00 – 08:30',
        precio: 'GRATIS',
        precioBg: const Color(0xFF16A34A),
        headerBg: const Color(0xFF052E16),
        headerText: const Color(0xFF4ADE80),
        cardBgLight: const Color(0xFFF0FDF4),
        cardBgDark: const Color(0xFF0A1A0F),
        borderLight: const Color(0xFFBBF7D0),
        borderDark: const Color(0xFF1A3A20),
      ),
      'almuerzo' => _ServiceTheme(
        emoji: '🍽️',
        titulo: 'Almuerzo',
        subtitulo: 'Reserva 08:00 – 08:20',
        precio: 'S/ 1.00',
        precioBg: const Color(0xFFF07613),
        headerBg: const Color(0xFF3A1F0A),
        headerText: const Color(0xFFFB923C),
        cardBgLight: const Color(0xFFFFFBF7),
        cardBgDark: const Color(0xFF1C1506),
        borderLight: const Color(0xFFFFE8D6),
        borderDark: const Color(0xFF3A1F0A),
      ),
      _ => _ServiceTheme(
        emoji: '🌙',
        titulo: 'Cena',
        subtitulo: '17:00 – 18:00',
        precio: 'S/ 1.00',
        precioBg: const Color(0xFF7C3AED),
        headerBg: const Color(0xFF0C0A1E),
        headerText: const Color(0xFFA78BFA),
        cardBgLight: const Color(0xFFF5F3FF),
        cardBgDark: const Color(0xFF0C0A1E),
        borderLight: const Color(0xFFDDD6FE),
        borderDark: const Color(0xFF1E1840),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = _theme;
    final bg = isDark ? t.cardBgDark : t.cardBgLight;
    final border = isDark ? t.borderDark : t.borderLight;
    final textColor = isDark ? const Color(0xFFF9FAFB) : const Color(0xFF18181B);
    final subColor = isDark ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF);

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: t.headerBg,
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: Row(
              children: [
                Text(t.emoji,
                    style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label != null ? '${label!} · ${t.titulo}' : t.titulo,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: t.headerText,
                        ),
                      ),
                      Text(
                        t.subtitulo,
                        style: const TextStyle(
                            fontSize: 10, color: Color(0xFF6B7280)),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: t.precioBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    t.precio,
                    style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white,
                        fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          // Contenido
          if (comida.isEmpty)
            Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                'Sin información disponible',
                style:
                TextStyle(fontSize: 12, color: subColor),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (tipo == 'desayuno') ...[
                    if (comida.bebidaCaliente != null)
                      _ItemRow(
                          emoji: '☕',
                          text: comida.bebidaCaliente!,
                          color: textColor,
                          sub: subColor),
                    if (comida.pan != null)
                      _ItemRow(
                          emoji: '🍞',
                          text: comida.pan!,
                          color: textColor,
                          sub: subColor),
                    if (comida.fruta != null)
                      _ItemRow(
                          emoji: '🍎',
                          text: comida.fruta!,
                          color: textColor,
                          sub: subColor),
                  ] else if (tipo == 'almuerzo') ...[
                    if (comida.entrada != null)
                      _ItemRow(
                          emoji: '🥣',
                          text: comida.entrada!,
                          color: textColor,
                          sub: subColor),
                    if (comida.segundo != null)
                      _ItemRow(
                          emoji: '🍗',
                          text: comida.segundo!,
                          color: textColor,
                          sub: subColor),
                    if (comida.refresco != null)
                      _ItemRow(
                          emoji: '🥤',
                          text: comida.refresco!,
                          color: textColor,
                          sub: subColor),
                    if (comida.frutaPostre != null)
                      _ItemRow(
                          emoji: '🍊',
                          text: comida.frutaPostre!,
                          color: textColor,
                          sub: subColor),
                  ] else ...[
                    if (comida.cenaSegundo != null)
                      _ItemRow(
                          emoji: '🍲',
                          text: comida.cenaSegundo!,
                          color: textColor,
                          sub: subColor),
                    if (comida.cenaFruta != null)
                      _ItemRow(
                          emoji: '🍇',
                          text: comida.cenaFruta!,
                          color: textColor,
                          sub: subColor),
                    if (comida.cenaRefresco != null)
                      _ItemRow(
                          emoji: '🥤',
                          text: comida.cenaRefresco!,
                          color: textColor,
                          sub: subColor),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final String emoji;
  final String text;
  final Color color;
  final Color sub;
  const _ItemRow(
      {required this.emoji,
        required this.text,
        required this.color,
        required this.sub});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceTheme {
  final String emoji;
  final String titulo;
  final String subtitulo;
  final String precio;
  final Color precioBg;
  final Color headerBg;
  final Color headerText;
  final Color cardBgLight;
  final Color cardBgDark;
  final Color borderLight;
  final Color borderDark;

  const _ServiceTheme({
    required this.emoji,
    required this.titulo,
    required this.subtitulo,
    required this.precio,
    required this.precioBg,
    required this.headerBg,
    required this.headerText,
    required this.cardBgLight,
    required this.cardBgDark,
    required this.borderLight,
    required this.borderDark,
  });
}