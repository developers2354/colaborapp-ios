//
//  PollsAnswerVO.h
//  KokoTemplate
//
//  Created by Sergio on 3/19/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "BaseWSResponseVO.h"

@interface PollsAnswerVO : BaseWSResponseVO

@property (nonatomic, assign) int idu_cuestionario;
@property (nonatomic, assign) int idu_pregunta;
@property (nonatomic, assign) int idu_preguntas;
@property (nonatomic, strong) NSString *des_contenido;
@property (nonatomic, strong) NSString *des_respuetascuestionario;

@end
