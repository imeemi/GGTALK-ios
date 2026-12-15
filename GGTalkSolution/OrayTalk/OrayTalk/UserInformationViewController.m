//
//  UserInformationViewController.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/10/15.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "UserInformationViewController.h"
#import "MediaCommunicationChatViewController.h"
#import "UpdateData4TextViewController.h"
#import "ChooseGroupTableViewController.h"
#import "AddFriendRequestViewController.h"

#import <Toast/Toast.h>

@interface UserInformationViewController ()<UIGestureRecognizerDelegate, BaseGlobalCacheDelegate, NoneChatViewControllerDelegate>
@property(nonatomic)BOOL isMe;
@property(nonatomic, strong) UILabel* remarkContentLabel;
@property(nonatomic, strong) UILabel* groupContentLabel;
@property(nonatomic, strong) UILabel* displayNameLabel;
@property(nonatomic, strong)UIButton* deleteFriendButton;
@property(nonatomic, strong)UIImageView* groupArrowImg;
@property(nonatomic, strong)UIImageView* remarkArrowImg;
@property(nonatomic, strong)UILabel* nameLabel;
@property(nonatomic, strong)UILabel* signatureLable;
@property(nonatomic)BOOL userIsFriend;
@end

@implementation UserInformationViewController
@synthesize remarkContentLabel;
@synthesize groupContentLabel;
@synthesize displayNameLabel;
@synthesize lastPageIsChatPage;
@synthesize noOperationButton;
@synthesize deleteFriendButton;
@synthesize parentTitleTextDic;
@synthesize groupArrowImg;
@synthesize nameLabel;
@synthesize remarkArrowImg;
@synthesize signatureLable;
-(void)orayTalkViewDidLoad
{
    
    self.isMe = [self.selectedUser.ID isEqualToString:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID];
    self.userIsFriend = [OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser isFriend:self.selectedUser.ID];
    self.view.backgroundColor = [UIColor colorWithRed:247/255.f green:247/255.f blue:247/255.f alpha:1.f];
    UIView *headView = [[UIView alloc]init];
    headView.backgroundColor = UIColor.whiteColor;
    [self.view addSubview:headView];
    [headView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f)
        {
            maker.top.mas_equalTo(self.mas_topLayoutGuideBottom).mas_offset(10);
        }
        else
        {
            maker.top.mas_equalTo(self.view).mas_offset(75);
        }
        maker.height.mas_equalTo(120);
    }];
    
    UIImageView* userHeaderImage = [[UIImageView alloc]init];
    [headView addSubview:userHeaderImage];
    userHeaderImage.image = [GlobalResourceManager getHeadImageOnlineByUser:self.selectedUser];
    [userHeaderImage mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(headView.mas_left).mas_offset(15);
        maker.centerY.mas_equalTo(headView.mas_centerY);
        maker.height.width.mas_equalTo(80);
    }];
    userHeaderImage.layer.cornerRadius = 40;
    userHeaderImage.layer.masksToBounds = YES;
    
    displayNameLabel = [[UILabel alloc]init];
    [headView addSubview:displayNameLabel];
    displayNameLabel.text = self.selectedUser.displayName;
    displayNameLabel.numberOfLines = 0;
    displayNameLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    displayNameLabel.font = [UIFont systemFontOfSize:16];
    displayNameLabel.textColor = [UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0];
    [displayNameLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(userHeaderImage.mas_right).mas_offset(16);
        maker.top.mas_equalTo(headView.mas_top).mas_offset(21);
        maker.height.mas_equalTo(16);
    }];
    displayNameLabel.preferredMaxLayoutWidth = 200;
    
    UIImageView* genderFlag = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"male_icon"]];
    [headView addSubview:genderFlag];
    [genderFlag mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(displayNameLabel.mas_right).mas_offset(10);
        maker.top.mas_equalTo(headView.mas_top).mas_equalTo(22);
        maker.height.width.mas_equalTo(16);
    }];
    
    UILabel* accountNumberLable = [[UILabel alloc]init];
    [headView addSubview:accountNumberLable];
    NSString *accountNumberText = [NSString stringWithFormat:@"账号：%@", self.selectedUser.ID];
    accountNumberLable.text = accountNumberText;
    accountNumberLable.textColor = [UIColor colorWithRed:145/255.0 green:146/255.0 blue:152/255.0 alpha:1.0];
    accountNumberLable.font = [UIFont systemFontOfSize:13];
    [accountNumberLable mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(displayNameLabel.mas_left);
        maker.top.mas_equalTo(displayNameLabel.mas_bottom).mas_offset(12);
        maker.height.mas_equalTo(14);
    }];
    accountNumberLable.preferredMaxLayoutWidth = 300;
    
    nameLabel = [[UILabel alloc]init];
    [headView addSubview:nameLabel];
    NSString *nameText = [NSString stringWithFormat:@"名称：%@", self.selectedUser.name];
    nameLabel.numberOfLines = 0;
    nameLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    nameLabel.text = nameText;
    nameLabel.textColor = [UIColor colorWithRed:145/255.0 green:146/255.0 blue:152/255.0 alpha:1.0];
    nameLabel.font = [UIFont systemFontOfSize:13];
    [nameLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(accountNumberLable.mas_left);
        maker.top.mas_equalTo(accountNumberLable.mas_bottom).mas_offset(3);
        maker.height.mas_equalTo(14);
        maker.right.mas_equalTo(headView.mas_right).mas_offset(-15);
    }];
    //nameLabel.preferredMaxLayoutWidth = 300;
    
    signatureLable = [[UILabel alloc]init];
    [headView addSubview:signatureLable];
    NSString *signText = [NSString stringWithFormat:@"签名：%@", self.selectedUser.signature];
    signatureLable.text = signText;
    signatureLable.numberOfLines = 0;
    signatureLable.lineBreakMode = NSLineBreakByTruncatingTail;
    signatureLable.textColor = [UIColor colorWithRed:145/255.0 green:146/255.0 blue:152/255.0 alpha:1.0];
    signatureLable.font = [UIFont systemFontOfSize:13];
    [signatureLable mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(nameLabel.mas_left);
        maker.top.mas_equalTo(nameLabel.mas_bottom).mas_offset(3);
        maker.height.mas_equalTo(14);
        maker.right.mas_equalTo(headView.mas_right).mas_offset(-15);
    }];
    //signatureLable.preferredMaxLayoutWidth = UIScreen.mainScreen.bounds.size.width - 80 - 15 - 16 - 15;
    
    UIView *groupView = [[UIView alloc]init];
    groupView.backgroundColor = UIColor.whiteColor;
    [self.view addSubview:groupView];
    [groupView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        maker.top.mas_equalTo(headView.mas_bottom).mas_offset(10);
        maker.height.mas_equalTo(53);
    }];
    
    UIImageView* groupImage = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"grouping_icon"]];
    [groupView addSubview:groupImage];
    [groupImage mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(groupView).mas_offset(15);
        maker.centerY.mas_equalTo(groupView);
        maker.height.width.mas_equalTo(22);
    }];
    
    
    UILabel* groupLabel = [[UILabel alloc]init];
    [groupView addSubview:groupLabel];
    groupLabel.text = @"分组";
    groupLabel.textColor = [UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0];
    groupLabel.font = [UIFont systemFontOfSize:14];
    [groupLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(groupImage.mas_right).mas_offset(14);
        maker.centerY.mas_equalTo(groupView);
        maker.height.mas_equalTo(14);
        maker.width.mas_equalTo(30);
    }];
    
    groupArrowImg = [[UIImageView alloc]init];
    [groupView addSubview:groupArrowImg];
    groupArrowImg.image = [UIImage imageNamed:@"point_icon"];
    [groupArrowImg mas_remakeConstraints:^(MASConstraintMaker* maker){
        maker.right.mas_equalTo(groupView.mas_right).mas_offset(-15);
        maker.centerY.mas_equalTo(groupView.mas_centerY);
        maker.width.mas_equalTo(16);
        maker.height.mas_equalTo(16);
    }];
    if (!self.userIsFriend) {
        groupArrowImg.hidden = YES;
    }
    
    
    groupContentLabel = [[UILabel alloc]init];
    [groupView addSubview:groupContentLabel];
    if (self.userIsFriend){
        groupContentLabel.text = [OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser getFriendCatalogWithFriend:self.selectedUser.ID];
    }
    else {
        groupContentLabel.text = @"无";
    }
    
    groupContentLabel.textColor = [UIColor colorWithRed:145/255.0 green:146/255.0 blue:152/255.0 alpha:1.0];
    groupContentLabel.font = [UIFont systemFontOfSize:14];
    groupContentLabel.textAlignment = NSTextAlignmentRight;
    [groupContentLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.right.mas_equalTo(groupArrowImg.mas_left).mas_offset(-15);
        maker.centerY.mas_equalTo(groupView);
        maker.height.mas_equalTo(14);
    }];
    
    groupContentLabel.preferredMaxLayoutWidth = 300;
    
    UIView* remarkView = [[UIView alloc]init];
    remarkView.backgroundColor = UIColor.whiteColor;
    [self.view addSubview:remarkView];
    
    [remarkView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(groupView.mas_bottom).mas_offset(1);
        maker.left.right.mas_equalTo(self.view);
        maker.height.mas_equalTo(53);
    }];
    
    if (self.userIsFriend) {
        // 允许用户交互
        groupView.userInteractionEnabled = YES;
        [groupView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(changeGroup:)]];
    }
    
    
    UIImageView* remarkImageView = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"remarks_icon"]];
    [remarkView addSubview:remarkImageView];
    [remarkImageView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(remarkView).mas_offset(15);
        maker.centerY.mas_equalTo(remarkView);
        maker.height.width.mas_equalTo(22);
    }];
    
    UILabel* remarkLabel = [[UILabel alloc]init];
    [remarkView addSubview:remarkLabel];
    remarkLabel.text = @"备注";
    remarkLabel.textColor = [UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0];
    remarkLabel.font = [UIFont systemFontOfSize:14];
    [remarkLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(remarkImageView.mas_right).mas_offset(14);
        maker.centerY.mas_equalTo(remarkView);
        maker.height.mas_equalTo(14);
        maker.width.mas_equalTo(30);
    }];

    remarkArrowImg = [[UIImageView alloc]init];
    [remarkView addSubview:remarkArrowImg];
    remarkArrowImg.image = [UIImage imageNamed:@"point_icon"];
    [remarkArrowImg mas_remakeConstraints:^(MASConstraintMaker* maker){
        maker.right.mas_equalTo(remarkView.mas_right).mas_offset(-15);
        maker.centerY.mas_equalTo(remarkView.mas_centerY);
        maker.width.mas_equalTo(16);
        maker.height.mas_equalTo(16);
    }];
    
    if (!self.userIsFriend) {
        remarkArrowImg.hidden = YES;
    }
    
    remarkContentLabel = [[UILabel alloc]init];
    [remarkView addSubview:remarkContentLabel];
    
    if (self.userIsFriend) {
        remarkContentLabel.text = self.selectedUser.displayName;
    }
    else {
        remarkContentLabel.text = self.selectedUser.name;
    }
    
    
    remarkContentLabel.textColor = [UIColor colorWithRed:145/255.0 green:146/255.0 blue:152/255.0 alpha:1.0];
    remarkContentLabel.font = [UIFont systemFontOfSize:14];
    remarkContentLabel.textAlignment = NSTextAlignmentRight;
    [remarkContentLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.right.mas_equalTo(remarkArrowImg.mas_left).mas_offset(-15);
        maker.centerY.mas_equalTo(remarkView);
        maker.height.mas_equalTo(14);
    }];
    
    if(self.userIsFriend) {
        // 允许用户交互
        remarkView.userInteractionEnabled = YES;
        [remarkView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(changeRemark:)]];
        
    }
    
    remarkContentLabel.preferredMaxLayoutWidth = 300;

    UIView* orgnizationView = [[UIView alloc]init];
    orgnizationView.backgroundColor = UIColor.whiteColor;
    [self.view addSubview:orgnizationView];
    
    [orgnizationView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(remarkView.mas_bottom).mas_offset(1);
        maker.left.right.mas_equalTo(self.view);
        maker.height.mas_equalTo(53);
    }];
    
    UIImageView* orgnizationImage = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"structure_icon_nor"]];
    [orgnizationView addSubview:orgnizationImage];
    [orgnizationImage mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(orgnizationView).mas_offset(15);
        maker.centerY.mas_equalTo(orgnizationView);
        maker.height.width.mas_equalTo(22);
    }];
    
    UILabel* orgnizationLabel = [[UILabel alloc]init];
    [orgnizationView addSubview:orgnizationLabel];
    orgnizationLabel.text = @"部门";
    orgnizationLabel.textColor = [UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0];
    orgnizationLabel.font = [UIFont systemFontOfSize:14];
    [orgnizationLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(orgnizationImage.mas_right).mas_offset(14);
        maker.centerY.mas_equalTo(orgnizationView);
        maker.height.mas_equalTo(14);
        maker.width.mas_equalTo(60);
    }];
    UIImageView* orgnizationArrowImg = [[UIImageView alloc]init];
    [orgnizationView addSubview:orgnizationArrowImg];
    orgnizationArrowImg.image = [UIImage imageNamed:@"point_icon"];
    [orgnizationArrowImg mas_remakeConstraints:^(MASConstraintMaker* maker){
        maker.right.mas_equalTo(orgnizationView.mas_right).mas_offset(-15);
        maker.centerY.mas_equalTo(orgnizationView.mas_centerY);
        maker.width.mas_equalTo(16);
        maker.height.mas_equalTo(16);
    }];
    orgnizationArrowImg.hidden = YES;
    
    UILabel *orgnizationContentLabel = [[UILabel alloc]init];
    [orgnizationView addSubview:orgnizationContentLabel];
    
    orgnizationContentLabel.text = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUnitByID:self.selectedUser.orgId].name;
    orgnizationContentLabel.textColor = [UIColor colorWithRed:145/255.0 green:146/255.0 blue:152/255.0 alpha:1.0];
    orgnizationContentLabel.font = [UIFont systemFontOfSize:14];
    orgnizationContentLabel.textAlignment = NSTextAlignmentRight;
    [orgnizationContentLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.right.mas_equalTo(orgnizationArrowImg.mas_left).mas_offset(-15);
        maker.centerY.mas_equalTo(orgnizationView);
        maker.height.mas_equalTo(14);
    }];
    // 允许用户交互
    orgnizationContentLabel.userInteractionEnabled = NO;
    
    if(_isMe) return;
    if(noOperationButton) return;
    UIButton* sendMessageButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.view addSubview:sendMessageButton];
    
    sendMessageButton.backgroundColor = UIColor.whiteColor;
    
    [sendMessageButton setTitleColor:[UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0] forState:UIControlStateNormal];
    [sendMessageButton setTitle:@"发送消息" forState:UIControlStateNormal];
    sendMessageButton.titleLabel.font = [UIFont systemFontOfSize:14];
    [sendMessageButton setImage:[UIImage imageNamed:@"send_icon"] forState:UIControlStateNormal];
    [sendMessageButton mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        maker.top.mas_equalTo(orgnizationView.mas_bottom).mas_offset(10);
        maker.height.mas_equalTo(45);
    }];
    [sendMessageButton addTarget:self action:@selector(sendMessageButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    
    UIButton* videoCallButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.view addSubview:videoCallButton];
    
    videoCallButton.backgroundColor = UIColor.whiteColor;
    
    [videoCallButton setTitleColor:[UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0] forState:UIControlStateNormal];
    [videoCallButton setTitle:@"视频聊天" forState:UIControlStateNormal];
    videoCallButton.titleLabel.font = [UIFont systemFontOfSize:14];
    [videoCallButton setImage:[UIImage imageNamed:@"video_icon"] forState:UIControlStateNormal];
    [videoCallButton mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        maker.top.mas_equalTo(sendMessageButton.mas_bottom).mas_offset(10);
        maker.height.mas_equalTo(45);
    }];
    [videoCallButton addTarget:self action:@selector(videoCallButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    
    deleteFriendButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.view addSubview:deleteFriendButton];
    
    deleteFriendButton.backgroundColor = UIColor.whiteColor;
    
    if(self.userIsFriend)
    {
        [deleteFriendButton setTitle:@"删除好友" forState:UIControlStateNormal];
        [deleteFriendButton setImage:[UIImage imageNamed:@"delete_icon"] forState:UIControlStateNormal];
        [deleteFriendButton setTitleColor:[UIColor colorWithRed:247/255.0 green:123/255.0 blue:118/255.0 alpha:1.0] forState:UIControlStateNormal];
    }
    else
    {
        [deleteFriendButton setTitle:@"添加好友" forState:UIControlStateNormal];
        [deleteFriendButton setImage:[UIImage imageNamed:@"add_friend"] forState:UIControlStateNormal];
        [deleteFriendButton setTitleColor:[UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0] forState:UIControlStateNormal];
    }
    
    deleteFriendButton.titleLabel.font = [UIFont systemFontOfSize:14];
    
    [deleteFriendButton mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        maker.top.mas_equalTo(videoCallButton.mas_bottom).mas_offset(10);
        maker.height.mas_equalTo(45);
    }];
    [deleteFriendButton addTarget:self action:@selector(deleteFriendButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    [OrayTalkLoginUtility.sharedInstance.clientClobalCache.baseGlobalCacheDelegates addObject:self];
}

#pragma mark 点击事件
-(void)changeGroup:(UITapGestureRecognizer *)gestureRecognizer
{
    ChooseGroupTableViewController* vc = [[ChooseGroupTableViewController alloc]init];
    [vc setUser: self.selectedUser];
    [self.navigationController pushViewController:vc animated:YES];
}

-(void)changeRemark:(UITapGestureRecognizer *)gestureRecognizer
{
    UpdateData4TextViewController* vc = [[UpdateData4TextViewController alloc]init];
    [vc setNavigationItemTitle:@"修改备注"];
    [vc setSelectedUser:self.selectedUser];
    [self.navigationController pushViewController:vc animated:YES];
}

-(void)removedFromFriendList {
    [OrayTalkLoginUtility executeToUpdateUI:^{
        self.userIsFriend = NO;
        [super showDetailedMsg:[NSString stringWithFormat:@"你已经被%@从好友里面移除", self.selectedUser.name] title:@"信息"];
        groupContentLabel.text = @"无";
        remarkContentLabel.text = self.selectedUser.name;
        remarkArrowImg.hidden = YES;
        groupArrowImg.hidden = YES;
        
        [deleteFriendButton setTitle:@"添加好友" forState:UIControlStateNormal];
        [deleteFriendButton setImage:[UIImage imageNamed:@"add_friend"] forState:UIControlStateNormal];
        [deleteFriendButton setTitleColor:[UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0] forState:UIControlStateNormal];
    }];
}

-(void)handleOnUserBaseInfoChanged:(id<IOrayTalkUser>)user {
    self.selectedUser = user;
    displayNameLabel.text = self.selectedUser.displayName;
    NSString *nameText = [NSString stringWithFormat:@"名称：%@", self.selectedUser.name];
    nameLabel.text = nameText;
    NSString *signText = [NSString stringWithFormat:@"签名：%@", self.selectedUser.signature];
    signatureLable.text = signText;
    
    if (self.userIsFriend) {
        remarkContentLabel.text = self.selectedUser.displayName;
    }
    else {
        remarkContentLabel.text = self.selectedUser.name;
    }
    
}

-(void)deleteFriendButtonTouched:(id)sender
{
    
    if(self.userIsFriend)
    {
        UIAlertController* alert = [UIAlertController alertControllerWithTitle:@"提示" message:@"要删除这个好友么?" preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction* cancleAction = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil];
        UIAlertAction* confirmAction = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:
                                        ^(UIAlertAction* action){
                                            if(OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.userStatus == OrayTalkUserStatusOffline)
                                            {
                                                [self showDetailedMsg:@"当前是离线状态" title:@"消息"
                                                             finished:nil];
                                                return;
                                            }
                                            if([self.selectedUser.ID isEqualToString:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID])
                                            {
                                                [self showDetailedMsg:@"不能移除自己" title:@"消息"
                                                             finished:nil];
                                                return;
                                            }
                                            
                                            [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter removeFriend:self.selectedUser.ID];
                                            
                                            [super showDetailedMsg:@"删除成功" title:@"消息" finished:^{
                                                [self.navigationController popToRootViewControllerAnimated:YES];
                                            }];
                                        }];
        [alert addAction:cancleAction];
        [alert addAction:confirmAction];
        [self presentViewController:alert animated:YES completion:nil];
    }
    else
    {
        if(OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.userStatus == OrayTalkUserStatusOffline) {
            [self.view makeToast:@"你已经离线，不能添加好友" duration:3 position:CSToastPositionCenter];
            return;
        }
        AddFriendRequestViewController* vc = [[AddFriendRequestViewController alloc]init];
        vc.targetUser = self.selectedUser;
        [self.navigationController pushViewController:vc animated:YES];
    }
}
-(void)videoCallButtonTouched:(id)sender
{
//    if (!_isMe) {
//        if (self.selectedUser.isUser) {
//
//            if(self.selectedUser.userStatus == OrayTalkUserStatusOffline) {
//                [self.view makeToast:[NSString stringWithFormat:@"%@不在线，不能发送或接收语音", self.selectedUser.name] duration:3 position:CSToastPositionCenter];
//                return;
//            }
//        }
//
//    }
    
    if(OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.userStatus == OrayTalkUserStatusOffline) {
        [self.view makeToast:@"当前还未重新登陆，请检查网络" duration:3 position:CSToastPositionCenter];
        return;
    }
    

    id<IFriendChatForm> controller = [OrayTalkLoginUtility.sharedInstance.resourceCenter.chatViewController getMediaCommunicateChatViewController:self.selectedUser.ID createInd:YES];
    ((UIViewController*)controller).modalPresentationStyle = UIModalPresentationFullScreen;
    controller.ownerVC = self;
    [self presentViewController:(UIViewController*)controller animated:YES completion:nil];
    [((MediaCommunicationChatViewController*)controller)requestVideo];

}

