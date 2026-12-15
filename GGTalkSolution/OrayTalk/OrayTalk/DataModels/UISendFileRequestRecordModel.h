//
//  UISendFileRequestRecordModel.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/6/13.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "OrayTalkCommon.h"
#import <ESFramework/ESFramework.h>
NS_ASSUME_NONNULL_BEGIN


@interface UIFileTransferRecordModel : NSObject
@property(nonatomic, copy, readonly)NSString* projectId;
@property(nonatomic, strong, readonly)id<IOrayTalkUser> speaker;
@property(nonatomic, strong, readonly)id<IOrayTalkUnit> destUnit;
@property(nonatomic, copy, readonly)NSString* fileName;
@property(nonatomic, strong, readonly)NSDate* showDate;
@property(nonatomic, readonly)unsigned long long fileTotalSize;
@property(nonatomic)SendFileReqeustStatus fileStatus;
@property(nonatomic)FileTransDisrupttedType distrupttedReason;
@property(nonatomic, copy)NSString* savedPath;

-(id)initWithPrjId:(NSString*)prjId from:(id<IOrayTalkUser>)speakUser destUnit:(id<IOrayTalkUnit>)dUnit fileName:(NSString*)fName fileSize:(unsigned long long)size date:(NSDate*)date acceptFlag:(BOOL)acceptFlag;
@end

NS_ASSUME_NONNULL_END
