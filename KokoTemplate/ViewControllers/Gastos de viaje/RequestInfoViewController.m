//
//  RequestInfoViewController.m
//  KokoTemplate
//
//  Created by Sergio on 4/1/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "RequestInfoViewController.h"

@interface RequestInfoViewController ()

@end

@implementation RequestInfoViewController

//HEADER PARA LA VISTA DE COLABORADOR O GERENTE

- (void)viewDidLoad {
    [super viewDidLoad];
    _profileImage.layer.cornerRadius = _profileImage.frame.size.width/2;
    _workerNameLabel.text = [NSString stringWithFormat:@"%@", [SimplePersistance GetUserInfo].nombre];
    _employeNumberLabel.text = [NSString stringWithFormat:@"%d", [SimplePersistance GetUserInfo].cliente];
    _statusLabel.layer.cornerRadius = 5;
    _statusLabel.clipsToBounds = YES;
    _travelDestinyLabel.numberOfLines = 0;
    [_travelDestinyLabel sizeToFit];
    if (IS_IPHONE_5) {
        UIFont *fontName = _workerNameLabel.font;
        _profileLeadingConstraint.constant = 8;
        _workerNameLabel.font = [fontName fontWithSize:14];
        UIFont *fontTitle = _controlTitleLabel.font;
        _controlTitleLabel.font = [fontTitle fontWithSize:12];
        _controlLabel.font = [fontTitle fontWithSize:12];
        _complementTitleLabel.font = [fontTitle fontWithSize:12];
        UIFont *fontNumber = _employeNumberLabel.font;
        _employeNumberLabel.font = [fontNumber fontWithSize:12];
        _employLabel.font = [fontNumber fontWithSize:12];
        _itineraryToDestinyOpConstraint.constant = 9;
        _dateEndToStatusLeadingConstraint.constant = 18;
        _startDateToDateTopConstraint.constant = 13;
        UIFont *fontItinerary = _travelDestinyLabel.font;
        _travelDestinyLabel.font = [fontItinerary fontWithSize:10];
        _startDateLabel.font = [fontItinerary fontWithSize:10];
        _endDateLabel.font = [fontItinerary fontWithSize:10];
        _destinyLabelWidthConstraint.constant = 85;
        _travelToDateLeadingCOnstraint.constant = 6;
    } else if (IS_IPHONE_6P || IS_IPHONE_XR) {
        _travelToDateLeadingCOnstraint.constant = 67;
    }
    // Do any additional setup after loading the view from its nib.
}

-(void)statusView:(int)colorNumber text:(NSString*)message {
    _statusLabel.text = message;
    switch (colorNumber) {
        case 0:
            _statusLabel.backgroundColor = [UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1];
            _statusLabel.textColor = [UIColor colorWithRed:(255/255.f) green:(255/255.f) blue:(255/255.f) alpha:1];
            break;
        case 1:
            _statusLabel.backgroundColor = [UIColor colorWithRed:(253/255.f) green:(221/255.f) blue:(46/255.f) alpha:1];
            _statusLabel.textColor = [UIColor colorWithRed:(62/255.f) green:(62/255.f) blue:(62/255.f) alpha:1];
            break;
        case 2:
            _statusLabel.backgroundColor = [UIColor colorWithRed:(109/255.f) green:(195/255.f) blue:(16/255.f) alpha:1];
            _statusLabel.textColor = [UIColor colorWithRed:(255/255.f) green:(255/255.f) blue:(255/255.f) alpha:1];
            break;
        case 3:
            _statusLabel.backgroundColor = [UIColor colorWithRed:(204/255.f) green:(21/255.f) blue:(21/255.f) alpha:1];
            _statusLabel.textColor = [UIColor colorWithRed:(255/255.f) green:(255/255.f) blue:(255/255.f) alpha:1];
            break;
        case 4:
            _statusLabel.backgroundColor = [UIColor colorWithRed:(10/255.f) green:(157/255.f) blue:(213/255.f) alpha:1];
            _statusLabel.textColor = [UIColor colorWithRed:(255/255.f) green:(255/255.f) blue:(255/255.f) alpha:1];
            break;
        case 5:
            _statusLabel.backgroundColor = [UIColor colorWithRed:(30/255.f) green:(31/255.f) blue:(31/255.f) alpha:1];
            _statusLabel.textColor = [UIColor colorWithRed:(255/255.f) green:(255/255.f) blue:(255/255.f) alpha:1];
            break;
        case 6:
            _statusLabel.backgroundColor = [UIColor colorWithRed:(255/255.f) green:(127/255.f) blue:(9/255.f) alpha:1];
            _statusLabel.textColor = [UIColor colorWithRed:(255/255.f) green:(255/255.f) blue:(255/255.f) alpha:1];
            break;
        default:
            break;
    }
}

-(void)viewWithoutImage {
    [self.view setNeedsDisplay];
    _profileViewHeight.constant = 15;
    [_profileView setHidden: YES];
}

@end
