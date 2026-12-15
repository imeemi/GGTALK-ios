//
//  MediaCommunicationChatViewController.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/3/31.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "MediaCommunicationChatViewController.h"
#import <Masonry/Masonry.h>
#import "OrayTalkLoginUtility.h"
#import <OMCSFramework/OMCSFramework.h>
#import "OrayTalk-Swift.h"
#import "OrayTalkUITabBarController.h"
#import "AppDelegate.h"
#import <Toast/Toast.h>
#import "OrayTalkLoginUtility.h"
@interface MediaCommunicationChatViewController ()<ConnectorDelegate, MultimediaDelegate, IChatForm>
{
    NSString* _targetUnitId;
    UIImageView *targetUnitHeader;
    id<IOrayTalkUnit> targetUnit;
    UILabel* promotionLabel;
    MicrophoneConnector *microphoneConnector;
    CameraConnector* cameraConnector;
    UIButton* acceptButton;
    UIButton* rejectButton;
    UIButton* handupButton;
    UIButton* switchCameraButton;
    dispatch_source_t timer;
    uint timeCount;
    UILabel* timeCountLabel;
    BOOL isSender;
    OrayTalkCommunicateMediaType communicateMediaType;
    ClientTypeEnum clientTypeForCurrent;
    BOOL deviceConnected;
    UIImageView* bgView;
    NSOperationQueue *queue;
    
    //BOOL handupButtonShowingForVideo = NO;
}
@end

@implementation MediaCommunicationChatViewController
@synthesize targetUnitID = _targetUnitId;
@synthesize ownerVC;
-(void)viewDidLoad
{
    queue = [[NSOperationQueue alloc] init];
    
    self.view.backgroundColor = [UIColor colorWithRed:47.0/255 green:48.0/255 blue:54.0/255 alpha:0.8];
    deviceConnected = NO;
    MultimediaManager.multimediaManager.multimediaDelegate = self;
}

- (NSString *)unitId {
    return _targetUnitId;
}


-(void)removeAllSubviews
{
    for (UIView* v in self.view.subviews) {
        [v removeFromSuperview];
    }
}

-(void)layoutMTKViewMiniature:(MTKView*)cameraView cameraSize:(CGSize)cameraSize {
    CGFloat width = self.view.bounds.size.width / 3;
    CGFloat widthScale = width / cameraSize.height;
    CGFloat height = cameraSize.width * widthScale;
    
    [cameraView mas_remakeConstraints:^(MASConstraintMaker *maker) {
        maker.right.mas_equalTo(self.view);
        maker.top.mas_equalTo(self.view).mas_offset(30);
        maker.height.mas_equalTo(height);
        maker.width.mas_equalTo(width);
    }];
}

-(void)layoutMTKViewFully:(MTKView*)cameraView cameraSize:(CGSize)cameraSize isRemote:(BOOL)isRemote remoteMachieType:(OMCSMachineType)type {
   
    
    if (isRemote) {
        CGFloat screenHeight = self.view.bounds.size.height;
        CGFloat heightScale, remoteWidth;
        if (type == OMCSDotNet) {
            heightScale =  cameraSize.height / screenHeight;
            remoteWidth = cameraSize.width / heightScale;
            
            [cameraView mas_remakeConstraints:^(MASConstraintMaker *maker) {
                maker.width.mas_equalTo(remoteWidth);
                maker.bottom.top.mas_equalTo(self.view);
                maker.centerX.mas_equalTo(self.view);
            }];
        }
        else {
            heightScale = cameraSize.width / screenHeight;
            remoteWidth = cameraSize.height / heightScale;
            
        }
        [cameraView mas_remakeConstraints:^(MASConstraintMaker *maker) {
            maker.width.mas_equalTo(remoteWidth);
            maker.bottom.top.mas_equalTo(self.view);
            maker.centerX.mas_equalTo(self.view);
        }];
        
    }
    else {
        CGSize screeSize = self.view.bounds.size;
        CGFloat width;
        //如果摄像头的高度大于屏幕的高度， 那么以屏幕的高度为准
        CGFloat scale = cameraSize.width / screeSize.height;
        width = cameraSize.height / scale;
        
        [cameraView mas_makeConstraints:^(MASConstraintMaker* maker){
            maker.width.mas_equalTo(width);
            maker.bottom.top.mas_equalTo(self.view);
            maker.centerX.mas_equalTo(self.view);
        }];
    }
    
}

- (void)viewWillAppear:(BOOL)animated {
    UIApplication.sharedApplication.idleTimerDisabled = YES;
}

- (void)viewWillDisappear:(BOOL)animated {
    UIApplication.sharedApplication.idleTimerDisabled = NO;
}

