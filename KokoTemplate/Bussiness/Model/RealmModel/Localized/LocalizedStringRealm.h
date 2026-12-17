//
//  LocalizedStringRealm.h
//  KokoTemplate
//
//  Created by Christian on 05/01/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface LocalizedStringRealm : RLMObject
@property (nonatomic, strong) NSString *key;
@property (nonatomic, strong) NSString *value;
@end
RLM_ARRAY_TYPE(LocalizedStringRealm)
