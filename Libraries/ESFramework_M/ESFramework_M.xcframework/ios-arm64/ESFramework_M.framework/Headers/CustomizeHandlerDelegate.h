//
//  customizeHandlerDelegate.h
//  ESPlus
//
//  Created by Zhang, Lawrence on 13-12-7.
//  Copyright (c) 2013年 Zhang, Lawrence. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "EnumTypeList.h"
@protocol CustomizeHandlerDelegate <NSObject>
@optional
// Summary:
//     处理接收到的自定义信息（包括大数据块信息）。
//
// Parameters:
//   sourceUserID:
//     发送该信息的用户ID。如果为null，表示信息发送者为服务端。
//
//   informationType:
//     自定义信息类型
//
//   info:
//     信息
- (void)handleInformationFromSourceUser: (NSString *)sourceUserID
                             clientType:(ClientTypeEnum)cType
                            informationType: (int)type
                             requestInformation: (NSData *) info;
//
// Summary:
//     处理接收到的请求并返回应答信息。
//
// Parameters:
//   sourceUserID:
//     发送该请求信息的用户ID。如果为null，表示信息发送者为服务端。
//
//   informationType:
//     自定义请求信息的类型
//
//   info:
//     请求信息
//
// Returns:
//     应答信息
- (NSData *)handleQueryFromSourceUser: (NSString *)sourceUserID
                    clientType:(ClientTypeEnum)cType
                       informationType: (int)type
                    requestInformation: (NSData *)info;

@end
