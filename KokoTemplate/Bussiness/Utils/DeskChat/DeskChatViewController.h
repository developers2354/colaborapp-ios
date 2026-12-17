//
//  DeskChatViewController.h
//  KokoTemplate
//
//  Created by Sergio on 14/07/22.
//  Copyright © 2022 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol DeskChatViewControllerDelegate <NSObject>
@optional
-(void)onGoingChat:(BOOL)check;
-(void)checkPush;
@end

@interface DeskChatViewController : UIViewController
-(void)startZendeskChat:(UIViewController *)viewController department:(NSString *)department;
-(void)closeChatWithAnimation:(UIViewController *)vc;
-(void)checkChat;
-(void)resetIdentity;
@property(nonatomic,weak)id <DeskChatViewControllerDelegate>delegate;
@end
