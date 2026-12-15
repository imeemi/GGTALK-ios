//
//  MicrophoneConnectorDelegate.h
//  ESStreamFramework
//
//  Created by Zhang, Lawrence on 2/8/15.
//  Copyright (c) 2015 Oray. All rights reserved.
//
#import "PublicMediaEnum.h"

@class BaseConnectorComponent;
@protocol ConnectorDelegate <NSObject>
@optional
// Summary:
//     当连接对方设备的尝试结束时，触发此事件。事件参数说明了连接的结果。
-(void)connectEndedWithResult:(ConnectResult)connectResult connector:(BaseConnectorComponent*)sender;
//
// Summary:
//     当与目标设备的连接断开时，触发该事件。
-(void)disconnectedWithType:(ConnectorDisconnectedType)disconnectedType connector:(BaseConnectorComponent*)sender;


-(void)ownerOutputChanged:(BOOL)changedValue connector: (BaseConnectorComponent*)sender;
@end
