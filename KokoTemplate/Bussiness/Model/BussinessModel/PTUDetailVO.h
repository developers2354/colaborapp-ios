//
//  PTUDetailVO.h
//  KokoTemplate
//
//  Created by Sergio on 10/5/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

NS_ASSUME_NONNULL_BEGIN

@interface PTUDetailVO : BaseWSResponseVO

@property (nonatomic, strong) NSString *totalapagar;
@property (nonatomic, strong) NSString *totalegresos;
@property (nonatomic, strong) NSString *totalingresos;

@property (nonatomic, strong) NSString *totalapagar2;
@property (nonatomic, strong) NSString *totalegresos2;
@property (nonatomic, strong) NSString *totalingresos2;

@end

NS_ASSUME_NONNULL_END
