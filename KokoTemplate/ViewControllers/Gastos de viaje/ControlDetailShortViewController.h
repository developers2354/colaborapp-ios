//
//  ControlDetailShortViewController.h
//  KokoTemplate
//
//  Created by Sergio on 4/4/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol ControlDetailShortEditDelegate <NSObject>
@optional
-(void)editValues:(NSMutableArray*)editArray newTotal:(NSString*)newTotal;
@end

@interface ControlDetailShortViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate, DeskChatViewControllerDelegate>
@property(nonatomic,weak)id <ControlDetailShortEditDelegate>delegate;
@property (nonatomic) NSMutableDictionary *data;
@property (nonatomic) NSMutableDictionary *originalData;
@property (nonatomic, assign) int status;
@property (nonatomic, assign) int typeRequest;
@property (nonatomic, weak) NSString *requestString;
@property (nonatomic, weak) NSString *option;
@property (nonatomic) BOOL workerFlow;
@property (nonatomic) BOOL complementOn;

@end

NS_ASSUME_NONNULL_END
