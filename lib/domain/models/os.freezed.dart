// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'os.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$Os {
  int get id => throw _privateConstructorUsedError;

  /// `OS` (Mantenimiento, nace de un reclamo) u `OT` (Distribución,
  /// instalaciones). Las órdenes antiguas llegan sin tipo: son O.S.
  String get tipoOrden => throw _privateConstructorUsedError;
  String? get numeroOrden => throw _privateConstructorUsedError;
  int? get reclamoId => throw _privateConstructorUsedError;
  int? get supervisorId => throw _privateConstructorUsedError;
  int? get cuadrillaId => throw _privateConstructorUsedError;
  int? get sectorId => throw _privateConstructorUsedError;
  String? get fechaProgramacion => throw _privateConstructorUsedError;
  String? get fechaEjecucionInicio => throw _privateConstructorUsedError;
  String? get fechaEjecucionFin => throw _privateConstructorUsedError;
  String? get estadoOrden => throw _privateConstructorUsedError;
  String? get insumosUtilizados => throw _privateConstructorUsedError;
  String? get observacionesGasfitero => throw _privateConstructorUsedError;
  String? get rutaCarpetaEvidencias => throw _privateConstructorUsedError;
  String? get createdAt => throw _privateConstructorUsedError;
  String? get trabajoEjecutado => throw _privateConstructorUsedError;
  String? get problemas => throw _privateConstructorUsedError;
  String? get soluciones => throw _privateConstructorUsedError;
  String? get comentariosInstrucciones => throw _privateConstructorUsedError;
  double? get latitud => throw _privateConstructorUsedError;
  double? get longitud => throw _privateConstructorUsedError;
  List<String> get fotosProblemaUrls => throw _privateConstructorUsedError;
  List<String> get fotosSolucionUrls => throw _privateConstructorUsedError;
  Reclamo? get reclamo => throw _privateConstructorUsedError;
  Cuadrilla? get cuadrilla => throw _privateConstructorUsedError;
  Gasfitero? get responsable =>
      throw _privateConstructorUsedError; // --- Solo O.T. (Distribución) ---
  String? get codigoMedidorNuevo => throw _privateConstructorUsedError;
  bool? get instalacionAgua => throw _privateConstructorUsedError;
  bool? get instalacionDesague => throw _privateConstructorUsedError;
  String? get otroTrabajo => throw _privateConstructorUsedError;
  String? get trabajoAEjecutar => throw _privateConstructorUsedError;
  String? get ubicacion => throw _privateConstructorUsedError;
  String? get propietario => throw _privateConstructorUsedError;

  /// Firma del supervisor de Distribución. Opcional: puede no venir.
  String? get firmaSupervisorUrl => throw _privateConstructorUsedError;

  /// Firma del jefe de cuadrilla registrada al cerrar la O.T.
  String? get firmaJefeCuadrillaUrl => throw _privateConstructorUsedError;

  /// Firma de conformidad del usuario que recibió el trabajo (opcional).
  String? get firmaUsuarioUrl => throw _privateConstructorUsedError;
  String? get supervisorNombre => throw _privateConstructorUsedError;

  /// Create a copy of Os
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OsCopyWith<Os> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OsCopyWith<$Res> {
  factory $OsCopyWith(Os value, $Res Function(Os) then) =
      _$OsCopyWithImpl<$Res, Os>;
  @useResult
  $Res call(
      {int id,
      String tipoOrden,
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
      List<String> fotosProblemaUrls,
      List<String> fotosSolucionUrls,
      Reclamo? reclamo,
      Cuadrilla? cuadrilla,
      Gasfitero? responsable,
      String? codigoMedidorNuevo,
      bool? instalacionAgua,
      bool? instalacionDesague,
      String? otroTrabajo,
      String? trabajoAEjecutar,
      String? ubicacion,
      String? propietario,
      String? firmaSupervisorUrl,
      String? firmaJefeCuadrillaUrl,
      String? firmaUsuarioUrl,
      String? supervisorNombre});

  $ReclamoCopyWith<$Res>? get reclamo;
  $CuadrillaCopyWith<$Res>? get cuadrilla;
  $GasfiteroCopyWith<$Res>? get responsable;
}