-(void)requestVideo
{
    communicateMediaType = OrayTalkCommunicateMediaTypeVideo;
    [self removeAllSubviews];
    if(OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.userStatus == OrayTalkUserStatusOffline) return;
    
    isSender = YES;
    
   
    MultimediaManager.multimediaManager.outputVideoOnLocal = YES;
    MultimediaManager.multimediaManager.outputVideoToGuest = YES;
    
    [self.view addSubview:MultimediaManager.multimediaManager.localCameraView];
    [self.view bringSubviewToFront:MultimediaManager.multimediaManager.localCameraView];
    
    [self layoutMTKViewFully:MultimediaManager.multimediaManager.localCameraView cameraSize:MultimediaManager.multimediaManager.realResolution isRemote:NO remoteMachieType:OMCSiOS];
    UIImage* headerImage = [GlobalResourceManager getHeadImageByUnit:targetUnit];
    
    targetUnitHeader = [[UIImageView alloc]initWithImage:headerImage];
    [self.view addSubview:targetUnitHeader];
    [targetUnitHeader mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_offset(OrayTalkLoginUtility.sharedInstance.isPhoneX ? (25 + 20) : 25);
        maker.left.mas_offset(25);
        maker.height.mas_equalTo(60);
        maker.width.mas_equalTo(60);
    }];
    [self.view bringSubviewToFront:targetUnitHeader];
    targetUnitHeader.layer.cornerRadius = 30;
    targetUnitHeader.layer.masksToBounds = YES;
    
    
    UILabel *targetNameLabel = [[UILabel alloc]init];
    targetNameLabel.font = [UIFont systemFontOfSize:20];
    targetNameLabel.textColor = UIColor.whiteColor;
    targetNameLabel.preferredMaxLayoutWidth = 200;
    targetNameLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    targetNameLabel.numberOfLines = 0;
    targetNameLabel.text = targetUnit.name;
    
    [self.view addSubview:targetNameLabel];
    [targetNameLabel mas_makeConstraints:^(MASConstraintMaker *maker){
        maker.left.mas_equalTo(95);
        maker.top.mas_equalTo(OrayTalkLoginUtility.sharedInstance.isPhoneX  ? 35 + 20 : 35);
        maker.right.mas_equalTo(MultimediaManager.multimediaManager.localCameraView).mas_offset(-10);
        maker.height.mas_greaterThanOrEqualTo(15);
    }];
    [self.view bringSubviewToFront:targetNameLabel];
    
    promotionLabel = [[UILabel alloc]init];
    promotionLabel.text = [NSString stringWithFormat:@"正在等待对方接受邀请..."];
    [promotionLabel setFont:[UIFont systemFontOfSize:13]];
    
    [self.view  addSubview:promotionLabel];
    
    [promotionLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(targetNameLabel.mas_left);
        maker.top.mas_equalTo(targetNameLabel.mas_bottom).mas_offset(8);
        maker.trailing.mas_equalTo(MultimediaManager.multimediaManager.localCameraView);
        maker.height.mas_equalTo(13);
    }];
    [self.view bringSubviewToFront:promotionLabel];
    
    promotionLabel.textColor = UIColor.whiteColor;
    promotionLabel.textAlignment = NSTextAlignmentLeft;
    
    handupButton = [UIButton buttonWithType:UIButtonTypeCustom];
    
    [handupButton setTitle:@"取消" forState:UIControlStateNormal];
    [handupButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [handupButton setBackgroundImage:[UIImage imageNamed:@"hangup_btn_nor"] forState:UIControlStateNormal];
    [handupButton setBackgroundImage:[UIImage imageNamed:@"hangup_btn_pre"] forState:UIControlStateHighlighted];
    
    
    handupButton.titleLabel.font = [UIFont systemFontOfSize:14];
    [handupButton setTitleEdgeInsets:UIEdgeInsetsMake(0, 40, 0, 0)];
    [self.view addSubview:handupButton];
    [handupButton mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.bottom.equalTo(self.view.mas_bottom).offset(-50);
        maker.height.mas_equalTo(41);
        maker.width.mas_equalTo(115);
        maker.centerX.mas_equalTo(self.view);
    }];
    
    [handupButton addTarget:self action:@selector(handupButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter sendMediaCommunicateToUser:_targetUnitId mediaType:OrayTalkCommunicateMediaTypeVideo communicateType:OrayTalkCommunicateTypeRequest tag:nil clientType:AllDevice];
}
-(void)requestAudio
{
    communicateMediaType = OrayTalkCommunicateMediaTypeAudio;
    [self removeAllSubviews];
    if(OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.userStatus == OrayTalkUserStatusOffline) return;
    
    [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter sendMediaCommunicateToUser:_targetUnitId mediaType:OrayTalkCommunicateMediaTypeAudio communicateType:OrayTalkCommunicateTypeRequest tag:nil clientType:AllDevice];
    isSender = YES;
    
    
    bgView = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"voice_bg"]];
    [self.view addSubview:bgView];
    [bgView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.top.bottom.mas_equalTo(self.view);
    }];
    UIImage* headerImage = [GlobalResourceManager getHeadImageByUnit:targetUnit];
    targetUnitHeader = [[UIImageView alloc]initWithImage:headerImage];
    
    [bgView addSubview:targetUnitHeader];
    bgView.userInteractionEnabled = YES;
    [targetUnitHeader mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_offset(186);
        maker.centerX.mas_equalTo(bgView);
        maker.height.mas_equalTo(110);
        maker.width.mas_equalTo(110);
    }];
    
    targetUnitHeader.layer.cornerRadius = 55;
    targetUnitHeader.layer.masksToBounds = YES;
    
    UILabel *targetUnitNameLabel = [[UILabel alloc]init];
    targetUnitNameLabel.font = [UIFont systemFontOfSize:24];
    targetUnitNameLabel.textColor = [UIColor whiteColor];
    targetUnitNameLabel.text = targetUnit.displayName;
    targetUnitNameLabel.textAlignment = NSTextAlignmentCenter;
    targetUnitNameLabel.numberOfLines = 0;
    [bgView addSubview:targetUnitNameLabel];
    
    [targetUnitNameLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(targetUnitHeader.mas_bottom).mas_offset(23);
        maker.left.mas_equalTo(bgView).mas_offset(10);
        maker.right.mas_equalTo(bgView).mas_offset(-10);
        maker.height.mas_greaterThanOrEqualTo(24);
    }];
    
    promotionLabel = [[UILabel alloc]init];
    promotionLabel.text = [NSString stringWithFormat:@"正在等待对方接受邀请"];
    [promotionLabel setFont:[UIFont systemFontOfSize:13]];
    promotionLabel.textColor = UIColor.whiteColor;
    promotionLabel.textAlignment = NSTextAlignmentCenter;
    
    [bgView addSubview:promotionLabel];
    
    [promotionLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(targetUnitNameLabel.mas_bottom).mas_offset(17);
        maker.centerX.mas_equalTo(bgView);
        maker.width.mas_equalTo(150);
        maker.height.mas_equalTo(13);
    }];
    
    
    
    handupButton = [UIButton buttonWithType:UIButtonTypeCustom];
    
    [handupButton setTitle:@"挂断" forState:UIControlStateNormal];
    [handupButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [handupButton setBackgroundImage:[UIImage imageNamed:@"hangup_btn_nor"] forState:UIControlStateNormal];
    [handupButton setBackgroundImage:[UIImage imageNamed:@"hangup_btn_pre"] forState:UIControlStateHighlighted];
    handupButton.titleLabel.font = [UIFont systemFontOfSize:14];
    [handupButton setTitleEdgeInsets:UIEdgeInsetsMake(0, 40, 0, 0)];
    [bgView addSubview:handupButton];
    [handupButton mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.bottom.equalTo(bgView.mas_bottom).offset(-50);
        maker.height.mas_equalTo(41);
        maker.width.mas_equalTo(115);
        maker.centerX.mas_equalTo(self.view);
    }];
    
    [handupButton addTarget:self action:@selector(handupButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
}

-(void)handleMediaCommunicate:(OrayTalkCommunicateMediaType)mediaType commType:(OrayTalkCommunicateType)communicateType withTag:(NSString *)tag handleOnDeviceType:(ClientTypeEnum)ctype isEcho:(BOOL)echoFlag
{
    
    clientTypeForCurrent = ctype;
    if (echoFlag) {
        switch (communicateType) {
            case OrayTalkCommunicateTypeAgree:
            case OrayTalkCommunicateTypeReject:
            {
                [GlobalResourceManager stopCallInAudio];
                [OrayTalkLoginUtility executeToUpdateUI:^{
                    [self dismissViewControllerAnimated:YES completion: ^{
                        [queue cancelAllOperations];
                        
                        NSString* mediaTypeString = @"";
                        if (mediaType == OrayTalkCommunicateMediaTypeVideo) {
                            mediaTypeString = @"视频";
                        }
                        else if(mediaType == OrayTalkCommunicateMediaTypeAudio) {
                            mediaTypeString = @"音频";
                        }
                        
                        NSString *clientTypeString = @"";
                        if(ctype == DOTNET) {
                            clientTypeString = @"电脑";
                        }
                        else if (ctype == Android) {
                            clientTypeString = @"安卓手机";
                        }
                        else if (ctype == WebSocket) {
                            clientTypeString = @"网页客户";
                        }
                        NSString* operateString = @"";
                        if(communicateType == OrayTalkCommunicateTypeAgree) {
                            operateString = @"接收";
                        }
                        else if (communicateType == OrayTalkCommunicateTypeReject) {
                            operateString = @"拒绝";
                        }
                        
                        NSString* msg = [NSString stringWithFormat:@"%@请求已经被%@端%@", mediaTypeString, clientTypeString, operateString];
                            
                        [self.ownerVC.view makeToast:msg duration:3 position:CSToastPositionCenter];
                        [OrayTalkLoginUtility.sharedInstance.resourceCenter.chatViewController clearMediaCommunicateChatViewController:_targetUnitId];
                     }];
                }];
                
                
                break;
            }
            default:
                break;
        }
    }
    else {
        switch (communicateType) {
            case OrayTalkCommunicateTypeRequest:
            {
                isSender = NO;
                if(mediaType == OrayTalkCommunicateMediaTypeAudio)[self handleRequestAudio];
                if(mediaType == OrayTalkCommunicateMediaTypeVideo)[self handleRequestVideo];
            }
                break;
            case OrayTalkCommunicateTypeTerminate:
            {
                if(mediaType == OrayTalkCommunicateMediaTypeAudio) [self terminateAudio];
                if(mediaType == OrayTalkCommunicateMediaTypeVideo) [self terminateVideo];
            }
                break;
            case OrayTalkCommunicateTypeReject:
            {
                if(mediaType == OrayTalkCommunicateMediaTypeAudio) [self audioRequestRejected];
                if(mediaType == OrayTalkCommunicateMediaTypeVideo) [self videoRequestRejected];
            }
                break;
            case OrayTalkCommunicateTypeAgree:
            {
                if(mediaType == OrayTalkCommunicateMediaTypeAudio) [self audioRequestAccepted];
                if(mediaType == OrayTalkCommunicateMediaTypeVideo) [self videoRequestAccepted];
            }
                break;
            default:
                break;
        }
    }
}

-(void)videoRequestAccepted
{
    [queue addOperationWithBlock:^{
        microphoneConnector = [[MicrophoneConnector alloc]init];

        cameraConnector = [[CameraConnector alloc]init];
        cameraConnector.connectorDelegate = self;
        [microphoneConnector beginConnectToUser:[NSString stringWithFormat:@"%d#%@", clientTypeForCurrent, _targetUnitId]];
        [cameraConnector beginConnectToUser:[NSString stringWithFormat:@"%d#%@", clientTypeForCurrent, _targetUnitId]];

    }];
   

}


-(void)audioRequestAccepted;
{
    [queue addOperationWithBlock:^{
        microphoneConnector = [[MicrophoneConnector alloc]init];
        microphoneConnector.connectorDelegate = self;
        
        [microphoneConnector beginConnectToUser:[NSString stringWithFormat:@"%d#%@", clientTypeForCurrent, _targetUnitId]];
    }];
   
}

-(void)audioRequestRejected
{
    
    [self dismissViewControllerAnimated:YES completion: ^{
            [queue cancelAllOperations];
            UINavigationController* navigationVC = self.navigationController;
            [self appendMessage2ChatViewController:navigationVC msg:@"通话被拒绝"];
            [self.ownerVC.view makeToast:@"通话被拒绝" duration:3 position:CSToastPositionCenter];
            [OrayTalkLoginUtility.sharedInstance.resourceCenter.chatViewController clearMediaCommunicateChatViewController:_targetUnitId];
     }];
    
}

-(void)appendMessage2ChatViewController:(UINavigationController*)navigationVC msg:(NSString*)msg
{
    NSPredicate* friendChatPredicate = [NSPredicate predicateWithFormat:@"self isKindOfClass:%@", [FriendChatViewController class]];
    NSArray* friendChatArray = [navigationVC.childViewControllers filteredArrayUsingPredicate:friendChatPredicate];
    if(friendChatArray.count > 0)
    {
        FriendChatViewController* friendChatObj = [friendChatArray objectAtIndex:0];
        if([friendChatObj.currentFriend.ID isEqualToString:_targetUnitId])
        {
            [friendChatObj appendMessage2ChatPannel:_targetUnitId msg:msg];
        }
    }
    /*
    else
    {
        
        
        NSPredicate* tabbarPredicate = [NSPredicate predicateWithFormat:@"self isKindOfClass:%@", [UITabBarController class]];
        NSArray* tabbarControllerArray = [navigationVC.childViewControllers filteredArrayUsingPredicate:tabbarPredicate];
        if(tabbarControllerArray.count > 0)
        {
            OrayTalkUITabBarController* tabbarController =[tabbarControllerArray objectAtIndex:0];
            [tabbarController.recentChatListViewController.recentListBox addRecentUnit:targetUnit index:0 lastWords:msg chatTime:[NSDate date] unreadCount:1];
        }
        
    }*/
    
}

-(void)videoRequestRejected
{
    UINavigationController* navigationVC = self.navigationController; //(UINavigationController*)((RESideMenu*)self.presentingViewController).contentViewController;
    [MultimediaManager.multimediaManager.localCameraView removeFromSuperview];
    MultimediaManager.multimediaManager.outputVideoToGuest = NO;
    MultimediaManager.multimediaManager.outputVideoOnLocal = NO;
    
    [self dismissViewControllerAnimated:YES completion:^{
        [queue cancelAllOperations];
        [self appendMessage2ChatViewController:navigationVC msg:@"通话被拒绝"];
        [self.ownerVC.view makeToast:@"通话被拒绝" duration:3 position:CSToastPositionCenter];
        [OrayTalkLoginUtility.sharedInstance.resourceCenter.chatViewController clearMediaCommunicateChatViewController:_targetUnitId];
    }];
}

-(void)connectionInterruptedWithTargetServer:(OMCSIPEndPoint *)IPAddress {
    [OrayTalkLoginUtility executeToUpdateUI:^{
        if (!self.isBeingDismissed) {
            [OrayTalkLoginUtility.sharedInstance.resourceCenter.chatViewController clearMediaCommunicateChatViewController:nil];
            [self dismissViewControllerAnimated:YES completion: ^{
                [queue cancelAllOperations];
                
                [self.ownerVC.view makeToast:@"网络连接断开， 结束通话" duration:3 position:CSToastPositionCenter];
            }];
        }
        
    }];
}
-(void)terminateAudio
{
    if(timer) dispatch_source_cancel(timer);
    [GlobalResourceManager stopCallInAudio];
    
    if(microphoneConnector)
    {
        [microphoneConnector disconnect];
        microphoneConnector = nil;
        
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter sendMediaCommunicateToUser:_targetUnitId mediaType:OrayTalkCommunicateMediaTypeAudio communicateType:OrayTalkCommunicateTypeTerminate tag:nil clientType:clientTypeForCurrent];
        });
    }
     
    
    [OrayTalkLoginUtility executeToUpdateUI:^{
        UINavigationController* navigationVC = self.navigationController;
        if(!self.isBeingDismissed) {
            [self dismissViewControllerAnimated:YES completion: ^{
                    [queue cancelAllOperations];
                    [self.ownerVC.view makeToast:@"通话结束" duration:3 position:CSToastPositionCenter];
                    [self appendMessage2ChatViewController:navigationVC msg:@"通话结束"];
                    [OrayTalkLoginUtility.sharedInstance.resourceCenter.chatViewController clearMediaCommunicateChatViewController:_targetUnitId];
            }];

        }
        
    }];
}

