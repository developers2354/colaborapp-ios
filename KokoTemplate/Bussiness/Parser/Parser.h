//
//  Parser.h
//  KokoTemplate
//
//  Created by Christian on 28/11/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//
/*
 
 Esta clase se encarga de intentar hacer un auto parseo, dependiendo del diccionario
 JSON que llegue de un servicio y regresa un VO del tipo solicitado
 
*/


#import <Foundation/Foundation.h>
#import <objc/runtime.h>

@interface Parser : NSObject

+(id) tryParseData:(id) data toObjectOfClass:(Class) className;


@end
