//
//  Styles.m
//  KokoTemplate
//
//  Created by Sergio on 11/30/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "Styles.h"

@implementation Styles



#pragma mark - Label Styles
+(void)setLabelWith:(UILabel*)lbl Color:(UIColor*)color Font:(UIFont*)font {
    [lbl setFont:font];
    [lbl setTextColor:color];
}

#pragma mark - type Style Fount

+(void)setLabelTileHeader:(UILabel*)lbl
{
    [lbl setFont:[Fonts titleHeaderLabel]];
    [lbl setTextColor:[UIColor blackColor]];
}

+(void)setButtonLogOut:(UIButton*)btn
{
    [btn.titleLabel setFont:[Fonts buttonLogOut]];
    [btn.titleLabel setTextColor:[UIColor blackColor]];
}

+(void)setLabelNameProfile:(UILabel*)lbl
{
    [lbl setFont:[Fonts labelProfileUserName]];
    [lbl setTextColor:[UIColor blackColor]];
}

+(void)setLabelGenericProfile:(UILabel*)lbl
{
    [lbl setFont:[Fonts labelGenericProfile]];
    [lbl setTextColor:[UIColor blackColor]];
}

+(void)setLabelDescriptionGeneridc:(UILabel*)lbl
{
    [lbl setFont:[Fonts descriptionGenericLabel]];
    [lbl setTextColor:[UIColor grayColor]];
}


+(void)setButtonDeleteAccount:(UIButton*)btn
{
    [btn.titleLabel setFont:[Fonts buttonDeleteAccount]];
    [btn.titleLabel setTextColor:[Colors gray121Color]];
}

+(void)setSmallTextButton:(UIButton*)btn
{
    [btn.titleLabel setFont:[Fonts buttonSmallText]];
    [btn.titleLabel setTextColor:[Colors gray121Color]];
}

+(void)setSmallLabelGray:(UILabel*)lbl
{
    [lbl setFont:[Fonts buttonSmallText]];
    [lbl setTextColor:[Colors gray121Color]];
}

+(void)setSmallLabelGray192:(UILabel *)lbl
{
    [lbl setFont:[Fonts buttonSmallText]];
    [lbl setTextColor:[Colors gray192Color]];
}

+(void)setLabelGenericOption:(UILabel*)lbl
{
    [lbl setFont:[Fonts labelGenericOptionAndDescription]];
    [lbl setTextColor:[UIColor blackColor]];
}

+(void)setTextFormGenericPlaceholder:(UITextForm*)txt andText:(NSString*)text
{
    txt.attributedPlaceholder = [[NSAttributedString alloc] initWithString:text attributes:@{NSFontAttributeName:[Fonts placeholderTextfieldGeneric]}];
}

+(void)setTitleGenericLabel:(UILabel*)lbl {
    [lbl setFont:[Fonts titleGenericLabel]];
    [lbl setTextColor:[UIColor blackColor]];
}

+(void)setSmallGenericLabel:(UILabel*)lbl {
    [lbl setFont:[Fonts smallGenericLabel]];
    [lbl setTextColor:[UIColor blackColor]];
}

+(void)setLabelTitleAlert:(UILabel*)lbl
{
    [lbl setFont:[Fonts alertTitle]];
    [lbl setTextColor:[UIColor whiteColor]];
}

+(void)setLabelTitleAlertNew:(UILabel*)lbl
{
    [lbl setFont:[Fonts alertTitleNew]];
    [lbl setTextColor:[UIColor whiteColor]];
}

+(void)setLabelMessageAlert:(UILabel*)lbl
{
    [lbl setFont:[Fonts textFieldRegular]];
    [lbl setTextColor:[Colors whiteColor]];
}

+(void)setLabelMessageAlertNew:(UILabel*)lbl
{
    [lbl setFont:[Fonts textFieldRegularNew]];
    [lbl setTextColor:[Colors whiteColor]];
}

+(void)setButtonGenericTextWhiteColor:(UIButton*)btn
{
    [btn.titleLabel setFont:[Fonts textFieldRegular]];
    [btn.titleLabel setTextColor:[Colors coppelBlueWashed]];
}

+(void)setButtonGenericTitle:(UIButton*)btn
{
    [btn.titleLabel setFont:[Fonts buttonGeneric]];
}

+(void)setLabelTitleCellGeneric:(UILabel*)lbl
{
    [lbl setFont:[Fonts descriptionErrorGeneric]];
    [lbl setTextColor:[UIColor blackColor]];
}

+(void)setLabelDescriptionCellGeneric:(UILabel*)lbl
{
    [lbl setFont:[Fonts cellDescriptionLabel]];
    [lbl setTextColor:[UIColor blackColor]];
}

+(void)setLabelDateCellGeneric:(UILabel*)lbl
{
    [lbl setFont:[Fonts dateCellGeneric]];
    [lbl setTextColor:[UIColor blackColor]];
}

+(void)setLabelTitleErrorGeneric:(UILabel*)lbl
{
    [lbl setFont:[Fonts titleErrorGeneric]];
    [lbl setTextColor:[UIColor blackColor]];
}

+(void)setLabelDescriptionError:(UILabel*)lbl
{
    [lbl setFont:[Fonts descriptionErrorGeneric]];
    [lbl setTextColor:[UIColor blackColor]];
}
#pragma mark - Menu Lateral
+(void)setLabelMenuHamburgesa:(UILabel*)lbl
{
    [lbl setFont:[Fonts titlesMenuHamburgesa]];
    [lbl setTextColor:[Colors coppelLabelBackGround]];
}

