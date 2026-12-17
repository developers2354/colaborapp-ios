//
//  CommentModalViewController.h
//  KokoTemplate
//
//  Created by Sergio on 7/15/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol ManagerCommentModalDelegate <NSObject>
@optional
-(void)rejectMessage:(NSString*)comment;
-(void)calendarAutorization:(NSString*)comment;
@end

@interface CommentModalViewController : UIViewController <UITextViewDelegate>

@property(nonatomic,weak)id <ManagerCommentModalDelegate>delegate;
@property (weak, nonatomic) IBOutlet UILabel *titleTextLabel;
@property (weak, nonatomic) IBOutlet UILabel *descriptionTitleLabel;
@property (weak, nonatomic) IBOutlet UITextView *commentsTextView;
@property (weak, nonatomic) IBOutlet UIButton *cancelButton;
@property (weak, nonatomic) IBOutlet UIButton *okButton;
@property (nonatomic) BOOL fromEdit;
@property (weak, nonatomic) IBOutlet UIView *contentView;
@property (strong, nonatomic) NSString *type;
@property (weak, nonatomic) IBOutlet UILabel *optionalLabel;

@end

NS_ASSUME_NONNULL_END
