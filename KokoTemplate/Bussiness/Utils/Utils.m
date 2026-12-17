//
//  Utils.m
//  KokoTemplate
//
//  Created by Sergio on 7/26/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "Utils.h"

@implementation Utils

+ (nonnull UIImage *)fixrotation:(nonnull UIImage *)image{
    
    if (image.imageOrientation == UIImageOrientationUp) return image;
    CGAffineTransform transform = CGAffineTransformIdentity;
    
    switch (image.imageOrientation) {
        case UIImageOrientationDown:
        case UIImageOrientationDownMirrored:
            transform = CGAffineTransformTranslate(transform, image.size.width, image.size.height);
            transform = CGAffineTransformRotate(transform, M_PI);
            break;
            
        case UIImageOrientationLeft:
        case UIImageOrientationLeftMirrored:
            transform = CGAffineTransformTranslate(transform, image.size.width, 0);
            transform = CGAffineTransformRotate(transform, M_PI_2);
            break;
            
        case UIImageOrientationRight:
        case UIImageOrientationRightMirrored:
            transform = CGAffineTransformTranslate(transform, 0, image.size.height);
            transform = CGAffineTransformRotate(transform, -M_PI_2);
            break;
        case UIImageOrientationUp:
        case UIImageOrientationUpMirrored:
            break;
    }
    
    switch (image.imageOrientation) {
        case UIImageOrientationUpMirrored:
        case UIImageOrientationDownMirrored:
            transform = CGAffineTransformTranslate(transform, image.size.width, 0);
            transform = CGAffineTransformScale(transform, -1, 1);
            break;
            
        case UIImageOrientationLeftMirrored:
        case UIImageOrientationRightMirrored:
            transform = CGAffineTransformTranslate(transform, image.size.height, 0);
            transform = CGAffineTransformScale(transform, -1, 1);
            break;
        case UIImageOrientationUp:
        case UIImageOrientationDown:
        case UIImageOrientationLeft:
        case UIImageOrientationRight:
            break;
    }
    
    // Now we draw the underlying CGImage into a new context, applying the transform
    // calculated above.
    CGContextRef ctx = CGBitmapContextCreate(NULL, image.size.width, image.size.height,
                                             CGImageGetBitsPerComponent(image.CGImage), 0,
                                             CGImageGetColorSpace(image.CGImage),
                                             CGImageGetBitmapInfo(image.CGImage));
    CGContextConcatCTM(ctx, transform);
    switch (image.imageOrientation) {
        case UIImageOrientationLeft:
        case UIImageOrientationLeftMirrored:
        case UIImageOrientationRight:
        case UIImageOrientationRightMirrored:
            // Grr...
            CGContextDrawImage(ctx, CGRectMake(0,0,image.size.height,image.size.width), image.CGImage);
            break;
            
        default:
            CGContextDrawImage(ctx, CGRectMake(0,0,image.size.width,image.size.height), image.CGImage);
            break;
    }
    
    // And now we just create a new UIImage from the drawing context
    CGImageRef cgimg = CGBitmapContextCreateImage(ctx);
    UIImage *img = [UIImage imageWithCGImage:cgimg];
    CGContextRelease(ctx);
    CGImageRelease(cgimg);
    return img;
}

+ (NSString*)cleanCharacters:(NSString*)string {
    string = [string stringByReplacingOccurrencesOfString:@"-" withString:@""];
    return string;
}

+ (UIColor *)colorWithHexString:(NSString *)stringToConvert {
    NSString *noHashString = [stringToConvert stringByReplacingOccurrencesOfString:@"#" withString:@""]; // remove the #
    NSScanner *scanner = [NSScanner scannerWithString:noHashString];
    [scanner setCharactersToBeSkipped:[NSCharacterSet symbolCharacterSet]]; // remove + and $
    
    unsigned hex;
    if (![scanner scanHexInt:&hex]) return nil;
    int r = (hex >> 16) & 0xFF;
    int g = (hex >> 8) & 0xFF;
    int b = (hex) & 0xFF;
    
    return [UIColor colorWithRed:r / 255.0f green:g / 255.0f blue:b / 255.0f alpha:1.0f];
}

+(bool)validarUsuario {
    int numemp = [SimplePersistance GetUserInfo].cliente;
    NSString *colaborador = [[NSString stringWithFormat:@"%d", numemp] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    NSString* usuariosValidos = [[NSUserDefaults standardUserDefaults] stringForKey:@"USER_ACCESS"];
    NSArray *componentes = [usuariosValidos componentsSeparatedByString:@","];
    NSUInteger indice = [componentes indexOfObject:colaborador];
    if (indice != NSNotFound) {
        return true;
    }else{
        return false;
    }
}

+(nullable NSString *)extractVacationsErrorMessage:(nullable id)payload {
    if (!payload) return nil;
    NSDictionary *body = nil;
    if ([payload isKindOfClass:[NSDictionary class]]) {
        body = (NSDictionary *)payload;
    } else if ([payload isKindOfClass:[NSError class]]) {
        id rb = [(NSError *)payload userInfo][@"ResponseBody"];
        if ([rb isKindOfClass:[NSDictionary class]]) body = (NSDictionary *)rb;
    }
    if (!body) return nil;
    @try {
        id data = body[@"data"];
        id response = [data isKindOfClass:[NSDictionary class]] ? data[@"response"] : nil;
        id errorDict = [response isKindOfClass:[NSDictionary class]] ? response[@"error"] : nil;
        if (![errorDict isKindOfClass:[NSDictionary class]]) return nil;
        // 1) oracleResponse → o:errorDetails[0].detail
        id oracleResponse = errorDict[@"oracleResponse"];
        if ([oracleResponse isKindOfClass:[NSDictionary class]]) {
            id details = oracleResponse[@"o:errorDetails"];
            if ([details isKindOfClass:[NSArray class]] && [(NSArray *)details count] > 0) {
                id first = ((NSArray *)details)[0];
                if ([first isKindOfClass:[NSDictionary class]]) {
                    id detail = ((NSDictionary *)first)[@"detail"];
                    if ([detail isKindOfClass:[NSString class]] && [(NSString *)detail length] > 0) {
                        return (NSString *)detail;
                    }
                }
            }
        }
        // 2) error.description (a veces ya viene normalizada)
        id description = errorDict[@"description"];
        if ([description isKindOfClass:[NSString class]] && [(NSString *)description length] > 0) {
            return (NSString *)description;
        }
        // 3) error.message
        id message = errorDict[@"message"];
        if ([message isKindOfClass:[NSString class]] && [(NSString *)message length] > 0) {
            return (NSString *)message;
        }
    } @catch (NSException *ignored) {}
    return nil;
}
+(NSString *)messageOrDefault:(id)message fallback:(NSString *)fallback {
    if (!message || message == [NSNull null]) return fallback;
    NSString *text = [[NSString stringWithFormat:@"%@", message] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (text.length == 0 || [text isEqualToString:@"(null)"] || [text isEqualToString:@"<null>"]) return fallback;
    return text;
}
@end
