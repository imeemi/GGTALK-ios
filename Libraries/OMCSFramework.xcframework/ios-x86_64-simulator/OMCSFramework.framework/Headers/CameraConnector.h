//
//  CameraConnector.h
//  ESStreamFramework
//
//  Created by Ping Zhang on 6/3/16.
//  Copyright © 2016 Oray. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "PublicMediaEnum.h"
#import "BaseConnectorComponent.h"
#import "CameraConnectorDelegate.h"
#import <CoreGraphics/CGGeometry.h>
#import <OpenGLES/EAGL.h>
#import <MetalKit/MetalKit.h>
@interface CameraConnector : BaseConnectorComponent
//用来显示远程设备的摄像头索引, connector连接之后才有正确的值
@property(nonatomic, readonly)int cameraIndex;
//用来显示远程设备的操作系统, connector连接成功之后才有正确的值
@property(nonatomic, readonly)OMCSMachineType ownerOSType;
//@property(nonatomic)BOOL displayVideoParameters;
//得到远程用户的视频采集状态
@property(nonatomic, readonly)BOOL ownerOutput;
//显示图像时的方向, 0-8;
@property(nonatomic)uint imageOrientation;
@property(nonatomic, weak)id<CameraConnectorDelegate> cameraConnectorDelegate;
//得到远程用户的视频采集的视频大小
@property (nonatomic, readonly)CGSize videoSize;
//用来播放当前摄像头连接器采集到的视频的view
@property(nonatomic, readonly)MTKView *cameraView;
//得到远程用户的设备类型

//设置这个视频流播放视图的大小,就是设置cameraView的大小
@property(nonatomic)CGRect playingRect;
//修改Owner的是否自动调节视频编码质量的控制
//-(void)changeOwnerAutoAdjustCameraEncodeQuality:(BOOL)autoAdjust;

//修改远程Owner的视频采集之后的编码质量
//quality:编码质量，取值0-31，值越小，越清晰
-(void)changeOwnerCameraEncodeQuality:(int)quality;

//修改远程Owner的摄像头的采集控制，如果修改成功，将触发本地的OwnerOutputChange事件
-(void)changeOwnerOutput:(BOOL)output;

//获取自连接成功后接受到的视频帧的总数
-(int)getReceivedFrameCount;

//获得远程采集视频的编码质量0-31, 数值越小越清晰
-(int)getVideoQuality;

//修改远程采集视频摄像头的采集大小
-(void)changeOwnerCameraVideoSize:(CGSize) size;

//得到当前正在播放的image,相当于截图
-(UIImage *)getCurrentImage;

//开始播放视频
-(void)startPlayVideo;
//停止播放h远程视频
-(void)stopPlayVideo;
@property (nonatomic)BOOL autoRotation;

@end
