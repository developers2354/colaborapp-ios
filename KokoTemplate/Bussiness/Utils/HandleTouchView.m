//
//  HandleTouchView.m
//  KokoTemplate
//
//  Created by Uriel on 27/02/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "HandleTouchView.h"

@implementation HandleTouchView
@synthesize hideKeyboardAction;

-(void)handleSingleTap:(UITapGestureRecognizer *) sender {
    UITextForm *textField = (UITextForm*)sender.view;
    [textField resignFirstResponder];
    if(hideKeyboardAction != nil){
        hideKeyboardAction();
    }
}

-(void)setKeyboardActionBlock:(Baseblock)block {
    hideKeyboardAction = block;
}

@end