/// @nodoc
class _$OsCopyWithImpl<$Res, $Val extends Os> implements $OsCopyWith<$Res> {
  _$OsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Os
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? tipoOrden = null,
    Object? numeroOrden = freezed,
    Object? reclamoId = freezed,
    Object? supervisorId = freezed,
    Object? cuadrillaId = freezed,
    Object? sectorId = freezed,
    Object? fechaProgramacion = freezed,
    Object? fechaEjecucionInicio = freezed,
    Object? fechaEjecucionFin = freezed,
    Object? estadoOrden = freezed,
    Object? insumosUtilizados = freezed,
    Object? observacionesGasfitero = freezed,
    Object? rutaCarpetaEvidencias = freezed,
    Object? createdAt = freezed,
    Object? trabajoEjecutado = freezed,
    Object? problemas = freezed,
    Object? soluciones = freezed,
    Object? comentariosInstrucciones = freezed,
    Object? latitud = freezed,
    Object? longitud = freezed,
    Object? fotosProblemaUrls = null,
    Object? fotosSolucionUrls = null,
    Object? reclamo = freezed,
    Object? cuadrilla = freezed,
    Object? responsable = freezed,
    Object? codigoMedidorNuevo = freezed,
    Object? instalacionAgua = freezed,
    Object? instalacionDesague = freezed,
    Object? otroTrabajo = freezed,
    Object? trabajoAEjecutar = freezed,
    Object? ubicacion = freezed,
    Object? propietario = freezed,
    Object? firmaSupervisorUrl = freezed,
    Object? firmaJefeCuadrillaUrl = freezed,
    Object? firmaUsuarioUrl = freezed,
    Object? supervisorNombre = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      tipoOrden: null == tipoOrden
          ? _value.tipoOrden
          : tipoOrden // ignore: cast_nullable_to_non_nullable
              as String,
      numeroOrden: freezed == numeroOrden
          ? _value.numeroOrden
          : numeroOrden // ignore: cast_nullable_to_non_nullable
              as String?,
      reclamoId: freezed == reclamoId
          ? _value.reclamoId
          : reclamoId // ignore: cast_nullable_to_non_nullable
              as int?,
      supervisorId: freezed == supervisorId
          ? _value.supervisorId
          : supervisorId // ignore: cast_nullable_to_non_nullable
              as int?,
      cuadrillaId: freezed == cuadrillaId
          ? _value.cuadrillaId
          : cuadrillaId // ignore: cast_nullable_to_non_nullable
              as int?,
      sectorId: freezed == sectorId
          ? _value.sectorId
          : sectorId // ignore: cast_nullable_to_non_nullable
              as int?,
      fechaProgramacion: freezed == fechaProgramacion
          ? _value.fechaProgramacion
          : fechaProgramacion // ignore: cast_nullable_to_non_nullable
              as String?,
      fechaEjecucionInicio: freezed == fechaEjecucionInicio
          ? _value.fechaEjecucionInicio
          : fechaEjecucionInicio // ignore: cast_nullable_to_non_nullable
              as String?,
      fechaEjecucionFin: freezed == fechaEjecucionFin
          ? _value.fechaEjecucionFin
          : fechaEjecucionFin // ignore: cast_nullable_to_non_nullable
              as String?,
      estadoOrden: freezed == estadoOrden
          ? _value.estadoOrden
          : estadoOrden // ignore: cast_nullable_to_non_nullable
              as String?,
      insumosUtilizados: freezed == insumosUtilizados
          ? _value.insumosUtilizados
          : insumosUtilizados // ignore: cast_nullable_to_non_nullable
              as String?,
      observacionesGasfitero: freezed == observacionesGasfitero
          ? _value.observacionesGasfitero
          : observacionesGasfitero // ignore: cast_nullable_to_non_nullable
              as String?,
      rutaCarpetaEvidencias: freezed == rutaCarpetaEvidencias
          ? _value.rutaCarpetaEvidencias
          : rutaCarpetaEvidencias // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as String?,
      trabajoEjecutado: freezed == trabajoEjecutado
          ? _value.trabajoEjecutado
          : trabajoEjecutado // ignore: cast_nullable_to_non_nullable
              as String?,
      problemas: freezed == problemas
          ? _value.problemas
          : problemas // ignore: cast_nullable_to_non_nullable
              as String?,
      soluciones: freezed == soluciones
          ? _value.soluciones
          : soluciones // ignore: cast_nullable_to_non_nullable
              as String?,
      comentariosInstrucciones: freezed == comentariosInstrucciones
          ? _value.comentariosInstrucciones
          : comentariosInstrucciones // ignore: cast_nullable_to_non_nullable
              as String?,
      latitud: freezed == latitud
          ? _value.latitud
          : latitud // ignore: cast_nullable_to_non_nullable
              as double?,
      longitud: freezed == longitud
          ? _value.longitud
          : longitud // ignore: cast_nullable_to_non_nullable
              as double?,
      fotosProblemaUrls: null == fotosProblemaUrls
          ? _value.fotosProblemaUrls
          : fotosProblemaUrls // ignore: cast_nullable_to_non_nullable
              as List<String>,
      fotosSolucionUrls: null == fotosSolucionUrls
          ? _value.fotosSolucionUrls
          : fotosSolucionUrls // ignore: cast_nullable_to_non_nullable
              as List<String>,
      reclamo: freezed == reclamo
          ? _value.reclamo
          : reclamo // ignore: cast_nullable_to_non_nullable
              as Reclamo?,
      cuadrilla: freezed == cuadrilla
          ? _value.cuadrilla
          : cuadrilla // ignore: cast_nullable_to_non_nullable
              as Cuadrilla?,
      responsable: freezed == responsable
          ? _value.responsable
          : responsable // ignore: cast_nullable_to_non_nullable
              as Gasfitero?,
      codigoMedidorNuevo: freezed == codigoMedidorNuevo
          ? _value.codigoMedidorNuevo
          : codigoMedidorNuevo // ignore: cast_nullable_to_non_nullable
              as String?,
      instalacionAgua: freezed == instalacionAgua
          ? _value.instalacionAgua
          : instalacionAgua // ignore: cast_nullable_to_non_nullable
              as bool?,
      instalacionDesague: freezed == instalacionDesague
          ? _value.instalacionDesague
          : instalacionDesague // ignore: cast_nullable_to_non_nullable
              as bool?,
      otroTrabajo: freezed == otroTrabajo
          ? _value.otroTrabajo
          : otroTrabajo // ignore: cast_nullable_to_non_nullable
              as String?,
      trabajoAEjecutar: freezed == trabajoAEjecutar
          ? _value.trabajoAEjecutar
          : trabajoAEjecutar // ignore: cast_nullable_to_non_nullable
              as String?,
      ubicacion: freezed == ubicacion
          ? _value.ubicacion
          : ubicacion // ignore: cast_nullable_to_non_nullable
              as String?,
      propietario: freezed == propietario
          ? _value.propietario
          : propietario // ignore: cast_nullable_to_non_nullable
              as String?,
      firmaSupervisorUrl: freezed == firmaSupervisorUrl
          ? _value.firmaSupervisorUrl
          : firmaSupervisorUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      firmaJefeCuadrillaUrl: freezed == firmaJefeCuadrillaUrl
          ? _value.firmaJefeCuadrillaUrl
          : firmaJefeCuadrillaUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      firmaUsuarioUrl: freezed == firmaUsuarioUrl
          ? _value.firmaUsuarioUrl
          : firmaUsuarioUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      supervisorNombre: freezed == supervisorNombre
          ? _value.supervisorNombre
          : supervisorNombre // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }

