//
//  GroupIDetailViewController.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/10/16.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "GroupDetailViewController.h"
#import "CreateModifyGroupViewController.h"
#import "UpdateData4TextViewController.h"
#import "LeftMenuViewController.h"
#import "UserInformationViewController.h"
#import "ApplyFriendViewController.h"
#import "DissolutionGroupViewController.h"
#import "OrayTalkLoginUtility.h"
@interface GroupDetailViewController ()<UICollectionViewDelegate, UICollectionViewDataSource, UITableViewDelegate, UITableViewDataSource, UserHeadCollectionViewCellDelegate, BaseGlobalCacheDelegate>
{
    UICollectionView* groupMemberCollection;
    NSMutableArray<NSString*>* selectedGroupMembers;
    
    UITableView* groupInfoTableView;
    bool isPrivate;
}
@end

@implementation GroupDetailViewController
@synthesize groupModel;
-(void)friendInfoChanged:(id<IOrayTalkUser>)friend {
    NSUInteger index = [self.groupModel.memberList indexOfObject:friend.ID];
    
    if (index != NSNotFound) {
        [groupMemberCollection reloadItemsAtIndexPaths:@[[NSIndexPath indexPathWithIndex:index]]];
    }
}

-(void)onModifyGroupMemberEvent
{
    CreateModifyGroupViewController* vc = [[CreateModifyGroupViewController alloc]init];
    vc.groupModel = self.groupModel;
    vc.doneGroupBlock = ^(id<IOrayTalkGroup> modifiedGroup){
        if(modifiedGroup)
        {
            self.groupModel = modifiedGroup;
            [selectedGroupMembers removeAllObjects];
            [selectedGroupMembers addObjectsFromArray:self.groupModel.memberList];
            [selectedGroupMembers addObject:@"*increase*"];
            [groupMemberCollection reloadData];
        }
    };
    [self.navigationController pushViewController:vc animated:YES];
}

