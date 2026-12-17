//
//  LanguageRealm.h
//  KokoTemplate
//
//  Created by Erick on 22/02/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface LanguageRealm : RLMObject
@property(nonatomic, strong) NSString *idiom;
@property(nonatomic, strong) NSString *detail;
@end

RLM_ARRAY_TYPE(LanguageRealm)
