//
//  DesktopConnector.h
//  OMCSFramework
//
//  Created by Ping Zhang on 25/07/2017.
//  Copyright © 2017 Oray. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "BaseConnectorComponent.h"
#import <UIKit/UIKit.h>
#import <MetalKit/MetalKit.h>
#import "DesktopConnectorDelegate.h"
@interface DesktopConnector : BaseConnectorComponent
//是否仅仅允许查看远程桌面，但是不能进行操作。这个属性表示是否本地允许操作
@property(nonatomic)BOOL watchingOnly;

//是否允许在远程桌面里进行拖动，默认为false，只允许拖动远程桌面的View
@property(nonatomic)BOOL panForDraggingInRemote;

//是否在远程桌面上显示Owner的鼠标光标。默认值为true。 注意：前提是WatchingOnly为true时，该属性设置才有效。
@property(nonatomic)BOOL showMouseCursor;

// Summary:
//     是否在桌面图像上面打印视频的相关信息（视频尺寸、编码质量、帧频）。默认值：false。("是否在桌面图像上面打印视频的相关信息（视频尺寸、编码质量、帧频）。")]
//@property(nonatomic)BOOL displayVideoParameters;

//是否开启放大缩小移动的手势操作，当开启手势操作时，即关闭远程控制pc的操作
//@property(nonatomic)BOOL gestureEnabled;

//重置远程桌面View缩放移动到原始状态
-(void)resetScale;
//
// Summary:
//     Owner是否允许操作桌面。【对应于Owner端的多媒体管理器的AllowControl属性】。注意其与WatchingOnly的区别：只有OwnerAllowControl为true的前提下，WatchingOnly的属性设置才有效果。这个属性表示远程owner是否允许客户端操作
@property(nonatomic, readonly)BOOL ownerAllowControl;

//设置远程桌面是否是横屏， 这只是个标记，会用到放大和移动屏幕时
@property(nonatomic)BOOL isLandscape;
//
// Summary:
//远程桌面的尺寸（长和宽都已经修正为8的整数倍）
@property(nonatomic, readonly)CGSize desktopSizeOfRemote;
//
// Summary:
//     Owner是否输出了桌面图像。【对应于Owner端的多媒体管理器的OutputDesktop属性】
@property(nonatomic, readonly)BOOL ownerOutput;

@property(nonatomic, readonly)MTKView *desktopView;

@property(nonatomic)CGRect showingRect;

@property(nonatomic, weak)id<DesktopConnectorDelegate> desktopConnectorDelegate;
-(void)changeOwnerDesktopEncodeQuality:(uint)quality;
-(void)changeOwnerOutput:(BOOL)output;
-(UIImage*)getCurrentImage;
-(int)getVideoQuality;
-(int)getReceivedFrameCount;
-(void)startShowingDesktop;
-(void)stopShowingDesktop;

-(void)sendKeyboradCommand:(char)value;
//发送文本给远程桌面
-(void)sendText2RemoteDesktop:(NSString*)text;
@end
