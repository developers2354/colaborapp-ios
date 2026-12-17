//
//  RealmFacade.h
//  KokoTemplate
//
//  Created by Christian on 05/01/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "LanguageLocalizationVO.h"
#import "SectionsVO.h"

@interface RealmFacade : NSObject
@property(strong, nonatomic)RLMRealm * _Nullable realm;

-(void)deletAllObject;
#pragma mark - DashboardUserItems
-(void) saveDashboardUserOrder:(NSArray<UserServiceVM*>*_Nonnull) array;
-(void) updateDashboardUserOrder:(NSArray<UserServiceVM*>*_Nonnull) newArray forUser:(NSString*_Nonnull) userId;
-(NSArray*_Nonnull) getDashboardUserOrder:(NSString*_Nonnull) userId;
-(void)deleteDashboard:(NSString*_Nonnull) userId;

#pragma mark - Sections & Subsections

-(void) saveSectionItems:(NSArray<SectionsVO*>*_Nonnull)sectionsArray;
-(void) deleteAllSectionItems;
-(NSArray<SectionsVO*>*_Nonnull) getUserSections;

#pragma mark - Localization
-(void)setLocalizationWithLanguage:(LocalizedVO*_Nonnull)localized;
-(void)updateLocalizationWithLanguage:(NSString*_Nullable)language andLocalizedVO:(LocalizedVO*_Nullable)localized;
-(NSMutableDictionary*_Nullable)getLocalizedDictionaryWithLanguage:(NSString*_Nullable)language;
-(NSString*_Nullable)getVersionLocalizedWithLanguage:(NSString*_Nullable)language;
-(void)deletObjectWithLanguage:(NSString*_Nullable)language;

#pragma mark - Language List

-(void)setLanguageWithArrayLanguage:(NSMutableArray <LanguageLocalizationVO*>*_Nullable)array;
-(void)setLanguageWithLanguageLocalizationVO:(LanguageLocalizationVO*_Nullable)languageLoVO;
-(void)updateLanguageWithLanguageLocalizationVO:(LanguageLocalizationVO*_Nullable)languageLoVO;
-(NSMutableArray<LanguageLocalizationVO*>*_Nullable)getArrayLanguage;
-(void)deletObjectWithLanguageLocalizationVO:(LanguageLocalizationVO*_Nullable)languageLoVO;

+(id _Nullable )sharedInstance;
@end
