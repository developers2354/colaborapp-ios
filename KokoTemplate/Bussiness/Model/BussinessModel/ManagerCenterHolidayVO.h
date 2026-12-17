//
//  ManagerCenterHolidayVO.h
//  KokoTemplate
//
//  Created by Sergio on 7/3/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface ManagerCenterHolidayVO : BaseWSResponseVO

@property (nonatomic, assign) int num_centro;
@property (nonatomic, strong) NSString *nom_centro;
@property (nonatomic, strong) NSString *fotoperfil;
@property (nonatomic, strong) NSString *nom_empleado;
@property (nonatomic, assign) int num_empleado;

@end

NS_ASSUME_NONNULL_END
