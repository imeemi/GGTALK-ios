//
//  UpdateSignNameViewController.m
//  OrayTalk
//
//  Created by ty on 2019/10/30.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "UpdateSignNameViewController.h"

@interface UpdateSignNameViewController ()
{
    UITextView* signNameTextField;
}
@end

@implementation UpdateSignNameViewController

-(void)orayTalkViewDidLoad
{
    
}

-(void)initComponents
{
    signNameTextField = [[UITextView alloc]init];
    signNameTextField.layer.borderColor = [[UIColor grayColor]CGColor];
    signNameTextField.layer.cornerRadius = 4;
    signNameTextField.layer.borderWidth = 0.5;
    signNameTextField.textContainerInset = UIEdgeInsetsZero;
    [self.view addSubview:signNameTextField];
    [signNameTextField mas_makeConstraints:^(MASConstraintMaker* maker){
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
    signNameTextField.scrollEnabled = NO;
    signNameTextField.text = OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.signature;
    signNameTextField.font = [UIFont systemFontOfSize:16];
    
    self.navigationItem.title = @"更改签名";
    [self.navigationController.navigationBar setBarTintColor:RGBCOLOR(0, 181, 251)];
    UIColor * color = [UIColor whiteColor];
    //这里我们设置的是颜色，
    NSDictionary * dict = [NSDictionary dictionaryWithObject:color forKey:NSForegroundColorAttributeName];
    //大功告成
    self.navigationController.navigationBar.titleTextAttributes = dict;
    
    UIButton*rightButton = [[UIButton alloc]initWithFrame:CGRectMake(0,0,30,30)];
    [rightButton setTitle:@"确认" forState:UIControlStateNormal];
    [rightButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [rightButton addTarget:self action:@selector(confirm:) forControlEvents:UIControlEventTouchUpInside];
    rightButton.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    UIBarButtonItem* rightItem = [[UIBarButtonItem alloc]initWithCustomView:rightButton];
         
    self.navigationItem.rightBarButtonItem= rightItem;
}
-(void)confirm:(id)sender
{
     OrayTalkUserEntity* mine = OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser;
    [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter changeMyBaseInfo:mine.name signature:signNameTextField.text depart:mine.orgId];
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
