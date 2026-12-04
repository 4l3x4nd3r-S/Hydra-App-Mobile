import '../../../core/utils/fecha_servidor.dart';
import '../../../domain/models/os.dart';

/// Agrupa las órdenes de servicio por fecha para la bandeja del técnico.
///
/// * ACTIVAS: por fecha de asignación (`fechaProgramacion`, que hoy coincide
///   con la creación y en el futuro será la fecha elegida por el supervisor).
///   Siempre son como máximo 4 grupos: Días anteriores · Ayer · Hoy · Sin fecha.
///   Solo el grupo de "Hoy" empieza desplegado; los demás, plegados, para que
///   el técnico vea primero el trabajo que le corresponde hoy.
/// * ARCHIVADAS: por fecha de finalización. Hoy · Ayer · Esta semana y luego
///   un grupo por mes, plegado por defecto.

/// Nivel de alerta según cuántos días lleva pendiente una orden activa.
enum OsAntiguedad { normal, atrasada, muyAtrasada }

class OsGrupo {
  /// Identificador estable del grupo (sirve para recordar si está plegado).
  final String id;
  final String titulo;
  final List<Os> ordenes;

  /// Grupo destacado como alerta (órdenes de días anteriores).
  final bool esAlerta;

  /// Si el grupo empieza plegado.
  final bool plegadoPorDefecto;

  const OsGrupo({
    required this.id,
    required this.titulo,
    required this.ordenes,
    this.esAlerta = false,
    this.plegadoPorDefecto = false,
  });
}

/// A partir de cuántos días una orden activa se marca como muy atrasada.
const int diasMuyAtrasada = 7;

const _meses = [
  'Enero',
  'Febrero',
  'Marzo',
  'Abril',
  'Mayo',
  'Junio',
  'Julio',
  'Agosto',
  'Septiembre',
  'Octubre',
  'Noviembre',
  'Diciembre',
];

/// "Hoy" y "Ayer" se cuentan en hora de Perú (UTC-5, sin horario de verano),
/// igual que el backend, aunque el celular o el servidor de pruebas estén
/// en otra zona horaria.
const Duration _offsetPeru = Duration(hours: -5);

/// Devuelve un DateTime cuyos campos (día, hora…) son la hora de Perú.
DateTime _enPeru(DateTime d) => d.toUtc().add(_offsetPeru);

/// Días de calendario en Perú entre [fecha] y [ahora] (0 = hoy, 1 = ayer…).
/// Negativo si [fecha] es un día futuro.
int diasDesde(DateTime fecha, DateTime ahora) {
  final f = _enPeru(fecha);
  final h = _enPeru(ahora);
  final a = DateTime.utc(f.year, f.month, f.day);
  final b = DateTime.utc(h.year, h.month, h.day);
  return b.difference(a).inDays;
}

/// Fecha en que la orden se asignó al técnico (la que ve como "Hoy", "Ayer"…).
DateTime? fechaAsignacion(Os os) =>
    parseFechaServidor(os.fechaProgramacion) ??
    parseFechaServidor(os.createdAt);

/// Fecha en que la orden se terminó (o la mejor aproximación disponible).
DateTime? fechaFinalizacion(Os os) =>
    parseFechaServidor(os.fechaEjecucionFin) ??
    parseFechaServidor(os.fechaEjecucionInicio) ??
    fechaAsignacion(os);

/// `false` si la orden está programada para un día posterior a [ahora].
/// Las órdenes sin fecha se muestran siempre.
bool esVisibleHoy(Os os, DateTime ahora) {
  final programada = parseFechaServidor(os.fechaProgramacion);
  if (programada == null) return true;
  return diasDesde(programada, ahora) >= 0;
}

OsAntiguedad antiguedad(DateTime fecha, DateTime ahora) {
  final dias = diasDesde(fecha, ahora);
  if (dias >= diasMuyAtrasada) return OsAntiguedad.muyAtrasada;
  if (dias >= 2) return OsAntiguedad.atrasada;
  return OsAntiguedad.normal;
}

String _hora(DateTime fecha) {
  final d = _enPeru(fecha);
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m ${d.hour >= 12 ? 'PM' : 'AM'}';
}

/// Texto corto para la tarjeta: "Hoy, 9:15 AM", "Ayer, 4:30 PM",
/// "Hace 3 días" o, para fechas futuras, "05/12/2026, 8:00 AM".
String fechaRelativa(DateTime fecha, DateTime ahora) {
  final dias = diasDesde(fecha, ahora);
  if (dias == 0) return 'Hoy, ${_hora(fecha)}';
  if (dias == 1) return 'Ayer, ${_hora(fecha)}';
  if (dias > 1) return 'Hace $dias días';
  final p = _enPeru(fecha);
  final dd = p.day.toString().padLeft(2, '0');
  final mm = p.month.toString().padLeft(2, '0');
  return '$dd/$mm/${p.year}, ${_hora(fecha)}';
}

