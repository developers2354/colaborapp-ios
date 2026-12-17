//
//  RealmFacade.m
//  KokoTemplate
//
//  Created by Christian on 05/01/18.
//  Copyright © 2018 Kokonut. All rights reserved.
//

#import "RealmFacade.h"
#import "LocalizedDictionaryRealm.h"
#import "DashboardOrderedItem.h"
#import "LanguageRealm.h"
#import "SubSectionVO.h"
#import "SectionItems.h"

@implementation RealmFacade

@synthesize realm = _realm;

+ (id)sharedInstance {
    static RealmFacade *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
    });
    
    return sharedInstance;
}

-(id)init
{
    if(self=[super init])
    {
        self.realm = [RLMRealm defaultRealm];
    }
    return self;
}

#pragma mark - Delete Object

-(void)deleteObject:(RLMObject*)objec
{
    [_realm beginWriteTransaction];
    [_realm deleteObject:objec];
    [_realm commitWriteTransaction];
}

-(void)deletAllObject
{
    [_realm beginWriteTransaction];
    [_realm deleteAllObjects];
    [_realm commitWriteTransaction];
}

#pragma mark - DashboardItemOrder
-(void) saveDashboardUserOrder:(NSArray<UserServiceVM*>*) array{
    for (int i=0; i<array.count; i++) {
        [_realm beginWriteTransaction];
        DashboardOrderedItem *obj = [[DashboardOrderedItem alloc] init];
        UserServiceVM *item = array[i];
        obj.name = item.model.title;
        obj.imageName = item.model.image;
        obj.identifier = item.model.identyfier;
        obj.userID = item.model.userId;
        [_realm addObject:obj];
        [_realm commitWriteTransaction];
    }
}

-(void)deleteDashboard:(NSString*) userId {
    NSPredicate *pred = [NSPredicate predicateWithFormat:@"userID = %@",
                         userId];
    RLMResults <DashboardOrderedItem*> *array = [DashboardOrderedItem objectsWithPredicate:pred];
    [_realm beginWriteTransaction];
    [_realm deleteObjects:array];
    [_realm commitWriteTransaction];
}

-(void) updateDashboardUserOrder:(NSArray<UserServiceVM*>*) newArray forUser:(NSString*) userId {
    [_realm beginWriteTransaction];
    
    NSPredicate *pred = [NSPredicate predicateWithFormat:@"userID = %@", userId];
    RLMResults <DashboardOrderedItem*> *oldObjects = [DashboardOrderedItem objectsWithPredicate:pred];
    [_realm deleteObjects:oldObjects];
    
    for (UserServiceVM *item in newArray) {
        DashboardOrderedItem *obj = [[DashboardOrderedItem alloc] init];
        obj.name = item.model.title;
        obj.imageName = item.model.image;
        obj.identifier = item.model.identyfier;
        obj.userID = userId;
        
        [_realm addObject:obj];
    }
    
    [_realm commitWriteTransaction];
}


-(NSArray*) getDashboardUserOrder:(NSString*) userId {
    NSPredicate *pred = [NSPredicate predicateWithFormat:@"userID = %@",
                         userId];
    RLMResults <DashboardOrderedItem*> *array = [DashboardOrderedItem objectsWithPredicate:pred];
    if(array == nil) return nil;
    else{
        NSMutableArray *result = [[NSMutableArray alloc] init];
        for (int i=0; i<array.count; i++) {
            UserServiceVO *obj = [[UserServiceVO alloc] init];
            obj.title = array[i].name;
            obj.image = array[i].imageName;
            obj.identyfier = array[i].identifier;
            obj.userId = array[i].userID;
            [result addObject:[[UserServiceVM alloc] initWithModel:obj]];
        }
        return result;
    }
}

