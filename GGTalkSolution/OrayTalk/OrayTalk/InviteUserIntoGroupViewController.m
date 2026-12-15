//
//  InviteUserIntoGroupViewController.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 2018/10/17.
//  Copyright © 2018 Ping Zhang. All rights reserved.
//

#import "InviteUserIntoGroupViewController.h"
#import "OrayTalkLoginUtility.h"
@interface InviteUserIntoGroupViewController ()<UISearchBarDelegate, UITableViewDataSource, UITableViewDelegate, UserInfoCellForGroupDelegate>
{
    UIView* operationView;
    UIBarButtonItem* addRightItem;
    UIButton *addUserIntoGroupButton;
    NSMutableArray<NSString*>* selectedUserIdList;
    UITableView* tableView;
    BOOL searchMode;
    NSArray<id<IOrayTalkUser>>* searchResult;
}
@end

@implementation InviteUserIntoGroupViewController
@synthesize group;
-(void)orayTalkViewDidLoad
{
    selectedUserIdList = [NSMutableArray new];
}

-(void)initComponents
{
    searchMode = NO;
    operationView = [[UIView alloc]init];
    [self.view addSubview:operationView];
    //operationView.layer.borderWidth = 1;
    //operationView.layer.borderColor = [UIColor colorWithRed:229.0/255 green:229.0/255 blue:229.0/255 alpha:1].CGColor;
    
    [operationView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(self.view);
        maker.right.mas_equalTo(self.view);
        if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f)
        {
            maker.top.mas_equalTo(self.mas_topLayoutGuideBottom);
        }
        else
        {
            maker.top.mas_equalTo(self.view).mas_offset(65);
        }
        maker.height.mas_equalTo(45);
    }];
    
    
    UISearchBar* searchBar = [[UISearchBar alloc]init];
    searchBar.barTintColor = UIColor.whiteColor;
    searchBar.delegate = self;
    [searchBar  setBackgroundImage:[UIImage new]];
    [searchBar  setLeftPlaceholder: @"用户账号或姓名"];
    
    
    [operationView addSubview:searchBar];
    
    [searchBar mas_remakeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(self->operationView.mas_left);
        maker.top.mas_equalTo(self->operationView.mas_top);
        maker.right.mas_equalTo(self->operationView.mas_right);
        maker.bottom.mas_equalTo(self->operationView.mas_bottom);
    }];
    
    tableView = [[UITableView alloc]init];
    [self.view addSubview:tableView];
    tableView.dataSource = self;
    tableView.delegate = self;
    [tableView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(operationView.mas_bottom);
        maker.left.right.bottom.mas_equalTo(self.view);
    }];
    
    
    addUserIntoGroupButton = [[UIButton alloc]initWithFrame:CGRectMake(0, 0, 80, 30)];
    [addUserIntoGroupButton setTitle:@"添加" forState:UIControlStateNormal];
    [addUserIntoGroupButton setTitleColor:[UIColor colorWithRed:84.0/255 green:148.0/255 blue:243.0/255 alpha:1] forState:UIControlStateNormal];
    [addUserIntoGroupButton addTarget:self action:@selector(addUserIntoGroupButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    addRightItem = [[UIBarButtonItem alloc]initWithCustomView:addUserIntoGroupButton];
    
    self.navigationItem.rightBarButtonItem = addRightItem;
    
   
}

-(void)addUserIntoGroupButtonTouched:(id)sender
{
    if(selectedUserIdList.count > 0)
    {
        NSMutableArray<NSString*>* currentGroupMembers = [[NSMutableArray alloc]initWithArray:self.group.memberList];
        
        if(![currentGroupMembers containsObject:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID])
        {
            [currentGroupMembers addObject:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID];
        }
        
        [currentGroupMembers addObjectsFromArray:selectedUserIdList];
        
        
        [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter changeGroupMembers:self.group.ID members:currentGroupMembers];
        
        [super showDetailedMsg:@"添加完成" title:@"成功" finished:^(){
            [self.navigationController popViewControllerAnimated:YES];
        }];
        
    }
}
/*
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section
{
    return selectedUserIdList.count;
}*/
-(void)cellToCheckedStatusChanged:(NSString*)userId status:(BOOL)itemCheckStatus
{
    if(itemCheckStatus) [selectedUserIdList addObject:userId];
    else [selectedUserIdList removeObject:userId];
}
-(UITableViewCell*)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    
    static NSString *identifier = @"userListTableViewCellForGroupInvite";
    UserInfoCellForGroup* cell = [UserInfoCellForGroup dequeueFromTableView:tableView identifier:identifier];
    cell.delegate  = self;
    cell.showCheckBox = YES;
    
    if(searchMode)
    {
        id<IOrayTalkUser> user = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:searchResult[indexPath.row].ID];
        if([self.group.memberList containsObject:[searchResult objectAtIndex:indexPath.row].ID])
        {
            [cell setUser:user isSelected:YES];
            [cell disableCheckBox];
        }
        else
        {
            BOOL isSelected = [selectedUserIdList containsObject:[searchResult objectAtIndex:indexPath.row].ID];
            [cell setUser:user isSelected:isSelected];
            [cell enableCheckBox];
        }
            
    }
    else
    {
        NSString* userId = [OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.getAllFriendList objectAtIndex:indexPath.row];
        id<IOrayTalkUser> user = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:userId];
        if([self.group.memberList containsObject:[OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.getAllFriendList objectAtIndex:indexPath.row]])
        {
            [cell setUser:user isSelected:YES];
            [cell disableCheckBox];
        }
        else
        {
            BOOL isSelected = [selectedUserIdList containsObject:[OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.getAllFriendList objectAtIndex:indexPath.row]];

            [cell setUser:user isSelected:isSelected];
            [cell enableCheckBox];
        }
    }
    
    
    return cell;
}
-(void)friendInfoChanged:(OrayTalkUserEntity *)user
{
    [OrayTalkLoginUtility executeToUpdateUI:^{
        NSUInteger rowIndex = [OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.getAllFriendList indexOfObject:user.ID];
        if(rowIndex != NSNotFound)
        {
            NSIndexPath *indexPath=[NSIndexPath indexPathForRow:rowIndex inSection:0];
            [tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationNone];
        }
    }];
}

-(void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText
{
    if(![searchText isEqualToString:@""])
    {
        searchResult = [OrayTalkLoginUtility.sharedInstance.resourceCenter searchUser:searchText];
        NSArray<NSString*>* allFriends = OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.getAllFriendList;
        
        
        NSPredicate* predicate = [NSPredicate predicateWithFormat:@"%K in %@",IOrayTalkUnitConstants.FIELD_NAME_ID, allFriends];
        searchResult = [searchResult filteredArrayUsingPredicate:predicate];
        
        searchMode = YES;
       
    }
    else
    {
        searchMode = NO;
        
    }
    [tableView reloadData];
    
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 60;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if(!searchMode)
        return OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.getAllFriendList.count;
    else
        return searchResult.count;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}


-(void)orayTalkViewWillAppear:(BOOL)animated
{
    self.navigationItem.title = @"邀请新成员";
}

-(void)orayTalkViewWillDisappear:(BOOL)animated
{
    [NoneChatViewControllerCache removeChildViewController:self];
}
@end
