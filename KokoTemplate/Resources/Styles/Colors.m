//
//  Colors.m
//  KokoTemplate
//
//  Created by Sergio on 11/30/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "Colors.h"

@implementation Colors

+ (UIColor *)colorFromHex:(NSString *) color{
    unsigned rgbValue = 0;
    NSScanner *scanner = [NSScanner scannerWithString:color];
    [scanner setScanLocation:1]; // bypass '#' character
    [scanner scanHexInt:&rgbValue];
    return [UIColor colorWithRed:((rgbValue & 0xFF0000) >> 16)/255.0 green:((rgbValue & 0xFF00) >> 8)/255.0 blue:(rgbValue & 0xFF)/255.0 alpha:1.0];
}

+ (UIColor *)grayDescription {
    return [UIColor colorWithRed:79.0f / 255.0f green:78.0f / 255.0f blue:78.0f / 255.0f alpha:1.0f];
}

+ (UIColor *)gray247Color {
    return [UIColor colorWithRed:240.0f / 255.0f green:240.0f / 255.0f blue:240.0f / 255.0f alpha:1.0f];
}

+ (UIColor *)steelGreyColor {
    return [UIColor colorWithRed:126.0f / 255.0f green:128.0f / 255.0f blue:131.0f / 255.0f alpha:1.0f];
}

+ (UIColor *)gray121Color
{
    return [UIColor colorWithRed:121.0f / 255.0f green:121.0f / 255.0f blue:121.0f / 255.0f alpha:1.0f];
}

+ (UIColor *)gray94Color
{
    return [UIColor colorWithRed:94.0f / 255.0f green:94.0f / 255.0f blue:94.0f / 255.0f alpha:1.0f];
}

+ (UIColor *)gray192Color
{
    return [UIColor colorWithRed:192.0f / 255.0f green:192.0f / 255.0f blue:192.0f / 255.0f alpha:1.0f];
}

+ (UIColor *)grayInvertedColor
{
    return [UIColor colorNamed:@"Text_gray_white"];
}

//Coppel

+ (UIColor *)coppelWhiteLow{
    return [UIColor colorWithRed:92.0f / 255.0f green:136.0f / 255.0f blue:187.0f / 255.0f alpha:1.0f];
}

+ (UIColor *)coppelBlueAlertBackground{
    return [UIColor colorWithRed:10.0f / 255.0f green:157.0f / 255.0f blue:213.0f / 255.0f alpha:1.0f];
}

+ (UIColor *)coppelBlueBackground{
    return [UIColor colorNamed:@"Labels"];
    //return [UIColor colorWithRed:0.0f / 255.0f green:70.0f / 255.0f blue:149.0f / 255.0f alpha:1.0f];
}

+ (UIColor *)shadowColors{
    return [UIColor colorNamed:@"Secondary_Gray"];
    //return [UIColor colorWithRed:0.0f / 255.0f green:70.0f / 255.0f blue:149.0f / 255.0f alpha:1.0f];
}

+ (UIColor *)coppelLabelBackGround{
    return [UIColor colorNamed:@"Labels"];
}

+ (UIColor *)coppelBlueLight{
    return [UIColor colorNamed:@"Text"];
   // return [UIColor colorWithRed:10.0f / 255.0f green:118.0f / 255.0f blue:196.0f / 255.0f alpha:1.0f];
}

+ (UIColor *)coppelBlueWashed{
    return [UIColor colorNamed:@"Primary"];
    //return [UIColor colorWithRed:91.0f / 255.0f green:135.0f / 255.0f blue:186.0f / 255.0f alpha:1.0f];
}

+ (UIColor *)coppelYellowBasic{
    return [UIColor colorWithRed:255.0f / 255.0f green:234.0f / 255.0f blue:0.0f / 255.0f alpha:1.0f];
}

+ (UIColor *)coppelErrorRed{
    return [UIColor colorWithRed:176.0f / 255.0f green:0.0f / 255.0f blue:32.0f / 255.0f alpha:1.0f];
}

@end