-(void) saveSectionItems:(NSArray<SectionsVO*>*)sectionsArray {
    RLMResults <SectionItems*> *array = [SectionItems allObjects];
    [_realm beginWriteTransaction];
    [_realm deleteObjects:array];
    [_realm commitWriteTransaction];
    for (int i=0; i<sectionsArray.count; i++) {
        [_realm beginWriteTransaction];
        SectionItems *obj = [[SectionItems alloc] init];
        SectionsVO *item = sectionsArray[i];
        obj.idu_seccion = item.idu_seccion;
        obj.seccion = item.seccion;
        obj.seccion_nombre = item.seccion_nombre;
        if (item.subseccion > 0) {
            for (int j=0; j<item.subseccion.count; j++) {
                SubSectionsItems *subItem = [[SubSectionsItems alloc] init];
                subItem.idu_subseccion = item.subseccion[j].idu_subseccion;
                subItem.cve_subseccion = item.subseccion[j].cve_subseccion;
                subItem.subseccion_nombre = item.subseccion[j].subseccion_nombre;
                [obj.subseccion addObject:subItem];
            }
        }
        [_realm addObject:obj];
        [_realm commitWriteTransaction];
    }
}

-(void) deleteAllSectionItems {
    RLMResults <SectionItems*> *array = [SectionItems allObjects];
    [_realm beginWriteTransaction];
    [_realm deleteObjects:array];
    [_realm commitWriteTransaction];
}

-(NSArray<SectionsVO*>*) getUserSections {
    RLMResults <SectionItems*> *array = [SectionItems allObjects];
    if(array == nil) return nil;
    else{
        NSMutableArray *result = [[NSMutableArray alloc] init];
        for (int i=0; i<array.count; i++) {
            SectionsVO *obj = [[SectionsVO alloc] init];
            SectionItems *itemRealm = array[i];
            obj.idu_seccion = itemRealm.idu_seccion;
            obj.seccion = itemRealm.seccion;
            obj.seccion_nombre = itemRealm.seccion_nombre;
            if (itemRealm.subseccion.count > 0 ) {
                NSMutableArray *subResult = [[NSMutableArray alloc] init];
                for (int j=0; j<itemRealm.subseccion.count; j++) {
                    SubSectionVO *subObj = [[SubSectionVO alloc] init];
                    subObj.idu_subseccion = itemRealm.subseccion[j].idu_subseccion;
                    subObj.cve_subseccion = itemRealm.subseccion[j].cve_subseccion;
                    subObj.subseccion_nombre = itemRealm.subseccion[j].subseccion_nombre;
                    [subResult addObject:subObj];
                }
                obj.subseccion = subResult;
            }
            [result addObject: obj];
        }
        return result;
    }
}

#pragma mark - Localization

-(void)setLocalizationWithLanguage:(LocalizedVO*)localized
{
    [_realm beginWriteTransaction];
    LocalizedDictionaryRealm *localizedDRealm = [[LocalizedDictionaryRealm alloc] init];
    localizedDRealm.language = localized.language;
    localizedDRealm.version = localized.version;
    
    for(int i=0, arrayContent = (int)localized.arrayLanguage.count; i<arrayContent; i++)
    {
        LocalizedStringRealm *localizedStringRLM = [[LocalizedStringRealm alloc] init];
        localizedStringRLM.key = [localized.arrayLanguage objectAtIndex:i].key;
        localizedStringRLM.value = [localized.arrayLanguage objectAtIndex:i].value;
        
        [localizedDRealm.arrayLocalized addObject:localizedStringRLM];
    }
    
    [_realm addObject:localizedDRealm];
    [_realm commitWriteTransaction];
}

-(void)updateLocalizationWithLanguage:(NSString*)language andLocalizedVO:(LocalizedVO*)localized
{
    LocalizedDictionaryRealm *localizedDRLM = [LocalizedDictionaryRealm objectForPrimaryKey:language];
    [_realm beginWriteTransaction];
    localizedDRLM.version = localized.version;
    
    for(int i=0, arrayContent = (int)localized.arrayLanguage.count; i<arrayContent; i++)
    {
        for(int j=0, arrayRLMCount = (int)localizedDRLM.arrayLocalized.count; j < arrayRLMCount; j++){
            
            if([[localized.arrayLanguage objectAtIndex:i].key isEqual:[localizedDRLM.arrayLocalized objectAtIndex:j].key]){
                [localizedDRLM.arrayLocalized objectAtIndex:j].value = [localized.arrayLanguage objectAtIndex:i].value;
            }else if(j == arrayRLMCount - 1){
                LocalizedStringRealm *localizedStringRLM = [[LocalizedStringRealm alloc] init];
                localizedStringRLM.key = [localized.arrayLanguage objectAtIndex:i].key;
                localizedStringRLM.value = [localized.arrayLanguage objectAtIndex:i].value;
                
                [localizedDRLM.arrayLocalized addObject:localizedStringRLM];
            }
        }
    }
    
    [_realm commitWriteTransaction];
}