-(void)onMemberClickEvent:(NSString *)userID
{
    if(isPrivate)
    {
        return;
    }
    bool isFriend =[OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser isFriend4UserId:userID];
     id<IOrayTalkUser> user = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:userID];
    if(userID == OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID)
    {
        LeftMenuViewController* vc = [[LeftMenuViewController alloc]init];
        UITabBarItem* settingTabBar = [[UITabBarItem alloc]initWithTitle:@"设置" image:[[UIImage imageNamed:@"my_btn_nor"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] tag:3];
        [settingTabBar setSelectedImage:[[UIImage imageNamed:@"my_btn_pre"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]];
        vc.tabBarItem = settingTabBar;
        [self.navigationController pushViewController:vc animated:YES];
    }
    else if(isFriend)
    {
        UserInformationViewController* vc = [[UserInformationViewController alloc]init];
        vc.selectedUser = user;
        vc.noOperationButton = NO;
        [self.navigationController pushViewController:vc animated:YES];

    }
    else if (user != nil)
    {
        ApplyFriendViewController *vc = [[ApplyFriendViewController alloc] init];
        vc.selectedUser =user;
        [self.navigationController pushViewController:vc animated:YES];
    }
}

-(void)orayTalkViewWillAppear:(BOOL)animated
{
    
    self.navigationItem.title = groupModel.displayName;
    self.navigationController.navigationBar.titleTextAttributes = @{NSForegroundColorAttributeName :[UIColor whiteColor]};
    [self.navigationController.navigationBar setBarTintColor:RGBCOLOR(0, 181, 251)];
  
}
-(void)viewDidDisappear:(BOOL)animated {
    [NoneChatViewControllerCache removeChildViewController:self];
}
-(void)orayTalkViewWillDisappear:(BOOL)animated
{
     [self.navigationController.navigationBar setBarTintColor:RGBCOLOR(0, 181, 251)];
}

- (void)orayTalkViewDidLoad {
    isPrivate = [OrayTalkLoginUtility.sharedInstance.clientClobalCache doGetGroupByID:groupModel.ID].isPrivate;
    selectedGroupMembers = [[NSMutableArray alloc]initWithArray: groupModel.memberList];
    if([groupModel.creatorId isEqualToString:OrayTalkLoginUtility.sharedInstance.resourceCenter.currentUserID] && !isPrivate) {
        [selectedGroupMembers addObject:@"*increase*"];
    }
    
    UICollectionViewFlowLayout *layout = ({
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        // 每个cell的大小
        layout.itemSize                    = CGSizeMake(48, 69);
        // 横向滚动
        layout.scrollDirection             = UICollectionViewScrollDirectionVertical;
        // cell间的间距
        layout.minimumLineSpacing          = 13;
        layout.minimumInteritemSpacing      = 20;
        layout.sectionInset = UIEdgeInsetsMake(12, 25, 12, 25);
        //CGFloat margin = (ScreenW - 180) * 0.5;
        //layout.sectionInset                = UIEdgeInsetsMake(0, margin, 0, margin);
        
        layout;
    });
    
    groupMemberCollection = ({
        UICollectionView *collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        // 这里千万记得在interface哪里写<UICollectionViewDataSource>！！！
        collectionView.backgroundColor = UIColor.whiteColor;
        collectionView.dataSource        = self;
        [collectionView setShowsHorizontalScrollIndicator:NO];
        [collectionView setShowsVerticalScrollIndicator:YES];
        [self.view addSubview:collectionView];
        collectionView;
    });
    
    [groupMemberCollection registerClass:[UserHeadCollectionViewCell class] forCellWithReuseIdentifier:@"groupDetailCollectionViewIdentifier"];
    [groupMemberCollection mas_makeConstraints:^(MASConstraintMaker* maker){
        if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f)
        {
            maker.top.mas_equalTo(self.mas_topLayoutGuideBottom);
        }
        else
        {
            maker.top.mas_equalTo(self.view);
        }
        maker.left.right.mas_equalTo(self.view);
        maker.bottom.mas_equalTo(self.view).mas_offset(-340);
    }];
    
    UIView* splitView = [[UIView alloc]init];
    [self.view addSubview:splitView];
    splitView.backgroundColor = [UIColor colorWithRed:240/255.0 green:240/255.0 blue:240/255.0 alpha:1.0];
    [splitView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        maker.top.mas_equalTo(groupMemberCollection.mas_bottom);
        maker.height.mas_equalTo(10);
    }];
    
    UIButton* exitGroupButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.view addSubview:exitGroupButton];
    NSString *exitButtonName =@"退出讨论组";
    if([self.groupModel.creatorId isEqualToString:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID])
    {
        exitButtonName = @"解散讨论组";
    }
    [exitGroupButton setTitle:exitButtonName forState:UIControlStateNormal];
    exitGroupButton.titleLabel.font = [UIFont systemFontOfSize:14];
    [exitGroupButton setTitleColor:[UIColor colorWithRed:244/255.0 green:67/255.0 blue:54/255.0 alpha:1.0] forState:UIControlStateNormal];
    [exitGroupButton setImage:[UIImage imageNamed:@"delete_icon"] forState:UIControlStateNormal];
    [exitGroupButton mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        maker.bottom.mas_equalTo(self.view);
        maker.height.mas_equalTo(45);
    }];
    [exitGroupButton addTarget:self action:@selector(exitGropupButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    
    
    UIView* splitView1 = [[UIView alloc]init];
    splitView1.backgroundColor = [UIColor colorWithRed:240/255.0 green:240/255.0 blue:240/255.0 alpha:1.0];
    [self.view addSubview:splitView1];
    [splitView1 mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        maker.bottom.mas_equalTo(exitGroupButton.mas_top);
        maker.height.mas_equalTo(20);
    }];
    
    groupInfoTableView = [[UITableView alloc]init];
    [self.view addSubview:groupInfoTableView];
    groupInfoTableView.dataSource = self;
    groupInfoTableView.delegate = self;
    
    [groupInfoTableView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        maker.top.mas_equalTo(splitView.mas_bottom);
        maker.bottom.mas_equalTo(splitView1.mas_top);
    }];
    
    groupInfoTableView.tableFooterView = [[UIView alloc]init];
    groupInfoTableView.bounces = NO;
