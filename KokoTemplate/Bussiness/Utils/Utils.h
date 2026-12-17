//
//  Utils.h
//  KokoTemplate
//
//  Created by Sergio on 7/26/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface Utils : NSObject
NS_ASSUME_NONNULL_BEGIN
+(nonnull UIImage *)fixrotation:(nonnull UIImage *)image;
+ (NSString*)cleanCharacters:(NSString*)string;
+ (UIColor *)colorWithHexString:(NSString *)stringToConvert;
+(bool)validarUsuario;
// Extrae el mensaje de error legible de una respuesta de vacaciones (OAS v2):
// data.response.error.oracleResponse["o:errorDetails"][0].detail → fallback a error.message → nil
// El parámetro `payload` puede ser el dictionary del successBlock, un NSError del errorBlock (con
// "ResponseBody" en userInfo) o un NSDictionary directo.
+(nullable NSString *)extractVacationsErrorMessage:(nullable id)payload;
// Regresa el mensaje del backend (ej. des_mensaje) o `fallback` si viene vacío, nil, NSNull, "(null)" o "<null>".
// Evita alertas sin texto cuando el servicio no manda el mensaje.
+(NSString *)messageOrDefault:(nullable id)message fallback:(NSString *)fallback;
NS_ASSUME_NONNULL_END
@end
