//
//  TextValidations.m
//  KokoTemplate
//
//  Created by Erick on 06/12/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "TextValidations.h"
#import "UITextForm.h"
#import "UITextFormWhiteLine.h"

@implementation TextValidations

+(BOOL)validateCharacterLimit:(NSString *)string
{
    if([string length] > MAXLENGTH)
    {
        return NO;
    }else{
        
        return YES;
    }
}

+(BOOL)isEmpty:(NSString*)string
{
    if([string length] == 0 || [string isEqualToString:@""])
    {
        return YES;
    }else{
        return NO;
    }
}

+(BOOL)validateWithRegex:(FormTypes)formType andString:(NSString*)string
{
    NSRegularExpression *regex = nil;
    
    switch (formType) {

            break;
        case FormTypeNumbers :
            regex = [NSRegularExpression regularExpressionWithPattern:RGX_NUMBERS
                                                              options:NSRegularExpressionCaseInsensitive
                                                                error:nil];
        case FormTypeAlphanumeric:
            regex = [NSRegularExpression regularExpressionWithPattern:RGX_ALPHANUMERIC options:NSRegularExpressionCaseInsensitive error:nil];
            break;
        case FormTypeDate:
            regex = [NSRegularExpression regularExpressionWithPattern:RGX_DATE options:NSRegularExpressionCaseInsensitive error:nil];
        default:
            break;
    }
    
    NSUInteger numberOfMatches = [regex numberOfMatchesInString:string
                                                        options:0
                                                          range:NSMakeRange(0, [string length])];
    if (numberOfMatches == 0)
    {
        return NO;
        
    }else{
        
        return YES;
    }
}

+(BOOL)validate:(FormTypes)formType andField:(UITextForm *)textField isRequired:(BOOL)isRequired
{
    
    if (isRequired)
    {
        if([TextValidations isEmpty:textField.text])
        {
            [TextValidations returnFormValid:FormErrorEmpty andTextField:textField];
            return NO;
            
        }else{
            
            //Validate form user name
            if(![TextValidations validateWithRegex:formType andString:textField.text])
            {
                [TextValidations returnFormValid:FormErrorInvalid andTextField:textField];
                return NO;
            }else{
                
                return YES;
            }
        }
        
    }else{
        
        return YES;
    }
}

+(BOOL)validateForAlert:(FormTypes)formType andField:(UITextFormWhiteLine *)textField isRequired:(BOOL)isRequired {
    if (isRequired)
    {
        if([TextValidations isEmpty:textField.text])
        {
            [TextValidations returnFormValidAlert:FormErrorEmpty andTextField:textField];
            return NO;
            
        }else{
            
            //Validate form user name
            if(![TextValidations validateWithRegex:formType andString:textField.text])
            {
                [TextValidations returnFormValidAlert:FormErrorInvalid andTextField:textField];
                return NO;
            }else{
                
                return YES;
            }
        }
        
    }else{
        
        return YES;
    }
}

+(BOOL)validateForMail:(FormTypes)formType andField:(UITextForm *)textField isRequired:(BOOL)isRequired
{
    
    if (isRequired)
    {
        if([TextValidations isEmpty:textField.text])
        {
            [TextValidations returnFormValid:FormErrorEmpty andTextField:textField];
            return NO;
            
        }else{
            
            //Validate form user name
            if(![TextValidations validateWithRegex:formType andString:textField.text])
            {
                [TextValidations returnFormValid:FormMailValid andTextField:textField];
                return NO;
            }else{
                
                return YES;
            }
        }
        
    }else{
        
        return YES;
    }
}

+(BOOL)validateForPassword:(FormTypes)formType andField:(UITextForm *)textField isRequired:(BOOL)isRequired
{
    
    if (isRequired)
    {
        if([TextValidations isEmpty:textField.text])
        {
            [TextValidations returnFormValidPassword:FormErrorEmpty andTextField:textField];
            return NO;
            
        }else{
            
            //Validate form user name
            if(![TextValidations validateWithRegex:formType andString:textField.text])
            {
                [TextValidations returnFormValid:FormPassword andTextField:textField];
                return NO;
            }else{
                
                return YES;
            }
        }
        
    }else{
        
        return YES;
    }
}

+(BOOL)AndField:(UITextForm *)textField isRequired:(BOOL)isRequired
{
    
    if (isRequired)
    {
        if([TextValidations isEmpty:textField.text])
        {
            [TextValidations returnFormValid:FormErrorEmpty andTextField:textField];
            return NO;
            
        } else {
            return YES;
        }
        
    }else{
        
        return YES;
    }
}

+(void)returnFormValid:(FormErrorMessage)formErrorMessage andTextField:(UITextForm*)txt
{
    

    
}

+(void)returnFormValidAlert:(FormErrorMessage)formErrorMessage andTextField:(UITextFormWhiteLine*)txt
{

    
}

+(void)returnFormValidPassword:(FormErrorMessage)formErrorMessage andTextField:(UITextForm*)txt
{
    

    
}

+(BOOL)Clean:(UITextForm*)textField isRequired:(BOOL)isRequired {
    [textField clearTextFieldValidation];
    return YES;
}

+(BOOL)validateMultipartPhone:(UITextForm*)firstField secondPart:(UITextForm*)
middleField thirdPart:(UITextForm*)thirdField{
    
    if([firstField.text isEqualToString:@""]){
        
    }
    
    return YES;
}

@end
