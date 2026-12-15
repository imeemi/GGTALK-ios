//
//  ModifyPasswordViewController.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 2018/5/17.
//  Copyright © 2018 Ping Zhang. All rights reserved.
//

#import "ModifyPasswordViewController.h"
#import "OrayTalkLoginUtility.h"
@interface ModifyPasswordViewController ()
{
    UITextField* newPwdTextField;
    UITextField* confirmPwdTextField;
    UITextField* oldPwdTextField;
}
@end

@implementation ModifyPasswordViewController

-(void)orayTalkViewDidLoad
{
    
}

-(void)initComponents
{
    oldPwdTextField = [[UITextField alloc]init];
    oldPwdTextField.placeholder = @"请输入旧密码";
    oldPwdTextField.secureTextEntry = YES;
    oldPwdTextField.borderStyle = UITextBorderStyleRoundedRect;
    [self.view addSubview:oldPwdTextField];
    [oldPwdTextField mas_makeConstraints:^(MASConstraintMaker* maker){
        if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f)
        {
            maker.top.mas_equalTo(self.mas_topLayoutGuideBottom).offset(20);
        }
        else
        {
            maker.top.mas_equalTo(self.view).offset(85);
        }
        maker.left.mas_equalTo(self.view).offset(10);
        maker.right.mas_equalTo(self.view).offset(-10);
        maker.height.mas_equalTo(40);
    }];
    
    newPwdTextField = [[UITextField alloc]init];
    newPwdTextField.placeholder = @"请输入新密码";
    newPwdTextField.secureTextEntry = YES;
    newPwdTextField.borderStyle = UITextBorderStyleRoundedRect;
    [self.view addSubview:newPwdTextField];
    [newPwdTextField mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(oldPwdTextField.mas_bottom).offset(20);
        maker.left.mas_equalTo(self.view).offset(10);
        maker.right.mas_equalTo(self.view).offset(-10);
        maker.height.mas_equalTo(40);
    }];
    
    confirmPwdTextField = [[UITextField alloc]init];
    confirmPwdTextField.placeholder = @"确认新密码";
    confirmPwdTextField.secureTextEntry = YES;
    confirmPwdTextField.borderStyle = UITextBorderStyleRoundedRect;
    [self.view addSubview:confirmPwdTextField];
    [confirmPwdTextField mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(newPwdTextField.mas_bottom).offset(20);
        maker.left.mas_equalTo(self.view).offset(10);
        maker.right.mas_equalTo(self.view).offset(-10);
        maker.height.mas_equalTo(40);
    }];
    
    UIButton* modifyConfirm = [UIButton buttonWithType:UIButtonTypeCustom];
    [modifyConfirm setTitle:@"确    认" forState:UIControlStateNormal];
    [modifyConfirm setBackgroundColor:[UIColor colorWithRed:90.0f/255 green:142.0f/255 blue:203.0f/255 alpha:1]];
    modifyConfirm.layer.cornerRadius = 5;
    modifyConfirm.layer.masksToBounds = YES;
    [modifyConfirm setTitleColor:[UIColor greenColor] forState:UIControlStateHighlighted];
    [self.view addSubview:modifyConfirm];
    [modifyConfirm mas_makeConstraints:^(MASConstraintMaker *maker){
        maker.top.mas_equalTo(confirmPwdTextField.mas_bottom).offset(20);
        maker.left.mas_equalTo(self.view).offset(10);
        maker.right.mas_equalTo(self.view).offset(-10);
        maker.height.mas_equalTo(40);
    }];
    
    [modifyConfirm addTarget:self action:@selector(modifyPwdButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
}
-(void)modifyPwdButtonTouched:(id)sender
{
    if([oldPwdTextField.text isEqualToString:@""])
    {
        [self showDetailedMsg:@"请输入旧密码" title:@"警告"];
        return;
    }
    if (![newPwdTextField.text isEqualToString:confirmPwdTextField.text]) {
        [self showDetailedMsg:@"两次密码输入不一致" title:@"警告"];
        return;
    }
    
    //ChangePasswordContract* contract = [[ChangePasswordContract alloc]initWithOldPWD:oldPwdTextField.text.MD5 newPWD:newPwdTextField.text.MD5];
    OrayTalkChangePasswordResult result = [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter changeMyPassword:oldPwdTextField.text.MD5 newPwd:newPwdTextField.text.MD5];
    
    if (result == OrayTalkChangePasswordResultOldPasswordWrong) {
        [self showDetailedMsg:@"旧密码不正确" title:@"错误" ];
        return;
    }
    
    if(result == OrayTalkChangePasswordResultUserNotExist)
    {
        [self showDetailedMsg:@"用户不存在" title:@"错误" ];
        return;
    }
    
    
    [self showDetailedMsg:@"密码修改成功" title:@"信息" finished:^(){
        [self.navigationController popViewControllerAnimated:YES];
    }];
    
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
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
