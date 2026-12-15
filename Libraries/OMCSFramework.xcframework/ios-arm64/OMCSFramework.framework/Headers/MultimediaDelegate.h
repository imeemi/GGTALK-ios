//
//  MultimediaDelegate.h
//  ESStreamFramework
//
//  Created by Zhang, Lawrence on 2/9/15.
//  Copyright (c) 2015 Oray. All rights reserved.
//
#import "BaseConnectorComponent.h"
#import "PublicMediaEnum.h"
#import <AVFoundation/AVFoundation.h>
#import "OMCSIPEndPoint.h"
@protocol MultimediaDelegate <NSObject>
@optional
// Summary:
//     刚刚从话筒采集的音频帧
-(void)audioCaptured:(NSData *)capturedData;
//
// Summary:
//     刚刚播放的音频帧
-(void)audioPlayed:(NSData *)playedData;

//
// Summary:
//     当摄像头切换完成以后，触发此事件。参数为：切换之前的摄像头位置,切换之后的摄像头位置
-(void)cameraDeviceChanged:(AVCaptureDevicePosition)positionBeforeChanged withPositionAfterChanged:(AVCaptureDevicePosition)positionAfterChanged;
//
// Summary:
//     当与目标媒体服务器的连接断开时，触发此事件。事件参数：目标多媒体服务器的地址。
-(void)connectionInterruptedWithTargetServer:(OMCSIPEndPoint *)IPAddress;
//
// Summary:
//     当与目标媒体服务器重连成功时，触发此事件。事件参数：目标多媒体服务器的地址。
-(void)connectionRebuildSucceedWithTargetServer:(OMCSIPEndPoint *)IPAddress;
//
// Summary:
//     当连接器与目标设备之间的连接断开时，触发此事件。参数为： 断开的连接器 - 断开的原因
-(void)connectorDisconnectedWithMediaConnector:(BaseConnectorComponent *)multimediaConnector disconnectType:(ConnectorDisconnectedType)disconnectType;
//
// Summary:
//     当某个guest连接到当前设备时，触发此事件。参数为guestID - MultimediaDeviceType
-(void)deviceConnectedFromGuest:(NSString *)guestID deviceType:(MultimediaDeviceType)deviceType;
//
// Summary:
//     当某个guest从当前设备断开时，触发此事件。参数为guestID - MultimediaDeviceType
-(void)deviceDisconnectedFromGuest:(NSString *)guestID deviceType:(MultimediaDeviceType)deviceType;
//
// Summary:
//     当本地多媒体设备报错时，会触发该事件。参数为 MultimediaDeviceType - 错误描述
-(void)deviceErrorOccurred:(MultimediaDeviceType)deviceType errorInfo:(NSString *)errorInfo;



@end
