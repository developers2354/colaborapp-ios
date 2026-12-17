//
//  UserVM.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 15/06/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface UserVM : NSObject

// Model
@property(nonatomic, strong) UserVO* model;

// ViewModel Custom Properties
@property(nonatomic,readonly, strong) NSString* name;
@property(nonatomic,readonly, strong) NSString* firstName;
@property(nonatomic,readonly, strong) NSString* lastName;
@property(nonatomic,readonly, strong) NSString* email;
@property(nonatomic,readonly, strong) NSString* employeNumber;
@property(nonatomic,readonly, strong) NSString* tokenFirebase;

// Constructor
-(instancetype) initWithModel:(UserVO*)model;

@end
