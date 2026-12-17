//
//  ActiveControlsPayOut.h
//  KokoTemplate
//
//  Created by Sergio on 4/12/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface ActiveControlsPayOut : BaseWSResponseVO

@property (nonatomic, strong) NSString *idu_estatus_factura;
@property (nonatomic, strong) NSString *nom_estatus_liq;
@property (nonatomic, strong) NSString *num_centro;
@property (nonatomic, strong) NSString *nom_centro;

@property (nonatomic, strong) NSString *clv_mes;
@property (nonatomic, strong) NSString *des_mes;
@property (nonatomic, strong) NSString *num_empleados;

@end

NS_ASSUME_NONNULL_END
