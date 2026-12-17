//
//  LocalizedDictionary.h
//  KokoTemplate
//
//  Created by Christian on 05/01/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface LocalizedDictionaryRealm : RLMObject

@property (nonatomic, strong) NSString *language;
@property (nonatomic, strong) NSString *version;
@property (nonatomic, strong) RLMArray<LocalizedStringRealm*><LocalizedStringRealm> *arrayLocalized;

@end
RLM_ARRAY_TYPE(LocalizedDictionaryRealm)
