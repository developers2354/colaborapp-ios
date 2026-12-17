//
//  ContactVO.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 29/12/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ContactVO : BaseWSResponseVO

@property(nonatomic, strong) NSString *id_contact;
@property(nonatomic, strong) NSString *title;
@property(nonatomic, strong) NSString *body;
@property(nonatomic, strong) NSString *detail;
@property(nonatomic, strong) NSString *cat_type;
@property(nonatomic, strong) NSString *created_at;
@property(nonatomic, strong) NSString *updated_at;

@end
