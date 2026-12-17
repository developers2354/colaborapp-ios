//
//  PushNotificationData.h
//  KokoTemplate
//
//  Created by Sergio on 1/23/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface PushNotificationData : BaseWSResponseVO

@property (nonatomic, strong) NSString *type;
@property (nonatomic, strong) NSString *title;
@property (nonatomic, strong) NSString *subtitle;
@property (nonatomic, strong) NSString *bt1Title;
@property (nonatomic, strong) NSString *btn1;
@property (nonatomic, strong) NSString *bt2Title;
@property (nonatomic, strong) NSString *btn2;
@property (nonatomic, strong) NSString *bt3Title;
@property (nonatomic, strong) NSString *btn3;
@property (nonatomic, strong) NSString *loginRequired;

@end
