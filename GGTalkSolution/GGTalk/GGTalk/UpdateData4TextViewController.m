//
//  UpdateData4TextViewController.m

//
//  Created by ty on 2019/10/31.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "UpdateData4TextViewController.h"

@interface UpdateData4TextViewController ()
{
    UITextView* textView;
    NSString *txtData;
    NSString *title;
    id<IOrayGroup> group;
    id<IOrayUser> user;
}

@end

@implementation UpdateData4TextViewController

-(void)setNavigationItemTitle:(NSString *)navigationItemTitle{
    self.navigationItem.title = navigationItemTitle;
    title = navigationItemTitle;
    
}

- (void)setGroupModel:(id<IOrayGroup>)groupModel
{
    group = groupModel;
    if([title isEqualToString:@"修改群名称"])
    {
        txtData = group.displayName;
    }
    else if([title isEqualToString:@"修改群公告"])
    {
        txtData = group.announce == nil || [group.announce isEqualToString:@""] ? @"" : group.announce;
    }
}

- (void)setSelectedUser:(id<IOrayUser>)selectedUser
{
    user = selectedUser;
    txtData = user.displayName;
}

-(void)ggTalkViewDidLoad
{
    
}

- (void)viewDidLayoutSubviews {
    [textView setContentOffset:CGPointZero animated:NO];
}

-(void)initComponents
{
    textView = [[UITextView alloc]init];
    textView.layer.borderColor = [[UIColor grayColor]CGColor];
    textView.layer.cornerRadius = 4;
    textView.layer.borderWidth = 0.5;
    [self.view addSubview:textView];
    [textView mas_makeConstraints:^(MASConstraintMaker* maker){
        if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f)
        {
            maker.top.mas_equalTo(self.mas_topLayoutGuideBottom).offset(20);
        }
        else
        {
            maker.top.mas_equalTo(self.view).offset(85);
        }
        maker.left.mas_equalTo(self.view).offset(15);
        maker.right.mas_equalTo(self.view).offset(-15);
        maker.height.mas_equalTo(100);
    }];
//     self.automaticallyAdjustsScrollViewInsets = NO;
    textView.font = [UIFont systemFontOfSize:16];
    textView.text = txtData;
    
    UIColor * color = [UIColor blackColor];
    //这里我们设置的是颜色，
    NSDictionary * dict = [NSDictionary dictionaryWithObject:color forKey:NSForegroundColorAttributeName];
    //大功告成
    self.navigationController.navigationBar.titleTextAttributes = dict;
    
    UIButton*rightButton = [[UIButton alloc]initWithFrame:CGRectMake(0,0,30,30)];
         [rightButton setTitle:@"确认" forState:UIControlStateNormal];
         [rightButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
         [rightButton addTarget:self action:@selector(confirm:) forControlEvents:UIControlEventTouchUpInside];
         
         UIBarButtonItem* rightItem = [[UIBarButtonItem alloc]initWithCustomView:rightButton];
         
         self.navigationItem.rightBarButtonItem= rightItem;
}
-(void)confirm:(id)sender
{
    if([title isEqualToString:@"修改群名称"])
    {
        [GGTalkLoginUtility.sharedInstance.resourceCenter.clientOutter changeGroupInfo:group.ID withName:textView.text withAnnounce:group.announce];
    }
    else if([title isEqualToString:@"修改群公告"])
    {
        [GGTalkLoginUtility.sharedInstance.resourceCenter.clientOutter changeGroupInfo:group.ID withName:group.displayName withAnnounce:textView.text];
    }
    else if([title isEqualToString:@"修改备注"])
    {
        [GGTalkLoginUtility.sharedInstance.resourceCenter.clientOutter changeUnitCommentName:user.ID commentName:textView.text];
    }
    else if([title isEqualToString:@"新增分组"])
    {
        [GGTalkLoginUtility.sharedInstance.resourceCenter.clientOutter addFriendCatalog:textView.text];
        if(self.updateDataCallback)
        {
            self.updateDataCallback(textView.text);
        }
    }
    UIColor * color = [UIColor whiteColor];
    //这里我们设置的是颜色，
    NSDictionary * dict = [NSDictionary dictionaryWithObject:color forKey:NSForegroundColorAttributeName];
    //大功告成
    self.navigationController.navigationBar.titleTextAttributes = dict;
    [self.navigationController popViewControllerAnimated:YES];
    
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
@end
