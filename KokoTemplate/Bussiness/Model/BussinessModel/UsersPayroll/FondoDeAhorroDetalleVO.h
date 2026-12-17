//
//  FondoDeAhorroDetalleVO.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 16/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface FondoDeAhorroDetalleVO : BaseWSResponseVO
@property (nonatomic, strong) NSString *mainTitle;
@property (nonatomic, strong) NSString *mainAmmount;
// Ahorro Adicional 1
@property (nonatomic, strong) NSString *ahorroadicional;
@property (nonatomic, strong) NSString *ahorroadicionaldes;
// Ahorro Adicional 2
@property (nonatomic, strong) NSString *ahorroadicional2;
@property (nonatomic, strong) NSString *ahorroadicional2des;
// AUTOCOMP
@property (nonatomic, strong) NSString *auntocopdes;
@property (nonatomic, strong) NSString *auntocopimp;
// Cuenta Corriente
@property (nonatomic, strong) NSString *CuentaCorrientedes;
@property (nonatomic, strong) NSString *CuentaCorrienteimp;
// Faer Colaborador
@property (nonatomic, strong) NSString *faerColaboradorDes;
@property (nonatomic, strong) NSString *faerdesimpempleado;
// FAER Empresa
@property (nonatomic, strong) NSString *faerEmpresaDes;
@property (nonatomic, strong) NSString *faerdesimpempresa;
// FONDO EMPRESA
@property (nonatomic, strong) NSString *fondoEmpdes;
@property (nonatomic, strong) NSString *fondoEmpimp;
// FONDO Trabajadores
@property (nonatomic, strong) NSString *fondotrabajado;
@property (nonatomic, strong) NSString *fondotrabajadordes;
// Margenes
@property (nonatomic, strong) NSString *margen_Credito_des;
@property (nonatomic, strong) NSString *margen_Credito_imp;
@property (nonatomic, strong) NSString *margen_Compra_des;
@property (nonatomic, strong) NSString *margen_Compra_imp;

@end