  /// Create a copy of Os
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ReclamoCopyWith<$Res>? get reclamo {
    if (_value.reclamo == null) {
      return null;
    }

    return $ReclamoCopyWith<$Res>(_value.reclamo!, (value) {
      return _then(_value.copyWith(reclamo: value) as $Val);
    });
  }

  /// Create a copy of Os
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CuadrillaCopyWith<$Res>? get cuadrilla {
    if (_value.cuadrilla == null) {
      return null;
    }

    return $CuadrillaCopyWith<$Res>(_value.cuadrilla!, (value) {
      return _then(_value.copyWith(cuadrilla: value) as $Val);
    });
  }

  /// Create a copy of Os
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $GasfiteroCopyWith<$Res>? get responsable {
    if (_value.responsable == null) {
      return null;
    }

    return $GasfiteroCopyWith<$Res>(_value.responsable!, (value) {
      return _then(_value.copyWith(responsable: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$OsImplCopyWith<$Res> implements $OsCopyWith<$Res> {
  factory _$$OsImplCopyWith(_$OsImpl value, $Res Function(_$OsImpl) then) =
      __$$OsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      String tipoOrden,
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
      List<String> fotosProblemaUrls,
      List<String> fotosSolucionUrls,
      Reclamo? reclamo,
      Cuadrilla? cuadrilla,
      Gasfitero? responsable,
      String? codigoMedidorNuevo,
      bool? instalacionAgua,
      bool? instalacionDesague,
      String? otroTrabajo,
      String? trabajoAEjecutar,
      String? ubicacion,
      String? propietario,
      String? firmaSupervisorUrl,
      String? firmaJefeCuadrillaUrl,
      String? firmaUsuarioUrl,
      String? supervisorNombre});

  @override
  $ReclamoCopyWith<$Res>? get reclamo;
  @override
  $CuadrillaCopyWith<$Res>? get cuadrilla;
  @override
  $GasfiteroCopyWith<$Res>? get responsable;
}

/// @nodoc
class __$$OsImplCopyWithImpl<$Res> extends _$OsCopyWithImpl<$Res, _$OsImpl>
    implements _$$OsImplCopyWith<$Res> {
  __$$OsImplCopyWithImpl(_$OsImpl _value, $Res Function(_$OsImpl) _then)
      : super(_value, _then);

  /// Create a copy of Os
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? tipoOrden = null,
    Object? numeroOrden = freezed,
    Object? reclamoId = freezed,
    Object? supervisorId = freezed,
    Object? cuadrillaId = freezed,
    Object? sectorId = freezed,
    Object? fechaProgramacion = freezed,
    Object? fechaEjecucionInicio = freezed,
    Object? fechaEjecucionFin = freezed,
    Object? estadoOrden = freezed,
    Object? insumosUtilizados = freezed,
    Object? observacionesGasfitero = freezed,
    Object? rutaCarpetaEvidencias = freezed,
    Object? createdAt = freezed,
    Object? trabajoEjecutado = freezed,
    Object? problemas = freezed,
    Object? soluciones = freezed,
    Object? comentariosInstrucciones = freezed,
    Object? latitud = freezed,
    Object? longitud = freezed,
    Object? fotosProblemaUrls = null,
    Object? fotosSolucionUrls = null,
    Object? reclamo = freezed,
    Object? cuadrilla = freezed,
    Object? responsable = freezed,
    Object? codigoMedidorNuevo = freezed,
    Object? instalacionAgua = freezed,
    Object? instalacionDesague = freezed,
    Object? otroTrabajo = freezed,
    Object? trabajoAEjecutar = freezed,
    Object? ubicacion = freezed,
    Object? propietario = freezed,
    Object? firmaSupervisorUrl = freezed,
    Object? firmaJefeCuadrillaUrl = freezed,
    Object? firmaUsuarioUrl = freezed,
    Object? supervisorNombre = freezed,
  }) {
    return _then(_$OsImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      tipoOrden: null == tipoOrden
          ? _value.tipoOrden
          : tipoOrden // ignore: cast_nullable_to_non_nullable
              as String,
      numeroOrden: freezed == numeroOrden
          ? _value.numeroOrden
          : numeroOrden // ignore: cast_nullable_to_non_nullable
              as String?,
      reclamoId: freezed == reclamoId
          ? _value.reclamoId
          : reclamoId // ignore: cast_nullable_to_non_nullable
              as int?,
      supervisorId: freezed == supervisorId
          ? _value.supervisorId
          : supervisorId // ignore: cast_nullable_to_non_nullable
              as int?,
      cuadrillaId: freezed == cuadrillaId
          ? _value.cuadrillaId
          : cuadrillaId // ignore: cast_nullable_to_non_nullable
              as int?,
      sectorId: freezed == sectorId
          ? _value.sectorId
          : sectorId // ignore: cast_nullable_to_non_nullable
              as int?,
      fechaProgramacion: freezed == fechaProgramacion
          ? _value.fechaProgramacion
          : fechaProgramacion // ignore: cast_nullable_to_non_nullable
              as String?,
      fechaEjecucionInicio: freezed == fechaEjecucionInicio
          ? _value.fechaEjecucionInicio
          : fechaEjecucionInicio // ignore: cast_nullable_to_non_nullable
              as String?,
      fechaEjecucionFin: freezed == fechaEjecucionFin
          ? _value.fechaEjecucionFin
          : fechaEjecucionFin // ignore: cast_nullable_to_non_nullable
              as String?,
      estadoOrden: freezed == estadoOrden
          ? _value.estadoOrden
          : estadoOrden // ignore: cast_nullable_to_non_nullable
              as String?,
      insumosUtilizados: freezed == insumosUtilizados
          ? _value.insumosUtilizados
          : insumosUtilizados // ignore: cast_nullable_to_non_nullable
              as String?,
      observacionesGasfitero: freezed == observacionesGasfitero
          ? _value.observacionesGasfitero
          : observacionesGasfitero // ignore: cast_nullable_to_non_nullable
              as String?,
      rutaCarpetaEvidencias: freezed == rutaCarpetaEvidencias
          ? _value.rutaCarpetaEvidencias
          : rutaCarpetaEvidencias // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as String?,
      trabajoEjecutado: freezed == trabajoEjecutado
          ? _value.trabajoEjecutado
          : trabajoEjecutado // ignore: cast_nullable_to_non_nullable
              as String?,
      problemas: freezed == problemas
          ? _value.problemas
          : problemas // ignore: cast_nullable_to_non_nullable
              as String?,
      soluciones: freezed == soluciones
          ? _value.soluciones
          : soluciones // ignore: cast_nullable_to_non_nullable
              as String?,
      comentariosInstrucciones: freezed == comentariosInstrucciones
          ? _value.comentariosInstrucciones
          : comentariosInstrucciones // ignore: cast_nullable_to_non_nullable
              as String?,
      latitud: freezed == latitud
          ? _value.latitud
          : latitud // ignore: cast_nullable_to_non_nullable
              as double?,
      longitud: freezed == longitud
          ? _value.longitud
          : longitud // ignore: cast_nullable_to_non_nullable
              as double?,
      fotosProblemaUrls: null == fotosProblemaUrls
          ? _value._fotosProblemaUrls
          : fotosProblemaUrls // ignore: cast_nullable_to_non_nullable
              as List<String>,
      fotosSolucionUrls: null == fotosSolucionUrls
          ? _value._fotosSolucionUrls
          : fotosSolucionUrls // ignore: cast_nullable_to_non_nullable
              as List<String>,
      reclamo: freezed == reclamo
          ? _value.reclamo
          : reclamo // ignore: cast_nullable_to_non_nullable
              as Reclamo?,
      cuadrilla: freezed == cuadrilla
          ? _value.cuadrilla
          : cuadrilla // ignore: cast_nullable_to_non_nullable
              as Cuadrilla?,
      responsable: freezed == responsable
          ? _value.responsable
          : responsable // ignore: cast_nullable_to_non_nullable
              as Gasfitero?,
      codigoMedidorNuevo: freezed == codigoMedidorNuevo
          ? _value.codigoMedidorNuevo
          : codigoMedidorNuevo // ignore: cast_nullable_to_non_nullable
              as String?,
      instalacionAgua: freezed == instalacionAgua
          ? _value.instalacionAgua
          : instalacionAgua // ignore: cast_nullable_to_non_nullable
              as bool?,
      instalacionDesague: freezed == instalacionDesague
          ? _value.instalacionDesague
          : instalacionDesague // ignore: cast_nullable_to_non_nullable
              as bool?,
      otroTrabajo: freezed == otroTrabajo
          ? _value.otroTrabajo
          : otroTrabajo // ignore: cast_nullable_to_non_nullable
              as String?,
      trabajoAEjecutar: freezed == trabajoAEjecutar
          ? _value.trabajoAEjecutar
          : trabajoAEjecutar // ignore: cast_nullable_to_non_nullable
              as String?,
      ubicacion: freezed == ubicacion
          ? _value.ubicacion
          : ubicacion // ignore: cast_nullable_to_non_nullable
              as String?,
      propietario: freezed == propietario
          ? _value.propietario
          : propietario // ignore: cast_nullable_to_non_nullable
              as String?,
      firmaSupervisorUrl: freezed == firmaSupervisorUrl
          ? _value.firmaSupervisorUrl
          : firmaSupervisorUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      firmaJefeCuadrillaUrl: freezed == firmaJefeCuadrillaUrl
          ? _value.firmaJefeCuadrillaUrl
          : firmaJefeCuadrillaUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      firmaUsuarioUrl: freezed == firmaUsuarioUrl
          ? _value.firmaUsuarioUrl
          : firmaUsuarioUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      supervisorNombre: freezed == supervisorNombre
          ? _value.supervisorNombre
          : supervisorNombre // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$OsImpl implements _Os {
  const _$OsImpl(
      {required this.id,
      this.tipoOrden = 'OS',
      this.numeroOrden,
      this.reclamoId,
      this.supervisorId,
      this.cuadrillaId,
      this.sectorId,
      this.fechaProgramacion,
      this.fechaEjecucionInicio,
      this.fechaEjecucionFin,
      this.estadoOrden,
      this.insumosUtilizados,
      this.observacionesGasfitero,
      this.rutaCarpetaEvidencias,
      this.createdAt,
      this.trabajoEjecutado,
      this.problemas,
      this.soluciones,
      this.comentariosInstrucciones,
      this.latitud,
      this.longitud,
      final List<String> fotosProblemaUrls = const [],
      final List<String> fotosSolucionUrls = const [],
      this.reclamo,
      this.cuadrilla,
      this.responsable,
      this.codigoMedidorNuevo,
      this.instalacionAgua,
      this.instalacionDesague,
      this.otroTrabajo,
      this.trabajoAEjecutar,
      this.ubicacion,
      this.propietario,
      this.firmaSupervisorUrl,
      this.firmaJefeCuadrillaUrl,
      this.firmaUsuarioUrl,
      this.supervisorNombre})
      : _fotosProblemaUrls = fotosProblemaUrls,
        _fotosSolucionUrls = fotosSolucionUrls;

  @override
  final int id;

  /// `OS` (Mantenimiento, nace de un reclamo) u `OT` (Distribución,
  /// instalaciones). Las órdenes antiguas llegan sin tipo: son O.S.
  @override
  @JsonKey()
  final String tipoOrden;
  @override
  final String? numeroOrden;
  @override
  final int? reclamoId;
  @override
  final int? supervisorId;
  @override
  final int? cuadrillaId;
  @override
  final int? sectorId;
  @override
  final String? fechaProgramacion;
  @override
  final String? fechaEjecucionInicio;
  @override
  final String? fechaEjecucionFin;
  @override
  final String? estadoOrden;
  @override
  final String? insumosUtilizados;
  @override
  final String? observacionesGasfitero;
  @override
  final String? rutaCarpetaEvidencias;
  @override
  final String? createdAt;
  @override
  final String? trabajoEjecutado;
  @override
  final String? problemas;
  @override
  final String? soluciones;
  @override
  final String? comentariosInstrucciones;
  @override
  final double? latitud;
  @override
  final double? longitud;
  final List<String> _fotosProblemaUrls;
  @override
  @JsonKey()
  List<String> get fotosProblemaUrls {
    if (_fotosProblemaUrls is EqualUnmodifiableListView)
      return _fotosProblemaUrls;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_fotosProblemaUrls);
  }

  final List<String> _fotosSolucionUrls;
  @override
  @JsonKey()
  List<String> get fotosSolucionUrls {
    if (_fotosSolucionUrls is EqualUnmodifiableListView)
      return _fotosSolucionUrls;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_fotosSolucionUrls);
  }

  @override
  final Reclamo? reclamo;
  @override
  final Cuadrilla? cuadrilla;
  @override
  final Gasfitero? responsable;
// --- Solo O.T. (Distribución) ---
  @override
  final String? codigoMedidorNuevo;
  @override
  final bool? instalacionAgua;
  @override
  final bool? instalacionDesague;
  @override
  final String? otroTrabajo;
  @override
  final String? trabajoAEjecutar;
  @override
  final String? ubicacion;
  @override
  final String? propietario;

  /// Firma del supervisor de Distribución. Opcional: puede no venir.
  @override
  final String? firmaSupervisorUrl;

  /// Firma del jefe de cuadrilla registrada al cerrar la O.T.
  @override
  final String? firmaJefeCuadrillaUrl;

  /// Firma de conformidad del usuario que recibió el trabajo (opcional).
  @override
  final String? firmaUsuarioUrl;
  @override
  final String? supervisorNombre;

  @override
  String toString() {
    return 'Os(id: $id, tipoOrden: $tipoOrden, numeroOrden: $numeroOrden, reclamoId: $reclamoId, supervisorId: $supervisorId, cuadrillaId: $cuadrillaId, sectorId: $sectorId, fechaProgramacion: $fechaProgramacion, fechaEjecucionInicio: $fechaEjecucionInicio, fechaEjecucionFin: $fechaEjecucionFin, estadoOrden: $estadoOrden, insumosUtilizados: $insumosUtilizados, observacionesGasfitero: $observacionesGasfitero, rutaCarpetaEvidencias: $rutaCarpetaEvidencias, createdAt: $createdAt, trabajoEjecutado: $trabajoEjecutado, problemas: $problemas, soluciones: $soluciones, comentariosInstrucciones: $comentariosInstrucciones, latitud: $latitud, longitud: $longitud, fotosProblemaUrls: $fotosProblemaUrls, fotosSolucionUrls: $fotosSolucionUrls, reclamo: $reclamo, cuadrilla: $cuadrilla, responsable: $responsable, codigoMedidorNuevo: $codigoMedidorNuevo, instalacionAgua: $instalacionAgua, instalacionDesague: $instalacionDesague, otroTrabajo: $otroTrabajo, trabajoAEjecutar: $trabajoAEjecutar, ubicacion: $ubicacion, propietario: $propietario, firmaSupervisorUrl: $firmaSupervisorUrl, firmaJefeCuadrillaUrl: $firmaJefeCuadrillaUrl, firmaUsuarioUrl: $firmaUsuarioUrl, supervisorNombre: $supervisorNombre)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OsImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.tipoOrden, tipoOrden) ||
                other.tipoOrden == tipoOrden) &&
            (identical(other.numeroOrden, numeroOrden) ||
                other.numeroOrden == numeroOrden) &&
            (identical(other.reclamoId, reclamoId) ||
                other.reclamoId == reclamoId) &&
            (identical(other.supervisorId, supervisorId) ||
                other.supervisorId == supervisorId) &&
            (identical(other.cuadrillaId, cuadrillaId) ||
                other.cuadrillaId == cuadrillaId) &&
            (identical(other.sectorId, sectorId) ||
                other.sectorId == sectorId) &&
            (identical(other.fechaProgramacion, fechaProgramacion) ||
                other.fechaProgramacion == fechaProgramacion) &&
            (identical(other.fechaEjecucionInicio, fechaEjecucionInicio) ||
                other.fechaEjecucionInicio == fechaEjecucionInicio) &&
            (identical(other.fechaEjecucionFin, fechaEjecucionFin) ||
                other.fechaEjecucionFin == fechaEjecucionFin) &&
            (identical(other.estadoOrden, estadoOrden) ||
                other.estadoOrden == estadoOrden) &&
            (identical(other.insumosUtilizados, insumosUtilizados) ||
                other.insumosUtilizados == insumosUtilizados) &&
            (identical(other.observacionesGasfitero, observacionesGasfitero) ||
                other.observacionesGasfitero == observacionesGasfitero) &&
            (identical(other.rutaCarpetaEvidencias, rutaCarpetaEvidencias) ||
                other.rutaCarpetaEvidencias == rutaCarpetaEvidencias) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.trabajoEjecutado, trabajoEjecutado) ||
                other.trabajoEjecutado == trabajoEjecutado) &&
            (identical(other.problemas, problemas) ||
                other.problemas == problemas) &&
            (identical(other.soluciones, soluciones) ||
                other.soluciones == soluciones) &&
            (identical(
                    other.comentariosInstrucciones, comentariosInstrucciones) ||
                other.comentariosInstrucciones == comentariosInstrucciones) &&
            (identical(other.latitud, latitud) || other.latitud == latitud) &&
            (identical(other.longitud, longitud) ||
                other.longitud == longitud) &&
            const DeepCollectionEquality()
                .equals(other._fotosProblemaUrls, _fotosProblemaUrls) &&
            const DeepCollectionEquality()
                .equals(other._fotosSolucionUrls, _fotosSolucionUrls) &&
            (identical(other.reclamo, reclamo) || other.reclamo == reclamo) &&
            (identical(other.cuadrilla, cuadrilla) ||
                other.cuadrilla == cuadrilla) &&
            (identical(other.responsable, responsable) ||
                other.responsable == responsable) &&
            (identical(other.codigoMedidorNuevo, codigoMedidorNuevo) ||
                other.codigoMedidorNuevo == codigoMedidorNuevo) &&
            (identical(other.instalacionAgua, instalacionAgua) ||
                other.instalacionAgua == instalacionAgua) &&
            (identical(other.instalacionDesague, instalacionDesague) ||
                other.instalacionDesague == instalacionDesague) &&
            (identical(other.otroTrabajo, otroTrabajo) ||
                other.otroTrabajo == otroTrabajo) &&
            (identical(other.trabajoAEjecutar, trabajoAEjecutar) ||
                other.trabajoAEjecutar == trabajoAEjecutar) &&
            (identical(other.ubicacion, ubicacion) ||
                other.ubicacion == ubicacion) &&
            (identical(other.propietario, propietario) ||
                other.propietario == propietario) &&
            (identical(other.firmaSupervisorUrl, firmaSupervisorUrl) ||
                other.firmaSupervisorUrl == firmaSupervisorUrl) &&
            (identical(other.firmaJefeCuadrillaUrl, firmaJefeCuadrillaUrl) ||
                other.firmaJefeCuadrillaUrl == firmaJefeCuadrillaUrl) &&
            (identical(other.firmaUsuarioUrl, firmaUsuarioUrl) ||
                other.firmaUsuarioUrl == firmaUsuarioUrl) &&
            (identical(other.supervisorNombre, supervisorNombre) ||
                other.supervisorNombre == supervisorNombre));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        tipoOrden,
        numeroOrden,
        reclamoId,
        supervisorId,
        cuadrillaId,
        sectorId,
        fechaProgramacion,
        fechaEjecucionInicio,
        fechaEjecucionFin,
        estadoOrden,
        insumosUtilizados,
        observacionesGasfitero,
        rutaCarpetaEvidencias,
        createdAt,
        trabajoEjecutado,
        problemas,
        soluciones,
        comentariosInstrucciones,
        latitud,
        longitud,
        const DeepCollectionEquality().hash(_fotosProblemaUrls),
        const DeepCollectionEquality().hash(_fotosSolucionUrls),
        reclamo,
        cuadrilla,
        responsable,
        codigoMedidorNuevo,
        instalacionAgua,
        instalacionDesague,
        otroTrabajo,
        trabajoAEjecutar,
        ubicacion,
        propietario,
        firmaSupervisorUrl,
        firmaJefeCuadrillaUrl,
        firmaUsuarioUrl,
        supervisorNombre
      ]);

  /// Create a copy of Os
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OsImplCopyWith<_$OsImpl> get copyWith =>
      __$$OsImplCopyWithImpl<_$OsImpl>(this, _$identity);
}

