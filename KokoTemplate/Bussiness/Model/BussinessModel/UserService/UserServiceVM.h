//
//  UserServiceVM.h
//  KokoTemplate
//
//  Created by Christian Fernandez on 27/06/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface UserServiceVM : NSObject

//Model
@property(nonatomic, strong) UserServiceVO* model;

// ViewModel Properties
@property(nonatomic, readonly, strong) NSString *title;
@property(nonatomic, readonly, strong) NSString *image;
@property(nonatomic, readonly, strong) NSString *identyfier;

// Constructor
-(instancetype) initWithModel:(UserServiceVO*) model;

@end
