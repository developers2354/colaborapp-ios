//
//  UserServiceVM.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 27/06/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "UserServiceVM.h"

@implementation UserServiceVM

@synthesize model;
@synthesize title;
@synthesize image;
@synthesize identyfier;

-(instancetype) initWithModel:(UserServiceVO*)model{
    
    self.model = model;
    // Custom Initialization
    title = model.title;
    image = model.image;
    identyfier = model.identyfier;
    
    return self;
    
}

@end