abstract class _Os implements Os {
  const factory _Os(
      {required final int id,
      final String tipoOrden,
      final String? numeroOrden,
      final int? reclamoId,
      final int? supervisorId,
      final int? cuadrillaId,
      final int? sectorId,
      final String? fechaProgramacion,
      final String? fechaEjecucionInicio,
      final String? fechaEjecucionFin,
      final String? estadoOrden,
      final String? insumosUtilizados,
      final String? observacionesGasfitero,
      final String? rutaCarpetaEvidencias,
      final String? createdAt,
      final String? trabajoEjecutado,
      final String? problemas,
      final String? soluciones,
      final String? comentariosInstrucciones,
      final double? latitud,
      final double? longitud,
      final List<String> fotosProblemaUrls,
      final List<String> fotosSolucionUrls,
      final Reclamo? reclamo,
      final Cuadrilla? cuadrilla,
      final Gasfitero? responsable,
      final String? codigoMedidorNuevo,
      final bool? instalacionAgua,
      final bool? instalacionDesague,
      final String? otroTrabajo,
      final String? trabajoAEjecutar,
      final String? ubicacion,
      final String? propietario,
      final String? firmaSupervisorUrl,
      final String? firmaJefeCuadrillaUrl,
      final String? firmaUsuarioUrl,
      final String? supervisorNombre}) = _$OsImpl;