-(NSMutableDictionary*)getLocalizedDictionaryWithLanguage:(NSString*)language
{
    LocalizedDictionaryRealm *data = [LocalizedDictionaryRealm objectForPrimaryKey:language];
    if(data == nil) return nil;
    else{
        NSMutableDictionary *result = [[NSMutableDictionary alloc] init];
        for (int i=0; i<data.arrayLocalized.count; i++) {
            LocalizedStringRealm *obj = [data.arrayLocalized objectAtIndex:i];
            [result setObject:obj.value forKey:obj.key];
        }
        return result;
    }
}

-(NSString*)getVersionLocalizedWithLanguage:(NSString*)language
{
    LocalizedDictionaryRealm *data = [LocalizedDictionaryRealm objectForPrimaryKey:language];
    if(data == nil) return nil;
    else
        return data.version;
}

-(void)deletObjectWithLanguage:(NSString*)language
{
    LocalizedDictionaryRealm *localizedDRLM = [LocalizedDictionaryRealm objectForPrimaryKey:language];
    [self deleteObject:localizedDRLM];
}

#pragma mark - Language List

-(void)setLanguageWithArrayLanguage:(NSMutableArray <LanguageLocalizationVO*>*_Nullable)array
{
    for(int i=0, Counst = (int)array.count;i<Counst;i++)
    {
        [_realm beginWriteTransaction];
        LanguageRealm *languageRLM = [[LanguageRealm alloc] init];
        
        languageRLM.idiom = [array objectAtIndex:i].idiom;
        languageRLM.detail = [array objectAtIndex:i].detail;
        
        [_realm addObject:languageRLM];
        [_realm commitWriteTransaction];
    }
}

-(void)setLanguageWithLanguageLocalizationVO:(LanguageLocalizationVO*)languageLoVO
{
    [_realm beginWriteTransaction];
    LanguageRealm *languageRLM = [[LanguageRealm alloc] init];
    
    languageRLM.idiom = languageLoVO.idiom;
    languageRLM.detail = languageLoVO.detail;
    
    [_realm addObject:languageRLM];
    [_realm commitWriteTransaction];
}

-(void)updateLanguageWithLanguageLocalizationVO:(LanguageLocalizationVO*_Nullable)languageLoVO
{
    
    LanguageRealm *languageRLM = [LanguageRealm objectForPrimaryKey:languageLoVO.idiom];
    
    [_realm beginWriteTransaction];
    
    languageRLM.detail = languageLoVO.detail;
    
    [_realm commitWriteTransaction];
}

-(NSMutableArray<LanguageLocalizationVO*>*_Nullable)getArrayLanguage
{
    
    RLMResults <LanguageRealm*>*array = [LanguageRealm allObjects];
    
    NSMutableArray<LanguageLocalizationVO*>* arrayLanguageLoVO = [[NSMutableArray alloc] init];
    
    for(int i=0, count=(int)array.count;i<count;i++)
    {
        LanguageLocalizationVO *languageVO = [[LanguageLocalizationVO alloc] init];
        
        languageVO.idiom = array[i].idiom;
        languageVO.detail = array[i].detail;
        
        [arrayLanguageLoVO addObject:languageVO];
    }
    
    return arrayLanguageLoVO;
}

-(void)deletObjectWithLanguageLocalizationVO:(LanguageLocalizationVO*_Nullable)languageLoVO
{
    LanguageRealm *languageRLM = [LanguageRealm objectForPrimaryKey:languageLoVO.idiom];
    [self deleteObject:languageRLM];
}

@end
