//
//  OptLikeDisLikeViewController.m
//  KokoTemplate
//
//  Created by Sergio on 24/11/20.
//  Copyright © 2020 Kokonut. All rights reserved.
//

#import "OptLikeDisLikeViewController.h"
#import "OptionCollectionViewCell.h"
#define CELL_LIST_ID @"OptionCell"
#import <QuartzCore/QuartzCore.h>

@interface OptLikeDisLikeViewController () {
    NSMutableArray *optionArray;
    NSIndexPath *currentIndexPath;
}

@property (weak, nonatomic) IBOutlet UIView *headerView;
@property (weak, nonatomic) IBOutlet UILabel *titleScreenLabel;
@property (weak, nonatomic) IBOutlet UILabel *questionLabel;
@property (weak, nonatomic) IBOutlet UIButton *sendButton;
@property (weak, nonatomic) IBOutlet UICollectionView *optionCollectionView;
@property (weak, nonatomic) IBOutlet UIImageView *likeDislikeImage;

@end

@implementation OptLikeDisLikeViewController
@synthesize delegate;

- (void)viewDidLoad {
    [super viewDidLoad];
    _optionCollectionView.dataSource = self;
    _optionCollectionView.delegate = self;
    currentIndexPath = nil;
    [_optionCollectionView registerNib:[UINib nibWithNibName:@"OptionCollectionViewCell" bundle:nil] forCellWithReuseIdentifier:@"OptionCell"];
    _titleScreenLabel.text = _moduleName;
    _questionLabel.text = _titleName;
    _likeDislikeImage.image = [UIImage imageNamed:_imageName];
    optionArray = [[NSMutableArray alloc] init];
    [_sendButton setUserInteractionEnabled:NO];
    [_sendButton setBackgroundColor:[UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1]];
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    _headerView.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.30f].CGColor;
    _headerView.layer.shadowOffset = CGSizeMake(1, 2);
    _headerView.layer.shadowOpacity = 0.5;
    _headerView.layer.shadowRadius = 5;
    
}

#pragma mark IBAction
- (IBAction)backAction:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)sendAction:(id)sender {
    int value = [optionArray[0] intValue];
    [self sendValue:value];
}

#pragma mark - UItableview delegates
//DELEGADOS DE TABLEVIEW

- (NSInteger)collectionView:(nonnull UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return _likeDisLikeVO.count;
}

- (nonnull __kindof UICollectionViewCell *)collectionView:(nonnull UICollectionView *)collectionView cellForItemAtIndexPath:(nonnull NSIndexPath *)indexPath {
    return [self getCellForTableView:indexPath withTableView:collectionView];
}

//Configuracion de la celda
-(UICollectionViewCell *)getCellForTableView:(NSIndexPath *)indexPath withTableView:(UICollectionView *)collectioView {
    OptionCollectionViewCell * cell = [collectioView dequeueReusableCellWithReuseIdentifier:CELL_LIST_ID forIndexPath:indexPath];
    cell.optionLabel.text = _likeDisLikeVO[indexPath.row].des_calificar;
    cell.layer.shadowColor = [UIColor colorWithRed:0.0f / 255.0f green:32.0f / 255.0f blue:56.0f / 255.0f alpha:0.30f].CGColor;
    cell.layer.shadowOffset = CGSizeMake(1, 2);
    cell.layer.shadowOpacity = 1;
    cell.layer.shadowRadius = 5;
    cell.layer.cornerRadius = 5;
    cell.clipsToBounds = NO;
    cell.layer.masksToBounds = NO;
    NSNumber *saveID = [NSNumber numberWithInt:_likeDisLikeVO[indexPath.row].idu_calificar];
    BOOL isTheObjectThere = [optionArray containsObject:saveID];
    if (isTheObjectThere != YES) {
        [cell.selectedImage setHidden:YES];
    } else {
        [cell.selectedImage setHidden:NO];
    }
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    OptionCollectionViewCell *cell = (OptionCollectionViewCell *)[collectionView cellForItemAtIndexPath:indexPath];
    NSNumber *saveID = [NSNumber numberWithInt:_likeDisLikeVO[indexPath.row].idu_calificar];
    BOOL isTheObjectThere = [optionArray containsObject:saveID];
    if (isTheObjectThere != YES) {
        if (currentIndexPath != nil) {
            OptionCollectionViewCell *pastCell = (OptionCollectionViewCell *)[collectionView cellForItemAtIndexPath:currentIndexPath];
            pastCell.selectedImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
            [pastCell.selectedImage setHidden:YES];
        }
        [optionArray removeAllObjects];
        [optionArray addObject:saveID];
        [_sendButton setHidden:NO];
        [_sendButton setUserInteractionEnabled:YES];
        [_sendButton setBackgroundColor:[UIColor colorNamed:@"Primary"]];
        dispatch_async(dispatch_get_main_queue(), ^(void) {
            cell.selectedImage.image = [UIImage imageNamed:@"icnSeleccionado"];
            cell.selectedImage.clipsToBounds = YES;
            cell.selectedImage.layer.cornerRadius = cell.selectedImage.frame.size.width/2;
            [cell.selectedImage setHidden:NO];
            cell.selectedImage.layer.masksToBounds = YES;
        });
    } else {
        [optionArray removeObject:saveID];
        if (optionArray.count == 0) {
            [_sendButton setUserInteractionEnabled:NO];
            [_sendButton setBackgroundColor:[UIColor colorWithRed:(155/255.f) green:(155/255.f) blue:(155/255.f) alpha:1]];
        }
        cell.selectedImage.image = [UIImage imageNamed:@"icnNoSeleccionado"];
        [cell.selectedImage setHidden:YES];
        currentIndexPath = nil;
    }
    currentIndexPath = indexPath;
}


- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    if (IS_IPHONE_5) {
        return CGSizeMake(120, 70);
    } else {
        return CGSizeMake(150, 70);
    }
}

//METODO PARA ENVIAR VALOR SELECCIONADO
-(void)sendValue:(int)value {
    [delegate sendLike:[NSString stringWithFormat:@"%d", value]];
    [self.navigationController popViewControllerAnimated:YES];
}

@end
