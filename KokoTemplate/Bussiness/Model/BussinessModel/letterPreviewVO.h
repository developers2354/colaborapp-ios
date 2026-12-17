//
//  letterPreviewVO.h
//  KokoTemplate
//
//  Created by Sergio on 8/23/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface letterPreviewVO : BaseWSResponseVO

@property (nonatomic, strong) NSString *cuerpo;
@property (nonatomic, strong) NSString *encabezado1;
@property (nonatomic, strong) NSString *encabezado2;
@property (nonatomic, strong) NSString *pie1;
@property (nonatomic, strong) NSString *pie2;

@end
