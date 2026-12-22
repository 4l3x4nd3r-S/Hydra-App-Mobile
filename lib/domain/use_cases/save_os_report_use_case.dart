import 'dart:async';

import '../../data/repositories/os_repository.dart';

/// El cierre quedó guardado en el teléfono, pero el servidor aún no lo recibió.
class CierrePendienteException implements Exception {
  const CierrePendienteException();
}

class SaveOsReportUseCase {
  final OsRepository _osRepository;

  SaveOsReportUseCase({required OsRepository osRepository})
      : _osRepository = osRepository;

  Future<void> call({
    required int osId,
    String? insumosUtilizados,
    String? observacionesGasfitero,
    String? rutaCarpetaEvidencias,
    String? trabajoEjecutado,
    String? problemas,
    String? soluciones,
    String? comentariosInstrucciones,
    double? latitud,
    double? longitud,
    String? fotosProblemaUrls,
    String? fotosSolucionUrls,
    String? fechaEjecucionInicio,
    String? fechaEjecucionFin,
    String? codigoMedidorNuevo,
  }) async {
    await _osRepository.saveReportOffline(
      osId: osId,
      insumosUtilizados: insumosUtilizados,
      observacionesGasfitero: observacionesGasfitero,
      rutaCarpetaEvidencias: rutaCarpetaEvidencias,
      trabajoEjecutado: trabajoEjecutado,
      problemas: problemas,
      soluciones: soluciones,
      comentariosInstrucciones: comentariosInstrucciones,
      latitud: latitud,
      longitud: longitud,
      fotosProblemaUrls: fotosProblemaUrls,
      fotosSolucionUrls: fotosSolucionUrls,
      fechaEjecucionInicio: fechaEjecucionInicio,
      fechaEjecucionFin: fechaEjecucionFin,
      codigoMedidorNuevo: codigoMedidorNuevo,
    );
    // Se espera la sincronización para subir al sistema de inmediato si hay red.
    await _osRepository.triggerSync();
    final pendientes = await _osRepository.getPendingReports();
    if (pendientes.any((reporte) => reporte.osId == osId)) {
      throw const CierrePendienteException();
    }
  }
}
