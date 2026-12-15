//
//  FileOutterDelegate.h
//  ESFramework
//
//  Created by Zhang, Lawrence on 5/11/14.
//  Copyright (c) 2014 Zhang, Lawrence. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ResumedProjectItem.h"
#import "TransferingProject.h"
#import "EnumTypeList.h"
@protocol FileOutterDelegate <NSObject>
@optional
- (void)fileRequestReceivedWithProjectID:(NSString *)projectID
                                fromUser:(NSString *)senderID
                              senderType:(ClientTypeEnum)senderType
                                fileName:(NSString *)fileName
                                fileSize:(unsigned long long)totalSize
                      resumedProjectItem:(ResumedProjectItem *)resumedItem
                            withComments:(NSString *)comments;
- (void)fileResponseReceivedWithTransferingProject:(TransferingProject *)transferingProject
                             fileReceivedIndicator:(BOOL)received occursOnDeviceType:(ClientTypeEnum)cType;;
-(void)answerFileRequestOnOtherDeviceWithPrjId:(NSString*)prjId agreeFlag:(BOOL)flag clientType:(ClientTypeEnum)cType;
@end
