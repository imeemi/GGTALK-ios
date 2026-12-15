//
//  GroupInfoViewController.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 2018/7/4.
//  Copyright © 2018 Ping Zhang. All rights reserved.
//

#import "GroupInfoViewController.h"
#import "OrayTalkLoginUtility.h"
#import "ModifyGroupInfoViewController.h"
#import "InviteUserIntoGroupViewController.h"

@interface GroupInfoViewController ()<UITableViewDelegate, UITableViewDataSource, UserInfoCellForGroupDelegate, NoneChatViewControllerDelegate>
{
    UITableView* tableViewForUserInGroup;
    BOOL deleteStatus;
    UIBarButtonItem* rightItem;
    UIBarButtonItem* deleteRightItem;
    NSMutableArray* selectedUserIdsForDelete;
    UIButton* deleteButton;
}
@end

@implementation GroupInfoViewController
@synthesize currentGroup;
-(void)tableViewReloadDataWithOriginalPosition
{
    CGPoint contentOffset = tableViewForUserInGroup.contentOffset;
    [tableViewForUserInGroup reloadData];
    [tableViewForUserInGroup layoutIfNeeded];
    [tableViewForUserInGroup setContentOffset:contentOffset];
}
-(void)orayTalkViewWillDisappear:(BOOL)animated
{
    if([self isMovingFromParentViewController])
    {
        if(self.delegate && [self.delegate respondsToSelector:@selector(groupInfoViewControllerPopup)])
        {
            [self.delegate groupInfoViewControllerPopup];
        }
    }
}


-(void)orayTalkViewDidLoad
{
   
}

-(void)initComponents
{
    selectedUserIdsForDelete = [[NSMutableArray alloc]init];
    tableViewForUserInGroup = [[UITableView alloc]init];
    [self.view addSubview:tableViewForUserInGroup];
    
    [tableViewForUserInGroup mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(self.view.mas_top);
        maker.left.mas_equalTo(self.view.mas_left);
        maker.right.mas_equalTo(self.view.mas_right);
        maker.bottom.mas_equalTo(self.view.mas_bottom);
    }];
    tableViewForUserInGroup.delegate = self;
    tableViewForUserInGroup.dataSource = self;
    
    [tableViewForUserInGroup reloadData];
    
    deleteStatus = NO;
    
    UIButton *rightButton = [[UIButton alloc]initWithFrame:CGRectMake(0,0,15,15)];
    
    [rightButton setImage:[UIImage imageNamed:@"ellipsis"] forState:UIControlStateNormal];
    
    [rightButton addTarget:self action:@selector(rightBarButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    
    rightItem = [[UIBarButtonItem alloc]initWithCustomView:rightButton];
    self.navigationItem.rightBarButtonItem = rightItem;
    
    deleteButton = [[UIButton alloc]initWithFrame:CGRectMake(0, 0, 80, 30)];
    [deleteButton setTitle:@"删除" forState:UIControlStateNormal];
    [deleteButton setTitleColor:[UIColor colorWithRed:84.0/255 green:148.0/255 blue:243.0/255 alpha:1] forState:UIControlStateNormal];
    [deleteButton addTarget:self action:@selector(deleteMemberButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    deleteRightItem = [[UIBarButtonItem alloc]initWithCustomView:deleteButton];
}

-(void)deleteMemberButtonTouched:(id)sender
{
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        
        if([self->selectedUserIdsForDelete containsObject:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID])
            [self->selectedUserIdsForDelete removeObject:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID];
        NSMutableArray* origalMembers = [[NSMutableArray alloc]initWithArray:self.currentGroup.memberList];
        
        [origalMembers removeObjectsInArray:self->selectedUserIdsForDelete];
        
        [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter changeGroupMembers:self->currentGroup.ID members:origalMembers];
        self->deleteStatus = !self->deleteStatus;
        [selectedUserIdsForDelete removeAllObjects];
        [OrayTalkLoginUtility executeToUpdateUI:^{
            self.navigationItem.rightBarButtonItem = self->rightItem;
            [self->tableViewForUserInGroup reloadData];
        }];
        
    });
    
}

-(void)friendInfoChanged:(OrayTalkUserEntity *)user
{
    [OrayTalkLoginUtility executeToUpdateUI:^{
        NSUInteger rowIndex = [self->currentGroup.memberList indexOfObject:user.ID];
        if(rowIndex != NSNotFound)
        {
            NSIndexPath *indexPath=[NSIndexPath indexPathForRow:rowIndex inSection:0];
            [self->tableViewForUserInGroup reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationNone];
        }
    }];
}


-(void)cellToCheckedStatusChanged:(NSString *)userId status:(BOOL)itemCheckStatus
{
    if(itemCheckStatus)
        [selectedUserIdsForDelete addObject:userId];
    else
        [selectedUserIdsForDelete removeObject:userId];
    
    if (selectedUserIdsForDelete.count > 0) {
        
        [deleteButton setTitle:[NSString stringWithFormat:@"删除(%lu)", (unsigned long)selectedUserIdsForDelete.count] forState:UIControlStateNormal];
    }
    else
    {
        
        [deleteButton setTitle:@"删除" forState:UIControlStateNormal];
    }
}

-(void)rightBarButtonTouched:(id)sender
{
    
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    
    
    UIAlertAction* modifyGroupInfo = [UIAlertAction actionWithTitle:@"修改组信息" style:UIAlertActionStyleDefault handler:^(UIAlertAction* action){
        ModifyGroupInfoViewController* controller = [[ModifyGroupInfoViewController alloc]init];
        controller.group = self.currentGroup;
        
        [self.navigationController pushViewController:controller animated:YES];
    }];
    
    [alert addAction:modifyGroupInfo];
    
    UIAlertAction* inviteNewMember = [UIAlertAction actionWithTitle:@"邀请新成员"
                                                           style:UIAlertActionStyleDefault
                                                         handler:^(UIAlertAction *action) {
                                                             
                                                             InviteUserIntoGroupViewController* inviteController = [[InviteUserIntoGroupViewController alloc]init];
                                                             inviteController.group = self.currentGroup;
                                                             [NoneChatViewControllerCache addChildViewController:inviteController];
                                                             [self.navigationController pushViewController:inviteController animated:YES];
                                                             
                                                         }];
    [alert addAction:inviteNewMember];
    UIAlertAction* deleteMember = [UIAlertAction actionWithTitle:@"删除群成员" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        [self->deleteButton setTitle:@"删除" forState:UIControlStateNormal];
        self->deleteStatus = !self->deleteStatus;
        self.navigationItem.rightBarButtonItem = self->deleteRightItem;
        [self->tableViewForUserInGroup reloadData];
    }];
    [alert addAction:deleteMember];
    
    [self presentViewController:alert animated:YES completion:nil];
}

-(void)orayTalkViewWillAppear:(BOOL)animated
{
    self.title = @"群用户列表";
    
    
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    
    return self.currentGroup.memberList.count;
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return  60;
}
-(UITableViewCell*)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    UserInfoCellForGroup* cell = [UserInfoCellForGroup dequeueFromTableView:tableView identifier:@"userListTableViewCellForGroup"];
    cell.showCheckBox = deleteStatus;
    id<IOrayTalkUser> user = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:self.currentGroup.memberList[indexPath.row]];
    [cell setUser:user isSelected:NO];
    cell.delegate = self;
    return cell;
}
@end
