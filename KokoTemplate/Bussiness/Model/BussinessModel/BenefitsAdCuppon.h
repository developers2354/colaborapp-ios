//
//  BenefitsAdCuppon.h
//  KokoTemplate
//
//  Created by Sergio on 11/1/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface BenefitsAdCuppon : BaseWSResponseVO

@property (nonatomic, strong) NSString *descuento;
@property (nonatomic, strong) NSString *direccion;
@property (nonatomic, strong) NSString *empresa;
@property (nonatomic, strong) NSString *nota;
@property (nonatomic, strong) NSString *telefono;
@property (nonatomic, strong) NSString *ruta;

@end

NS_ASSUME_NONNULL_END
