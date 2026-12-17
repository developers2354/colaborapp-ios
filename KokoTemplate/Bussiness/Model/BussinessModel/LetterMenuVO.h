//
//  LetterMenuVO.h
//  KokoTemplate
//
//  Created by Sergio on 7/9/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface LetterMenuVO : BaseWSResponseVO

@property (nonatomic, assign) int Clave;
@property (nonatomic, strong) NSString *Mensaje;
@property (nonatomic, strong) NSString *letterName;
@property (nonatomic, assign) int TipoCarta;
@property (nonatomic, assign) int Impresiones;
@property (nonatomic, assign) int Limite;
@property (nonatomic, assign) int Restantes;
@property (nonatomic, strong) NSString *subseccion_nombre;
@property (nonatomic, assign) int idu_seccion;
@property (nonatomic, strong) NSString *nombreImagen;

@end
