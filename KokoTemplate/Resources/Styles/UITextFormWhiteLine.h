//
//  UITextFormWhiteLine.h
//  KokoTemplate
//
//  Created by Sergio on 9/12/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

#define MAXLENGTH 50
#define MAXZIPCODE 5
#define MAXPHONE3 3
#define MAXPHONE4 4

@protocol TextFieldFormWhiteDelegate <NSObject>
@required
-(void)textFieldReturnGoOrDone;
-(void)keyboardOff;
@end

@interface UITextFormWhiteLine : UITextField <UITextFieldDelegate, UIPickerViewDataSource, UIPickerViewDelegate>
{
    UILabel *errlbl;
    UIPickerView *pickerView;
    UIDatePicker *datePicker;
    NSArray *pickerData;
    FormTypes actualFormType;
    FormPickerTypes actualPickerType;
}

@property BOOL forceToScroll;
@property int messureY;
@property BOOL isFieldEditing;
@property(strong, nonatomic)NSString * _Nonnull idState;
@property(nonatomic, assign) BOOL scrollToTop;

NS_ASSUME_NONNULL_BEGIN
@property(nonatomic,weak)id <TextFieldFormDelegate>delegateTextForm;
NS_ASSUME_NONNULL_END

#pragma mark - Register for Keyboard Notifications;
+(void)deregisterFromKeyboardNotifications;

//All the method to use in every tex field.
-(void)setScrollView:(nonnull UIScrollView*)scrollView;
-(void)showValidationError:(nonnull NSString*)errorMessage;
-(void)showValidationErrorWide:(nonnull NSString*)errorMessage;
-(void)setTextFieldType:(FormTypes)formType;
-(void)setTextPickerType:(FormPickerTypes)formType andData:(nonnull NSArray*)data;
-(void)removeWhiteBottomLine;
-(void)hideClearButton;
-(void)clearTextFieldValidation;
@end
