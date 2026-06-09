// lib/data/mock/mock_menu_data.dart

import '../../domain/models/menu_day.dart';
import '../../domain/models/weekly_menu.dart';

class MockMenuData {
  static WeeklyMenu weekly(String anexo) {
    final start = DateTime.now()
        .subtract(Duration(days: DateTime.now().weekday - 1));

    return WeeklyMenu(
      anexo: anexo,
      weekStart: start,
      days: [
        _day(start,                              'Lunes',      'lun', 'Sopa de verduras',   'Arroz con pollo',          'Maracuyá',     'Gelatina'),
        _day(start.add(const Duration(days: 1)), 'Martes',     'mar', 'Crema de zapallo',   'Guiso de carne con arroz', 'Chicha morada', null),
        _day(start.add(const Duration(days: 2)), 'Miércoles',  'mie', 'Ensalada fresca',    'Lentejas con pollo',       'Agua de manzana', null),
        _day(start.add(const Duration(days: 3)), 'Jueves',     'jue', 'Sopa minuta',        'Tallarín saltado',         'Emoliente frío', null),
        _day(start.add(const Duration(days: 4)), 'Viernes',    'vie', 'Caldo de pollo',     'Pescado con menestra',     'Cebada',        null),
      ],
    );
  }

  static MenuDay _day(
      DateTime date,
      String dayName,
      String dayKey,
      String entrada,
      String segundo,
      String refresco,
      String? postre,
      ) {
    return MenuDay(
      date: date,
      dayName: dayName,
      dayKey: dayKey,
      desayuno: const MenuComida(
        bebidaCaliente: 'Avena con leche',
        pan: '2 panes',
        fruta: 'Manzana',
      ),
      almuerzo: MenuComida(
        entrada: entrada,
        segundo: segundo,
        refresco: refresco,
        frutaPostre: postre,
      ),
      cena: const MenuComida(
        cenaSegundo: 'Tallarines rojos',
        cenaFruta: 'Uva',
        cenaRefresco: 'Limonada',
      ),
    );
  }
}