import 'package:freezed_annotation/freezed_annotation.dart';
import 'reclamo.dart';
import 'cuadrilla.dart';
import 'gasfitero.dart';

part 'os.freezed.dart';

@freezed
class Os with _$Os {
  const factory Os({
    required int id,

    /// `OS` (Mantenimiento, nace de un reclamo) u `OT` (Distribución,
    /// instalaciones). Las órdenes antiguas llegan sin tipo: son O.S.
    @Default('OS') String tipoOrden,
    String? numeroOrden,
    int? reclamoId,
    int? supervisorId,
    int? cuadrillaId,
    int? sectorId,
    String? fechaProgramacion,
    String? fechaEjecucionInicio,
    String? fechaEjecucionFin,
    String? estadoOrden,
    String? insumosUtilizados,
    String? observacionesGasfitero,
    String? rutaCarpetaEvidencias,
    String? createdAt,
    String? trabajoEjecutado,
    String? problemas,
    String? soluciones,
    String? comentariosInstrucciones,
    double? latitud,
    double? longitud,
    @Default([]) List<String> fotosProblemaUrls,
    @Default([]) List<String> fotosSolucionUrls,
    Reclamo? reclamo,
    Cuadrilla? cuadrilla,
    Gasfitero? responsable,

    // --- Solo O.T. (Distribución) ---
    String? codigoMedidorNuevo,
    bool? instalacionAgua,
    bool? instalacionDesague,
    String? otroTrabajo,
    String? trabajoAEjecutar,
    String? ubicacion,
    String? propietario,

    /// Firma del supervisor de Distribución. Opcional: puede no venir.
    String? firmaSupervisorUrl,

    /// Firma del jefe de cuadrilla registrada al cerrar la O.T.
    String? firmaJefeCuadrillaUrl,

    /// Firma de conformidad del usuario que recibió el trabajo (opcional).
    String? firmaUsuarioUrl,
    String? supervisorNombre,
  }) = _Os;
}
