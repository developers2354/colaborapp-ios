//
//  AlertMessageVO.h
//  KokoTemplate
//
//  Created by Christian on 08/01/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface AlertMessageVO : BaseWSResponseVO
@property (nonatomic, strong) NSString *type;
@property (nonatomic, strong) NSString *title;
@property (nonatomic, strong) NSString *url_image;
@property (nonatomic, strong) NSString *desc;
@property (nonatomic) BOOL has_btn_close;
@property (nonatomic, strong) NSString *btnAction;
@property (nonatomic, strong) NSString *message_active;
@property (nonatomic, strong) NSString *timestamp;
@end
