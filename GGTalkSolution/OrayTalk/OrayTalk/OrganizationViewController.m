//
//  OranizationViewController.m
//  OrayTalk
//
//  Created by Ping Zhang on 11/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "OrganizationViewController.h"
#import <RATreeView/RATreeView.h>
#import <Masonry/Masonry.h>
#import "FindFirendViewController.h"
@interface OrganizationViewController ()
{
    OrgView* _orgView;
    UIBarButtonItem *rightItem ;
}
@end

@implementation OrganizationViewController
@synthesize orgView = _orgView;
-(id)init
{
    if(self = [super init])
    {
        
        NSArray<IOrayTalkOrgItem>* orgList = (NSArray<IOrayTalkOrgItem>*)[OrayTalkLoginUtility.sharedInstance.clientClobalCache.organizationManager getItems];
        _orgView = [[OrgView alloc]initWithOrgList:orgList currentUser:OrayTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache.currentUser resourceCenter:OrayTalkLoginUtility.sharedInstance.resourceCenter];
    }
    return self;
}

-(void)orayTalkViewDidLoad
{
    [super orayTalkViewDidLoad];
    self.title = @"组织机构";
    
    _orgView.frame = self.view.frame;
    [self.view addSubview:_orgView];
    [_orgView loadUserData];
    //[_orgView finishBatchLoad];
    UIButton*rightButton = [[UIButton alloc]initWithFrame:CGRectMake(0,0,25,25)];
    [rightButton setImage:[UIImage imageNamed:@"search_btn"] forState:UIControlStateNormal];
    rightButton.backgroundColor = UIColor.clearColor;
    [rightButton addTarget:self action:@selector(addFriendButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    UIView *containVew = [[UIView alloc] initWithFrame:rightButton.bounds];
    [containVew addSubview:rightButton];
    rightItem = [[UIBarButtonItem alloc]initWithCustomView:containVew];
}
-(void)addFriendButtonTouched:(id)sender
{
    FindFirendViewController* vc = [[FindFirendViewController alloc]init];
    [self.navigationController pushViewController:vc animated:YES];
}



-(void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear: animated];
    [_orgView mas_makeConstraints:^(MASConstraintMaker *make)
     {
        if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f) {
            make.top.equalTo(self.mas_topLayoutGuide);
            make.bottom.equalTo(self.mas_bottomLayoutGuide);
        }
        else
        {
            make.top.bottom.equalTo(self.view);
            make.bottom.equalTo(self.view);
        }

        make.left.equalTo(self.view.mas_left);
        make.right.equalTo(self.view.mas_right);
     }];    
}


- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
-(void)orayTalkViewWillAppear:(BOOL)animated
{
    [super orayTalkViewWillAppear:animated];
    self.navigationController.navigationBar.topItem.title = @"组织机构";
    self.tabBarController.navigationController.navigationBarHidden = NO;
    self.tabBarController.navigationItem.hidesBackButton=YES;
    self.tabBarController.navigationItem.rightBarButtonItem = nil;
    self.tabBarController.navigationItem.rightBarButtonItem = rightItem;
    UIColor * color = [UIColor whiteColor];
    //这里我们设置的是颜色，
    NSDictionary * dict = [NSDictionary dictionaryWithObject:color forKey:NSForegroundColorAttributeName];
    //大功告成
    self.navigationController.navigationBar.titleTextAttributes = dict;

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
