//
//  ChatUnit.h
//  ESStreamFramework
//
//  Created by Zhang, Lawrence on 2/3/15.
//  Copyright (c) 2015 Oray. All rights reserved.
//


#import <Foundation/Foundation.h>
#import "MicrophoneConnector.h"
#import "CameraConnector.h"


//用于封装聊天组一个成员的相关信息的单元
@interface ChatUnit : NSObject
//对应的组成员的ID
@property (nonatomic, copy, readonly)NSString *memberID;
//是否有效，如果对应的组成员退出组或者掉线，则返回false
@property (nonatomic, readonly, getter=getUnitValid)BOOL valid;
//麦克风连接器，可将其连接到对应组成员的麦克风
@property (nonatomic,strong, readonly)MicrophoneConnector *microphoneConnector;
@property (nonatomic, strong, readonly)CameraConnector* cameraConnector;
-(id)init __attribute__((unavailable("not support")));
@end


