//
//  LocalizedVO.h
//  KokoTemplate
//
//  Created by Erick on 15/01/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "LanguageVO.h"

@interface LocalizedVO : NSObject

@property (nonatomic, strong) NSString* language;
@property (nonatomic, strong) NSString* version;
@property (nonatomic, strong) NSMutableArray <LanguageVO*>* arrayLanguage;

@end
