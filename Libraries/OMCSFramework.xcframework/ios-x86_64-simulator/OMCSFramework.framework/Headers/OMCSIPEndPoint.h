//
//  IPEndPoint.h
//  ESFramework
//
//  Created by Zhang, Lawrence on 13-12-21.
//  Copyright (c) 2013年 Zhang, Lawrence. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface OMCSIPEndPoint : NSObject
@property (nonatomic, strong)NSString *IPAddress;
@property (nonatomic)int port;
@end
