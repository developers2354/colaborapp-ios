//
//  ManagerHolidaysLapse.h
//  KokoTemplate
//
//  Created by Sergio on 7/16/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface ManagerHolidaysLapse : BaseWSResponseVO

@property (nonatomic, assign) int num_empleado;
@property (nonatomic, strong) NSString *nom_empleado;
@property (nonatomic, assign) int idu_estatus;
@property (nonatomic, strong) NSString *nom_estaus;
@property (nonatomic, strong) NSString *color;
@property (nonatomic, strong) NSString *num_dias;
@property (nonatomic, strong) NSString *fec_ini;
@property (nonatomic, strong) NSString *fec_fin;
@property (nonatomic, assign) int idu_folio;
@property (nonatomic, strong) NSString *fotoperfil;

@end

NS_ASSUME_NONNULL_END
