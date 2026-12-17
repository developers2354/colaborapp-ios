//
//  SavingFund.h
//  KokoTemplate
//
//  Created by Sergio on 7/9/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

@interface SavingFund : BaseWSResponseVO

@property (nonatomic, strong) NSString *ahorroAdicional;
@property (nonatomic, strong) NSString *cuentaCorriente;
@property (nonatomic, strong) NSString *fondoEmpresa;
@property (nonatomic, strong) NSString *fondoTrabajador;
@property (nonatomic, strong) NSString *margenCompra;
@property (nonatomic, strong) NSString *margenCredito;
@property (nonatomic, strong) NSString *subseccion_nombre;
@property (nonatomic, strong) NSString *aerEName;
@property (nonatomic, strong) NSString *aerEValue;
@property (nonatomic, strong) NSString *aerTName;
@property (nonatomic, strong) NSString *aerTValue;
@property (nonatomic, assign) int idu_seccion;
@property (nonatomic, strong) NSString *nombreImagen;

@end
