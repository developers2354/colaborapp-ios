//
//  SavingsVO.h
//  KokoTemplate
//
//  Created by Sergio on 3/21/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface SavingsVO : BaseWSResponseVO

@property (nonatomic, assign) int imp_cuotaahorro;
@property (nonatomic, assign) int imp_cuotaproceso;
@property (nonatomic, assign) int imp_maximo;
@property (nonatomic, strong) NSString *des_maximo;
@property (nonatomic, strong) NSString *des_titulo;
@property (nonatomic, strong) NSString *des_actual;
@property (nonatomic, strong) NSString *des_proceso;
@property (nonatomic, strong) NSString *des_ahorro;
@property (nonatomic, strong) NSString *des_cuota;
@property (nonatomic, strong) NSString *des_mensaje;

@end

NS_ASSUME_NONNULL_END