/// Ordena por fecha; solo se usa con órdenes que tienen fecha.
int _compararPor(DateTime? Function(Os) fecha, Os a, Os b, {bool asc = true}) {
  final fa = fecha(a)!;
  final fb = fecha(b)!;
  final cmp = asc ? fa.compareTo(fb) : fb.compareTo(fa);
  return cmp != 0 ? cmp : a.id.compareTo(b.id);
}

/// Grupos de ACTIVAS en orden de atención: primero lo atrasado.
/// Dentro de cada grupo, la más antigua primero. Omite grupos vacíos.
List<OsGrupo> agruparActivas(List<Os> ordenes, DateTime ahora) {
  final anteriores = <Os>[];
  final ayer = <Os>[];
  final hoy = <Os>[];
  final sinFecha = <Os>[];

  for (final os in ordenes) {
    final fecha = fechaAsignacion(os);
    if (fecha == null) {
      sinFecha.add(os);
      continue;
    }
    final dias = diasDesde(fecha, ahora);
    if (dias >= 2) {
      anteriores.add(os);
    } else if (dias == 1) {
      ayer.add(os);
    } else {
      // Hoy (o una fecha futura que llegó por error: se trata como de hoy).
      hoy.add(os);
    }
  }

  int porAsignacion(Os a, Os b) => _compararPor(fechaAsignacion, a, b);
  for (final lista in [anteriores, ayer, hoy]) {
    lista.sort(porAsignacion);
  }

  return [
    if (anteriores.isNotEmpty)
      OsGrupo(
        id: 'activas-anteriores',
        titulo: 'Pendientes de días anteriores',
        ordenes: anteriores,
        esAlerta: true,
        plegadoPorDefecto: true,
      ),
    if (ayer.isNotEmpty)
      OsGrupo(
        id: 'activas-ayer',
        titulo: 'Ayer',
        ordenes: ayer,
        plegadoPorDefecto: true,
      ),
    if (hoy.isNotEmpty) OsGrupo(id: 'activas-hoy', titulo: 'Hoy', ordenes: hoy),
    if (sinFecha.isNotEmpty)
      OsGrupo(
        id: 'activas-sin-fecha',
        titulo: 'Sin fecha',
        ordenes: sinFecha,
        plegadoPorDefecto: true,
      ),
  ];
}

/// Grupos de ARCHIVADAS, de lo más reciente a lo más antiguo.
/// Los meses anteriores a esta semana empiezan plegados.
List<OsGrupo> agruparArchivadas(List<Os> ordenes, DateTime ahora) {
  final hoy = <Os>[];
  final ayer = <Os>[];
  final semana = <Os>[];
  final porMes = <DateTime, List<Os>>{};
  final sinFecha = <Os>[];

  for (final os in ordenes) {
    final fecha = fechaFinalizacion(os);
    if (fecha == null) {
      sinFecha.add(os);
      continue;
    }
    final dias = diasDesde(fecha, ahora);
    if (dias <= 0) {
      hoy.add(os);
    } else if (dias == 1) {
      ayer.add(os);
    } else if (dias < 7) {
      semana.add(os);
    } else {
      final p = _enPeru(fecha);
      final mes = DateTime(p.year, p.month);
      porMes.putIfAbsent(mes, () => []).add(os);
    }
  }

  int recientePrimero(Os a, Os b) =>
      _compararPor(fechaFinalizacion, a, b, asc: false);
  for (final lista in [hoy, ayer, semana, ...porMes.values]) {
    lista.sort(recientePrimero);
  }
  final meses = porMes.keys.toList()..sort((a, b) => b.compareTo(a));

  return [
    if (hoy.isNotEmpty)
      OsGrupo(id: 'archivadas-hoy', titulo: 'Hoy', ordenes: hoy),
    if (ayer.isNotEmpty)
      OsGrupo(id: 'archivadas-ayer', titulo: 'Ayer', ordenes: ayer),
    if (semana.isNotEmpty)
      OsGrupo(id: 'archivadas-semana', titulo: 'Esta semana', ordenes: semana),
    for (final mes in meses)
      OsGrupo(
        id: 'archivadas-${mes.year}-${mes.month}',
        titulo: '${_meses[mes.month - 1]} ${mes.year}',
        ordenes: porMes[mes]!,
        plegadoPorDefecto: true,
      ),
    if (sinFecha.isNotEmpty)
      OsGrupo(
        id: 'archivadas-sin-fecha',
        titulo: 'Sin fecha',
        ordenes: sinFecha,
        plegadoPorDefecto: true,
      ),
  ];
}
