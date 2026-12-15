//
//  FindFirendViewController.m
//  OrayTalk
//
//  Created by ty on 2019/11/8.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "FindFirendViewController.h"

#import "LeftMenuViewController.h"
#import "UserInformationViewController.h"
#import "ApplyFriendViewController.h"
#import "GroupDetailViewController.h"
#import "ApplyGroupViewController.h"
#import "OrayTalkLoginUtility.h"

@interface FindFirendViewController ()<UITableViewDelegate, UITableViewDataSource>
{
    dispatch_semaphore_t semaphore;
}
@property(nonatomic, strong) UITextField *fieldLabel;
@property(nonatomic, strong) UIView *splitView2;
@property(nonatomic, strong) UITableView *tableView;
@property(nonatomic, copy) NSArray<id<IOrayTalkUnit>>* searchResult;
@end

@implementation FindFirendViewController
-(void)viewWillAppear:(BOOL)animated {
    self.navigationController.navigationBar.titleTextAttributes = @{NSForegroundColorAttributeName :[UIColor whiteColor]};
    [self.navigationController.navigationBar setBarTintColor:RGBCOLOR(0, 181, 251)];
}
-(void)willMoveToParentViewController:(UIViewController *)parent {
    self.navigationController.navigationBar.titleTextAttributes = @{NSForegroundColorAttributeName :[UIColor whiteColor]};
}
- (void)viewDidLoad {
    [super viewDidLoad];
    semaphore = dispatch_semaphore_create(1);
    self.navigationItem.title = @"查找用户或群组";
    
    UIView *splitView = [[UIView alloc]init];
    splitView.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];
    [self.view addSubview:splitView];
    [splitView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.width.mas_equalTo(self.view);
        if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f)
        {
            maker.top.mas_equalTo(self.mas_topLayoutGuideBottom);
        }
        else
        {
            maker.top.mas_equalTo(self.view).mas_offset(65);
        }
        maker.height.mas_equalTo(15);
    }];
    
    _fieldLabel = [[UITextField alloc] init];
    _fieldLabel.returnKeyType = UIReturnKeySearch;//变为搜索按钮
    _fieldLabel.placeholder = @"请输入用户或组编号或名称";
    
    [_fieldLabel addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
    [self.view addSubview:_fieldLabel];
    [_fieldLabel mas_makeConstraints:^(MASConstraintMaker* maker){
            maker.top.mas_equalTo(splitView.mas_bottom);
            maker.left.mas_equalTo(self.view).offset(15);
            maker.right.mas_equalTo(self.view).offset(-15);
            maker.height.mas_equalTo(50);
    }];
    
    _splitView2 = [[UIView alloc]init];
    _splitView2.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];
    [self.view addSubview:_splitView2];
    [_splitView2 mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.width.mas_equalTo(self.view);
        maker.top.mas_equalTo(_fieldLabel.mas_bottom);
        maker.height.mas_equalTo(15);
    }];
    
    self.tableView = ({
        UITableView *tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        tableView.tag = 88;
        //tableView.autoresizingMask = UIViewAutoresizingFlexibleTopMargin | UIViewAutoresizingFlexibleBottomMargin | UIViewAutoresizingFlexibleWidth;
        tableView.delegate = self;
        tableView.dataSource = self;
        tableView.opaque = NO;
        //tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        tableView.bounces = YES;
        tableView;
    });
    
    [self.view addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *maker){
        maker.left.right.mas_equalTo(self.view);
        maker.top.mas_equalTo(_splitView2.mas_bottom);
        maker.bottom.mas_equalTo(self.view);
    }];
}

-(NSMutableArray<id<IOrayTalkUnit>>*)searchUserOrGroupByIdOrName:(NSString*)searchCriteria {
    NSMutableArray<id<IOrayTalkUnit>>* result = [NSMutableArray new];
    if (searchCriteria == nil || [searchCriteria isEqualToString:@""]) {
        return result;
    }
    [result addObjectsFromArray:[OrayTalkLoginUtility.sharedInstance.resourceCenter searchUser:searchCriteria]];
    [result addObjectsFromArray:[OrayTalkLoginUtility.sharedInstance.resourceCenter searchGroup:searchCriteria]];;

    return result;
}
- (void) textFieldDidChange:(UITextField *) textField{
    dispatch_semaphore_wait(semaphore, 0.5);
    __block NSString* searchCriteria = textField.text;
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        if (searchCriteria.length > 0) {
            _searchResult = [self searchUserOrGroupByIdOrName:searchCriteria];
        }
        else {
            _searchResult = nil;
        }
        [OrayTalkLoginUtility executeToUpdateUI:^{
            [self.tableView reloadData];
            dispatch_semaphore_signal(semaphore);
        }];
    });
}
- (BOOL)textFieldShouldReturn:(UITextField *)textField
{
    dispatch_semaphore_wait(semaphore, 0.5);
    
    __block NSString *idOrName = self.fieldLabel.text;
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        if (idOrName.length > 0) {
            _searchResult = [self searchUserOrGroupByIdOrName:idOrName];
        }
        else {
            _searchResult = nil;
        }
        [OrayTalkLoginUtility executeToUpdateUI:^{
            [self.tableView reloadData];
            [self.fieldLabel resignFirstResponder];
            dispatch_semaphore_signal(semaphore);
        }];

    });
        
    return YES;
}

#pragma mark UITableView Datasource

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 54;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

