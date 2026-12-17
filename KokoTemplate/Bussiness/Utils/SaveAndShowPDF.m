//
//  SaveAndShowPDF.m
//  KokoTemplate
//
//  Created by Sergio on 8/27/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "SaveAndShowPDF.h"

@implementation SaveAndShowPDF

-(NSString*)showShareFile:(NSString*)pdfString pdfName:(NSString*)name {
    
    if (pdfString.length == 0) {
        return nil;
    }
    
    // Se decodifica el base64 directamente (antes se armaba una URL data: y se leía con dataWithContentsOfURL:).
    // Se quitan espacios/saltos de línea y se completa el relleno "=" para aceptar los mismos PDFs que antes.
    NSArray *partes = [pdfString componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSMutableString *base64 = [[partes componentsJoinedByString:@""] mutableCopy];
    while (base64.length % 4 != 0) {
        [base64 appendString:@"="];
    }
    NSData *dataPdf = [[NSData alloc] initWithBase64EncodedString:base64
                                                          options:NSDataBase64DecodingIgnoreUnknownCharacters];

    if (dataPdf.length == 0) {
        return nil;
    }

    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *documentsDirectory = [paths firstObject];
    
    NSString *safeName = [self pdfName:name];
    
    if (safeName.length == 0) {
        safeName = @"Document";
    }
    
    NSString *fileName = [safeName stringByAppendingPathExtension:@"pdf"];
    NSString *filePath = [documentsDirectory stringByAppendingPathComponent:fileName];
    
    NSError *error = nil;
    BOOL success = [dataPdf writeToFile:filePath options:NSDataWritingAtomic error:&error];
    
    if (!success || error) {
        NSLog(@"Failed to save PDF file");
        return nil;
    }
    
    return filePath;
}
-(NSString*)PathTraversalFixed:(NSString*)url{
    return  [url stringByReplacingOccurrencesOfString:@".." withString:@""];
}
-(NSString*)pdfName:(NSString*)name {
    if ([name isEqualToString:@"Constancia laboral"]) {
        return @"Constancia_Laboral";
    } else if ([name isEqualToString:@"Visa o Pasaporte"]) {
        return @"Constancia_Visa_Pasaporte";
    } else if ([name isEqualToString:@"Crédito bancario"]) {
        return @"Constancia_Crédito_Bancario";
    } else if ([name isEqualToString:@"Infonavit"]) {
        return @"Constancia_Infonavit";
    } else if ([name isEqualToString:@"IMSS"]) {
        return @"Constancia_AltaÚltimo_Movto_IMSS";
    } else if ([name isEqualToString:@"Guardería"]) {
        return @"Constancia_Guardería";
    }
    return @"Document";
}

@end
