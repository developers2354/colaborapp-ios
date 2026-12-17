//
//  MessageNavigation.m
//  KokoTemplate
//
//  Created by Sergio on 7/13/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "MessageNavigation.h"
#import "MessageCenterViewController.h"

@implementation MessageNavigation

//Este metodo se encarga de la navegacion al Centro de Mensajes
-(void)navigationForMessageCenter:(UINavigationController*)navigation {
    MessageCenterViewController *message = [[MessageCenterViewController alloc]initWithNibName:@"MessageCenterViewController" bundle:[NSBundle mainBundle]];
    [navigation pushViewController:message animated:YES];
}

@end
