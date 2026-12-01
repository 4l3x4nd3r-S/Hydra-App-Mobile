import 'package:flutter_test/flutter_test.dart';
import 'package:hydra/core/utils/os_pdf_generator.dart';
import 'package:hydra/domain/models/cuadrilla.dart';
import 'package:hydra/domain/models/gasfitero.dart';
import 'package:hydra/domain/models/os.dart';
import 'package:hydra/domain/models/reclamo.dart';

// Sin fotos ni coordenadas: el PDF se genera sin red ni plugins nativos.
const _os = Os(
  id: 1,
  numeroOrden: '0000001',
  estadoOrden: 'COMPLETADO',
  reclamo: Reclamo(
    id: 2,
    codigoSolicitud: '00123',
    formato: 'Anexo 6',
    tipoProblema: 'OP-1',
    descripcion: 'Fuga en la conexion',
    direccion: 'Direccion de prueba 123',
    nombreSolicitante: 'Solicitante de prueba',
    telefono: '900000001',
    numeroSuministro: '004444',
  ),
  cuadrilla: Cuadrilla(
    id: 17,
    codigoGrupo: '017',
    especialidad: 'Alcantarillado',
    lider: Gasfitero(id: 3, nombre: 'Gasfitero principal de prueba'),
  ),
  trabajoEjecutado: 'Cambio de tuberia',
  problemas: 'Tuberia rota',
  observacionesGasfitero: 'Sin observaciones adicionales',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('genera un PDF válido con los datos de la OS', () async {
    final bytes = await OsPdfGenerator.generate(_os);

    expect(bytes, isNotEmpty);
    // Todo PDF comienza con la cabecera "%PDF-".
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  test('genera el PDF aunque la OS no tenga reporte de trabajo', () async {
    const osVacia = Os(id: 2, numeroOrden: '0000002');

    final bytes = await OsPdfGenerator.generate(osVacia);

    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}
