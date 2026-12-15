//
//  MicrophoneConnector.h
//  ESStreamFramework
//
//  Created by Zhang, Lawrence on 2/8/15.
//  Copyright (c) 2015 Oray. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "BaseConnectorComponent.h"
#import "MicrophoneConnectorDelegate.h"

@interface MicrophoneConnector : BaseConnectorComponent

// Summary:
//     是否静音。默认值false。
@property(nonatomic)BOOL mute;

// Summary:
//     Owner是否输出了音频。【对应于Owner端的多媒体管理器的OutputAudio属性】
@property(nonatomic, readonly)BOOL ownerOutput;

@property(nonatomic, weak)id<MicrophoneConnectorDelegate> microphoneConnectorDelegate;

//
// Summary:
//     修改Owner的麦克风的输出控制。如果Owner方修改成功，将会触发本地的OwnerOutputChanged事件。
//
// Parameters:
//   output:
//     是否采集音频
-(void)changeOwnerOutput:(BOOL)output;


@end






