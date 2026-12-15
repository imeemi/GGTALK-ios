//
//  FileTransferingDelegate.h
//  ESFramework
//
//  Created by Zhang, Lawrence on 6/29/14.
//  Copyright (c) 2014 Zhang, Lawrence. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "TransferingProject.h"
#import "EnumTypeList.h"

@protocol FileTransferingDelegate <NSObject>
@optional
- (void)fileResumedTransStarted:(TransferingProject *)project;
- (void)fileTransCompleted:(TransferingProject *)project;
- (void)fileTransDisruptted:(TransferingProject *)project withType:(FileTransDisrupttedType)disrupttedType;
- (void)fileTransProgressWithProjectID : (NSString *)projectID
                         withTotalSize : (unsigned long long)total
                     withTransferedSize: (unsigned long long)transfered;
- (void)fileTransStarted:(TransferingProject *)project;

@end
