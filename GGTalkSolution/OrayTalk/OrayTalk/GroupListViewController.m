//
//  GroupListViewController.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 18/11/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "GroupListViewController.h"
#import "UIButton(Badge).h"
#import "AddGroupRequestListViewController.h"
#import "CreateModifyGroupViewController.h"
@interface GroupListViewController ()
{
    GroupListBox* _groupListBox;
    UIButton* newJoinGroupButton;
    UIBarButtonItem*rightItem;
    
    BOOL firstLoad;
}
@end

@implementation GroupListViewController
@synthesize groupListBox = _groupListBox;
-(id)init{
    if (self = [super init]) {
        _groupListBox = [[GroupListBox alloc]initByCurrentUser:OrayTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache.currentUser  withFilter:nil];
    }
    return self;
}
-(void)orayTalkViewDidLoad
{
    [super orayTalkViewDidLoad];
    firstLoad = YES;
    
    UIButton* newJoinGroupView = [UIButton buttonWithType:UIButtonTypeCustom];
    [newJoinGroupView addTarget:self action:@selector(newJoinGroupButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:newJoinGroupView];
    [newJoinGroupView mas_makeConstraints:^(MASConstraintMaker* maker){
        if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f)
        {
            maker.top.mas_equalTo(self.mas_topLayoutGuideBottom);
        }
        else
        {
            maker.top.mas_equalTo(self.view).offset(65);
        }
        maker.left.right.mas_equalTo(self.view);
        maker.height.mas_equalTo(50);
    }];
    
    UILabel* newJoinTitle = [[UILabel alloc]init];
    [newJoinGroupView addSubview:newJoinTitle];
    newJoinTitle.text = @"组验证";
    newJoinTitle.font = [UIFont systemFontOfSize:15];
    [newJoinTitle mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(newJoinGroupView.mas_left).mas_offset(10);
        maker.centerY.mas_equalTo(newJoinGroupView.mas_centerY);
        maker.height.mas_equalTo(15);
        maker.width.mas_equalTo(100);
    }];
    
    newJoinGroupButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [newJoinGroupView addSubview:newJoinGroupButton];
    [newJoinGroupButton setBackgroundImage:[UIImage imageNamed:@"rightArrow"] forState:UIControlStateNormal];
    [newJoinGroupButton mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.right.mas_equalTo(newJoinGroupView.mas_right).mas_offset(-10);
        maker.centerY.mas_equalTo(newJoinGroupView.mas_centerY);
        maker.height.mas_equalTo(15);
        maker.width.mas_equalTo(8);
    }];
    
    [newJoinGroupButton addTarget:self action:@selector(newJoinGroupButtonTouched:) forControlEvents:UIControlEventTouchUpInside];

    UIView* splitView = [[UIView alloc]init];
    splitView.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];
    [self.view addSubview:splitView];
    
    [splitView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(newJoinGroupView.mas_bottom);
        maker.left.right.mas_equalTo(self.view);
        maker.height.mas_equalTo(10);
    }];
    
    [self.view addSubview:_groupListBox];
    [_groupListBox mas_makeConstraints:^(MASConstraintMaker* make){
        make.top.equalTo(splitView.mas_bottom);
        make.bottom.equalTo(self.mas_bottomLayoutGuide);
        make.left.equalTo(self.view.mas_left);
        make.right.equalTo(self.view.mas_right);
    }];
    
    
    _groupListBox.separatorInset = UIEdgeInsetsMake(0, 60, 0, 10);
    
    
    UIButton*rightButton = [[UIButton alloc]initWithFrame:CGRectMake(0,0,25,25)];
    [rightButton setImage:[UIImage imageNamed:@"addto_btn_icon"] forState:UIControlStateNormal];
    rightButton.backgroundColor = UIColor.clearColor;
    [rightButton addTarget:self action:@selector(createGroupButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    UIView *containVew = [[UIView alloc] initWithFrame:rightButton.bounds];
    [containVew addSubview:rightButton];
    rightItem = [[UIBarButtonItem alloc]initWithCustomView:containVew];
    [self setNewGroupNotifyCount:OrayTalkLoginUtility.sharedInstance.clientClobalCache.groupApplyCount];
    
}


-(void)createGroupButtonTouched:(id)sender
{
    CreateModifyGroupViewController *vc = [[CreateModifyGroupViewController alloc]init];
    __weak CreateModifyGroupViewController* weakVC = vc;
    vc.doneGroupBlock = ^(id<IOrayTalkGroup> createdGroup){
        
        if(createdGroup)
        {
            createdGroup.createTime = [NSDate date];
            weakVC.groupModel = createdGroup;
            [_groupListBox addGroup:createdGroup];
            //[_groupListBox reloadData];
        }
    };
    [self.navigationController pushViewController:vc animated:YES];
}
-(void)newJoinGroupButtonTouched:(id)sender
{
    [self setNewGroupNotifyCount:0];
    AddGroupRequestListViewController* vc = [[AddGroupRequestListViewController alloc]init];
    [self.navigationController pushViewController:vc animated:YES];

}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
-(void)setNewGroupNotifyCount:(NSUInteger)count
{
    if(count > 0)
    {
        newJoinGroupButton.badgeValue = [NSString stringWithFormat:@"%lu", (unsigned long)count];
        newJoinGroupButton.badgeBGColor = UIColor.redColor;
        newJoinGroupButton.badgeTextColor = UIColor.whiteColor;
        newJoinGroupButton.badgeOriginX = 0;
        
        [newJoinGroupButton setBackgroundImage:nil forState:UIControlStateNormal];
        self.tabBarItem.badgeValue = [NSString stringWithFormat:@"%lu", (unsigned long)count];
    }
    else
    {
        [OrayTalkLoginUtility.sharedInstance.clientClobalCache clearGroupApply];
        newJoinGroupButton.badgeValue = @"";
        [newJoinGroupButton setBackgroundImage:[UIImage imageNamed:@"rightArrow"] forState:UIControlStateNormal];
        self.tabBarItem.badgeValue = nil;
    }
}

-(void)orayTalkViewWillDisappear:(BOOL)animated
{
//    self.tabBarController.navigationItem.rightBarButtonItem = nil;
}

-(void)orayTalkViewWillAppear:(BOOL)animated
{
    [super orayTalkViewWillAppear:animated];
    self.navigationController.navigationBar.topItem.title = @"讨论组";
    self.tabBarController.navigationController.navigationBarHidden = NO;
    self.tabBarController.navigationItem.hidesBackButton=YES;
    self.tabBarController.navigationItem.rightBarButtonItem = rightItem;
    UIColor * color = [UIColor whiteColor];
       //这里我们设置的是颜色，
    NSDictionary * dict = [NSDictionary dictionaryWithObject:color forKey:NSForegroundColorAttributeName];
       //大功告成
    self.navigationController.navigationBar.titleTextAttributes = dict;
    _groupListBox.loadByController = true;
    if (firstLoad) {
        NSArray<id<IOrayTalkGroup>> *groups = [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache getAllGroups];
        for (OrayTalkGroupEntity* group in groups) {
            [_groupListBox addGroup:group];
        }
        firstLoad = NO;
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
