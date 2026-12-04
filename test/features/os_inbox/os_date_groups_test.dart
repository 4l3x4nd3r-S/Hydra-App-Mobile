import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/domain/models/os.dart';
import 'package:hydra/ui/features/os_inbox/os_date_groups.dart';

/// Instante en hora de Perú (UTC-5). Así las pruebas dan lo mismo en un
/// equipo en Perú y en GitHub Actions, que corre en UTC.
DateTime _p(int y, int m, int d, [int h = 0, int min = 0]) =>
    DateTime.utc(y, m, d, h + 5, min);

// "Ahora" fijo para todas las pruebas: miércoles 2 de diciembre de 2026, 3 PM.
final _ahora = _p(2026, 12, 2, 15);

/// Orden asignada [dias] días antes de [_ahora] (negativo = futura).
Os _asignada(int id, int dias, {int hora = 9}) {
  final d = DateTime(2026, 12, 2 - dias, hora);
  final iso = '${d.year}-${_dos(d.month)}-${_dos(d.day)}T${_dos(hora)}:00:00';
  return Os(id: id, fechaProgramacion: iso);
}

/// Orden terminada en la fecha indicada.
Os _terminada(int id, DateTime fin) => Os(
      id: id,
      estadoOrden: 'COMPLETADO',
      fechaEjecucionFin:
          '${fin.year}-${_dos(fin.month)}-${_dos(fin.day)}T10:00:00',
    );

String _dos(int n) => n.toString().padLeft(2, '0');

List<int> _ids(OsGrupo g) => g.ordenes.map((o) => o.id).toList();

void main() {
  group('diasDesde', () {
    test('cuenta días de calendario, no horas', () {
      expect(diasDesde(_p(2026, 12, 2, 0, 5), _ahora), 0);
      expect(diasDesde(_p(2026, 12, 1, 23, 59), _ahora), 1);
      expect(diasDesde(_p(2026, 11, 2), _ahora), 30);
      expect(diasDesde(_p(2026, 12, 3), _ahora), -1);
    });
  });

  group('fechaRelativa', () {
    test('hoy y ayer muestran la hora', () {
      expect(fechaRelativa(_p(2026, 12, 2, 9, 15), _ahora), 'Hoy, 9:15 AM');
      expect(fechaRelativa(_p(2026, 12, 1, 16, 30), _ahora), 'Ayer, 4:30 PM');
      expect(fechaRelativa(_p(2026, 12, 2, 0, 5), _ahora), 'Hoy, 12:05 AM');
      expect(fechaRelativa(_p(2026, 12, 2, 12), _ahora), 'Hoy, 12:00 PM');
    });

    test('desde dos días atrás muestra la antigüedad', () {
      expect(fechaRelativa(_p(2026, 11, 29), _ahora), 'Hace 3 días');
      expect(fechaRelativa(_p(2026, 11, 2), _ahora), 'Hace 30 días');
    });

    test('una fecha futura se muestra completa', () {
      expect(fechaRelativa(_p(2026, 12, 5, 8), _ahora), '05/12/2026, 8:00 AM');
    });
  });

  group('antiguedad', () {
    test('normal hasta ayer, atrasada desde 2 días y muy atrasada desde 7', () {
      expect(antiguedad(_p(2026, 12, 1), _ahora), OsAntiguedad.normal);
      expect(antiguedad(_p(2026, 11, 30), _ahora), OsAntiguedad.atrasada);
      expect(antiguedad(_p(2026, 11, 26), _ahora), OsAntiguedad.atrasada);
      expect(antiguedad(_p(2026, 11, 25), _ahora), OsAntiguedad.muyAtrasada);
    });
  });

  group('esVisibleHoy', () {
    test('oculta solo las programadas para un día posterior', () {
      expect(esVisibleHoy(_asignada(1, 0, hora: 23), _ahora), isTrue);
      expect(esVisibleHoy(_asignada(2, 3), _ahora), isTrue);
      expect(esVisibleHoy(_asignada(3, -1, hora: 7), _ahora), isFalse);
      expect(esVisibleHoy(const Os(id: 4), _ahora), isTrue);
    });
  });

  group('agruparActivas', () {
    test('ordena los grupos con lo atrasado primero', () {
      final grupos = agruparActivas([
        _asignada(1, 0),
        _asignada(2, 1),
        _asignada(3, 5),
        _asignada(4, 30),
        const Os(id: 5),
      ], _ahora);

      expect(grupos.map((g) => g.titulo), [
        'Pendientes de días anteriores',
        'Ayer',
        'Hoy',
        'Sin fecha',
      ]);
      expect(grupos.first.esAlerta, isTrue);
      // Solo el grupo de hoy se muestra desplegado; el resto empieza plegado
      // para que el técnico vea primero el trabajo del día.
      expect(
        grupos.map((g) => g.plegadoPorDefecto),
        [true, true, false, true],
      );
    });

    test('dentro de cada grupo atiende primero la más antigua', () {
      final grupos = agruparActivas([
        _asignada(1, 2),
        _asignada(2, 30),
        _asignada(3, 9),
        _asignada(4, 0, hora: 14),
        _asignada(5, 0, hora: 8),
      ], _ahora);

      expect(_ids(grupos[0]), [2, 3, 1]);
      expect(_ids(grupos[1]), [5, 4]);
    });

    test('omite los grupos vacíos', () {
      final grupos = agruparActivas([_asignada(1, 0)], _ahora);
      expect(grupos.map((g) => g.titulo), ['Hoy']);
      expect(agruparActivas([], _ahora), isEmpty);
    });

    test('sin fecha programada usa la fecha de creación', () {
      const os = Os(id: 1, createdAt: '2026-12-01T10:00:00');
      expect(agruparActivas([os], _ahora).single.titulo, 'Ayer');
    });
  });

  group('agruparArchivadas', () {
    test('agrupa por día reciente y luego por mes, más reciente primero', () {
      final grupos = agruparArchivadas([
        _terminada(1, DateTime(2026, 12, 2)),
        _terminada(2, DateTime(2026, 12, 1)),
        _terminada(3, DateTime(2026, 11, 28)),
        _terminada(4, DateTime(2026, 11, 10)),
        _terminada(5, DateTime(2026, 10, 3)),
        _terminada(6, DateTime(2026, 11, 20)),
      ], _ahora);

      expect(grupos.map((g) => g.titulo), [
        'Hoy',
        'Ayer',
        'Esta semana',
        'Noviembre 2026',
        'Octubre 2026',
      ]);
      expect(_ids(grupos[3]), [6, 4]);
    });

    test('solo los meses anteriores empiezan plegados', () {
      final grupos = agruparArchivadas([
        _terminada(1, DateTime(2026, 12, 2)),
        _terminada(2, DateTime(2025, 12, 15)),
      ], _ahora);

      expect(grupos[0].plegadoPorDefecto, isFalse);
      expect(grupos[1].titulo, 'Diciembre 2025');
      expect(grupos[1].plegadoPorDefecto, isTrue);
    });

    test('usa el inicio o la asignación si no hay fecha de fin', () {
      final grupos = agruparArchivadas([
        const Os(id: 1, fechaEjecucionInicio: '2026-12-01T08:00:00'),
        const Os(id: 2, fechaProgramacion: '2026-12-02T08:00:00'),
        const Os(id: 3),
      ], _ahora);

      expect(grupos.map((g) => g.titulo), ['Hoy', 'Ayer', 'Sin fecha']);
      expect(grupos.last.plegadoPorDefecto, isTrue);
    });
  });
}
