//
//  UserPayrollsVO.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 09/08/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface UserPayrollsVO : BaseWSResponseVO

// Service Data
@property(nonatomic, strong) NSString* sfechanomina;
@property(nonatomic, strong) NSString* sfechanominanombre;
@property(nonatomic, strong) NSString* stotalapagar;
@property(nonatomic, strong) NSString* sfechanominanombre2;
@property(nonatomic, strong) NSString* itipocomprobante;

// Menu Identifier
@property(nonatomic, strong) NSString* menuId;
@property(nonatomic, strong) NSString* imageName;
@property(nonatomic, strong) NSString* sectionTitle;

@end
