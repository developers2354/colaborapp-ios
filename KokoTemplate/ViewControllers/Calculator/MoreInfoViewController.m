//
//  MoreInfoViewController.m
//  KokoTemplate
//
//  Created by Sergio on 30/10/23.
//  Copyright © 2023 Kokonut. All rights reserved.
//

#import "MoreInfoViewController.h"

@interface MoreInfoViewController ()
@property (strong, nonatomic) IBOutlet UIView *contentViewModal;
@property (weak, nonatomic) IBOutlet UIScrollView *contentScroll;

@end

@implementation MoreInfoViewController
@synthesize delegate;

- (void)viewDidLoad {
    [super viewDidLoad];
    [_contentScroll addSubview:_contentViewModal];
    // Do any additional setup after loading the view from its nib.
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    int valueScroll = 0;
    if (IS_IPHONE_X) {
        valueScroll = 100;
    }
    [_contentViewModal setFrame:CGRectMake(0, 0, self.view.frame.size.width - 70, _contentViewModal.frame.size.height + valueScroll)];
    [_contentScroll setContentSize:CGSizeMake(self.view.frame.size.width - 70, _contentViewModal.frame.size.height + valueScroll)];
    _contentViewModal.layer.cornerRadius = 5;
}


- (IBAction)closeAction:(id)sender {
    [delegate closeModal];
}


@end
