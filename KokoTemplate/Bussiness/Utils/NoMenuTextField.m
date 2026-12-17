//
//  NoMenuTextField.m
//  KokoTemplate
//
//  Created by Sergio on 27/03/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import "NoMenuTextField.h"

@implementation NoMenuTextField

- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField {
    textField.userInteractionEnabled = NO;
    return YES;
}

- (void)textFieldDidEndEditing:(UITextField *)textField {
    textField.userInteractionEnabled = YES;
}

- (BOOL)canPerformAction:(SEL)action withSender:(id)sender {
    return NO;
}

- (void)buildMenuWithBuilder:(id<UIMenuBuilder>)builder {
    [builder removeMenuForIdentifier:UIMenuLookup];
}

@end
