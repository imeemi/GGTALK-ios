//
//  CreateGroupForNewDesignViewController.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/10/15.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "CreateModifyGroupViewController.h"
#import "OrayTalkLoginUtility.h"
#import <OrayTalkGUI/OrayTalkGUI-Swift.h>
@interface CreateModifyGroupViewController ()<OrayTalkUserSelectionTableViewDelegate>
{
    OrayTalkUserSelectionTableView* userListTableView;
    UILabel *statusLabel;
    UIButton* isPrivateButton;
    BOOL isPrvate;
}
@end

@implementation CreateModifyGroupViewController
@synthesize groupModel;
@synthesize doneGroupBlock;
- (void)orayTalkViewDidLoad {
    NSArray<NSString*> *myFriendList = [[NSMutableArray alloc]initWithArray:[OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser getAllFriendList]];
    NSArray<NSString*>* groupMemberList = nil;
    if(groupModel)
    {
        groupMemberList = [[NSMutableArray alloc]initWithArray:groupModel.memberList];
       
    }
    else
    {
        groupMemberList = [[NSMutableArray alloc]init];
    }
    
    UIView* statusView = [[UIView alloc]init];
    [self.view addSubview: statusView];
    
    statusView.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];
    
    statusLabel = [[UILabel alloc]init];
    [statusView addSubview:statusLabel];
    statusLabel.textColor = UIColor.blackColor;
    statusLabel.font = [UIFont systemFontOfSize:14];
    int memberCount = 0;
    if (groupMemberList == nil || groupMemberList.count == 0) {
        
    }
    else {
        memberCount = (int)groupMemberList.count - 1;
    }
    statusLabel.text = [NSString stringWithFormat:@"已选择  (%d人)", memberCount];
    [statusLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(statusView.mas_left).mas_offset(15);
        maker.centerY.mas_equalTo(statusView);
        maker.height.mas_equalTo(14);
    }];
    statusLabel.preferredMaxLayoutWidth = 200;
    
    userListTableView = [[OrayTalkUserSelectionTableView alloc]init];
    [self.view addSubview:userListTableView];
    
    [userListTableView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        maker.top.mas_equalTo(statusView.mas_bottom);
        maker.bottom.mas_equalTo(self.view.mas_bottom);
    }];
    
    

    NSString *title = nil;
    if(self.groupModel)
    {
        title = @"修改讨论组成员";
        [statusView mas_makeConstraints:^(MASConstraintMaker* maker){
            maker.left.right.mas_equalTo(self.view);
            if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f)
            {
                maker.top.mas_equalTo(self.mas_topLayoutGuideBottom);
            }
            else
            {
                maker.top.mas_equalTo(self.view).mas_offset(65);
            }
            maker.height.mas_equalTo(40);
        }];
    }
    else
    {
        title = @"创建讨论组";
        UIView* privateView = [[UIView alloc]init];
        [self.view addSubview: privateView];
        [privateView mas_makeConstraints:^(MASConstraintMaker* maker){
            maker.left.right.mas_equalTo(self.view);
            if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f)
            {
                maker.top.mas_equalTo(self.mas_topLayoutGuideBottom);
            }
            else
            {
                maker.top.mas_equalTo(self.view).mas_offset(65);
            }
            maker.height.mas_equalTo(40);
        }];
        UILabel* privateLabel = [[UILabel alloc]init];
        [privateView addSubview:privateLabel];
        privateLabel.textColor = UIColor.grayColor;
        privateLabel.font = [UIFont systemFontOfSize:14];
        privateLabel.text = @"密聊群：群成员间不可看资料、不可互加好友";
        [privateLabel mas_makeConstraints:^(MASConstraintMaker* maker){
            maker.left.mas_equalTo(privateView.mas_left).mas_offset(15);
            maker.centerY.mas_equalTo(privateView);
            maker.height.mas_equalTo(14);
        }];
        isPrivateButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [isPrivateButton setTitle:@"密" forState:UIControlStateNormal];
        [isPrivateButton setTitleColor:UIColor.redColor forState:UIControlStateNormal];
        [isPrivateButton setImage:[UIImage imageNamed:@"checkbox_nor"] forState:UIControlStateNormal];
        isPrivateButton.imageView.contentMode = UIViewContentModeScaleAspectFit;
        [isPrivateButton addTarget:self action:@selector(isPrivateButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
        [privateView addSubview:isPrivateButton];
        [isPrivateButton mas_makeConstraints:^(MASConstraintMaker* maker){
            maker.right.mas_equalTo(privateView.mas_right);
            maker.width.mas_equalTo(60);
            maker.centerY.mas_equalTo(privateView.mas_centerY);
            maker.height.mas_equalTo(privateLabel.mas_height);
        }];
        
        [statusView mas_makeConstraints:^(MASConstraintMaker* maker){
            maker.left.right.mas_equalTo(self.view);
            maker.top.mas_equalTo(privateView.mas_bottom);
            maker.height.mas_equalTo(40);
        }];
    }

    UIButton *rightButton = [UIButton buttonWithType:UIButtonTypeCustom];
    rightButton.frame = CGRectMake(0, 0, 45, 21);
    [rightButton addTarget:self action:@selector(confirmButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    [rightButton setBackgroundImage:[UIImage imageNamed:@"confirm_btn_nor"] forState:UIControlStateNormal];
    [rightButton setBackgroundImage:[UIImage imageNamed:@"confirm_btn_pre"] forState:UIControlStateHighlighted];
    UIBarButtonItem *rightItem = [[UIBarButtonItem alloc] initWithCustomView:rightButton];
    self.navigationItem.rightBarButtonItem = rightItem;
    self.navigationItem.title = title;
    self.navigationController.navigationBar.titleTextAttributes = @{NSForegroundColorAttributeName :[UIColor blackColor]};
    NSMutableArray* arrayRemoveSelf = [NSMutableArray arrayWithArray:groupMemberList];
    [arrayRemoveSelf removeObject:OrayTalkLoginUtility.sharedInstance.resourceCenter.currentUserID];
    
    [userListTableView initWithSourceUsers:myFriendList withOrigionSelectedUsers:arrayRemoveSelf clientCache:OrayTalkLoginUtility.sharedInstance.clientClobalCache];
    userListTableView.selectionTableViewDelegate = self;
}

-(void)isPrivateButtonTouched:(id)sender
{
    isPrvate = !isPrvate;
    if(isPrvate)
    {
        [isPrivateButton setImage:[UIImage imageNamed:@"checkbox_checked-1"] forState:UIControlStateNormal];
    }
    else
    {
        [isPrivateButton setImage:[UIImage imageNamed:@"checkbox_nor"] forState:UIControlStateNormal];
    }
}


-(void)confirmButtonTouched:(id)sender
{
    if (userListTableView.selectedUsersList.count == 0 || (userListTableView.selectedUsersList.count == 1 && [userListTableView.selectedUsersList[0] isEqualToString:OrayTalkLoginUtility.sharedInstance.resourceCenter.currentUserID])) {
        [super showDetailedMsg:@"创建或修改群至少选择一个用户" title:@"信息"];
        return;
    }
    if(groupModel)
    {
        [super showProcessingView];
        dispatch_async(dispatch_get_global_queue(0, 0), ^{
            NSMutableArray* memberList = [[NSMutableArray alloc]init];
            [memberList addObject:OrayTalkLoginUtility.sharedInstance.resourceCenter.currentUserID];
            [memberList addObjectsFromArray: userListTableView.selectedUsersList];
            [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter changeGroupMembers:groupModel.ID members:memberList];
          
            [super hideProcessingView];
            __block id<IOrayTalkGroup> group = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getGroupByID:groupModel.ID];
            [super showDetailedMsg:@"修改成功" title:@"消息" finished:^{
                
                if(self.doneGroupBlock)
                {
                    self.doneGroupBlock(group);
                }
                [self.navigationController popViewControllerAnimated:YES];
            }];
        });
    }
    else
    {
        NSString* groupId = [NSString stringWithFormat:@"*%@_%d", OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID, arc4random() % 1000];
        NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
        formatter.dateFormat = @"yyyyMMddHHmmss";
        NSString* groupName = [formatter stringFromDate:NSDate.date];
        [super showProcessingView];
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            NSMutableArray* memberList = [[NSMutableArray alloc]init];
            [memberList addObject:OrayTalkLoginUtility.sharedInstance.resourceCenter.currentUserID];
            [memberList addObjectsFromArray: userListTableView.selectedUsersList];
            OrayTalkCreateGroupResult res = [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter createGroup:groupId withName:groupName withAnnounce:@"" withMembers:memberList withIsPrivate:isPrvate];
            [super hideProcessingView];
            
            if(res == OrayTalkCreateGroupResultExisted)
            {
                [super showValidationMSG:@"同ID的组已经存在"];
                
                return;
            }
            
            __block id<IOrayTalkGroup> createdGroup = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getGroupByID:groupId];
            [super showDetailedMsg:@"创建成功" title:@"消息" finished:^{
                if(self.doneGroupBlock)
                {
                    self.doneGroupBlock(createdGroup);
                }
                [self.navigationController popViewControllerAnimated:YES];
            }];
        });
    }
}

-(void)userSelectedWithCount:(NSUInteger)userCount {
    [OrayTalkLoginUtility executeToUpdateUI:^{
        statusLabel.text = [NSString stringWithFormat:@"已选择  (%lu人)", (unsigned long)userCount];
    }];
}
-(void)orayTalkViewWillAppear:(BOOL)animated
{
    self.navigationController.navigationBar.titleTextAttributes = @{NSForegroundColorAttributeName :[UIColor whiteColor]};
    [self.navigationController.navigationBar setBarTintColor:RGBCOLOR(0, 181, 251)];
    
}
-(void)orayTalkViewWillDisappear:(BOOL)animated
{
    [self.navigationController.navigationBar setBarTintColor:RGBCOLOR(0, 181, 251)];
}


@end
