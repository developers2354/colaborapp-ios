//
//  ManagerHolidayVO.h
//  KokoTemplate
//
//  Created by Sergio on 7/3/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"
#import "ManagerCenterHolidayVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface ManagerHolidayVO : BaseWSResponseVO

@property (nonatomic, assign) long long num_centro;
@property (nonatomic, strong) NSString *nom_centro;
@property (nonatomic, strong) NSString *fotoperfil;
@property (nonatomic, strong) NSString *nom_empleado;
@property (nonatomic, assign) int num_empleado;
@property (nonatomic, strong) NSString *clv_mensaje;
@property (nonatomic, strong) NSString *des_mensaje;
@property (nonatomic, assign) int idu_marca;
@property (nonatomic, assign) int idu_estatus;
@property (nonatomic, assign) long long idu_folio;
@property (nonatomic, strong) NSString *fec_ini;
@property (nonatomic, strong) NSString *fec_fin;
@property (nonatomic, strong) NSString *nom_empmarca;
@property (nonatomic, assign) int num_empmarca;
@property (nonatomic, strong) NSString *color;
@property (nonatomic, strong) NSString *colorletra;
@property (nonatomic, strong) NSString *nom_estatus;
@property (nonatomic, strong) NSString *personId;
@property (nonatomic, strong) NSString *assignmentId;
@property (nonatomic, strong) NSString *assignmentNumber;
@property (nonatomic, strong) NSString *legalEntityId;

@end

NS_ASSUME_NONNULL_END
