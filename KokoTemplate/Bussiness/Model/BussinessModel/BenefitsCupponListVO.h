//
//  BenefitsCupponListVO.h
//  KokoTemplate
//
//  Created by Sergio on 10/30/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface BenefitsCupponListVO : BaseWSResponseVO

@property (nonatomic, strong) NSString *descripciondes; // Campo legacy
@property (nonatomic, strong) NSString *descripcionDes; // Campo nuevo v2 (camelCase)
@property (nonatomic, strong) NSString *descuento;
@property (nonatomic, assign) int idempresa; // Campo legacy
@property (nonatomic, assign) int id_empresa; // Campo legacy
@property (nonatomic, assign) int idEmpresa; // Campo nuevo v2 (camelCase)
@property (nonatomic, strong) NSString *ruta;

@end

NS_ASSUME_NONNULL_END
