//
//  IBasicOutter.h
//  ESPlus
//
//  Created by Zhang, Lawrence on 13-12-7.
//  Copyright (c) 2013年 Zhang, Lawrence. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "IPEndPoint.h"
#import "LogonResponse.h"

@protocol BasicOutterDelegate <NSObject>
@optional
// Summary:
//     当自己被服务端踢出掉线时，触发此事件。此时，客户端引擎已被Dispose。
- (void)beingKickedOut;
// Summary:
//     当自己被服务端踢出掉线时，触发此事件。此时，客户端引擎已被Dispose。
- (void)beingPushedOut;
-(void)myDeviceOnlineWithType:(ClientTypeEnum)cType;
-(void)myDeviceOfflineWithType:(ClientTypeEnum)cType;
@end
