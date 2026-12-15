//
//  MultimediaManager.h
//  ESStreamFramework
//
//  Created by Zhang, Lawrence on 1/22/15.
//  Copyright (c) 2015 Oray. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "MultimediaDelegate.h"
#import <AVFoundation/AVFoundation.h>
#import <CoreGraphics/CGGeometry.h>
#import <OpenGLES/EAGL.h>
#import <MetalKit/MetalKit.h>
#import "ChatGroupEntrance.h"
#import "OMCSIPEndPoint.h"
#import "OMCSLogonResponse.h"
#import "AudioMessageDefinition.h"
@interface MultimediaManager:NSObject
//
// Summary:
//     是否记录安全日志（每次连接他人设备的结果和自己的设备被连接的结果）。默认值为false。
@property (nonatomic)BOOL securityLogEnabled;

-(OMCSLogonResponse *)initializeWithUserID:(NSString *)userID withPassword:(NSString *)password withTargetServer:(NSString *)serverIP
             withServerPort:(int)serverPort;
//
// Summary:
//     掉线后，是否自动重连。默认为true（如果要set该属性，则必须在调用Initialize方法之前设置才有效。）
@property (nonatomic)BOOL autoReconnect;

//
// Summary:
//     当前多媒体管理器是否可用？（与OMCS服务器成功连接？并且设备初始化成功）
@property (nonatomic, readonly)BOOL available;

//
// Summary:
//     语音视频聊天组入口。（只有多媒体管理器初始化成功之后，该属性才有效）
@property(nonatomic, strong, readonly)ChatGroupEntrance* chatGroupEntrance;
//
// Summary:
//     当前登录用户的ID。
@property (nonatomic, readonly, copy)NSString *currentUserID;
//
// Summary:
//     当缺少音频帧时，使用尾音填充的最大时长。单位：毫秒，默认值0ms。0表示不填充尾音。可在运行时动态修改。
//@property (nonatomic)int maxEndSoundSpanInMSecs;

//
// Summary:
// 是否静音（来自任何owner的声音都不播放）。
@property(nonatomic)BOOL mute;
//
// Summary:
//     是否将话筒采集到的音频输出给Guest, 如果为false, 相当于mute自己。（必须在初始化完成之后设置才有效，可动态修改。） 如果为true，表示输出；否则，表示将采集到的音频数据丢弃，不发送给guest。默认值为true。（比如在视频会议中，只将发言人的OutputAudio设为true，以减少带宽和避免杂音）
@property (nonatomic)BOOL outputAudioToGuest;

//
// Summary:
//     已连接的多媒体服务器的地址。
@property (nonatomic, readonly)OMCSIPEndPoint *serverIPE;

//
// Summary:
//     系统标志。用于区分不同的基于OMCS开发的系统。
@property(nonatomic, copy)NSString *systemToken;
//
// Summary:
//     是否开启回音消除。默认值为true。（必须在初始化完成之后设置才有效，可动态修改。）
@property(nonatomic, setter=setUseAudioAEC:)BOOL useAudioAEC;
//
// Summary:
//     输出音量的放大系数。取值范围1~10。默认值1(表示不放大)。可以在运行时动态修改。
@property(nonatomic, setter=setVolumeAmplifyFactorValue:)uint volumeAmplifyFactor;
//
// Summary:
//     当前多媒体管理器是否正在工作？ 如果没有任何guest连接到本地多媒体设备，而自己也没有连接到别人的设备，则返回false。否则返回true。
@property (nonatomic, readonly, getter=getWorking)BOOL working;
@property(nonatomic, weak)id<MultimediaDelegate> multimediaDelegate;
//
// Summary:
//     查询本地的某设备是否正在工作？
//
// Parameters:
//   deviceType:
//     设备类型
//
// Returns:
//     工作中？
-(BOOL)deviceIsWorkingForDeviceType:(MultimediaDeviceType)deviceType;
//
// Summary:
//     主动断开所有来访者到本地多媒体设备的连接。
//
// Parameters:
//   notifyGuest:
//     是否通知对方。如果通知对方，对方的连接器将触发Disconnected事件。
-(void)disconnectGuestWithNotifyIndicator:(BOOL)notifyGuest;
//
// Summary:
//     主动断开来访者guest到本地多媒体设备的连接。
//
// Parameters:
 //   guestID:
