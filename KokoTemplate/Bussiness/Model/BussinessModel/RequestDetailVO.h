//
//  RequestDetailVO.h
//  KokoTemplate
//
//  Created by Sergio on 4/12/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface RequestDetailVO : BaseWSResponseVO

@property (nonatomic, assign) int idu_tipoGasto;
@property (nonatomic, strong) NSString *des_tipoGasto;
@property (nonatomic, strong) NSString *imp_total;
@property (nonatomic, assign) int clv_editar;

@property (nonatomic, assign) int idu_motivo;
@property (nonatomic, strong) NSString *des_motivo;
@property (nonatomic, strong) NSString *des_especificacion;
@property (nonatomic, assign) int clv_subcuenta;
@property (nonatomic, assign) int num_subcuenta;
@property (nonatomic, strong) NSString *des_subcuenta;

@property (nonatomic, assign) int id_itinerario;
@property (nonatomic, strong) NSString *fec_salida;
@property (nonatomic, strong) NSString *fec_cambio;
@property (nonatomic, strong) NSString *des_ciudadO;
@property (nonatomic, strong) NSString *des_ciudadD;
@property (nonatomic, assign) int num_noches;
@property (nonatomic, assign) int clv_transporte;
@property (nonatomic, assign) int num_ciudadO;
@property (nonatomic, assign) int num_ciudadD;

@property (nonatomic, assign) int total_viajeros;
@property (nonatomic, assign) int num_colaborador;
@property (nonatomic, strong) NSString *nom_colaborador;
@property (nonatomic, assign) int num_centro;
@property (nonatomic, strong) NSString *nom_centro;
@property (nonatomic, assign) int num_puesto;
@property (nonatomic, strong) NSString *nom_puesto;
@property (nonatomic, strong) NSString *empalme;

@property (nonatomic, assign) int idu_tipoHospedaje;
@property (nonatomic, strong) NSString *des_tipoHospedaje;

@property (nonatomic, strong) NSString *des_observacionesColaborador;
@property (nonatomic, strong) NSString *des_observacionesGerente;

@property (nonatomic, strong) NSString *fec_deposito;
@property (nonatomic, strong) NSString *desc_movimiento;
@property (nonatomic, strong) NSString *importe;
@property (nonatomic, strong) NSString *total;

@property (nonatomic, strong) NSString *totalAutorizado;
@property (nonatomic, strong) NSString *totalComprobado;
@property (nonatomic, strong) NSString *totalFaltante;

@property (nonatomic, strong) NSString *saldo_total;

@end

NS_ASSUME_NONNULL_END
