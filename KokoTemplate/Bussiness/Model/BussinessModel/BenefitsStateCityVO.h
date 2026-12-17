//
//  BenefitsStateCityVO.h
//  KokoTemplate
//
//  Created by Sergio on 11/14/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface BenefitsStateCityVO : BaseWSResponseVO

@property (nonatomic, assign) int id_es;
@property (nonatomic, strong) NSString *nombre;

@end

NS_ASSUME_NONNULL_END
