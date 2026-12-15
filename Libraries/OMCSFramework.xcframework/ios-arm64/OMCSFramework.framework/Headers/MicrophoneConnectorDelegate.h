//
//  MicrophoneConnectorDelegate.h
//  ESStreamFramework
//
//  Created by Zhang, Lawrence on 2/8/15.
//  Copyright (c) 2015 Oray. All rights reserved.
//

@protocol MicrophoneConnectorDelegate <NSObject>
@optional
// Summary:
//     当接收到目标用户的麦克风的数据时，触发该事件。（解码后的数据，20ms）
-(void)audioDataReceived:(NSData *)audioData;
//
// Summary:
//     当Owner音频输出控制改变时，触发此事件。【对应于Owner端的多媒体管理器的OutputAudio属性的修改】
//-(void)ownerAECChanged;
//


@end
