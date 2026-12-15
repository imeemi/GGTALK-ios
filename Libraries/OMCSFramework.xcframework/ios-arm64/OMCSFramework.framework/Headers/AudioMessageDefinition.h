//
//  AudioMessageDefinition.h
//  OMCSFramework
//
//  Created by Lawrence Zhang on 2019/11/5.
//  Copyright © 2019 Oray. All rights reserved.
//
#import "AudioMessage.h"
#import "PublicMediaEnum.h"
#ifndef AudioMessageDefinition_h
#define AudioMessageDefinition_h
@protocol AudioMessagePlayerDelegate<NSObject>;
@optional
-(void)playFinished;
-(void)playInterrupted;
@end
@protocol IAudioMessagePlayer<NSObject>
@property(nonatomic, readonly)BOOL isPlaying;
@property(nonatomic)int maxAmplifier;
@property(nonatomic, weak)id<AudioMessagePlayerDelegate> audioMessageDelegate;
-(void)playAudioMessage:(AudioMessage*)audioMessage;

-(void)stopWithBlock:(void(^)(void)) callbackBlock;
@end
@protocol IAudioMessageController<NSObject>
@property(nonatomic, readonly)BOOL initialized;
@property(nonatomic, readonly)BOOL isCapturing;
//determine which channel plays audio message when play auido from intercom, default value is ESSpeaker
//if bluetooth is connected, bluetooth will be default device.
@property(nonatomic)ESSpeakerType speakerType;
@property(nonatomic, readonly, strong)id<IAudioMessagePlayer> audioMessagePlayer;
-(void)initialize;
-(void)startCapture;
-(AudioMessage*)stopCapture;

@end
#endif /* AudioMessageDefinition_h */