+(void)setLabelNameColaborador:(UILabel*)lbl
{
    [lbl setFont:[Fonts poppins_Regular:28.0f]];
    [lbl setTextColor: [UIColor colorNamed:@"Labels Blancas"]];
}
+(void)setLabelNumColaborador:(UILabel*)lbl
{
    [lbl setFont:[Fonts poppins_Regular:16.0f]];
    [lbl setTextColor: [UIColor colorNamed:@"Labels Blancas"]];
}
+(void)setLabelbtnVerPerfil:(UILabel*)lbl
{
    [lbl setFont:[Fonts poppins_Regular:14.0f]];
    [lbl setTextColor: [UIColor colorNamed:@"Labels Blancas"]];
}
+(void)setLabelGeneric:(UILabel*)lbl
{
    [lbl setFont:[Fonts poppins_Regular:14.0f]];
    [lbl setTextColor: [UIColor colorNamed:@"Labels"]];
}

#pragma mark - Menu Principal (Home)
+(void)setLabelDashboardCell:(UILabel*)lbl
{
    [lbl setFont:[Fonts titlesMenuDashboardViewCell]];
    [lbl setTextColor:[Colors coppelLabelBackGround]];
}
#pragma mark - Comunicados (Home)
+(void)setLabelComunicadosListUnread:(UILabel*)lbl
{
    [lbl setFont:[Fonts poppins_SemiBold:14.0f]];
    [lbl setTextColor: [UIColor colorNamed:@"Label_unread_title_comunicados"]];
}

+(void)setLabelComunicadosListRead:(UILabel*)lbl
{
    [lbl setFont:[Fonts poppins_Regular:14.0f]];
    [lbl setTextColor: [UIColor colorNamed:@"Label_read_title_comunicados"]];
}

#pragma mark - Loading Launch (Main)

+(void)setAppNameMain:(UILabel*)lbl
{
    [lbl setFont:[Fonts poppins_Regular:47.0f]];
    [lbl setTextColor:[UIColor colorNamed:@"Labels Blancas"]];
}
#pragma mark - Set Border Views
+(void)setBorderAndShadow:(UIView*)view
{
    
    view.backgroundColor = [UIColor whiteColor];
    view.layer.cornerRadius = 6;
    view.layer.shadowColor = (__bridge CGColorRef _Nullable)([Colors shadowColors]);
    //view.layer.shadowColor = [UIColor colorWithRed:59.0f / 255.0f green:74.0f / 255.0f blue:116.0f / 255.0f alpha:0.35f].CGColor;
    view.layer.shadowOffset = CGSizeMake(0, 15);
    view.layer.shadowRadius = 12.5;
    view.layer.shadowOpacity = 0.8;
}

+(void)setBorderForHome:(UIView*)view
{
    view.layer.backgroundColor = [UIColor whiteColor].CGColor;
    view.layer.masksToBounds = YES;
    view.layer.cornerRadius = 6;
    view.layer.shadowColor = (__bridge CGColorRef _Nullable)([Colors shadowColors]);
    //view.layer.shadowColor = [UIColor colorWithRed:59.0f / 255.0f green:74.0f / 255.0f blue:116.0f / 255.0f alpha:0.35f].CGColor;
    
    view.layer.shadowOffset = CGSizeMake(0, 15);
    view.layer.shadowRadius = 12.5;
    view.layer.shadowOpacity = 0.8;
}

+(void)setWhiteBorderAndShadow:(UIView*)view
{
    view.backgroundColor = [UIColor whiteColor];
    
    view.layer.cornerRadius = view.frame.size.width / 2;
    
    view.layer.borderColor = [UIColor whiteColor].CGColor;
    view.layer.borderWidth = 2.0;
    view.layer.shadowColor = (__bridge CGColorRef _Nullable)([Colors shadowColors]);
   // view.layer.shadowColor = [UIColor colorWithRed:59.0f / 255.0f green:74.0f / 255.0f blue:116.0f / 255.0f alpha:0.35f].CGColor;
    view.layer.shadowOffset = CGSizeMake(0, 15);
    view.layer.shadowRadius = 12.5;
    view.layer.shadowOpacity = 0.8;
}

+(void)setBorderForView:(UIView*)view{
    view.layer.masksToBounds = YES;
    view.layer.cornerRadius = 6;
    view.layer.shadowColor = (__bridge CGColorRef _Nullable)([Colors shadowColors]);
   // view.layer.shadowColor = [UIColor colorWithRed:59.0f / 255.0f green:74.0f / 255.0f blue:116.0f / 255.0f alpha:0.35f].CGColor;
    view.layer.shadowOffset = CGSizeMake(0, 15);
    view.layer.shadowRadius = 12.5;
    view.layer.shadowOpacity = 0.8;
}

+(void)setLinkStyleToButton:(UIButton*)button{
    button.clipsToBounds = NO;
    
}

+(void)setTableCellBorderAndShadow:(UIView*)view
{
    view.layer.shadowColor = (__bridge CGColorRef _Nullable)([Colors shadowColors]);
    //view.layer.shadowColor = [UIColor colorWithRed:59.0f / 255.0f green:74.0f / 255.0f blue:116.0f / 255.0f alpha:0.35f].CGColor;
    view.layer.shadowOffset = CGSizeMake(0, 6);
    view.layer.shadowRadius = 4.0;
    view.layer.shadowOpacity = 0.6;
    
    view.layer.cornerRadius = 6;
}



@end
