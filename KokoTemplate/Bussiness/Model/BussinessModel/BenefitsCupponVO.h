//
//  BenefitsCupponVO.h
//  KokoTemplate
//
//  Created by Sergio on 10/31/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface BenefitsCupponVO : BaseWSResponseVO

@property (nonatomic, assign) int activo;
@property (nonatomic, strong) NSString *aplica;
@property (nonatomic, assign) int cve;
@property (nonatomic, strong) NSString *descuento;
@property (nonatomic, strong) NSString *des_descripcionapp; // Campo legacy
@property (nonatomic, strong) NSString *desDescripcionapp; // Campo nuevo v2 (camelCase)
@property (nonatomic, strong) NSString *domicilio;
@property (nonatomic, strong) NSString *empresa;
@property (nonatomic, strong) NSString *fecha_fin; // Campo legacy
@property (nonatomic, strong) NSString *fechaFin; // Campo nuevo v2 (camelCase)
@property (nonatomic, strong) NSString *fecha_ini; // Campo legacy
@property (nonatomic, strong) NSString *fechaIni; // Campo nuevo v2 (camelCase)
@property (nonatomic, strong) NSString *id_empresa; // Campo legacy
@property (nonatomic, strong) NSString *idEmpresa; // Campo nuevo v2 (camelCase)
@property (nonatomic, strong) NSString *nota;
@property (nonatomic, strong) NSString *requisitos;
@property (nonatomic, strong) NSString *ruta;
@property (nonatomic, assign) int servicios;
@property (nonatomic, strong) NSString *telefono;
@property (nonatomic, assign) int vigencia;

@end

NS_ASSUME_NONNULL_END
