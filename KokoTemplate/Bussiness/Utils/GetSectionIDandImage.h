//
//  GetSectionIDandImage.h
//  KokoTemplate
//
//  Created by Sergio on 11/01/22.
//  Copyright © 2022 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface GetSectionIDandImage : NSObject

-(NSString*)getImageName:(NSString*) sectionName;
-(NSString*)getIDSection:(NSString*) sectionName;
-(NSMutableArray*)sectionArray:(NSMutableArray*)serviceSection;
-(BOOL)checkSectionValidation:(NSString*)nameSection;

@end
