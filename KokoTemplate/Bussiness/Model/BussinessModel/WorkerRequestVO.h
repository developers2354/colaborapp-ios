//
//  WorkerRequestVO.h
//  KokoTemplate
//
//  Created by Sergio on 4/12/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface WorkerRequestVO : BaseWSResponseVO

@property (nonatomic, assign) int CLV_CONTROL;
@property (nonatomic, strong) NSString *FCierre;
@property (nonatomic, assign) int autorizado;
@property (nonatomic, assign) int clv_estatus;
@property (nonatomic, assign) int clv_solicitud;
@property (nonatomic, strong) NSString *des_motivo;
@property (nonatomic, strong) NSString *estatus;
@property (nonatomic, strong) NSString *fecha;
@property (nonatomic, strong) NSString *fecha_rechazo;
@property (nonatomic, strong) NSString *fechaautoriza;
@property (nonatomic, strong) NSString *fecharegreso;
@property (nonatomic, strong) NSString *fechasalida;
@property (nonatomic, strong) NSString *importe;
@property (nonatomic, strong) NSString *nom_motivo;
@property (nonatomic, strong) NSString *nombreautorizo;
@property (nonatomic, strong) NSString *nomviajero;
@property (nonatomic, strong) NSString *nom_viajero;
@property (nonatomic, assign) int num_autorizo;
@property (nonatomic, assign) int num_destino;
@property (nonatomic, assign) int num_origen;
@property (nonatomic, assign) int num_rechazo;
@property (nonatomic, assign) int numeviajero;
@property (nonatomic, strong) NSString *num_viajero;
@property (nonatomic, strong) NSString *numviajero;
@property (nonatomic, strong) NSString *rutapago;
@property (nonatomic, assign) int tipo;
@property (nonatomic, strong) NSString *des_solicitud;
@property (nonatomic, strong) NSString *itinerario;
@property (nonatomic, strong) NSString *empalme;
@property (nonatomic, strong) NSString *des_color;
@property (nonatomic, strong) NSString *des_colorletra;
@property (nonatomic, strong) NSString *control;
@property (nonatomic, assign) int estado;
@property (nonatomic, strong) NSString *clv_estatus_string;
@property (nonatomic, strong) NSString *fec_regreso;
@property (nonatomic, strong) NSString *fec_salida;
@property (nonatomic, strong) NSString *razon_viaje;
@property (nonatomic, strong) NSString *nom_estatus;
@property (nonatomic, assign) int clv_mes;
@property (nonatomic, strong) NSString *des_mes;
@property (nonatomic, assign) int numSolicitud;
@property (nonatomic, strong) NSString *num_empleados;
@property (nonatomic, strong) NSString *subseccion_nombre;
@property (nonatomic, assign) int idu_seccion;
@property (nonatomic, strong) NSString *nombreImagen;

@end

NS_ASSUME_NONNULL_END
