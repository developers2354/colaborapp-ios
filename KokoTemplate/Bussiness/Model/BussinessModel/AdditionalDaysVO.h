//
//  AdditionalDaysVO.h
//  KokoTemplate
//
//  Created by Sergio on 7/23/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface AdditionalDaysVO : BaseWSResponseVO

@property (nonatomic, assign) int nun_diasadicionales;
@property (nonatomic, strong) NSString *des_mensaje;

@property (nonatomic, assign) int idu_motivo;
@property (nonatomic, strong) NSString *nom_motivo;

@property (nonatomic, assign) int idu_estado;
@property (nonatomic, assign) int clv_estado;

@end

NS_ASSUME_NONNULL_END
