//
//  DashboardOrderedItem.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 24/07/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface DashboardOrderedItem : RLMObject
@property(nonatomic, strong) NSString *identifier;
@property(nonatomic, strong) NSString *orderPlace;
@property(nonatomic, strong) NSString *imageName;
@property(nonatomic, strong) NSString *name;
@property(nonatomic, strong) NSString *userID;
@end

RLM_ARRAY_TYPE(DashboardOrderedItem)
