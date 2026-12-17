//
//  Styles.h
//  KokoTemplate
//
//  Created by Sergio on 11/30/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface Styles : UIView

#pragma mark - Label Styles
+(void)setLabelWith:(UILabel*)lbl Color:(UIColor*)color Font:(UIFont*)font;

#pragma mark - type Style Fount

+(void)setLabelTileHeader:(UILabel*)lbl;
+(void)setButtonLogOut:(UIButton*)btn;
+(void)setLabelNameProfile:(UILabel*)lbl;
+(void)setLabelGenericProfile:(UILabel*)lbl;
+(void)setButtonDeleteAccount:(UIButton*)btn;
+(void)setLabelGenericOption:(UILabel*)lbl;
+(void)setTextFormGenericPlaceholder:(UITextForm*)txt andText:(NSString*)text;
+(void)setTitleGenericLabel:(UILabel*)lbl;
+(void)setSmallGenericLabel:(UILabel*)lbl;
+(void)setLabelTitleAlert:(UILabel*)lbl;
+(void)setLabelMessageAlert:(UILabel*)lbl;
+(void)setButtonGenericTextWhiteColor:(UIButton*)btn;
+(void)setSmallTextButton:(UIButton*)btn;
+(void)setButtonGenericTitle:(UIButton*)btn;
+(void)setLabelTitleCellGeneric:(UILabel*)lbl;
+(void)setLabelDescriptionCellGeneric:(UILabel*)lbl;
+(void)setLabelDateCellGeneric:(UILabel*)lbl;
+(void)setLabelTitleErrorGeneric:(UILabel*)lbl;
+(void)setLabelDescriptionError:(UILabel*)lbl;
+(void)setSmallLabelGray:(UILabel*)lbl;
+(void)setLabelNameColaborador:(UILabel*)lbl;
+(void)setLabelMenuHamburgesa:(UILabel*)lbl;
+(void)setLabelDashboardCell:(UILabel*)lbl;
+(void)setSmallLabelGray192:(UILabel *)lbl;
+(void)setLabelDescriptionGeneridc:(UILabel*)lbl;
+(void)setLabelTitleAlertNew:(UILabel*)lbl;
+(void)setLabelMessageAlertNew:(UILabel*)lbl;
+(void)setLabelNumColaborador:(UILabel*)lbl;
+(void)setLabelbtnVerPerfil:(UILabel*)lbl;
#pragma mark - Set Border Views
+(void)setBorderAndShadow:(UIView*)view;
+(void)setBorderForHome:(UIView*)view;
+(void)setWhiteBorderAndShadow:(UIView*)view;
+(void)setBorderForView:(UIView*)view;
+(void)setLinkStyleToButton:(UIButton*)button;
+(void)setLabelGeneric:(UILabel*)lbl;
+(void)setTableCellBorderAndShadow:(UIView*)view;
+(void)setLabelComunicadosListUnread:(UILabel*)lbl;
+(void)setLabelComunicadosListRead:(UILabel*)lbl;
+(void)setAppNameMain:(UILabel*)lbl;
@end
