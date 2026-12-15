//
//  GroupMemberVideoChatSelectionViewController.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 2020/12/13.
//  Copyright © 2020 Ping Zhang. All rights reserved.
//

#import "GroupMemberVideoChatSelectionViewController.h"
#import <OrayTalkGUI/OrayTalkGUI-Swift.h>
@interface GroupMemberVideoChatSelectionViewController()
{
    OrayTalkUserSelectionTableView* selectedTableView;
}
@end
@implementation GroupMemberVideoChatSelectionViewController
-(void)orayTalkViewDidLoad {
    selectedTableView = [[OrayTalkUserSelectionTableView alloc]init];
    [self.view addSubview:selectedTableView];
    
    [selectedTableView mas_makeConstraints:^(MASConstraintMaker* maker) {
        maker.top.bottom.right.left.mas_equalTo(self.view);
    }];
    NSMutableArray* selectedUsers = [[NSMutableArray alloc]initWithArray:self.selectedGroup.memberList];
    [selectedUsers removeObject:OrayTalkLoginUtility.sharedInstance.resourceCenter.currentUserID];
    [selectedTableView initWithSourceUsers:selectedUsers withOrigionSelectedUsers:nil clientCache:OrayTalkLoginUtility.sharedInstance.clientClobalCache];
    UIButton *rightButton = [UIButton buttonWithType:UIButtonTypeCustom];
    rightButton.frame = CGRectMake(0, 0, 45, 21);
    [rightButton addTarget:self action:@selector(confirmButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    [rightButton setBackgroundImage:[UIImage imageNamed:@"confirm_btn_nor"] forState:UIControlStateNormal];
    [rightButton setBackgroundImage:[UIImage imageNamed:@"confirm_btn_pre"] forState:UIControlStateHighlighted];
    UIBarButtonItem *rightItem = [[UIBarButtonItem alloc] initWithCustomView:rightButton];
    self.navigationItem.rightBarButtonItem = rightItem;
    
}

-(void)confirmButtonTouched:(id)button {
    if(selectedTableView.selectedUsersList.count == 0) {
        [self.view makeToast:@"没有选择用户进行视频" duration:3 position:CSToastPositionCenter];
        return;
    }
    
    if (self.delegate != nil && [self.delegate respondsToSelector:@selector(groupMemebersSeleted:)]) {
        [self.delegate groupMemebersSeleted:selectedTableView.selectedUsersList];
    }
    
    [self.navigationController popViewControllerAnimated:YES]; 
}

-(void)orayTalkViewWillAppear:(BOOL)animated{
    [self.navigationController.navigationBar setBarTintColor:UIColor.whiteColor];
    self.navigationItem.title = @"选择组成员群视频";
}

-(void)orayTalkViewWillDisappear:(BOOL)animated {
    
}
@end
