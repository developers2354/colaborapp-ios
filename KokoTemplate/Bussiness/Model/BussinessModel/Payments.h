//
//  Payments.h
//  KokoTemplate
//
//  Created by SNAKE on 3/18/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface Payments : BaseWSResponseVO

@property (nonatomic, strong) NSString *nom_retiro;
@property (nonatomic, assign) int clv_retiro;
@property (nonatomic, assign) int imp_disponible;

@end

NS_ASSUME_NONNULL_END
