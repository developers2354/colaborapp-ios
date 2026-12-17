//
//  ManagerRequestWSFacade.h
//  KokoTemplate
//
//  Created by Sergio on 4/11/19.
//  Copyright © 2019 Kokonut. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface ManagerRequestWSFacade : NSObject

+ (void)managerRequests:(NSString *)employeNumber option:(NSString *)optionNumber workersName:(NSString *)workersName centerNumber:(NSString *)centerNumber statusCode:(NSString *)statusCode requestCode:(NSString *)requestCode successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

+ (void)managerAuthorization:(NSString *)employeNumber option:(NSString *)optionNumber statusCode:(NSString *)statusCode requestCode:(NSString *)requestCode managerNumber:(NSString *)managerNumber controlNumber:(NSString *)controlNumber comments:(NSString *)comments rejectComment:(NSString *)rejectComment ammountAirPlane:(NSString *)ammountAirPlane ammountTravel:(NSString *)ammountTravel ammountLodging:(NSString *)ammountLodging ammountFood:(NSString *)ammountFood ammountTaxi:(NSString *)ammountTaxi ammountLaundry:(NSString *)ammountLaundry ammountOthers:(NSString *)ammountOthers ammountTotal:(NSString *)ammountTotal typeCode:(NSString *)typeCode managerCapture:(NSMutableArray*)managerCapture successBlock:(ResponseBlock)onSuccess errorBlock:(ResponseBlock)onError;

@end

NS_ASSUME_NONNULL_END
