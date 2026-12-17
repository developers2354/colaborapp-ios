//
//  StylesForTextField.m
//  KokoTemplate
//
//  Created by Sergio on 11/30/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "StylesForTextField.h"

@implementation StylesForTextField

+(void)setTextViewWith:(UITextView*)txt Color:(UIColor*)color Font:(UIFont*)font {
    [txt setFont:font];
    [txt setTextColor:color];
}

@end
