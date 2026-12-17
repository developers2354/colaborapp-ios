//
//  RetiroVO.h
//  KokoTemplate
//
//  Created by Sergio on 3/15/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface RetiroVO : BaseWSResponseVO

@property (nonatomic, assign) float imp_ahorroadicional;
@property (nonatomic, assign) float imp_ahorroadiciona;
@property (nonatomic, assign) float imp_margencredito;
@property (nonatomic, assign) float imp_total;
@property (nonatomic, assign) float imp_cuentacorriente;
@property (nonatomic, assign) float imp_fondotrabajador;
@property (nonatomic, strong) NSString *des_cambiar;
@property (nonatomic, strong) NSString *des_mensaje;
@property (nonatomic, strong) NSString *des_proceso;
@property (nonatomic, strong) NSString *fec_captura;
@property (nonatomic, strong) NSString *hrs_captura;
@property (nonatomic, strong) NSString *des_abonoProceso;
@property (nonatomic, assign) int clv_clave;
@property (nonatomic, assign) NSString *clv_folio;
@property (nonatomic, assign) int clv_retirocuentacorriente;
@property (nonatomic, assign) int clv_retiroahorroadicional;
@property (nonatomic, assign) int clv_retirofondotrabajador;
@property (nonatomic, assign) int opc_retiroenlinea;
@property (nonatomic, assign) NSString *clv_folioahorro;
@property (nonatomic, strong) NSString *formapago;
@property (nonatomic, strong) NSString *formapagoahorro;
@property (nonatomic, assign) int opc_filiales;
@property (nonatomic, strong) NSString *des_bloqueoAhorro;
@property (nonatomic, strong) NSString *des_colorletra;

@end

NS_ASSUME_NONNULL_END
