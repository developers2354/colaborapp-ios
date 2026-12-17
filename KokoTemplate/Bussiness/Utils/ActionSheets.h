//
//  ActionSheets.h
//  KokoTemplate
//
//  Created by Sergio on 12/1/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol ActionSheetNotification <NSObject>

@optional
-(void)optionSelectedFromAction:(ActionSheet)act;
@end

@interface ActionSheets : NSObject

NS_ASSUME_NONNULL_BEGIN
@property(weak, nonatomic)id <ActionSheetNotification>delegate;
NS_ASSUME_NONNULL_END

-(void)showActionSheet:(nonnull UIViewController*)viewController;
+(void)shareContentWithUrl:(nonnull NSString*)urlString andView:(nonnull UIViewController*)viewController;

@end
