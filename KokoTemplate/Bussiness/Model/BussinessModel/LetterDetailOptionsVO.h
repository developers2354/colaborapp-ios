//
//  LetterDetailOptionsVO.h
//  KokoTemplate
//
//  Created by Sergio on 7/9/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface LetterDetailOptionsVO : BaseWSResponseVO

@property (nonatomic, assign) int Clave;
@property (nonatomic, strong) NSString *Mensaje;

@property (nonatomic, assign) int idu_datoscartas;
@property (nonatomic, assign) int idu_defaultdatoscarta;
@property (nonatomic, strong) NSString *nom_datoscartas;
@property (nonatomic, assign) int opc_estatus;

@end
