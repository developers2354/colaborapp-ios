//
//  CommentModalViewController.m
//  KokoTemplate
//
//  Created by Sergio on 7/15/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import "CommentModalViewController.h"

@interface CommentModalViewController ()

@end

@implementation CommentModalViewController
@synthesize delegate;

- (void)viewDidLoad {
    [super viewDidLoad];
    _commentsTextView.delegate = self;
    [_okButton setUserInteractionEnabled:NO];
    [_okButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
    UIGestureRecognizer *tapper;
    tapper = [[UITapGestureRecognizer alloc]
              initWithTarget:self action:@selector(handleSingleTap:)];
    tapper.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tapper];
    // Que el teclado no tape las observaciones/comentarios (igual que Android).
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillChangeFrame:) name:UIKeyboardWillChangeFrameNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
    if ([_type isEqualToString:@"1"]) {
        _titleTextLabel.text = @"Observaciones";
        if (_fromEdit) {
            _descriptionTitleLabel.text = @"Escribe el motivo por el cual modifica las vacaciones del colaborador";
            // En edición las observaciones son obligatorias: ocultamos el label "(opcional)"
            // y dejamos el botón deshabilitado hasta que el usuario escriba algo.
            [_optionalLabel setHidden:YES];
            [_okButton setUserInteractionEnabled:NO];
            [_okButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
        } else {
            _descriptionTitleLabel.text = @"Escribe el motivo por el cual agenda las vacaciones del colaborador";
            [_okButton setUserInteractionEnabled:YES];
            [_okButton setBackgroundColor:[UIColor colorNamed:@"Primary"]];
            [_optionalLabel setHidden:NO];
        }
        _commentsTextView.text = @"Ingresa tus observaciones aquí";
    }
    
    if (IS_IPHONE_5) {
        UIFont *font = _descriptionTitleLabel.font;
        _descriptionTitleLabel.font = [font fontWithSize:12];
        
        UIFont *fontTitle = _titleTextLabel.font;
        _titleTextLabel.font = [fontTitle fontWithSize:18];
        
        UIFont *fontOptional = _optionalLabel.font;
        _optionalLabel.font = [fontOptional fontWithSize:11];
    }
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self setStyles];
}

-(void)setStyles {
    _commentsTextView.layer.cornerRadius = 5;
    _cancelButton.layer.cornerRadius = _cancelButton.frame.size.height / 2.0;
    _cancelButton.clipsToBounds = YES;
    _okButton.layer.cornerRadius = _okButton.frame.size.height / 2.0;
    _okButton.clipsToBounds = YES;
    _contentView.layer.cornerRadius = 5;
}

- (IBAction)cancelAction:(id)sender {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)okAction:(id)sender {
    if ([_type isEqualToString:@"1"]) {
        if ([_commentsTextView.text isEqualToString:@"Ingresa tus observaciones aquí"]) {
            _commentsTextView.text = @"";
        }
        [delegate calendarAutorization:_commentsTextView.text];
    } else {
        [delegate rejectMessage:_commentsTextView.text];
    }
    
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

// Sube el modal lo necesario para que el campo y los botones queden arriba del teclado.
- (void)keyboardWillChangeFrame:(NSNotification *)notification {
    CGRect keyboardFrame = [self.view convertRect:[notification.userInfo[UIKeyboardFrameEndUserInfoKey] CGRectValue] fromView:nil];
    CGFloat contentBottom = CGRectGetMaxY([_contentView convertRect:_contentView.bounds toView:self.view]) - _contentView.transform.ty;
    CGFloat overlap = contentBottom + 8 - CGRectGetMinY(keyboardFrame);
    NSTimeInterval duration = [notification.userInfo[UIKeyboardAnimationDurationUserInfoKey] doubleValue];
    [UIView animateWithDuration:duration animations:^{
        self.contentView.transform = overlap > 0 ? CGAffineTransformMakeTranslation(0, -overlap) : CGAffineTransformIdentity;
    }];
}

- (void)keyboardWillHide:(NSNotification *)notification {
    NSTimeInterval duration = [notification.userInfo[UIKeyboardAnimationDurationUserInfoKey] doubleValue];
    [UIView animateWithDuration:duration animations:^{
        self.contentView.transform = CGAffineTransformIdentity;
    }];
}

//Accion para desaparecer el teclado al tocar la pantalla
- (void)handleSingleTap:(UITapGestureRecognizer *) sender {
    [self.view endEditing:YES];
}

- (void)textViewDidBeginEditing:(UITextView *)textView {
    [_commentsTextView setTextColor:[UIColor colorNamed:@"Labels"]];
    if ([_type isEqualToString:@"1"]) {
        if ([textView.text isEqualToString:@"Ingresa tus observaciones aquí"]) {
            textView.text = @"";
        }
    } else {
        if ([textView.text isEqualToString:@"Ingresa tus razones aquí"]) {
            textView.text = @"";
        }
    }
}

- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text {
    if ([textView isFirstResponder]) {
        if ([[[textView textInputMode] primaryLanguage] isEqualToString:@"emoji"] || ![[textView textInputMode] primaryLanguage]) {
            return NO;
        } else {
            return textView.text.length + (text.length - range.length) <= 200;
        }
    }
    return YES;
}

- (void)textViewDidChange:(UITextView *)textView {
    // En edición las observaciones son obligatorias: validamos en cada cambio
    // para que el botón se habilite tan pronto haya texto real (sin esperar al endEditing).
    if ([_type isEqualToString:@"1"] && _fromEdit) {
        NSString *trimmed = [textView.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        BOOL hasContent = trimmed.length > 0 && ![trimmed isEqualToString:@"Ingresa tus observaciones aquí"];
        if (hasContent) {
            [_okButton setUserInteractionEnabled:YES];
            [_okButton setBackgroundColor:[UIColor colorNamed:@"Primary"]];
        } else {
            [_okButton setUserInteractionEnabled:NO];
            [_okButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
        }
    }
}

- (void)textViewDidEndEditing:(UITextView *)textView{
    if ([_type isEqualToString:@"1"]) {
        if (_fromEdit) {
            // Misma validación que textViewDidChange: obligatorio cuando es edición.
            NSString *trimmed = [textView.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
            BOOL hasContent = trimmed.length > 0 && ![trimmed isEqualToString:@"Ingresa tus observaciones aquí"];
            if (hasContent) {
                [_okButton setUserInteractionEnabled:YES];
                [_okButton setBackgroundColor:[UIColor colorNamed:@"Primary"]];
            } else {
                [_okButton setUserInteractionEnabled:NO];
                [_okButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
            }
        }
    } else {
        if (textView.text.length > 4) {
            [_okButton setUserInteractionEnabled:YES];
            [_okButton setBackgroundColor:[UIColor colorNamed:@"Primary"]];
        } else {
            [_okButton setUserInteractionEnabled:NO];
            [_okButton setBackgroundColor:[UIColor colorNamed:@"Text Soft"]];
        }
    }
}

@end