-(void)sendMessageButtonTouched:(id)sender
{
    if(self.lastPageIsChatPage)
    {
        [self.navigationController popViewControllerAnimated:YES];
    }
    else
    {
        [OrayTalkLoginUtility.sharedInstance.resourceCenter.chatViewController focusOnFormWithUnitID:self.selectedUser.ID];   
    }
}
-(void)orayTalkViewWillAppear:(BOOL)animated
{
    self.navigationItem.title = @"用户资料";
    
    self.navigationController.navigationBar.titleTextAttributes = @{NSForegroundColorAttributeName :[UIColor whiteColor]};
    [self.navigationController.navigationBar setBarTintColor:RGBCOLOR(0, 181, 251)];
    
}

-(void)willMoveToParentViewController:(UIViewController *)parent {
    
    self.navigationController.navigationBar.titleTextAttributes = parentTitleTextDic;
}
-(void)orayTalkViewWillDisappear:(BOOL)animated
{
    [self.navigationController.navigationBar setBarTintColor:RGBCOLOR(0, 181, 251)];
}
/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

#pragma mark 实现BaseGlobalCacheDelegate
- (void)unitCommentNameChanged:(id<IOrayTalkUnit>)unit
{
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
        self.remarkContentLabel.text = self.selectedUser.displayName;
        self.displayNameLabel.text = self.selectedUser.displayName;
    }];
}

- (void)moveFriendCatalog:(NSString *)friendID from:(NSString *)oldCatalog to:(NSString *)newCatalog
{
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
        groupContentLabel.text = newCatalog;
    }];
}


-(void)viewDidDisappear:(BOOL)animated {
    [NoneChatViewControllerCache removeChildViewController:self];
}
@end
