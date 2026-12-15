//
//  SendingFileParas.h
//  ESFramework
//
//  Created by Zhang, Lawrence on 6/29/14.
//  Copyright (c) 2014 Zhang, Lawrence. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface SendingFileParas : NSObject
//相邻两个文件数据包之间的发送间隔。单位，毫秒。默认值为0.
@property (nonatomic)NSUInteger sendingSpanInMSecs;
//文件数据包大小。默认值为2048.网络环境越好，则数据包可以越大。比如，局域网内部文件传输可以设为204800
@property (nonatomic)NSUInteger filePackageSize;
- (id)initWithPackageSize:(NSUInteger)size withSendSpans:(NSUInteger)secs;
@end
