//
//  SocialNetworksTableViewCell.m
//  KokoTemplate
//
//  Created by Christian Fernandez on 27/12/17.
//  Copyright © 2017 Kokonut. All rights reserved.
//

#import "SocialNetworksTableViewCell.h"
#define CELL_WIDTH 200
#define CELL_SPACING 10

@implementation SocialNetworksTableViewCell{
    NSMutableArray *socialNetworksArray;
}
@synthesize lblDescription;
@synthesize socialCollectionView;

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    socialNetworksArray = [[NSMutableArray alloc] init];
    [lblDescription setFont:[Fonts mainTitleFont]];
    socialCollectionView.delegate = self;
    socialCollectionView.dataSource = self;
    [socialCollectionView registerNib:[UINib nibWithNibName:@"SNCollectionViewCell" bundle:[NSBundle mainBundle]] forCellWithReuseIdentifier:@"snCell"];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

#pragma mark - Reload Collection
-(void) setDataWithArray:(NSMutableArray*) data{
    socialNetworksArray = data;
    [socialCollectionView reloadData];
}

#pragma mark - Collection Delegates

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return socialNetworksArray.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    SNCollectionViewCell *cell = [socialCollectionView dequeueReusableCellWithReuseIdentifier:@"snCell" forIndexPath:indexPath];
    ContactVO *contact = socialNetworksArray[indexPath.row];
    if([contact.detail isEqualToString:@"Facebook"]){
        //Facebook
        cell.imgSocial.image = [UIImage imageNamed:@"fbicon_alpha"];
    } else if([contact.detail isEqualToString:@"Twitter"]){
        //Twitter
        cell.imgSocial.image = [UIImage imageNamed:@"twittericon_alpha"];
    }else if([contact.detail isEqualToString:@"Instagram"])
    {
        //Instagram
        cell.imgSocial.image = [UIImage imageNamed:@"Instagram"];
    }
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    ContactVO *contact = socialNetworksArray[indexPath.row];
//    if([contact.type isEqualToString:@"1"]){
//        if ([[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:[NSString stringWithFormat:@"fb://profile/%@", @"fb://profile/"]]]) {
//            NSURL *url = [NSURL URLWithString:contact.body];
//            [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:NULL];
//            return;
//        }
//    } else if([contact.type isEqualToString:@"2"]){
//        NSURL *twitterUrl = [NSURL URLWithString:[NSString stringWithFormat:@"twitter://profile/%@", contact]];
//        if ([[UIApplication sharedApplication] canOpenURL:twitterUrl]) {
//            [[UIApplication sharedApplication] openURL:twitterUrl];
//        }
//    }
    NSURL *url = [NSURL URLWithString:contact.body];
    [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:NULL];
}


- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section
{
    // Add inset to the collection view if there are not enough cells to fill the width.
    CGFloat cellSpacing = ((UICollectionViewFlowLayout *) collectionViewLayout).minimumLineSpacing;
    CGFloat cellWidth = ((UICollectionViewFlowLayout *) collectionViewLayout).itemSize.width;
    NSInteger cellCount = [collectionView numberOfItemsInSection:section];
    CGFloat inset = (collectionView.bounds.size.width - (cellCount * cellWidth) - ((cellCount - 1)*cellSpacing)) * 0.5;
    inset = MAX(inset, 0.0);
    return UIEdgeInsetsMake(0.0, inset, 0.0, 0.0);
}

@end
