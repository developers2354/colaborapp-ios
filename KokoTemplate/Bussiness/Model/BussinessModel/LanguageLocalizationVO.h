//
//  LanguageLocalizationVO.h
//  KokoTemplate
//
//  Created by Erick on 21/02/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface LanguageLocalizationVO : BaseWSResponseVO

@property (nonatomic, strong) NSString* idiom;
@property (nonatomic, strong) NSString* detail;

@end
