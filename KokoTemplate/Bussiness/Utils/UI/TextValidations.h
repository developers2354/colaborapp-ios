//
//  TextValidations.h
//  KokoTemplate
//
//  Created by Erick on 06/12/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "UITextForm.h"
#import "UITextFormWhiteLine.h"

@interface TextValidations : NSObject

+(BOOL)validate:(FormTypes)formType andField:(UITextForm*)textField isRequired:(BOOL)isRequired;
+(BOOL)validateForMail:(FormTypes)formType andField:(UITextForm*)textField isRequired:(BOOL)isRequired;
+(BOOL)AndField:(UITextForm*)textField isRequired:(BOOL)isRequired;
+(BOOL)validateForPassword:(FormTypes)formType andField:(UITextForm*)textField isRequired:(BOOL)isRequired;
+(BOOL)validateMultipartPhone:(UITextForm*)firstField secondPart:(UITextForm*)
middleField thirdPart:(UITextForm*)thirdField;
+(BOOL)Clean:(UITextForm*)textField isRequired:(BOOL)isRequired;
+(BOOL)validateForAlert:(FormTypes)formType andField:(UITextFormWhiteLine *)textField isRequired:(BOOL)isRequired;

@end