  @override
  int get id;

  /// `OS` (Mantenimiento, nace de un reclamo) u `OT` (Distribución,
  /// instalaciones). Las órdenes antiguas llegan sin tipo: son O.S.
  @override
  String get tipoOrden;
  @override
  String? get numeroOrden;
  @override
  int? get reclamoId;
  @override
  int? get supervisorId;
  @override
  int? get cuadrillaId;
  @override
  int? get sectorId;
  @override
  String? get fechaProgramacion;
  @override
  String? get fechaEjecucionInicio;
  @override
  String? get fechaEjecucionFin;
  @override
  String? get estadoOrden;
  @override
  String? get insumosUtilizados;
  @override
  String? get observacionesGasfitero;
  @override
  String? get rutaCarpetaEvidencias;
  @override
  String? get createdAt;
  @override
  String? get trabajoEjecutado;
  @override
  String? get problemas;
  @override
  String? get soluciones;
  @override
  String? get comentariosInstrucciones;
  @override
  double? get latitud;
  @override
  double? get longitud;
  @override
  List<String> get fotosProblemaUrls;
  @override
  List<String> get fotosSolucionUrls;
  @override
  Reclamo? get reclamo;
  @override
  Cuadrilla? get cuadrilla;
  @override
  Gasfitero? get responsable; // --- Solo O.T. (Distribución) ---
  @override
  String? get codigoMedidorNuevo;
  @override
  bool? get instalacionAgua;
  @override
  bool? get instalacionDesague;
  @override
  String? get otroTrabajo;
  @override
  String? get trabajoAEjecutar;
  @override
  String? get ubicacion;
  @override
  String? get propietario;

  /// Firma del supervisor de Distribución. Opcional: puede no venir.
  @override
  String? get firmaSupervisorUrl;

  /// Firma del jefe de cuadrilla registrada al cerrar la O.T.
  @override
  String? get firmaJefeCuadrillaUrl;

  /// Firma de conformidad del usuario que recibió el trabajo (opcional).
  @override
  String? get firmaUsuarioUrl;
  @override
  String? get supervisorNombre;

  /// Create a copy of Os
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OsImplCopyWith<_$OsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