//    groupInfoTableView.allowsSelection = NO;
    groupInfoTableView.separatorInset = UIEdgeInsetsZero;

    [groupMemberCollection reloadData];
    [OrayTalkLoginUtility.sharedInstance.clientClobalCache.baseGlobalCacheDelegates addObject:self];
}

-(void)exitGropupButtonTouched:(id)sender
{
   
//    if([self.groupModel.creatorId isEqualToString:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID])
//    {
//
//        //DissolutionGroupViewController *vc = [[DissolutionGroupViewController alloc]initWithPhone:[OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter getUserPhone:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID] groupID:self.groupModel.ID];
//        //[self.navigationController pushViewController:vc animated:YES];
//    }
//    else
    {
        BOOL ownerFlag = [groupModel.creatorId isEqualToString:OrayTalkLoginUtility.sharedInstance.resourceCenter.currentUserID];
        NSString* msg = ownerFlag ? @"你是群主,此操作会解散该群,确定吗?" : @"确定要退出群吗？";
        UIAlertController* alertViewController = [UIAlertController alertControllerWithTitle:@"信息" message:msg preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
            
        }];
        UIAlertAction *okAction = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_HIGH, 0), ^{
                dispatch_async(dispatch_get_main_queue(), ^{
                    self.navigationController.navigationBar.userInteractionEnabled = NO;
                });
                
                
                if (ownerFlag) {
                    [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter deleteGroup:groupModel.ID operatorId:OrayTalkLoginUtility.sharedInstance.resourceCenter.currentUserID];
                    
                }
                else {
                    [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter quitGroup:groupModel.ID];
                }
                NSString* finalMsg = ownerFlag ? @"成功解散群" : @"退群成功";
                [super showDetailedMsg:finalMsg title:@"信息" finished:^{
                    self.navigationController.navigationBar.userInteractionEnabled = YES;
                    [self.navigationController popToRootViewControllerAnimated:YES];
                }];
            });
            
            
        }];
        [alertViewController addAction:cancelAction];
        [alertViewController addAction:okAction];
        [self presentViewController:alertViewController animated:YES completion:nil];
    }
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section
{
    return selectedGroupMembers.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString* groupDetailCollectionViewIdentifier = @"groupDetailCollectionViewIdentifier";
    UserHeadCollectionViewCell* cell = [collectionView dequeueReusableCellWithReuseIdentifier:groupDetailCollectionViewIdentifier forIndexPath:indexPath];
    if(!cell)
    {
        cell = [[UserHeadCollectionViewCell alloc]init];
    }
    
    [cell setUserInfoById:[selectedGroupMembers objectAtIndex:indexPath.row]];
    cell.delegate = self;
    return cell;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return 5;
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 53.f;
}
-(UITableViewCell*)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString* groupInfoTableViewCellIdentifier = @"GroupInfoTableViewCell";
    GroupInfoTableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:groupInfoTableViewCellIdentifier];
    if(!cell)
    {
        cell = [[GroupInfoTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:groupInfoTableViewCellIdentifier];
    }
    [cell layoutWithIndex:indexPath.row groupModel:groupModel isPrivate:isPrivate];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}
