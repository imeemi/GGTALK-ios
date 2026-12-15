//
//  BaseConnectorComponent.h
//  ESStreamFramework
//
//  Created by Zhang, Lawrence on 2/8/15.
//  Copyright (c) 2015 Oray. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ConnectorDelegate.h"
@class MultimediaManager;

@interface BaseConnectorComponent : NSObject
{
    
}
// Summary:
//     与目标设备是否已连接？
@property (nonatomic, readonly)BOOL connected;

//多媒体设备类型
@property (nonatomic, readonly)MultimediaDeviceType multimediaDeviceType;
//
// Summary:
//     设备主人的UserID。
@property (nonatomic, readonly, copy)NSString *ownerID;
//     当调用BeginConnect连接Owner的设备时，如果Owner不在线，则等待对方上线的最长时间。如果超过这个时间，owner还没连接上来，则BeginConnect的结果仍然为TargetUserOffline。
//     单位：秒。默认值0。
@property (nonatomic)int waitOwnerOnlineSpanInSecs;

@property (nonatomic, weak)id<ConnectorDelegate> connectorDelegate;
// Summary:
//     尝试连接目标多媒体设备。如果多媒体设备未被授权、或多媒体管理器未成功初始化、或当前连接器正在工作、或目标多媒体设备已经被连接、或上次的连接尝试还未结束，则将抛出相应的异常。
//
// Parameters:
//   destUserID:
//     目标用户的UserID
-(void)beginConnectToUser:(NSString *)destUserID;
//
// Summary:
//     与目标设备断开连接，并释放通道。
-(void)disconnect;

@end