-(void)determineShowNoData {
    if (self.searchResult && self.searchResult.count > 0) {
        self.tableView.backgroundView = nil;
        self.tableView.separatorStyle = UITableViewCellSeparatorStyleSingleLine;
    }else {
        self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        if (self.searchResult == nil) {
            self.tableView.backgroundView = nil;
        }
        else {
            UIView* containerView = [[UIView alloc]init];
            self.tableView.backgroundView = containerView;
            UILabel* messageLabel = [[UILabel alloc]init];
            messageLabel.text = @"查询无数据";
            messageLabel.font = [UIFont systemFontOfSize:15];
            messageLabel.textColor = UIColor.grayColor;
            messageLabel.textAlignment = NSTextAlignmentCenter;
            [containerView addSubview:messageLabel];
            [messageLabel mas_makeConstraints:^(MASConstraintMaker* maker) {
                maker.left.right.mas_equalTo(containerView);
                maker.top.mas_equalTo(containerView.mas_top).mas_offset(10);
                maker.height.mas_equalTo(15);
            }];
        }
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)sectionIndex
{
    [self determineShowNoData];
    return self.searchResult ? self.searchResult.count : 0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *cellIdentifier = @"cell";
    UIFriendTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
       
    if (cell == nil) {
        cell = [[UIFriendTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIdentifier];
    }
    
    [cell setDataModel:self.searchResult[indexPath.row]];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}

#pragma mark UITableView Delegate
-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    id<IOrayTalkUnit> unit = self.searchResult[indexPath.row];
    if(unit.isUser) {
        bool isFriend =[OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser isFriend4UserId:unit.ID];
        if(unit.ID == OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID)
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
            vc.selectedUser = (id<IOrayTalkUser>)unit;
            vc.lastPageIsChatPage = NO;
            //vc.parentTitleTextDic =
            [self.navigationController pushViewController:vc animated:YES];

        }
        else
        {
            ApplyFriendViewController *vc = [[ApplyFriendViewController alloc] init];
            vc.selectedUser = (id<IOrayTalkUser>)unit;
            [self.navigationController pushViewController:vc animated:YES];
        }
    }
    else {
        id<IOrayTalkGroup> group = (id<IOrayTalkGroup>)unit;
        if([group.memberList containsObject:OrayTalkLoginUtility.sharedInstance.resourceCenter.currentUserID]) {
            GroupDetailViewController* groupInfoVC = [[GroupDetailViewController alloc]init];
            groupInfoVC.groupModel = group;
            [self.navigationController pushViewController:groupInfoVC animated:YES];
        }
        else {
            ApplyGroupViewController* applyGroupVC = [[ApplyGroupViewController alloc]init];
            applyGroupVC.group = group;
            [self.navigationController pushViewController:applyGroupVC animated:YES];
        }
    }
    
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

@interface UIFriendTableViewCell()
{
    UIImageView* settingImageView;
    UILabel* titleLabel;
    UILabel* contentLabel;
}
@end
@implementation UIFriendTableViewCell
-(id)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    if(self = [super initWithStyle:style reuseIdentifier:reuseIdentifier])
    {
        settingImageView = [[UIImageView alloc]init];
        settingImageView.layer.cornerRadius = 25;
        settingImageView.layer.masksToBounds = YES;
        titleLabel = [[UILabel alloc]init];
        titleLabel.textAlignment = NSTextAlignmentLeft;
        titleLabel.font = [UIFont systemFontOfSize:15];
        titleLabel.numberOfLines = 0;
        titleLabel.lineBreakMode = NSLineBreakByTruncatingMiddle;
        titleLabel.textColor = [UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0];
        contentLabel = [[UILabel alloc]init];
        contentLabel.textAlignment = NSTextAlignmentLeft;
        contentLabel.font = [UIFont systemFontOfSize:12];
        contentLabel.textColor = [UIColor blackColor];
        
        [self.contentView addSubview: settingImageView];
        [self.contentView addSubview:titleLabel];
        [self.contentView addSubview:contentLabel];
    }
    return self;
}

-(void)setDataModel:(id<IOrayTalkUnit>)unit
{
    [settingImageView mas_remakeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(self.contentView.mas_left).mas_offset(15);
        maker.centerY.mas_equalTo(self.contentView.mas_centerY);
        maker.height.width.mas_equalTo(50);
    }];
    
    [titleLabel mas_remakeConstraints:^(MASConstraintMaker *maker){
        maker.left.mas_equalTo(settingImageView.mas_right).mas_offset(8);
        maker.height.mas_equalTo(30);
        maker.right.mas_equalTo(self.contentView.mas_right).mas_offset(-8);
    }];
    [contentLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(titleLabel.mas_left);
        maker.height.mas_equalTo(15);
        maker.width.mas_equalTo(titleLabel.mas_width);
        maker.top.mas_equalTo(titleLabel.mas_bottom).offset(5);
    }];
    if (unit.isUser) {
        
        NSString *name = unit.name;
        bool isFriend =[OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser isFriend4UserId:unit.ID];
        if(isFriend)
        {
            if(name != unit.displayName)
            {
                name = [NSString stringWithFormat:@"%@ (%@)", unit.displayName, unit.name];
            }
            name = [NSString stringWithFormat:@"%@ [%@]", name, [OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser getFriendCatalogWithFriend:unit.ID]];
        }
        titleLabel.text = name;
        settingImageView.image = [GlobalResourceManager getHeadImageByUnit:unit];
        contentLabel.text = unit.ID;
    }
    else {
        titleLabel.text = unit.name;
        settingImageView.image = [GlobalResourceManager getHeadImageByUnit:unit];
        BOOL isMemeber = [((id<IOrayTalkGroup>)unit).memberList containsObject:OrayTalkLoginUtility.sharedInstance.resourceCenter.currentUserID];
        if(isMemeber) {
            contentLabel.text = [NSString stringWithFormat:@"%@ 讨论组 已是成员", unit.ID];
        }
        else {
            contentLabel.text = [NSString stringWithFormat:@"%@ 讨论组", unit.ID];
        }
        
    }
    
}
@end