-(void)terminateVideo
{
    if(timer) dispatch_source_cancel(timer);
    [GlobalResourceManager stopCallInAudio];
    
    if(microphoneConnector)
    {
        [microphoneConnector disconnect];
        microphoneConnector = nil;
    }
    
    if(cameraConnector)
    {
        [cameraConnector.cameraView removeFromSuperview];
        [cameraConnector disconnect];
        microphoneConnector = nil;
    }
    if(MultimediaManager.multimediaManager.outputVideoToGuest && MultimediaManager.multimediaManager.outputVideoOnLocal)
    {
        [MultimediaManager.multimediaManager.localCameraView removeFromSuperview];
        MultimediaManager.multimediaManager.outputVideoToGuest = NO;
        MultimediaManager.multimediaManager.outputVideoOnLocal = NO;
    }
    
    [OrayTalkLoginUtility executeToUpdateUI:^{
        if(!self.isBeingDismissed) {
            UINavigationController* navigationVC = self.navigationController;
            [self dismissViewControllerAnimated:YES completion: ^{
                [queue cancelAllOperations];
                [self.ownerVC.view makeToast:@"通话结束" duration:3 position:CSToastPositionCenter];
                [self appendMessage2ChatViewController:navigationVC msg:@"通话结束"];
                [OrayTalkLoginUtility.sharedInstance.resourceCenter.chatViewController clearMediaCommunicateChatViewController:_targetUnitId];
            }];
        }
        
    }];
}
-(void)handleRequestVideo
{
    communicateMediaType = OrayTalkCommunicateMediaTypeVideo;
    [self removeAllSubviews];
    [GlobalResourceManager playCallInAudioAsync];
    
    MultimediaManager.multimediaManager.localCameraViewPlayingRect = CGRectMake(0, 0, OrayTalkLoginUtility.sharedInstance.screenBound.width, OrayTalkLoginUtility.sharedInstance.screenBound.height);
    MultimediaManager.multimediaManager.outputVideoToGuest = YES;
    MultimediaManager.multimediaManager.outputVideoOnLocal = YES;
    [self.view addSubview:MultimediaManager.multimediaManager.localCameraView];
    
    
    [self layoutMTKViewFully:MultimediaManager.multimediaManager.localCameraView cameraSize:MultimediaManager.multimediaManager.realResolution isRemote:NO remoteMachieType:OMCSiOS];
    UIImage* headerImage = [GlobalResourceManager getHeadImageByUnit:targetUnit];
    
    targetUnitHeader = [[UIImageView alloc]initWithImage:headerImage];
    [self.view addSubview:targetUnitHeader];
    [targetUnitHeader mas_makeConstraints:^(MASConstraintMaker* maker){
        //maker.top.mas_offset(25);
        maker.top.mas_offset(OrayTalkLoginUtility.sharedInstance.isPhoneX  ? (25 + 20) : 25);
        maker.left.mas_offset(25);
        maker.height.mas_equalTo(60);
        maker.width.mas_equalTo(60);
    }];
    targetUnitHeader.layer.cornerRadius = 30;
    targetUnitHeader.layer.masksToBounds = YES;
    
    UILabel *targetNameLabel = [[UILabel alloc]init];
    targetNameLabel.font = [UIFont systemFontOfSize:20];
    targetNameLabel.textColor = UIColor.whiteColor;
    targetNameLabel.preferredMaxLayoutWidth = 200;
    targetNameLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    targetNameLabel.numberOfLines = 0;
    targetNameLabel.text = targetUnit.name;
    
    [self.view addSubview:targetNameLabel];
    [targetNameLabel mas_makeConstraints:^(MASConstraintMaker *maker){
        maker.left.mas_equalTo(95);
        maker.top.mas_equalTo(OrayTalkLoginUtility.sharedInstance.isPhoneX  ? 35 + 20 : 35);
        maker.right.mas_equalTo(self.view).mas_offset(-10);
        maker.height.mas_greaterThanOrEqualTo(15);
    }];
    
    
    promotionLabel = [[UILabel alloc]init];
    promotionLabel.text = [NSString stringWithFormat:@"邀请你视频通话"];
    [promotionLabel setFont:[UIFont systemFontOfSize:13]];
    
    [self.view addSubview:promotionLabel];
    
    [promotionLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(targetNameLabel.mas_left);
        maker.top.mas_equalTo(targetNameLabel.mas_bottom).mas_offset(8);
        maker.trailing.mas_equalTo(self.view);
        maker.height.mas_equalTo(13);
    }];
    
    promotionLabel.textColor = UIColor.whiteColor;
    promotionLabel.textAlignment = NSTextAlignmentLeft;
    
    acceptButton = [UIButton buttonWithType:UIButtonTypeCustom];
    rejectButton = [UIButton buttonWithType:UIButtonTypeCustom];
    
   
    
    [acceptButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [rejectButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [acceptButton setTitle:@"接听" forState:UIControlStateNormal];
    [rejectButton setTitle:@"拒绝" forState:UIControlStateNormal];
    
    [acceptButton setBackgroundImage:[UIImage imageNamed:@"answer_btn_nor"] forState:UIControlStateNormal];
    [acceptButton setBackgroundImage:[UIImage imageNamed:@"answer_btn_pre"] forState:UIControlStateHighlighted];
    [acceptButton setTitleEdgeInsets:UIEdgeInsetsMake(0, 40, 0, 0)];
    acceptButton.titleLabel.font = [UIFont systemFontOfSize:14];
    [rejectButton setBackgroundImage:[UIImage imageNamed:@"hangup_btn_nor"] forState:UIControlStateNormal];
    [rejectButton setBackgroundImage:[UIImage imageNamed:@"hangup_btn_pre"] forState:UIControlStateHighlighted];
    [rejectButton setTitleEdgeInsets:UIEdgeInsetsMake(0, 40, 0, 0)];
    rejectButton.titleLabel.font = [UIFont systemFontOfSize:14];
    
    [self.view addSubview:acceptButton];
    [self.view addSubview:rejectButton];
    
    [@[rejectButton, acceptButton] mas_distributeViewsAlongAxis:MASAxisTypeHorizontal withFixedItemLength:115 leadSpacing:40 tailSpacing:40];
    
    [@[acceptButton, rejectButton]mas_makeConstraints: ^(MASConstraintMaker* maker){
        maker.bottom.equalTo(self.view.mas_bottom).offset(-50);
        maker.height.mas_equalTo(41);
    }];
   
    
    [acceptButton addTarget:self action:@selector(acceptButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    [rejectButton addTarget:self action:@selector(rejectButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
}
-(void)handleRequestAudio
{
    communicateMediaType = OrayTalkCommunicateMediaTypeAudio;
    [self removeAllSubviews];
    [GlobalResourceManager playCallInAudioAsync];
    
    UIImage* headerImage = [GlobalResourceManager getHeadImageByUnit:targetUnit];
    
    bgView = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"voice_bg"]];
    [self.view addSubview:bgView];
    [bgView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.top.bottom.mas_equalTo(self.view);
    }];
    bgView.userInteractionEnabled = YES;
    
    targetUnitHeader = [[UIImageView alloc]initWithImage:headerImage];
    
    [bgView addSubview:targetUnitHeader];
    
    [targetUnitHeader mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_offset(186);
        maker.centerX.mas_equalTo(bgView);
        maker.height.mas_equalTo(110);
        maker.width.mas_equalTo(110);
    }];
    
    targetUnitHeader.layer.cornerRadius = 55;
    targetUnitHeader.layer.masksToBounds = YES;
        
    UILabel *targetUnitNameLabel = [[UILabel alloc]init];
    targetUnitNameLabel.font = [UIFont systemFontOfSize:24];
    targetUnitNameLabel.textColor = [UIColor whiteColor];
    targetUnitNameLabel.text = targetUnit.displayName;
    targetUnitNameLabel.textAlignment = NSTextAlignmentCenter;
    targetUnitNameLabel.numberOfLines = 0;
    [bgView addSubview:targetUnitNameLabel];
    
    [targetUnitNameLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(targetUnitHeader.mas_bottom).mas_offset(23);
        maker.left.mas_equalTo(bgView).mas_offset(10);
        maker.right.mas_equalTo(bgView).mas_offset(-10);
        maker.height.mas_greaterThanOrEqualTo(24);
    }];
    
    
    promotionLabel = [[UILabel alloc]init];
    promotionLabel.text = [NSString stringWithFormat:@"邀请你语音通话"];
    [promotionLabel setFont:[UIFont systemFontOfSize:13]];
    promotionLabel.textColor = UIColor.whiteColor;
    promotionLabel.textAlignment = NSTextAlignmentCenter;
    
    [bgView addSubview:promotionLabel];
    
    [promotionLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(targetUnitNameLabel.mas_bottom).mas_offset(17);
        maker.centerX.mas_equalTo(bgView);
        maker.width.mas_equalTo(100);
        maker.height.mas_equalTo(13);
    }];
    
    
    acceptButton = [UIButton buttonWithType:UIButtonTypeCustom];
    rejectButton = [UIButton buttonWithType:UIButtonTypeCustom];
    
    [acceptButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [rejectButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [acceptButton setTitle:@"接听" forState:UIControlStateNormal];
    [rejectButton setTitle:@"挂断" forState:UIControlStateNormal];
    acceptButton.titleLabel.font = [UIFont systemFontOfSize:14];
    rejectButton.titleLabel.font = [UIFont systemFontOfSize:14];
    [acceptButton setBackgroundImage:[UIImage imageNamed:@"call_btn_nor"] forState:UIControlStateNormal];
    [acceptButton setBackgroundImage:[UIImage imageNamed:@"call_btn_pre"] forState:UIControlStateHighlighted];
    [acceptButton setTitleEdgeInsets:UIEdgeInsetsMake(0, 40, 0, 0)];
    [rejectButton setBackgroundImage:[UIImage imageNamed:@"hangup_btn_nor"] forState:UIControlStateNormal];
    [rejectButton setBackgroundImage:[UIImage imageNamed:@"hangup_btn_pre"] forState:UIControlStateHighlighted];
    [rejectButton setTitleEdgeInsets:UIEdgeInsetsMake(0, 40, 0, 0)];
    
    [bgView addSubview:acceptButton];
    [bgView addSubview:rejectButton];
    
    
    [@[rejectButton, acceptButton] mas_distributeViewsAlongAxis:MASAxisTypeHorizontal withFixedItemLength:115 leadSpacing:40 tailSpacing:40];
    
    [@[acceptButton, rejectButton]mas_makeConstraints: ^(MASConstraintMaker* maker){
        maker.bottom.equalTo(bgView.mas_bottom).offset(-50);
        maker.height.mas_equalTo(41);
    }];
    
    [acceptButton addTarget:self action:@selector(acceptButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    [rejectButton addTarget:self action:@selector(rejectButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
}

-(void)acceptButtonTouched:(id)sender
{
    if ([OrayTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:_targetUnitId].userStatus == OrayTalkUserStatusOffline) {
        [OrayTalkLoginUtility.sharedInstance.resourceCenter.chatViewController dismissMediaCommunicateChatViewController:_targetUnitId];
        return;
    }
    
    acceptButton.enabled = NO;
   // rejectButton.enabled = NO;
    if(communicateMediaType == OrayTalkCommunicateMediaTypeAudio)
    {
        promotionLabel.text = [NSString stringWithFormat:@"正在连接%@", targetUnit.name];
       
        timeCountLabel = [[UILabel alloc]init];
        timeCountLabel.text = [self convertHHMMSSFromSS:0];
        [self.view addSubview:timeCountLabel];
        [timeCountLabel setFont:[UIFont systemFontOfSize:18]];
        timeCountLabel.textColor = UIColor.whiteColor;
        timeCountLabel.textAlignment = NSTextAlignmentCenter;
        [timeCountLabel mas_makeConstraints:^(MASConstraintMaker* maker){
            maker.top.mas_equalTo(promotionLabel.mas_bottom).offset(15);
            maker.left.right.mas_equalTo(self.view);
            maker.height.mas_equalTo(20);
        }];
        
        [GlobalResourceManager stopCallInAudio];
        [queue addOperationWithBlock:^{
            [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter sendMediaCommunicateToUser:_targetUnitId mediaType:OrayTalkCommunicateMediaTypeAudio communicateType:OrayTalkCommunicateTypeAgree tag:_targetUnitId clientType:clientTypeForCurrent];
            
            microphoneConnector = [[MicrophoneConnector alloc]init];
            microphoneConnector.connectorDelegate = self;
            
            [microphoneConnector beginConnectToUser:[NSString stringWithFormat:@"%d#%@", clientTypeForCurrent, _targetUnitId]];
        }];
            
        return;
    }
    if(communicateMediaType == OrayTalkCommunicateMediaTypeVideo)
    {
        [GlobalResourceManager stopCallInAudio];
        
        [promotionLabel removeFromSuperview];
        [targetUnitHeader removeFromSuperview];
        
        [queue addOperationWithBlock:^{
            [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter sendMediaCommunicateToUser:_targetUnitId mediaType:OrayTalkCommunicateMediaTypeVideo communicateType:OrayTalkCommunicateTypeAgree tag:nil clientType:clientTypeForCurrent];
            
            microphoneConnector = [[MicrophoneConnector alloc]init];
            [microphoneConnector beginConnectToUser:[NSString stringWithFormat:@"%d#%@", clientTypeForCurrent, _targetUnitId]];
            cameraConnector = [[CameraConnector alloc]init];
            cameraConnector.connectorDelegate = self;
        
            [cameraConnector beginConnectToUser:[NSString stringWithFormat:@"%d#%@", clientTypeForCurrent, _targetUnitId]];
        }];
            
        
        return;
    }
}

-(void)startTimeCount
{
    dispatch_queue_t queue = dispatch_get_global_queue(QOS_CLASS_USER_INTERACTIVE, 0);
    timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, queue);
    dispatch_source_set_timer(timer, dispatch_walltime(NULL, 0), 1.0 * NSEC_PER_SEC, 0); //每秒执行
    dispatch_source_set_event_handler(timer, ^{
        timeCount++;
        [OrayTalkLoginUtility executeToUpdateUI:^{
            timeCountLabel.text = [self convertHHMMSSFromSS:timeCount];
        }];
    });
    
    dispatch_resume(timer);
}

-(NSString *)convertHHMMSSFromSS:(uint)seconds
{
    uint remainder = seconds % 3600;
    uint hours = seconds / 3600;
    uint minutes = remainder / 60;
    uint forSeconds = remainder % 60;
    
    return [NSString stringWithFormat:@"%02d:%02d:%02d", hours, minutes, forSeconds];
}

-(void)disconnectedWithType:(ConnectorDisconnectedType)disconnectedType connector:(BaseConnectorComponent *)sender
{
    if(disconnectedType == GuestActiveDisconnect || disconnectedType == OwnerActiveDisconnect) return;
    NSString* message = nil;
    
    if(disconnectedType == GuestOffline)
    {
        message = @"您已失去连接, 通话结束";
    }
    else if(disconnectedType == OwnerOffline)
    {
        message = [NSString stringWithFormat:@"%@已经掉线, 通话结束", targetUnit.name];
    }
    else
    {
        message = @"失去网络连接, 通话结束";
    }
    
    deviceConnected = NO;
    
    
    if(timer) dispatch_source_cancel(timer);
    [GlobalResourceManager stopCallInAudio];
    
    if(microphoneConnector)
    {
        [microphoneConnector disconnect];
        microphoneConnector = nil;
    }
    
    if(cameraConnector)
    {
        [cameraConnector disconnect];
        microphoneConnector = nil;
    }
    
    if(MultimediaManager.multimediaManager.outputVideoToGuest)
    {
        MultimediaManager.multimediaManager.outputVideoToGuest = NO;
        MultimediaManager.multimediaManager.outputVideoOnLocal = NO;
    }
     
    [OrayTalkLoginUtility executeToUpdateUI:^{
        if(!self.isBeingDismissed) {
            [self dismissViewControllerAnimated:YES completion: ^{
                [queue cancelAllOperations];
                UINavigationController* navigationVC = self.navigationController;
                [self appendMessage2ChatViewController:navigationVC msg:message];
                [self.ownerVC.view makeToast:message duration:3 position:CSToastPositionCenter];
                [OrayTalkLoginUtility.sharedInstance.resourceCenter.chatViewController clearMediaCommunicateChatViewController:_targetUnitId];
            }];
        }
    }];
    
    
}

-(void)connectEndedWithResult:(ConnectResult)connectResult connector:(BaseConnectorComponent *)sender
{
    if(connectResult == MediaConnectSucceed || connectResult == DeviceInvalid || connectResult == Denied)
    {
        deviceConnected = YES;
        if(communicateMediaType == OrayTalkCommunicateMediaTypeAudio )
        {
            [OrayTalkLoginUtility executeToUpdateUI:^{
                promotionLabel.hidden = YES;
                
                if(acceptButton) [acceptButton removeFromSuperview];
                if(rejectButton) [rejectButton removeFromSuperview];
                if(handupButton) [handupButton removeFromSuperview];
                handupButton = [UIButton buttonWithType:UIButtonTypeCustom];
                
                [handupButton setTitle:@"挂断" forState:UIControlStateNormal];
                handupButton.titleLabel.font = [UIFont systemFontOfSize:14];
                [handupButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
                [handupButton setBackgroundImage:[UIImage imageNamed:@"hangup_btn_nor"] forState:UIControlStateNormal];
                [handupButton setBackgroundImage:[UIImage imageNamed:@"hangup_btn_pre"] forState:UIControlStateHighlighted];
                [handupButton setTitleEdgeInsets:UIEdgeInsetsMake(0, 40, 0, 0 )];
                [bgView addSubview:handupButton];
                [handupButton mas_makeConstraints:^(MASConstraintMaker* maker){
                    maker.bottom.equalTo(self.view.mas_bottom).offset(-50);
                    maker.height.mas_equalTo(41);
                    maker.width.mas_equalTo(115);
                    maker.centerX.mas_equalTo(bgView);
                }];
               
                [handupButton addTarget:self action:@selector(handupButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
                
                if(timeCountLabel) [timeCountLabel removeFromSuperview];
                timeCountLabel = [[UILabel alloc]init];
                timeCountLabel.text = [self convertHHMMSSFromSS:0];
                [bgView addSubview:timeCountLabel];
                [timeCountLabel setFont:[UIFont systemFontOfSize:13]];
                timeCountLabel.preferredMaxLayoutWidth = 200;
                timeCountLabel.textColor = UIColor.whiteColor;
                timeCountLabel.textAlignment = NSTextAlignmentCenter;
                [timeCountLabel mas_makeConstraints:^(MASConstraintMaker* maker){
                    maker.centerX.mas_equalTo(bgView);
                    maker.bottom.mas_equalTo(handupButton.mas_top).mas_offset(-25);
                    maker.height.mas_equalTo(14);
                }];
                
                UIButton* speakOutButton = [UIButton buttonWithType:UIButtonTypeCustom];
                speakOutButton.titleLabel.font = [UIFont systemFontOfSize:11];
                [speakOutButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
                [speakOutButton setImage:[UIImage imageNamed:@"hf_btn_nor"] forState:UIControlStateNormal];
                [speakOutButton setImage:[UIImage imageNamed:@"hf_btn_pre"] forState:UIControlStateSelected];
                [speakOutButton setTitle:@"免提" forState:UIControlStateNormal];
                [speakOutButton setTitle:@"免提" forState:UIControlStateSelected];
                if(MultimediaManager.multimediaManager.speakerIndex == ESReceiver)
                {
                    speakOutButton.selected = NO;
                }
                else if(MultimediaManager.multimediaManager.speakerIndex == ESSpeaker)
                {
                    speakOutButton.selected = YES;
                }
                [speakOutButton addTarget:self action:@selector(speakoutButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
                [bgView addSubview:speakOutButton];
                [speakOutButton mas_makeConstraints:^(MASConstraintMaker* maker){
                    maker.right.mas_equalTo(bgView).mas_offset(-47);
                    maker.top.mas_equalTo(handupButton.mas_top);
                    maker.width.mas_equalTo(41);
                    maker.height.mas_equalTo(56);
                }];
                speakOutButton.titleEdgeInsets = UIEdgeInsetsMake(speakOutButton.imageView.frame.size.height+5, -speakOutButton.imageView.bounds.size.width, 0,0);
                // button图片的偏移量
                speakOutButton.imageEdgeInsets = UIEdgeInsetsMake(0, speakOutButton.titleLabel.frame.size.width/2, speakOutButton.titleLabel.frame.size.height+5, -speakOutButton.titleLabel.frame.size.width/2);
                
                UIButton* silenceButton = [UIButton buttonWithType:UIButtonTypeCustom];
                silenceButton.titleLabel.font = [UIFont systemFontOfSize:11];
                [silenceButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
                [silenceButton setImage:[UIImage imageNamed:@"mute_btn_nor"] forState:UIControlStateNormal];
                [silenceButton setImage:[UIImage imageNamed:@"mute_btn_pre"] forState:UIControlStateSelected];
                [silenceButton setTitle:@"静音" forState:UIControlStateNormal];
                [silenceButton setTitle:@"静音" forState:UIControlStateSelected];
                silenceButton.selected = !MultimediaManager.multimediaManager.outputAudioToGuest;
                [silenceButton addTarget:self action:@selector(silenceButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
                
                [bgView addSubview:silenceButton];
                [silenceButton mas_makeConstraints:^(MASConstraintMaker* maker){
                                   maker.left.mas_equalTo(bgView).mas_offset(47);
                                   maker.top.mas_equalTo(handupButton.mas_top);
                                   maker.width.mas_equalTo(41);
                                   maker.height.mas_equalTo(56);
                               }];
                silenceButton.titleEdgeInsets = UIEdgeInsetsMake(silenceButton.imageView.frame.size.height+5, -silenceButton.imageView.bounds.size.width, 0,0);
                               // button图片的偏移量
                silenceButton.imageEdgeInsets = UIEdgeInsetsMake(0, silenceButton.titleLabel.frame.size.width/2, silenceButton.titleLabel.frame.size.height+5, -silenceButton.titleLabel.frame.size.width/2);
            }];
        }
        else if(communicateMediaType == OrayTalkCommunicateMediaTypeVideo)
        {
            [OrayTalkLoginUtility executeToUpdateUI:^{
                //cameraConnector.playingRect = CGRectMake(0, 0, OrayTalkLoginUtility.sharedInstance.screenBound.width, OrayTalkLoginUtility.sharedInstance.screenBound.height);
                
                
                for (UIView* tmpView in MultimediaManager.multimediaManager.localCameraView.subviews) {
                    [tmpView removeFromSuperview];
                }
                
                [self layoutMTKViewMiniature:MultimediaManager.multimediaManager.localCameraView cameraSize:MultimediaManager.multimediaManager.realResolution];
              
                [cameraConnector startPlayVideo];
                [self.view addSubview:cameraConnector.cameraView];
                [self layoutMTKViewFully:cameraConnector.cameraView cameraSize:cameraConnector.videoSize isRemote:YES remoteMachieType:cameraConnector.ownerOSType];
                if(handupButton)
                {
                    [handupButton removeFromSuperview];
                }
                else
                {
                    handupButton = [UIButton buttonWithType:UIButtonTypeCustom];
                    [handupButton setBackgroundImage:[UIImage imageNamed:@"hangup_btn_nor"] forState:UIControlStateNormal];
                    [handupButton setBackgroundImage:[UIImage imageNamed:@"hangup_btn_pre"] forState:UIControlStateHighlighted];
                    handupButton.titleLabel.font = [UIFont systemFontOfSize:14];
                    [handupButton setTitleEdgeInsets:UIEdgeInsetsMake(0, 40, 0, 0)];
                    [handupButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
                    [handupButton setTitle:@"挂断" forState:UIControlStateNormal];
                }
                
                [cameraConnector.cameraView addSubview:handupButton];
                [handupButton mas_makeConstraints:^(MASConstraintMaker* maker){
                    maker.bottom.equalTo(self.view.mas_bottom).offset(-50);
                    maker.height.mas_equalTo(41);
                    maker.width.mas_equalTo(115);
                    maker.centerX.mas_equalTo(self.view);
                }];
               
                [handupButton addTarget:self action:@selector(handupButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
                
                if(switchCameraButton)
                {
                    [switchCameraButton removeFromSuperview];
                }
                else
                {
                    switchCameraButton = [UIButton buttonWithType:UIButtonTypeCustom];
                    [switchCameraButton setImage:[UIImage imageNamed:@"switch_btn_nor"] forState:UIControlStateNormal];
                    [switchCameraButton setImage:[UIImage imageNamed:@"switch_btn_pre"] forState:UIControlStateHighlighted];
                    switchCameraButton.titleLabel.font = [UIFont systemFontOfSize:11];
                    [switchCameraButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
                    [switchCameraButton setTitle:@"切换摄像头" forState:UIControlStateNormal];
                }
                [self.view addSubview:switchCameraButton];
                [switchCameraButton mas_makeConstraints:^(MASConstraintMaker* maker){
                    maker.right.mas_equalTo(self.view.mas_right).mas_offset(-33);
                    maker.top.mas_equalTo(handupButton.mas_top);
                    maker.width.mas_equalTo(57);
                    maker.height.mas_equalTo(57);
                }];
                [self.view bringSubviewToFront:switchCameraButton];
                switchCameraButton.contentHorizontalAlignment = UIControlContentHorizontalAlignmentCenter;
                [switchCameraButton setTitleEdgeInsets:UIEdgeInsetsMake(switchCameraButton.imageView.frame.size.height+5, -switchCameraButton.imageView.bounds.size.width, 0,0)];
                [switchCameraButton setImageEdgeInsets:UIEdgeInsetsMake(0, switchCameraButton.titleLabel.frame.size.width/2, switchCameraButton.titleLabel.frame.size.height + 5, -switchCameraButton.titleLabel.frame.size.width/2)];
                
                [switchCameraButton addTarget:self action:@selector(switchCameraButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
                
                if(timeCountLabel)
                {
                    [timeCountLabel removeFromSuperview];
                }
                timeCountLabel = [[UILabel alloc]init];
                timeCountLabel.text = [self convertHHMMSSFromSS:0];
                [self.view addSubview:timeCountLabel];
                [timeCountLabel setFont:[UIFont systemFontOfSize:13]];
                timeCountLabel.textColor = UIColor.whiteColor;
                timeCountLabel.textAlignment = NSTextAlignmentCenter;
                timeCountLabel.preferredMaxLayoutWidth = 200;
                [timeCountLabel mas_makeConstraints:^(MASConstraintMaker* maker){
                    maker.centerX.mas_equalTo(self.view.mas_centerX);
                    maker.bottom.mas_equalTo(handupButton.mas_top).mas_offset(-25);
                    maker.height.mas_equalTo(13);
                }];
                [self.view bringSubviewToFront:timeCountLabel];
               
                dispatch_time_t delayInNanoSeconds = dispatch_time(DISPATCH_TIME_NOW, 3*NSEC_PER_SEC);
                dispatch_after(delayInNanoSeconds, dispatch_get_main_queue(), ^{
                    handupButton.hidden = YES;
                    switchCameraButton.hidden = YES;
                    timeCountLabel.hidden = YES;
                });
                
                UITapGestureRecognizer* singleTapGes = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(singleTapGesForRemoteView:)];
                [cameraConnector.cameraView addGestureRecognizer:singleTapGes];
                [self.view bringSubviewToFront:MultimediaManager.multimediaManager.localCameraView];
            }];
        }
        
        [self startTimeCount];
    }
    else
    {
        [OrayTalkLoginUtility executeToUpdateUI:^{
            if(!self.isBeingDismissed) {
                [self dismissViewControllerAnimated:YES completion:^{
                    [queue cancelAllOperations];
                    UINavigationController* navigationVC = self.navigationController;
                    [self.ownerVC.view makeToast:@"多媒体连接失败" duration:3 position:CSToastPositionCenter];
                    
                    [self appendMessage2ChatViewController:navigationVC msg:@"多媒体连接失败"];
                    [OrayTalkLoginUtility.sharedInstance.resourceCenter.chatViewController clearMediaCommunicateChatViewController:_targetUnitId];
                }];
            }
        }];
    }
}

-(void)silenceButtonTouched:(UIButton*)sender
{
    //如果selected为true， 表明已经静音， 那么outputAudioToGuest应该为false， 表明不输出到客户端
    //如果selected为false，表明没有静音，那么outputAudioToGuest应该为true，表明输出到客户端
    sender.selected = !sender.selected;
    MultimediaManager.multimediaManager.outputAudioToGuest = !sender.selected;
}
-(void)speakoutButtonTouched:(UIButton*)sender
{
    sender.selected = !sender.selected;
    if(sender.selected)
    {
        MultimediaManager.multimediaManager.speakerIndex = ESSpeaker;
    }
    else
    {
        MultimediaManager.multimediaManager.speakerIndex = ESReceiver;
    }
}
-(void)switchCameraButtonTouched: (id)sender
{
    if(MultimediaManager.multimediaManager.cameraIndex == AVCaptureDevicePositionFront)
    {
        MultimediaManager.multimediaManager.cameraIndex = AVCaptureDevicePositionBack;
    }
    else
    {
        MultimediaManager.multimediaManager.cameraIndex = AVCaptureDevicePositionFront;
    }
}
-(void)singleTapGesForRemoteView:(id)sender
{
    if(handupButton.hidden)
    {
        //handupButtonShowingForVideo = YES;
        handupButton.hidden = NO;
        switchCameraButton.hidden = NO;
        timeCountLabel.hidden = NO;
        dispatch_time_t delayInNanoSeconds = dispatch_time(DISPATCH_TIME_NOW, 3*NSEC_PER_SEC);
        dispatch_after(delayInNanoSeconds, dispatch_get_main_queue(), ^{
            handupButton.hidden = YES;
            switchCameraButton.hidden = YES;
            timeCountLabel.hidden = YES;
        });
    }
}

-(void)handupButtonTouched:(id)sender
{
    ClientTypeEnum targType = ServerSide;
    if(deviceConnected)
    {
        targType = clientTypeForCurrent;
    }
    else
    {
        targType = AllDevice;
    }
    if(communicateMediaType == OrayTalkCommunicateMediaTypeAudio)
    {
        if(isSender)
        {
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter sendMediaCommunicateToUser:_targetUnitId mediaType:OrayTalkCommunicateMediaTypeAudio communicateType:OrayTalkCommunicateTypeTerminate tag:nil clientType:targType];
            });
        }
        [self terminateAudio];
    }
    else if(communicateMediaType == OrayTalkCommunicateMediaTypeVideo)
    {
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter sendMediaCommunicateToUser:_targetUnitId mediaType:OrayTalkCommunicateMediaTypeVideo communicateType:OrayTalkCommunicateTypeTerminate tag:nil clientType:targType];
        });
        [self terminateVideo];
    }
}

-(void)rejectButtonTouched:(id)sender
{
    if(communicateMediaType == OrayTalkCommunicateMediaTypeAudio)
    {
        [GlobalResourceManager stopCallInAudio];
        [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter sendMediaCommunicateToUser:_targetUnitId mediaType:OrayTalkCommunicateMediaTypeAudio communicateType:OrayTalkCommunicateTypeReject tag:nil clientType:clientTypeForCurrent];
        
        [self dismissViewControllerAnimated:YES completion:^{
            [queue cancelAllOperations];
            [OrayTalkLoginUtility.sharedInstance.resourceCenter.chatViewController clearMediaCommunicateChatViewController:_targetUnitId];
        }];
        return;
    }
    
    if(communicateMediaType == OrayTalkCommunicateMediaTypeVideo)
    {
        [GlobalResourceManager stopCallInAudio];
        [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter sendMediaCommunicateToUser:_targetUnitId mediaType:OrayTalkCommunicateMediaTypeVideo communicateType:OrayTalkCommunicateTypeReject tag:nil clientType:clientTypeForCurrent];
        
        MultimediaManager.multimediaManager.outputVideoToGuest = NO;
        MultimediaManager.multimediaManager.outputVideoOnLocal = NO;
        [self dismissViewControllerAnimated:YES completion:^{
            [queue cancelAllOperations];
            [OrayTalkLoginUtility.sharedInstance.resourceCenter.chatViewController clearMediaCommunicateChatViewController:_targetUnitId];
        }];
        return;
    }
}


-(id)initWithTargetUnit:(NSString *)targetUnitId
{
    if(self = [super init])
    {
        _targetUnitId = targetUnitId;
        targetUnit = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:_targetUnitId];
    }
    return self;
}

/*
 #pragma mark - Navigation
 
 // In a storyboard-based application, you will often want to do a little preparation before navigation
 - (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
 // Get the new view controller using [segue destinationViewController].
 // Pass the selected object to the new view controller.
 }
 */

@end
