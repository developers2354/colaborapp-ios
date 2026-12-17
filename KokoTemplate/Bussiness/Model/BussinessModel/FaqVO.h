//
//  FaqVO.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 25/12/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface FaqVO : BaseWSResponseVO
@property(nonatomic, strong) NSString *question;
@property(nonatomic, strong) NSString *answer;
@property(nonatomic, strong) NSString *created_at;
@end
