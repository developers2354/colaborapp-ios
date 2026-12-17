//
//  DatosPensionVO.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 09/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface DatosPensionVO : BaseWSResponseVO

// Nomina Detalle

@property(nonatomic, strong) NSString *capellidomaterno;
@property(nonatomic, strong) NSString *capellidopaterno;
@property(nonatomic, strong) NSString *ccorreoempleado;
@property(nonatomic, strong) NSString *ccurp;
@property(nonatomic, strong) NSString *cdesccentro;
@property(nonatomic, strong) NSString *cdescciudad;
@property(nonatomic, strong) NSString *cdescrutapago;
@property(nonatomic, strong) NSString *cnombre;
@property(nonatomic, strong) NSString *cnombreempresa;
@property(nonatomic, strong) NSString *cnumafiliacion;
@property(nonatomic, strong) NSString *crfc;
@property(nonatomic, strong) NSString *ctarjetabanco;
@property(nonatomic, strong) NSString *ctarjetadespensa;
@property(nonatomic, strong) NSString *dfechafinal;
@property(nonatomic, strong) NSString *dfechainicio;
@property(nonatomic, strong) NSString *fechaalta;
@property(nonatomic, strong) NSNumber *icentro;
@property(nonatomic, strong) NSNumber *iempleado;
@property(nonatomic, strong) NSNumber *importeseguros;
@property(nonatomic, strong) NSNumber *inumciudad;
@property(nonatomic, strong) NSNumber *inumeroempresa;
@property(nonatomic, strong) NSString *msueldomensual;
@property(nonatomic, strong) NSString *mtotalapagar;
@property(nonatomic, strong) NSString *mtotaldespensa;
@property(nonatomic, strong) NSString *mtotalegresos;
@property(nonatomic, strong) NSString *mtotalingresos;
@property(nonatomic, strong) NSNumber *numeroseguros;

@property(nonatomic, strong) NSMutableArray *IngresosEgresos;

@end