/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/
#pragma mark UITableView Delegate
-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(![groupModel.creatorId isEqualToString: OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID])
    {
        return;
    }
    switch (indexPath.row) {
       case 3:
       {
           UpdateData4TextViewController* vc = [[UpdateData4TextViewController alloc]init];
           [vc setNavigationItemTitle:@"修改群名称"];
           [vc setGroupModel:groupModel];
//           [vc setTxtData:groupModel.displayName groupID:groupModel.ID];
           [self.navigationController pushViewController:vc animated:YES];
       }
       break;
       case 4:
       {
           UpdateData4TextViewController* vc = [[UpdateData4TextViewController alloc]init];
           [vc setNavigationItemTitle:@"修改群公告"];
           [vc setGroupModel:groupModel];
           //[vc setTxtData:groupModel.announce == nil || [groupModel.announce isEqualToString:@""] ? @"" : groupModel.announce groupID:groupModel.ID];
           [self.navigationController pushViewController:vc animated:YES];
       }
       break;
       default:
           break;
   }
}

#pragma mark 刷新数据
-(void)groupChanged:(id<IOrayTalkGroup>)group withChangeType:(OrayTalkGroupChangedType)type byOperator:(NSString *)operatorID targetUser:(NSString *)targetUserID
{
    self.groupModel = group;
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
        [groupInfoTableView reloadData];
        self.navigationItem.title = groupModel.displayName;
    }];
    
}
@end


@interface UserHeadCollectionViewCell()
{
    NSString *_userID;
    UILabel* _userNameLabel;
    UIButton* _headImageButton;
}

@end
@implementation UserHeadCollectionViewCell


-(UILabel*)userNameLabel
{
    if(!_userNameLabel)
    {
        _userNameLabel = [[UILabel alloc]init];
        _userNameLabel.textColor = [UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0];
        _userNameLabel.lineBreakMode = NSLineBreakByTruncatingMiddle;
        _userNameLabel.numberOfLines = 0;
        _userNameLabel.font = [UIFont systemFontOfSize:12];
        [self.contentView addSubview:_userNameLabel];
    }
    return _userNameLabel;
}

-(UIButton*)headImageButton
{
    if(!_headImageButton)
    {
        _headImageButton = [UIButton buttonWithType:UIButtonTypeCustom];
        
        [self.contentView addSubview:_headImageButton];
        _headImageButton.layer.cornerRadius = 25;
        _headImageButton.layer.masksToBounds = YES;
        
    }
    return _headImageButton;
}

-(void)setUserInfoById:(NSString*)userId
{
    _userID = userId;
    if([userId isEqualToString:@"*increase*"])
    {
        self.headImageButton.userInteractionEnabled = YES;
        [self.headImageButton setBackgroundImage:[UIImage imageNamed:@"addto_btn"] forState:UIControlStateNormal];
        [self.headImageButton mas_remakeConstraints:^(MASConstraintMaker* maker){
            maker.top.left.right.mas_equalTo(self.contentView);
            maker.height.mas_equalTo(50);
        }];
       self. userNameLabel.hidden = YES;
        [self.headImageButton addTarget:self action:@selector(inviteNewUserTouched:) forControlEvents:UIControlEventTouchUpInside];
    }
    else
    {
       
        self.headImageButton.userInteractionEnabled = YES;
        id<IOrayTalkUser> user = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:userId];
        [self.headImageButton setBackgroundImage:[GlobalResourceManager getHeadImageOnlineByUser:user] forState:UIControlStateNormal];
        [self.headImageButton mas_remakeConstraints:^(MASConstraintMaker* maker){
            maker.top.left.right.mas_equalTo(self.contentView);
            maker.height.mas_equalTo(50);
        }];
        self.userNameLabel.text = user.displayName;
        [self.userNameLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
            maker.top.mas_equalTo(self.headImageButton.mas_bottom).mas_offset(8);
            maker.centerX.mas_equalTo(self.contentView.mas_centerX);
            maker.height.mas_equalTo(12);
        }];
        self.userNameLabel.hidden = NO;
        self.userNameLabel.preferredMaxLayoutWidth = 50;
        [self.headImageButton addTarget:self action:@selector(headImageTouched:) forControlEvents:UIControlEventTouchUpInside];
    }
    
    
}
-(void)inviteNewUserTouched:(id)sender
{
    if(self.delegate && [self.delegate respondsToSelector:@selector(onModifyGroupMemberEvent)])
    {
        [self.delegate onModifyGroupMemberEvent];
    }
}

