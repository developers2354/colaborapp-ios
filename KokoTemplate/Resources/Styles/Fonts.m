//
//  Fonts.m
//  KokoTemplate
//
//  Created by Sergio on 11/30/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "Fonts.h"

@implementation Fonts

+ (UIFont *)mainTitleFont {
    //return [UIFont fontWithName:@"System" size:16.0f];
    return [UIFont fontWithName:@"lineto-circular-pro-bold" size:18];
}

+ (UIFont *)splashBigTitle {
    //return [UIFont fontWithName:@"System" size:22.0f];
    return [UIFont systemFontOfSize:22.0];
}

+ (UIFont *)titleSmallTitle {
    //return [UIFont fontWithName:@"System" size:14.0f];
    return [UIFont systemFontOfSize:14.0];
}

+ (UIFont *)titleSmallDescription {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont systemFontOfSize:13.0];
}

+ (UIFont *)titleGenericLabel {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont systemFontOfSize:18.0];
}

+ (UIFont *)descriptionGenericLabel {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont systemFontOfSize:13.0];
}

+ (UIFont *)buttonGeneric {
   // return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont systemFontOfSize:15.0];
}

+ (UIFont *)buttonGenericSkip {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont systemFontOfSize:13.0];
}

+ (UIFont *)smallGenericLabel {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont systemFontOfSize:13.0];
}

+ (UIFont *)titleLegalesRegistroLabel {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont systemFontOfSize:13.0];
}

+ (UIFont *)titleDescriptionLabel {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont systemFontOfSize:13.0];
}

+ (UIFont *)placeholderTextfieldGeneric {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont systemFontOfSize:13.0];
}

+ (UIFont *)titleHeaderLabel {
    //return [UIFont fontWithName:@"System" size:20.0f];
    return [UIFont systemFontOfSize:20.0];
}

+ (UIFont *)descriptionErrorGeneric
{
    return [UIFont systemFontOfSize:17.0f];
}

+ (UIFont *)titleErrorGeneric {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont systemFontOfSize:22.0f];
}

+ (UIFont *)cellTitleLabel {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont systemFontOfSize:20.0];
}

+ (UIFont *)cellDescriptionLabel {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont systemFontOfSize:15.0];
}

+ (UIFont *)titlesMenuLabel {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont systemFontOfSize:17.0];
}
#pragma mark - menu hamburgesa
+ (UIFont *)titlesMenuHamburgesa {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont fontWithName:@"Poppins-Regular" size:16.0f];
   
}

+ (UIFont *)poppins_Regular:(CGFloat)fontSize {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont fontWithName:@"Poppins-Regular" size:fontSize];
   
}
+ (UIFont *)poppins_SemiBold:(CGFloat)fontSize {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont fontWithName:@"Poppins-SemiBold" size:fontSize];
   
}
#pragma mark - menu principal
+ (UIFont *)titlesMenuDashboardViewCell {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont fontWithName:@"Poppins-Regular" size:12.0f];
}

+ (UIFont *)titlesMenuUserNameLabel {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont systemFontOfSize:13.0];
}

+ (UIFont *)labelProfileUserName {
    //return [UIFont fontWithName:@"System" size:17.0f];
    return [UIFont systemFontOfSize:17.0];
}

+ (UIFont *)labelGenericProfile {
    return [UIFont fontWithName:@"HelveticaNeue-Bold" size:20.0f];
}

+ (UIFont *)buttonDeleteAccount {
    //return [UIFont fontWithName:@"System" size:15.0f];
    return [UIFont systemFontOfSize:15.0];
}

+ (UIFont *)buttonSmallText {
    //return [UIFont fontWithName:@"System" size:15.0f];
    return [UIFont systemFontOfSize:13.0];
}

+ (UIFont *)buttonLogOut {
    //return [UIFont fontWithName:@"System" size:18.0f];
    return [UIFont systemFontOfSize:18.0];
}

+ (UIFont *)pickerGeneric {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont systemFontOfSize:13.0];
}

+ (UIFont *)alertTitle {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont fontWithName:@"lineto-circular-pro-bold" size:26];
}

+ (UIFont *)alertTitleNew {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont fontWithName:@"lineto-circular-pro-bold" size:16];
}

+ (UIFont *)alertMensaje {
    //return [UIFont fontWithName:@"System" size:13.0f];
    return [UIFont systemFontOfSize:15.0];
}

+(UIFont *)labelGenericOptionAndDescription
{
    return [UIFont systemFontOfSize:17.0];
}

+(UIFont *)dateCellGeneric
{
    return [UIFont systemFontOfSize:13.0f];
}

+ (UIFont *)headerViewTitle{
    return [UIFont fontWithName:@"lineto-circular-pro-bold" size:21];
}
+ (UIFont *)textFieldRegular{
    return [UIFont fontWithName:@"lineto-circular-pro-medium" size:13];
}

+ (UIFont *)textFieldRegularNew{
    return [UIFont fontWithName:@"lineto-circular-pro-medium" size:8];
}


@end
