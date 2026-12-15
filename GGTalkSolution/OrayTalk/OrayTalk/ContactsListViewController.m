//
//  FriendsListViewController.m
//  OrayTalk
//
//  Created by Ping Zhang on 13/06/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "ContactsListViewController.h"
#import <Masonry/Masonry.h>
#import <RATreeView/RATreeView.h>
#import "UIButton(Badge).h"
#import "AddFriendRequestListViewController.h"
#import "FindFirendViewController.h"
@interface ContactsListViewController()<BaseGlobalCacheDelegate>
{
    UnitListBox* _friendListBox;
    UIButton* newFriendButton;
    UIBarButtonItem *rightItem ;
    BOOL firstLoad;
}
@end

@implementation ContactsListViewController
@synthesize friendListBox = _friendListBox;
-(id)init{
    if (self = [super init]) {
        _friendListBox = [[UnitListBox alloc]initByCurrentUser:OrayTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache.currentUser];
    }
    return self;
}

-(void)orayTalkViewWillAppear:(BOOL)animated
{
    [super orayTalkViewWillAppear:animated];
   
    self.navigationController.navigationBar.topItem.title = @"我的好友";
    self.tabBarController.navigationController.navigationBarHidden = NO;
    self.tabBarController.navigationItem.hidesBackButton=YES;
    self.tabBarController.navigationItem.rightBarButtonItem = nil;
    self.tabBarController.navigationItem.rightBarButtonItem = rightItem;
    self.navigationController.navigationBar.titleTextAttributes = nil;
    
    UIColor * color = [UIColor whiteColor];
    
    NSDictionary * dict = [NSDictionary dictionaryWithObject:color forKey:NSForegroundColorAttributeName];
    
    self.navigationController.navigationBar.titleTextAttributes = dict;
    
    
    if (firstLoad) {
        [_friendListBox addUnit:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser];
        
        for (NSString* friendID in [OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser getAllFriendList]) {
            if([friendID isEqualToString:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID])
            {
                continue;
            }
            
            OrayTalkUserEntity* friend = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:friendID];
            
            if(friend)
            {
                [_friendListBox addUnit:friend];
            }
        }
        
        
        [_friendListBox sortAllUnit];
        
        [_friendListBox expandCatalog:_friendListBox.defaultFriendCatalogName];
        firstLoad = NO;
    }
    

}

-(void)orayTalkViewWillDisappear:(BOOL)animated
{
//    self.tabBarController.navigationItem.rightBarButtonItem = nil;
}


-(void)addFriendButtonTouched:(id)sender
{
    FindFirendViewController* vc = [[FindFirendViewController alloc]init];
    [self.navigationController pushViewController:vc animated:YES];
}

-(void)orayTalkViewDidLoad
{
    [super orayTalkViewDidLoad];
    firstLoad = YES;
    
    UIButton*rightButton = [[UIButton alloc]initWithFrame:CGRectMake(0,0,25,25)];
    [rightButton setImage:[UIImage imageNamed:@"search_btn"] forState:UIControlStateNormal];
    rightButton.backgroundColor = UIColor.clearColor;
    [rightButton addTarget:self action:@selector(addFriendButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    UIView *containVew = [[UIView alloc] initWithFrame:rightButton.bounds];
    [containVew addSubview:rightButton];
    rightItem = [[UIBarButtonItem alloc]initWithCustomView:containVew];
    
    UIButton* newFriendView = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.view addSubview:newFriendView];
    [newFriendView mas_makeConstraints:^(MASConstraintMaker* maker){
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
    
    [newFriendView addTarget:self action:@selector(viewNewFriendButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    
    UILabel* newFriendTitle = [[UILabel alloc]init];
    [newFriendView addSubview:newFriendTitle];
    newFriendTitle.text = @"新朋友";
    newFriendTitle.font = [UIFont systemFontOfSize:15];
    [newFriendTitle mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(newFriendView.mas_left).mas_offset(10);
        maker.centerY.mas_equalTo(newFriendView.mas_centerY);
        maker.height.mas_equalTo(15);
        maker.width.mas_equalTo(60);
    }];
    
    newFriendButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [newFriendView addSubview:newFriendButton];
    [newFriendButton setBackgroundImage:[UIImage imageNamed:@"rightArrow"] forState:UIControlStateNormal];
    [newFriendButton mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.right.mas_equalTo(newFriendView.mas_right).mas_offset(-15);
        maker.centerY.mas_equalTo(newFriendView.mas_centerY);
        maker.height.mas_equalTo(15);
        maker.width.mas_equalTo(8);
    }];
    [newFriendButton addTarget:self action:@selector(viewNewFriendButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    
    UIView* splitView = [[UIView alloc]init];
    splitView.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];
    [self.view addSubview:splitView];
    
    [splitView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        maker.top.mas_equalTo(newFriendView.mas_bottom);
        maker.height.mas_equalTo(10);
    }];
    [self.view addSubview:_friendListBox];
    [_friendListBox mas_makeConstraints:^(MASConstraintMaker* make){
        make.top.equalTo(splitView.mas_bottom);
        make.bottom.equalTo(self.mas_bottomLayoutGuide);
        make.left.equalTo(self.view.mas_left);
        make.right.equalTo(self.view.mas_right);
    }];
    

   
    _friendListBox.separatorStyle = RATreeViewCellSeparatorStyleNone;
    [OrayTalkLoginUtility.sharedInstance.clientClobalCache.baseGlobalCacheDelegates addObject:self];
    [self setNewFriendNotifyCount:OrayTalkLoginUtility.sharedInstance.clientClobalCache.friendAddCount];
}

-(void)viewNewFriendButtonTouched:(id)sender
{
    [self setNewFriendNotifyCount:0];
    AddFriendRequestListViewController* vc = [[AddFriendRequestListViewController alloc]init];
    [self.navigationController pushViewController:vc animated:YES];
}

-(void)setNewFriendNotifyCount:(NSUInteger)count
{
    if(count > 0)
    {
        newFriendButton.badgeValue = [NSString stringWithFormat:@"%ld", count];
        newFriendButton.badgeBGColor = UIColor.redColor;
        newFriendButton.badgeTextColor = UIColor.whiteColor;
        newFriendButton.badgeOriginX = 0;
        
        [newFriendButton setBackgroundImage:nil forState:UIControlStateNormal];
        self.tabBarItem.badgeValue = [NSString stringWithFormat:@"%lu", (unsigned long)count];
    }
    else
    {
        [OrayTalkLoginUtility.sharedInstance.clientClobalCache resetFriendAddCount];
        newFriendButton.badgeValue = @"";
        [newFriendButton setBackgroundImage:[UIImage imageNamed:@"rightArrow"] forState:UIControlStateNormal];
        self.tabBarItem.badgeValue = nil;
    }
}


- (void)addFriendCatalog:(NSString *)catalog
{
    [_friendListBox assureCatalog:catalog];
    //[self updateView];
}



- (void)moveFriendCatalog:(NSString *)friendID from:(NSString *)oldCatalog to:(NSString *)newCatalog
{
    [_friendListBox moveFriend:friendID fromCatalog:oldCatalog toCatalog:newCatalog];
}

@end