//     来访者的用户ID
//
//   deviceType:
//     设备类型
//
//   notifyGuest:
//     是否通知对方。如果通知对方，对方的连接器将触发Disconnected事件。
-(void)disconnectGuest:(NSString *)guestID deviceType:(MultimediaDeviceType)deviceType notifyIndicator:(BOOL)notifyGuest;
//
// Summary:
//     获取所有连接到当前多媒体设备的Guest列表。
-(NSArray *)getGuestsWithDeviceType:(MultimediaDeviceType)deviceType;

//
//得到MultimediaManager的单例对象

@property(class, readonly, strong, nonatomic)MultimediaManager *multimediaManager;
//+(MultimediaManager *)getSingletonMultimediaManager;

//摄像头的采集视频的帧率，即fps，设置必须在这个范围之内, 可以动态调整
/*
格式	      分辨率	       FPS
420v	1280x720	5 - 240
420f	1280x720	5 - 240
420v	1920x1080	2 - 30
420f	1920x1080	2 - 30
420v	1920x1080	2 - 60
420f	1920x1080	2 - 60
*/
@property (nonatomic)uint maxCameraFrameRate;


//-(void)switchCameraDevice;

//摄像头采集的视频编码质量，取值0-31 默认值为3， 取值越小，质量越高，可以在运行时动态修改
@property(nonatomic)uint cameraEncodeQuality;
//摄像头采集视频的大小，如果当前摄像头不支持指定的尺寸，会自动匹配到最近的分辨率，默认为320*240，可以在运行时动态修改
@property(nonatomic, setter=setCameraVideoSize:, getter=getCameraVideoSize)CGSize cameraVideoSize;


//是否将摄像头采集的视频输出给Guest，默认值为true
@property(nonatomic, setter=setOutputVideoToGuest:)BOOL outputVideoToGuest;

//要使用的扬声器,如果设置蓝牙或设置耳机没有对应设备，自动切换到内置听筒
@property(nonatomic, setter=setSpeakIndex:)ESSpeakerType speakerIndex;

//用来指示第一次使用哪个摄像头, 默认为前置摄像头，不要设置为未指定AVCaptureDevicePositionUnspecified，否则不会输出视频
//切换前后摄像头
@property(nonatomic)AVCaptureDevicePosition cameraIndex;

//是否输出本地视频
@property(nonatomic)BOOL outputVideoOnLocal;
//模糊本地视频的输出, 默认值为0.5f, 不要大于0或小于1;
@property(nonatomic)CGFloat blurValueLocalVideo;
//输出的本地视频
@property(nonatomic, readonly)MTKView *localCameraView;
@property(nonatomic, readonly)CGSize realResolution;
//设置这个视频流播放视图的大小,就是设置cameraView的大小
@property(nonatomic)CGRect localCameraViewPlayingRect;

//得到当前正在播放的image,相当于截图
-(UIImage *)getCurrentImage;

-(void)closeConnection;
//     桌面的最大帧频。默认值：3。（必须在调用Initialize方法之前设置才有效。）
@property(nonatomic)int maxDesktopFrameRate;
//     是否将桌面图像输出给Guest。默认值为true。（必须在初始化完成之后设置才有效，可动态修改。）
@property(nonatomic)BOOL outputDesktop;
//     允许guest操作手机桌面。默认值为true。（必须在初始化完成之后设置才有效，可动态修改。）
@property(nonatomic, readonly)BOOL allowControlDesktop;
//     本地桌面的编码质量。取值0~31，默认值6。取值越小，越清晰。可以在运行时动态修改。
@property(nonatomic)uint desktopEncodeQuality;
//     要捕捉的屏幕的区域。 如果set为null，则表示捕捉整个屏幕。可以在运行时动态修改。【桌面采集器会将长和宽修正为8的整数倍】
@property(nonatomic)CGRect desktopRegion;
-(void)processBroadcastExtensionData:(CMSampleBufferRef)sampleData;
+(void)setMaxUserIDLength:(Byte)userIDLength;
+(void)setMaxLengthOfMessage:(unsigned long)maxLen;


@property(nonatomic, strong, readonly)id<IAudioMessageController> audioMessageController;
@end
