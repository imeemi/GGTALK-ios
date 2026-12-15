//
//  UpdateNameViewController.m
//  OrayTalk
//
//  Created by ty on 2019/10/29.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "UpdateNameViewController.h"
#import "OrayTalkLoginUtility.h"
@interface UpdateNameViewController()
{
    UITextView* nameTxtField;
}
@end

@implementation UpdateNameViewController

-(void)orayTalkViewDidLoad
{
    
}
-(void)orayTalkViewWillAppear:(BOOL)animated {
    [self.navigationController.navigationBar setBarTintColor:RGBCOLOR(0, 181, 251)];
    NSDictionary *attributes=[NSDictionary dictionaryWithObjectsAndKeys:UIColor.whiteColor,NSForegroundColorAttributeName,nil];
    self.navigationController.navigationBar.titleTextAttributes = attributes;
}
-(void)initComponents
{
    nameTxtField = [[UITextView alloc]init];
    nameTxtField.layer.borderColor = [[UIColor grayColor]CGColor];
    nameTxtField.layer.cornerRadius = 4;
    nameTxtField.layer.borderWidth = 0.5;
    nameTxtField.textContainerInset = UIEdgeInsetsZero;
    //nameTxtField.textContainer.lineFragmentPadding = 0;
    [self.view addSubview:nameTxtField];
    [nameTxtField mas_makeConstraints:^(MASConstraintMaker* maker){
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
    self.navigationItem.title = @"更改昵称";
    nameTxtField.scrollEnabled = NO;
    nameTxtField.font = [UIFont systemFontOfSize:16];
    nameTxtField.text = OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.name;
    
    
    UIButton*rightButton = [[UIButton alloc]initWithFrame:CGRectMake(0,0,30,30)];
    [rightButton setTitle:@"确认" forState:UIControlStateNormal];
    [rightButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    rightButton.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    [rightButton addTarget:self action:@selector(confirm:) forControlEvents:UIControlEventTouchUpInside];
       
    UIBarButtonItem* rightItem = [[UIBarButtonItem alloc]initWithCustomView:rightButton];
       
    self.navigationItem.rightBarButtonItem= rightItem;
}

-(void)confirm:(id)sender
{
    NSString *name = nameTxtField.text;
    if([name isEqualToString:@""])
    {
        [self showDetailedMsg:@"昵称不能为空" title:@""];
        return;
    }
    if(name.length < 2 || name.length > 15)
    {
        [self showDetailedMsg:@"昵称必须为 2-15 字符" title:@""];
        return;
    }
    OrayTalkUserEntity* mine = OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser;
    [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter changeMyBaseInfo:name signature:mine.signature depart:mine.orgId];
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
