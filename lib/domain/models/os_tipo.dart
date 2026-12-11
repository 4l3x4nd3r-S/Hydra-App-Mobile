import 'os.dart';

/// Diferencias entre una orden de servicio (O.S., Mantenimiento) y una orden
/// de trabajo (O.T., Distribución). Ambas se ejecutan con el mismo flujo.
extension OsTipo on Os {
  static const tipoOrdenTrabajo = 'OT';

  bool get esOt => tipoOrden.toUpperCase() == tipoOrdenTrabajo;

  /// "O.S." u "O.T.".
  String get siglaTipo => esOt ? 'O.T.' : 'O.S.';

  /// "orden de servicio" u "orden de trabajo".
  String get nombreTipo => esOt ? 'orden de trabajo' : 'orden de servicio';

  /// Trabajos marcados en la O.T.: "Inst. agua · Inst. desagüe · Otro".
  String? get tiposTrabajo {
    if (!esOt) return null;
    final partes = <String>[
      if (instalacionAgua == true) 'Inst. agua',
      if (instalacionDesague == true) 'Inst. desagüe',
      if (otroTrabajo?.trim().isNotEmpty == true) otroTrabajo!.trim(),
    ];
    return partes.isEmpty ? null : partes.join(' · ');
  }

  /// Qué hay que hacer: la descripción del reclamo o el trabajo de la O.T.
  String? get descripcionVisible =>
      esOt ? trabajoAEjecutar : reclamo?.descripcion;

  /// Dónde: la dirección del reclamo o la ubicación de la O.T.
  String? get direccionVisible => esOt ? ubicacion : reclamo?.direccion;

  /// `true` cuando el supervisor ya firmó la O.T.
  bool get tieneFirmaSupervisor =>
      firmaSupervisorUrl?.trim().isNotEmpty == true;
}
