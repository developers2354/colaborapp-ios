//
//  SonNameViewController.h
//  KokoTemplate
//
//  Created by Sergio on 7/5/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>
@protocol SonNameViewControllerDelegate <NSObject>
@optional
-(void)sonsArray:(NSMutableArray*)sons;
@end

@interface SonNameViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, DeskChatViewControllerDelegate>
@property(nonatomic,weak)id <SonNameViewControllerDelegate>delegate;
@property (nonatomic) NSMutableDictionary *options;
@property (nonatomic, weak) NSString *letterType;
@property (nonatomic, weak) NSString *letterName;
@property (nonatomic) NSMutableArray *kinderOptions;
@property (nonatomic) NSMutableArray *workOptions;

@end
