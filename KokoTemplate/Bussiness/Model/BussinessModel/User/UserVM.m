//
//  UserVM.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 15/06/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "UserVM.h"

@implementation UserVM

@synthesize model;
@synthesize name;
@synthesize firstName;
@synthesize lastName;
@synthesize employeNumber;
@synthesize tokenFirebase;

-(instancetype) initWithModel:(UserVO*)model{
    
    self.model = model;
    // Custom Initialization
    name = model.name;
    firstName = model.firstName;
    lastName = model.last_name;
    employeNumber = model.employeNumber;
    tokenFirebase = model.tokenFirebase;
    // View Format by methods
    
    // Return de View Model
    return self;
    
}

// Inner Format Methods


@end
