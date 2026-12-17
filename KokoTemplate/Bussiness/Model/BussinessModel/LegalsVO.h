//
//  LegalsVO.h
//  KokoTemplate
//
//  Created by Sergio on 12/15/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "BaseWSResponseVO.h"

@interface LegalsVO : BaseWSResponseVO

@property(nonatomic, strong) NSString *id_legal;
@property(nonatomic, strong) NSString *title;
@property(nonatomic, strong) NSString *body;
@property(nonatomic, strong) NSString *slug;
@property(nonatomic, strong) NSString *required;
@property(nonatomic, strong) NSString *created_at;
@property(nonatomic, strong) NSString *updated_at;

@end
