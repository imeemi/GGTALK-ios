//
//  AddFriendRequestViewController.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/9/22.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "AddFriendRequestViewController.h"
#import "ChooseGroupTableViewController.h"
#import <Toast/Toast.h>
@interface AddFriendRequestViewController ()
{
    UITextField* commentText;
    UIButton* catalogButton;
}
@end

@implementation AddFriendRequestViewController
@synthesize targetUser;

-(void)willMoveToParentViewController:(UIViewController *)parent {
    UIColor * color = [UIColor grayColor];
    
    NSDictionary * dict = [NSDictionary dictionaryWithObject:color forKey:NSForegroundColorAttributeName];
    self.navigationController.navigationBar.titleTextAttributes = dict;
}
-(void)orayTalkViewDidLoad
{
    UIColor * color = [UIColor whiteColor];
    
    NSDictionary * dict = [NSDictionary dictionaryWithObject:color forKey:NSForegroundColorAttributeName];
    self.navigationController.navigationBar.titleTextAttributes = dict;
    self.title = @"验证申请";
    UIButton*rightButton = [[UIButton alloc]initWithFrame:CGRectMake(0,0,50,30)];
    [rightButton setTitle:@"确认" forState:UIControlStateNormal];
    [rightButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    [rightButton addTarget:self action:@selector(rightBarButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    
    UIBarButtonItem* rightItem = [[UIBarButtonItem alloc]initWithCustomView:rightButton];
    
    self.navigationItem.rightBarButtonItem= rightItem;
    
    
    UIView* targetView = [[UIView alloc]init];
    [self.view addSubview:targetView];
    [targetView mas_makeConstraints:^(MASConstraintMaker* maker){
        if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f)
        {
            maker.top.mas_equalTo(self.mas_topLayoutGuideBottom);
        }
        else
        {
            maker.top.mas_equalTo(self.view);
        }
        maker.left.right.mas_equalTo(self.view);
        maker.height.mas_equalTo(70);
    }];
    
    UIImageView *headerImage = [[UIImageView alloc]initWithImage: [GlobalResourceManager getHeadImageByUnit:self.targetUser]];
    headerImage.layer.cornerRadius = 25;
    headerImage.layer.masksToBounds = YES;
    [targetView addSubview:headerImage];
    [headerImage mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(targetView.mas_left).mas_offset(10);
        maker.centerY.mas_equalTo(targetView.mas_centerY);
        maker.height.width.mas_equalTo(50);
    }];
    
    UILabel* nameLabel = [[UILabel alloc]init];
    nameLabel.text = targetUser.name;
    nameLabel.font = [UIFont systemFontOfSize:18];
    [targetView addSubview:nameLabel];
    [nameLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(headerImage.mas_right).offset(10);
        maker.centerY.mas_equalTo(targetView.mas_centerY);
        maker.height.mas_equalTo(15);
        maker.right.mas_equalTo(targetView.mas_right);
    }];
    
    UIView* splitView = [[UIView alloc]init];
    splitView.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];;
    
    [self.view addSubview:splitView];
    [splitView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        maker.top.mas_equalTo(targetView.mas_bottom);
        maker.height.mas_equalTo(5);
    }];
    
    UILabel *commentTitleText = [[UILabel alloc]init];
    commentTitleText.text = @"填写验证信息";
    [commentTitleText setTextColor:UIColor.lightGrayColor];
    [self.view addSubview:commentTitleText];
    [commentTitleText mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(splitView.mas_bottom);
        maker.left.right.mas_equalTo(self.view);
        maker.height.mas_equalTo(25);
    }];
    
    commentText = [[UITextField alloc]init];
//    commentText.placeholder = @"填写验证信息";
    [self.view addSubview:commentText];
    [commentText mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(commentTitleText.mas_bottom);
        maker.left.right.mas_equalTo(self.view);
        maker.height.mas_equalTo(50);
    }];
    commentText.layer.borderWidth= 2.0;
    commentText.borderStyle = UITextBorderStyleNone;
    commentText.layer.borderColor= [UIColor orangeColor].CGColor;
    commentText.text = [NSString stringWithFormat:@"我是%@", OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.name];
    
    
    UIView* splitView1 = [[UIView alloc]init];
    splitView1.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];;
    
    [self.view addSubview:splitView1];
    [splitView1 mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        maker.top.mas_equalTo(commentText.mas_bottom);
        maker.height.mas_equalTo(5);
    }];

    
    UIView* groupView = [[UIView alloc]init];
    [self.view addSubview:groupView];
    [groupView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(splitView1.mas_bottom);
        maker.left.right.mas_equalTo(self.view);
        maker.height.mas_equalTo(40);
    }];
    
    
    UILabel* groupTitle = [[UILabel alloc]init];
    [groupView addSubview:groupTitle];
    groupTitle.text = @"分组";
    groupTitle.font = [UIFont systemFontOfSize:15];
    [groupTitle mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(groupView.mas_left).mas_offset(10);
        maker.centerY.mas_equalTo(groupView.mas_centerY);
        maker.height.mas_equalTo(15);
        maker.width.mas_equalTo(50);
    }];
    
    catalogButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [catalogButton setTitle:[NSString stringWithFormat:@"%@>", FunctionOptions.defaultFriendCatalog] forState:UIControlStateNormal];
    catalogButton.titleLabel.font = [UIFont systemFontOfSize:15];
    [catalogButton setTitleColor:UIColor.lightGrayColor forState:UIControlStateNormal];
    [groupView addSubview:catalogButton];
    [catalogButton mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.right.mas_equalTo(groupView.mas_right).mas_offset(-10);
        maker.centerY.mas_equalTo(groupView.mas_centerY);
        maker.height.mas_equalTo(15);
        maker.width.mas_equalTo(100);
    }];
    
    [catalogButton addTarget:self action:@selector(catalogButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    
    UIView* splitView2 = [[UIView alloc]init];
    splitView2.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];;
    
    [self.view addSubview:splitView2];
    [splitView2 mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        maker.top.mas_equalTo(groupTitle.mas_bottom).mas_offset(15);
        maker.height.mas_equalTo(self.view.mas_height);
    }];
    
     //[OrayTalkLoginUtility.sharedInstance.clientClobalCache.baseGlobalCacheDelegates addObject:self];
}
-(void)catalogButtonTouched:(id)sender
{
    ChooseGroupTableViewController* vc = [[ChooseGroupTableViewController alloc]init];
    [vc setUser: targetUser];
    [self.navigationController pushViewController:vc animated:YES];
}
-(void)rightBarButtonTouched:(id)sender
{
    if(OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.userStatus == OrayTalkUserStatusOffline || !OrayTalkLoginUtility.sharedInstance.socketEngine.connected) {
        
        [self.view makeToast:@"你已经离线，不能添加好友" duration:3 position:CSToastPositionCenter];
        return;
    }
    [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter requestAddFriendWithAccepterId:targetUser.ID withComment:commentText.text catalogName:FunctionOptions.defaultFriendCatalog];
    [self showDetailedMsg:@"已发送申请给好友" title:@"消息" finished:^{
        [self.navigationController popToRootViewControllerAnimated:YES];
    }];
    
    
}

#pragma mark 实现BaseGlobalCacheDelegate
- (void)moveFriendCatalog:(NSString *)friendID from:(NSString *)oldCatalog to:(NSString *)newCatalog
{
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
        [catalogButton setTitle:[NSString stringWithFormat:@"%@>", newCatalog] forState:UIControlStateNormal];
    }];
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
