//
//  RequestControlsTableViewCell.m
//  KokoTemplate
//
//  Created by Sergio on 4/1/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "RequestControlsTableViewCell.h"

@implementation RequestControlsTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    _statusLabel.layer.cornerRadius = 5;
    _statusLabel.clipsToBounds = YES;
    _travelDestinyLabel.numberOfLines = 0;
    [_travelDestinyLabel sizeToFit];
    if (IS_IPHONE_5) {
        UIFont *font = _requestNumberLabel.font;
        _requestNumberLabel.font = [font fontWithSize:9];
        _complementLabel.font = [font fontWithSize:9];
        _travelDestinyLabel.font = [font fontWithSize:9];
        _startDateLabel.font = [font fontWithSize:9];
        _endDateLabel.font = [font fontWithSize:9];
        _startDateTopConstraint.constant = 4;
        _travelDestinyTopConstraint.constant = 4;
        _requestNumberTopConstraint.constant = 13;
        _travelDestinyWidth.constant = 83;
    } else if (IS_IPHONE_6P) {
        _travelLeftConstraint.constant = 10;
        _startDateRightConstraint.constant = 40;
        _endDateRightConstraint.constant = 40;
    } else {
        _startDateRightConstraint.constant = 12;
        _endDateRightConstraint.constant = 12;
    }
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

-(void)statusView:(int)colorNumber text:(NSString*)message {
    _statusLabel.text = message;
    switch (colorNumber) {
        case 0:
            //GRIS
            _statusLabel.backgroundColor = [UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1];
            _statusLabel.textColor = [UIColor colorWithRed:(255/255.f) green:(255/255.f) blue:(255/255.f) alpha:1];
            break;
        case 1:
            //AMARILLO
            _statusLabel.backgroundColor = [UIColor colorWithRed:(253/255.f) green:(221/255.f) blue:(46/255.f) alpha:1];
            _statusLabel.textColor = [UIColor colorWithRed:(62/255.f) green:(62/255.f) blue:(62/255.f) alpha:1];
            break;
        case 2:
            //VERDE
            _statusLabel.backgroundColor = [UIColor colorWithRed:(109/255.f) green:(195/255.f) blue:(16/255.f) alpha:1];
            _statusLabel.textColor = [UIColor colorWithRed:(255/255.f) green:(255/255.f) blue:(255/255.f) alpha:1];
            break;
        case 3:
            //ROJO
            _statusLabel.backgroundColor = [UIColor colorWithRed:(204/255.f) green:(21/255.f) blue:(21/255.f) alpha:1];
            _statusLabel.textColor = [UIColor colorWithRed:(255/255.f) green:(255/255.f) blue:(255/255.f) alpha:1];
            break;
        case 4:
            //AZUL
            _statusLabel.backgroundColor = [UIColor colorWithRed:(10/255.f) green:(157/255.f) blue:(213/255.f) alpha:1];
            _statusLabel.textColor = [UIColor colorWithRed:(255/255.f) green:(255/255.f) blue:(255/255.f) alpha:1];
            break;
        case 5:
            //NEGRO
            _statusLabel.backgroundColor = [UIColor colorWithRed:(30/255.f) green:(31/255.f) blue:(31/255.f) alpha:1];
            _statusLabel.textColor = [UIColor colorWithRed:(255/255.f) green:(255/255.f) blue:(255/255.f) alpha:1];
            break;
        case 6:
            //NARANJA
            _statusLabel.backgroundColor = [UIColor colorWithRed:(255/255.f) green:(127/255.f) blue:(9/255.f) alpha:1];
            _statusLabel.textColor = [UIColor colorWithRed:(255/255.f) green:(255/255.f) blue:(255/255.f) alpha:1];
            break;
        default:
            break;
    }
}

-(void)nameView {
    _requestNumberTopConstraint.constant = 32;
    _travelDestinyTopConstraint.constant = 18;
    _startDateTopConstraint.constant = 18;
    _statusLabelTopConstraint.constant = 21;
}

@end
