//
//  PayOutControlVO.h
//  KokoTemplate
//
//  Created by Sergio on 4/12/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface PayOutControlVO : BaseWSResponseVO

@property (nonatomic, assign) int *numvaiejro;
@property (nonatomic, strong) NSString *nomviajero;
@property (nonatomic, strong) NSString *control;
@property (nonatomic, assign) int estado;
@property (nonatomic, strong) NSString *clv_estatus;
@property (nonatomic, strong) NSString *estatus;
@property (nonatomic, strong) NSString *fec_regreso;
@property (nonatomic, strong) NSString *fec_salida;
@property (nonatomic, strong) NSString *itinerario;
@property (nonatomic, strong) NSString *razon_viaje;

@end

NS_ASSUME_NONNULL_END
