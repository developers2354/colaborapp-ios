//
//  LetterKinderGardenOptions.h
//  KokoTemplate
//
//  Created by Sergio on 7/9/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"
#import "LetterDetailOptionsVO.h"

@interface LetterKinderGardenOptions : BaseWSResponseVO

@property (nonatomic, strong) NSMutableArray *Nombre_hijos;
@property (nonatomic, strong) NSMutableArray *horario_Comida;
@property (nonatomic, strong) NSMutableArray *horario_Laboral;
@property (nonatomic, strong) NSMutableArray *horario_Seccion;
@property (nonatomic, strong) LetterDetailOptionsVO *datos_Carta;

@end
