//
//  BaseWSResponseVO.h
//  KokoTemplate
//
//  Created by Christian on 27/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface BaseWSResponseVO : NSObject

@property(nonatomic, strong) NSString *errorDescription;
@property(nonatomic, strong) NSString *code;
@property(nonatomic, strong) NSString *errorCode;
@property(nonatomic, strong) NSString *userMessage;
@property(nonatomic, strong) NSString *status;
@property(nonatomic, strong) NSString *message;
@property(nonatomic, strong) NSString *success;
@property(nonatomic, strong) NSString *data;

-(NSMutableArray*) getPropertyNames;

@end
