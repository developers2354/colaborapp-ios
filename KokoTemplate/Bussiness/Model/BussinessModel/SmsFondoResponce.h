//
//  SmsFondoResponce.h
//  KokoTemplate
//
//  Created by Desarrollo Personal Mac_2 on 18/09/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface SmsFondoResponce : BaseWSResponseVO

@property (nonatomic, assign) NSString *des_mensaje;
@property (nonatomic, assign) int nError;
@property (nonatomic, assign) int id_status;

@end

NS_ASSUME_NONNULL_END