-(void)headImageTouched:(id)sender
{
    if(self.delegate && [self.delegate respondsToSelector:@selector(onMemberClickEvent:)])
    {
        [self.delegate onMemberClickEvent:_userID];
    }
}

@end


@interface GroupInfoTableViewCell()
{
    UILabel* titleLabel;
    UILabel *valueLabel;
    UIButton* arrowButton;
}
@end
@implementation GroupInfoTableViewCell

-(id)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    if(self = [super initWithStyle:style reuseIdentifier:reuseIdentifier])
    {
        titleLabel = [[UILabel alloc]init];
        titleLabel.textColor = [UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0];
        titleLabel.font = [UIFont systemFontOfSize:14];
        titleLabel.textAlignment = NSTextAlignmentLeft;
        [self.contentView addSubview:titleLabel];
        
        valueLabel = [[UILabel alloc]init];
        valueLabel.textColor = [UIColor colorWithRed:145/255.0 green:146/255.0 blue:152/255.0 alpha:1.0];
        valueLabel.font = [UIFont systemFontOfSize:14];
        valueLabel.textAlignment = NSTextAlignmentRight;
        [self.contentView addSubview:valueLabel];
        
        arrowButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [arrowButton setImage:[UIImage imageNamed:@"point_icon"] forState:UIControlStateNormal];
        [self.contentView addSubview:arrowButton];
    }
    return self;
}

-(void)layoutWithIndex:(NSUInteger)index groupModel:(id<IOrayTalkGroup>)groupModel isPrivate:(bool) isPrivate
{
    //static NSString* groupInfoCellIdentifier = @"groupInfoCellIdentifier";
    switch (index) {
        case 0:
            titleLabel.text = @"群帐号";
            valueLabel.text = groupModel.ID;
            arrowButton.hidden = YES;
            break;
        case 1:
            titleLabel.text = @"群管理";
            valueLabel.text = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:groupModel.creatorId].displayName;
            arrowButton.hidden = YES;
            break;
        case 2:
            titleLabel.text = @"群类型";
            if(isPrivate)
            {
                valueLabel.text = @"密聊群";
            }
            else
            {
                valueLabel.text = @"普通群";
            }
            arrowButton.hidden = YES;
            break;
        case 3:
            titleLabel.text = @"群名称";
            valueLabel.text = groupModel.displayName;
            if([groupModel.creatorId isEqualToString:OrayTalkLoginUtility.sharedInstance.resourceCenter.currentUserID]) {
                arrowButton.hidden = NO;
            }
            else {
                arrowButton.hidden = YES;
            }
            break;
        case 4:
            titleLabel.text = @"群公告";
            valueLabel.text = groupModel.announce == nil || [groupModel.announce isEqualToString:@""] ? @"无" : groupModel.announce;
            if([groupModel.creatorId isEqualToString:OrayTalkLoginUtility.sharedInstance.resourceCenter.currentUserID]) {
                arrowButton.hidden = NO;
            }
            else {
                arrowButton.hidden = YES;
            }
            break;
        default:
            break;
    }
    [titleLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(self.contentView.mas_left).mas_offset(15);
        maker.centerY.mas_equalTo(self.contentView.mas_centerY);
        maker.width.mas_equalTo(50);
        maker.height.mas_equalTo(14);
    }];
    
    [arrowButton mas_remakeConstraints:^(MASConstraintMaker* maker){
        maker.right.mas_equalTo(self.contentView).mas_offset(-15);
        maker.centerY.mas_equalTo(self.contentView);
        maker.width.height.mas_equalTo(13);
    }];
    
    
    
    
    [valueLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
        maker.right.mas_equalTo(arrowButton).mas_offset(-15);
        maker.centerY.mas_equalTo(self.contentView);
        maker.height.mas_equalTo(14);
    }];
    valueLabel.preferredMaxLayoutWidth = 300;
}

@end
