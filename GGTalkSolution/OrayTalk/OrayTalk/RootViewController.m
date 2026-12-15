//
//  RootViewController.m
//  OrayTalk
//
//  Created by Ping Zhang on 09/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "RootViewController.h"
#import "OrganizationViewController.h"
#import "RecentChatListViewController.h"
#import "OrayTalkBaseViewController.h"
#import "OrayTalkLoginUtility.h"
#import "OrayTalkUITabBarController.h"
#import "ContactsListViewController.h"
#import "GroupListViewController.h"
#import "Event2ListViewBridge.h"
#import "OrayTalkLoginUtility.h"
#import "Event2ChatFormBridge.h"
#import <TalkBase/UserLocalPersistence.h>
#import <OMCSFramework/OMCSFramework.h>
#import "LeftMenuViewController.h"
#import "ForgetPwdViewController.h"
#import "OrayTalkLoginUtility.h"
#import "AppDelegate.h"
@interface RootViewController()<ForgetPwdViewControllerDelegate>
{
    //NSString* _addressRapidEngine;
    uint _portRapidEngine;
    uint _portOMCS;
    UITextField *usernameTextField;
    UITextField *passwordTextField;
    UITextField *serverAddressTextField;
    UIButton    *loginButton;
    UIImageView *backgroudImageView;
    CGRect windowFrame;
    LogonUsersList* _logonUserList;
    UIView *headView;
    UIView *ipView;
    UIView *nameView;
    UIView *pwdView;
    UIButton *registerButton;
    
    UIView *nameView4Register;
    UIView *pwdView4Register;
    UIView *phoneView4Register;
    UIView *codeView4Register;
    UIButton *sendRegisterButton;
    UITextField *usernameTextField4Register;
    UITextField *passwordTextField4Register;
    UITextField *phoneTextField4Register;
    UITextField *codeTextField4Register;
    UILabel *forgetPwdLabe;
    UILabel *loginPageLabe;
    UIView *forgetUnderLine;
    UIView *loginPageunderLine;
    UILabel *codeTitle;
    
    NSTimer *codeTimer;
    NSDate* codeStartDate;
    NSInteger codeTime;
}
@end
@implementation RootViewController


- (void)orayTalkViewDidLoad {
  
    _logonUserList = UserLocalPersistence.logonUserList;
    //_loginUserList = [UserLocalPersistence loadLogonUserList];
    codeTime = 90;
    if(_logonUserList)
    {
        LogonUserInfo* latestLoginUser = [_logonUserList getLatestLogonUser];
        if(latestLoginUser)
        {
            usernameTextField.text = latestLoginUser.userId;
            passwordTextField.text = latestLoginUser.password;
            serverAddressTextField.text = latestLoginUser.serverAddress;
        }
        /*
        if(_addressRapidEngine)
        {
            serverAddressTextField.text = _addressRapidEngine;
        }*/
    }
    if([serverAddressTextField.text isEqualToString:@""])
    {
        serverAddressTextField.text = @"115.29.214.238";
    }
}

-(void)orayTalkViewWillAppear:(BOOL)animated
{
    
}
static const NSString* KeyForPortRapidEngine = @"Port of Rapid Engine";

-(void)initComponents
{
    windowFrame = [[UIScreen mainScreen] bounds];
    
    headView = [[UIView alloc] init];
    [self.view addSubview:headView];
    [headView mas_makeConstraints:^(MASConstraintMaker *maker) {
        maker.left.right.mas_equalTo(self.view);
        if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f)
        {
            maker.top.mas_equalTo(self.mas_topLayoutGuideBottom);
        }
        else
        {
            maker.top.mas_equalTo(self.view);
        }
        maker.height.mas_equalTo(self.view.mas_height).multipliedBy(0.3);
    }];
    
    backgroudImageView = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"image"]];
    [headView addSubview:backgroudImageView];
    [backgroudImageView mas_makeConstraints:^(MASConstraintMaker* make){
        make.height.mas_equalTo(headView.mas_height);
        make.top.equalTo(self.view.mas_top);
        make.width.mas_equalTo(headView.mas_width);
    }];
    
    UIView *titleView = [[UIView alloc] init];
    UIImageView *logo = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"logo.jpg"]];
     [titleView addSubview:logo];
     [logo mas_makeConstraints:^(MASConstraintMaker* make){
            make.centerY.equalTo(titleView.mas_centerY);
            make.left.mas_equalTo(titleView.mas_left);
    }];
    
    UILabel* title = [[UILabel alloc]init];
    title.text = @"欢迎来到OrayTalk";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont systemFontOfSize:20];
    [titleView addSubview:title];
    [title mas_makeConstraints:^(MASConstraintMaker* make){
            make.centerY.equalTo(titleView.mas_centerY);
            make.right.mas_equalTo(titleView.mas_right);
    }];
    [headView addSubview:titleView];
    [titleView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.centerY.mas_equalTo(headView.mas_centerY).offset(-30);
        maker.centerX.mas_equalTo(headView.mas_centerX);
        maker.width.mas_equalTo(220);
        maker.height.mas_equalTo(100);
    }];
    [self setLoginView];
    _portRapidEngine = [[[NSBundle mainBundle]objectForInfoDictionaryKey:(NSString*)KeyForPortRapidEngine] intValue];
}

#pragma mark 设置登陆界面
-(void)setLoginView{
    [self setIpView];
    [self setNameView];
    [self setPwdView];
    loginButton = [UIButton buttonWithType:UIButtonTypeCustom];
    loginButton.backgroundColor = UIColor.whiteColor;
    [self.view addSubview:loginButton];

    loginButton.backgroundColor = RGBCOLOR(109, 152, 250);
    [loginButton setTitle:@"登陆" forState:UIControlStateNormal];
    loginButton.layer.cornerRadius = 5;
    loginButton.layer.masksToBounds = YES;
    [loginButton mas_makeConstraints:^(MASConstraintMaker *make){
        make.height.mas_equalTo(40);
        make.top.equalTo(pwdView.mas_bottom).with.offset(20);
        make.left.mas_equalTo(25);
        make.right.mas_equalTo(-25);
    }];
    //[loginButton addTarget:self action:@selector(userInfo) forControlEvents:UIControlEventTouchUpInside];
    [loginButton addTarget:self action:@selector(loginButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    [loginButton layoutIfNeeded];
    

    [loginButton addTarget:self action:@selector(loginButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    
    registerButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.view addSubview:registerButton];
    registerButton.backgroundColor = RGBCOLOR(109, 152, 250);
    [registerButton setTitle:@"注册" forState:UIControlStateNormal];
    registerButton.layer.cornerRadius = 5;
    registerButton.layer.masksToBounds = YES;
    
    [registerButton mas_makeConstraints:^(MASConstraintMaker *make){
        make.height.mas_equalTo(40);
        make.top.equalTo(loginButton.mas_bottom).with.offset(20);
        make.left.mas_equalTo(25);
        make.right.mas_equalTo(-25);
    }];
    [registerButton addTarget:self action:@selector(registerButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    
    [self setForgetPwdLabe];
}

-(void) forgetPwdLabeTouchUpInside:(UITapGestureRecognizer *)recognizer{
//    self.view.hidden = YES;
    ForgetPwdViewController *vc = [[ForgetPwdViewController alloc] initWithAddress:serverAddressTextField.text withPortRapidEngine:_portRapidEngine];
    vc.delegate = self;
    [self.navigationController pushViewController: vc animated: true ];
}
- (void)jumpLogin
{
    [self OpenLoginPage];
}

- (void)jumpRegister
{
    [self openRegisterPage];
}

-(void)setForgetPwdLabe
{
    if(forgetPwdLabe != nil)
    {
        [forgetPwdLabe removeFromSuperview];
        forgetPwdLabe = nil;
        [forgetUnderLine removeFromSuperview];
        forgetUnderLine = nil;
    }
    forgetPwdLabe = [[UILabel alloc]init];
    forgetPwdLabe.textColor = UIColor.blueColor;
    forgetPwdLabe.text = @"忘记密码";
    [self.view addSubview:forgetPwdLabe];
    forgetPwdLabe.userInteractionEnabled=YES;
    UITapGestureRecognizer *labelTapGestureRecognizer = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(forgetPwdLabeTouchUpInside:)];
    [forgetPwdLabe addGestureRecognizer:labelTapGestureRecognizer];
    if(loginPageLabe == nil)
    {
        [forgetPwdLabe mas_makeConstraints:^(MASConstraintMaker *make){
            make.height.mas_equalTo(20);
            make.bottom.equalTo(self.view.mas_bottom).offset(-20);
            make.centerX.equalTo(self.view.mas_centerX);
        }];
    }
    else
    {
        if(loginPageLabe.hidden)
        {
            [forgetPwdLabe mas_makeConstraints:^(MASConstraintMaker *make){
                make.height.mas_equalTo(20);
                make.bottom.equalTo(self.view.mas_bottom).offset(-20);
                make.centerX.equalTo(self.view.mas_centerX);
            }];
        }
        else
        {
            [forgetPwdLabe mas_makeConstraints:^(MASConstraintMaker *make){
                make.height.mas_equalTo(20);
                make.bottom.equalTo(self.view.mas_bottom).offset(-20);
                make.left.equalTo(loginPageLabe.mas_right).offset(30);
            }];
        }
    }
    /*
    forgetUnderLine = [[UIView alloc]init];
   forgetUnderLine.backgroundColor = [UIColor blueColor];
   [self.view addSubview:forgetUnderLine];
   [forgetUnderLine mas_makeConstraints:^(MASConstraintMaker* maker){
       maker.left.mas_equalTo(forgetPwdLabe.mas_left);
       maker.width.mas_equalTo(forgetPwdLabe.mas_width);
       maker.top.mas_equalTo(forgetPwdLabe.mas_bottom).mas_offset(1);;
       maker.height.mas_equalTo(1);
   }];*/
}

-(void) setIpView{
    ipView = [[UIView alloc] init];
    UIImageView *ipImaView = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"ip_icon"]];
    [ipView addSubview:ipImaView];
    [ipImaView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(ipView.mas_left).offset(25);
        make.width.height.mas_equalTo(30);
        make.centerY.equalTo(ipView.mas_centerY);
    }];
    
    serverAddressTextField = [[UITextField alloc]init];
    serverAddressTextField.backgroundColor = UIColor.whiteColor;
    serverAddressTextField.text = @"115.29.214.238";
    serverAddressTextField.placeholder = @"请输入IP地址";
//    serverAddressTextField.borderStyle = UITextBorderStyleRoundedRect;
    serverAddressTextField.delegate = self;
    [ipView addSubview:serverAddressTextField];
    [serverAddressTextField mas_makeConstraints:^(MASConstraintMaker* make){
        make.height.mas_equalTo(40);
        make.centerY.equalTo(ipView.mas_centerY);
        make.left.mas_equalTo(ipImaView.mas_right).offset(15);
        make.right.mas_equalTo(ipView.mas_right).offset(-25);
    }];
    
    UIView *underLine = [[UIView alloc]init];
    underLine.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];
    [ipView addSubview:underLine];
    [underLine mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.width.mas_equalTo(serverAddressTextField);
        maker.top.mas_equalTo(serverAddressTextField.mas_bottom);
        maker.height.mas_equalTo(1);
    }];

    [self.view addSubview:ipView];
      [ipView mas_makeConstraints:^(MASConstraintMaker *make) {
          make.top.mas_equalTo(headView.mas_bottom).offset(30);
          make.centerX.mas_equalTo(self.view.mas_centerX);
          make.left.mas_equalTo(self.view.mas_left).offset(25);
          make.height.mas_equalTo(50);
      }];
}

-(void) setNameView{
   nameView = [[UIView alloc] init];
    UIImageView *imageView = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"user_icon"]];
    [nameView addSubview:imageView];
    [imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(nameView.mas_left).offset(25);
        make.width.height.mas_equalTo(30);
        make.centerY.equalTo(nameView.mas_centerY);
    }];
    
    usernameTextField = [[UITextField alloc]init];
    usernameTextField.placeholder = @"请输入用户名";
    usernameTextField.delegate = self;
    [nameView addSubview:usernameTextField];
    usernameTextField.backgroundColor = UIColor.whiteColor;
    usernameTextField.userInteractionEnabled = YES;
    [usernameTextField mas_makeConstraints:^(MASConstraintMaker *make){
       make.height.mas_equalTo(40);
        make.centerY.equalTo(nameView.mas_centerY);
        make.left.mas_equalTo(imageView.mas_right).offset(15);
        make.right.mas_equalTo(nameView.mas_right).offset(-25);
    }];
    
    UIView *underLine = [[UIView alloc]init];
    underLine.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];
    [nameView addSubview:underLine];
    [underLine mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.width.mas_equalTo(usernameTextField);
        maker.top.mas_equalTo(usernameTextField.mas_bottom);
        maker.height.mas_equalTo(1);
    }];

    [self.view addSubview:nameView];
      [nameView mas_makeConstraints:^(MASConstraintMaker *make) {
          make.top.mas_equalTo(ipView.mas_bottom).offset(15);
          make.centerX.mas_equalTo(self.view.mas_centerX);
          make.left.mas_equalTo(self.view.mas_left).offset(25);
          make.height.mas_equalTo(50);
      }];
}

-(void) setPwdView{
    pwdView = [[UIView alloc] init];
    UIImageView *imageView = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"password_icon"]];
    [pwdView addSubview:imageView];
    [imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(pwdView.mas_left).offset(25);
        make.width.height.mas_equalTo(30);
        make.centerY.equalTo(pwdView.mas_centerY);
    }];
    
    passwordTextField = [[UITextField alloc]init];
    passwordTextField.placeholder = @"请输入密码";
    passwordTextField.backgroundColor = UIColor.whiteColor;
//    passwordTextField.borderStyle = UITextBorderStyleRoundedRect;
    passwordTextField.secureTextEntry = YES;
    passwordTextField.delegate = self;
    [pwdView addSubview:passwordTextField];
    [passwordTextField mas_makeConstraints:^(MASConstraintMaker *make){
       make.height.mas_equalTo(40);
        make.centerY.equalTo(pwdView.mas_centerY);
        make.left.mas_equalTo(imageView.mas_right).offset(15);
        make.right.mas_equalTo(pwdView.mas_right).offset(-25);
    }];
    
    UIView *underLine = [[UIView alloc]init];
    underLine.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];
    [pwdView addSubview:underLine];
    [underLine mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.width.mas_equalTo(passwordTextField);
        maker.top.mas_equalTo(passwordTextField.mas_bottom);
        maker.height.mas_equalTo(1);
    }];

    [self.view addSubview:pwdView];
      [pwdView mas_makeConstraints:^(MASConstraintMaker *make) {
          make.top.mas_equalTo(nameView.mas_bottom).offset(15);
          make.centerX.mas_equalTo(self.view.mas_centerX);
          make.left.mas_equalTo(self.view.mas_left).offset(25);
          make.height.mas_equalTo(50);
      }];
}

-(void)loginButtonTouched:(UIButton *)button
{
    [self.view endEditing:YES];
    if([self validateInput])
    {
        NSString* userName = usernameTextField.text;
        NSString* pwd = passwordTextField.text;
        NSString* serverAddress = serverAddressTextField.text;
        [self loginToServer:userName password:pwd serverAddress:serverAddress];
    }

}

#pragma mark 打开注册页面
-(void)registerButtonTouched:(UIButton *)button
{
    [self openRegisterPage];
}

-(void)openRegisterPage
{
    ipView.hidden = YES;
    nameView.hidden = YES;
    pwdView.hidden = YES;
    registerButton.hidden = YES;
    loginButton.hidden = YES;
    
    [self setRegisterView];
}

#pragma mark 设置注册页面
-(void)setRegisterView{
    if(nameView4Register != nil)
    {
        nameView4Register.hidden = NO;
        pwdView4Register.hidden = NO;
        phoneView4Register.hidden = NO;
        codeView4Register.hidden = NO;
        loginPageLabe.hidden = NO;
        loginPageunderLine.hidden = NO;
        sendRegisterButton.hidden = NO;
        
        usernameTextField4Register.text = @"";
        passwordTextField4Register.text = @"";
        phoneTextField4Register.text = @"";
        codeTextField4Register.text = @"";
         [self setForgetPwdLabe];
        return;
    }
    [self setNameView4Register];
    [self setPwdView4Register];
    [self setPhoneView4Register];
    [self setCodeView4Register];
    
    sendRegisterButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.view addSubview:sendRegisterButton];

    [sendRegisterButton setBackgroundColor:RGBCOLOR(109, 152, 250)];
    
    [sendRegisterButton setTitle:@"注册" forState:UIControlStateNormal];
    sendRegisterButton.layer.cornerRadius = 5;
    sendRegisterButton.layer.masksToBounds = YES;
    [sendRegisterButton mas_makeConstraints:^(MASConstraintMaker *make){
        make.height.mas_equalTo(40);
        make.top.equalTo(codeView4Register.mas_bottom).with.offset(20);
        make.left.mas_equalTo(25);
        make.right.mas_equalTo(-25);
    }];
    [sendRegisterButton addTarget:self action:@selector(sendRegisterButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    [self setLoginPageLabe];
}

-(void) setLoginPageLabe
{
    loginPageLabe = [[UILabel alloc]init];
    loginPageLabe.textColor = UIColor.blueColor;
    loginPageLabe.text = @"登录";
    [self.view addSubview:loginPageLabe];
    [loginPageLabe mas_makeConstraints:^(MASConstraintMaker *make){
        make.height.mas_equalTo(20);
        make.bottom.equalTo(self.view.mas_bottom).offset(-20);
        make.centerX.equalTo(self.view.mas_centerX).offset(-50);
    }];
    loginPageLabe.userInteractionEnabled=YES;
    UITapGestureRecognizer *labelTapGestureRecognizer = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(loginPageLabeTouchUpInside:)];
    [loginPageLabe addGestureRecognizer:labelTapGestureRecognizer];
   
    [self setForgetPwdLabe];
}

#pragma mark 打开登陆页面
-(void) loginPageLabeTouchUpInside:(UITapGestureRecognizer *)recognizer{
    [self OpenLoginPage];
}

-(void)OpenLoginPage
{
    ipView.hidden = NO;
    nameView.hidden = NO;
    pwdView.hidden = NO;
    registerButton.hidden = NO;
    loginButton.hidden = NO;
    
    nameView4Register.hidden = YES;
    pwdView4Register.hidden = YES;
    phoneView4Register.hidden = YES;
    codeView4Register.hidden = YES;
    loginPageLabe.hidden = YES;
    loginPageunderLine.hidden = YES;
    sendRegisterButton.hidden = YES;
    [self closeTimer];
     [self setForgetPwdLabe];
}

-(void)sendRegisterButtonTouched:(UIButton *)button
{
    NSString *name = usernameTextField4Register.text;
    if(name.length < 2 || name.length > 15)
    {
        [self alertTitle:@"提示" Msg:@"昵称必须为 2-15 字符" ];
        return;
    }
 
    NSString *pattern = @"^1+[3578]+\\d{9}";
    NSPredicate *pred = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", pattern];
    
    NSString* phoneNumber = phoneTextField4Register.text.trim;
    BOOL isMatch = [pred evaluateWithObject:phoneNumber];
    if(!isMatch) {
        [self alertTitle:@"提示" Msg:@"手机号码不符合格式"];
    }
    
    NSString *pwd = passwordTextField4Register.text;
    NSRegularExpression *tNumRegularExpression = [NSRegularExpression regularExpressionWithPattern:@"[0-9]" options:NSRegularExpressionCaseInsensitive error:nil];
    //符合数字条件的有几个字节
    NSUInteger tNumMatchCount = [tNumRegularExpression numberOfMatchesInString:pwd options:NSMatchingReportProgress range:NSMakeRange(0, pwd.length)];
     //英文字条件
     NSRegularExpression *tLetterRegularExpression = [NSRegularExpression regularExpressionWithPattern:@"[A-Za-z]" options:NSRegularExpressionCaseInsensitive error:nil];
     //符合英文字条件的有几个字节
     NSUInteger tLetterMatchCount = [tLetterRegularExpression numberOfMatchesInString:pwd options:NSMatchingReportProgress range:NSMakeRange(0, pwd.length)];

    if(pwd.length < 6 || pwd.length > 18 || tNumMatchCount == 0 || tLetterMatchCount == 0)
    {
        [self alertTitle:@"提示" Msg:@"密码必须为 6-18 字符，且包含数组、字母！" ];
        return;
    }
    dispatch_sync(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^
    {
        NSString *token = [[NSString alloc]initWithFormat:@"#Reg:%@;%@;%@;%@;#0;1;", name, pwd, phoneTextField4Register.text, codeTextField4Register.text];
        NSString* serverAddress = serverAddressTextField.text;
        
        LogonResponse* response = [OrayTalkLoginUtility.sharedInstance.socketEngineForRegister initializeWithUserID:@"register" withPassword:token toServer:serverAddress toPort:_portRapidEngine withCustomizeHanlder:nil];
        [OrayTalkLoginUtility executeToUpdateUI:^{
            if(response && response.logonResult == Failed)
            {
                NSString *msg = response.failureCause;
                if([msg isEqualToString:@"Existed"])
                {
                    [self alertTitle:@"提示" Msg:@"验证码发送失败，请检查手机号码稍后再试！" ];
                }
                else if([msg isEqualToString:@"PhoneExisted"])
                {
                    [self alertTitle:@"提示" Msg:@"手机号码已绑定过！" ];
                }
                else if([msg isEqualToString:@"SmsCodeExpired"])
                {
                    [self alertTitle:@"提示" Msg:@"验证码不存在或已过期！" ];
                }
                else if([msg isEqualToString:@"SmsCodeError"])
                {
                    [self alertTitle:@"提示" Msg:@"验证码错误！" ];
                }
                else if([msg isEqualToString:@"Error"])
                {
                    [self alertTitle:@"提示" Msg:@"注册出现错误！" ];
                }
                else if([msg isEqualToString:@"PhoneBindExceedMaxNumber"])
                {
                    [self alertTitle:@"提示" Msg:@"手机号绑定超过最大数量！" ];
                }
                else if([msg containsString:@"Succeed"])
                {
                    UIAlertController *alertVC = [UIAlertController alertControllerWithTitle:@"提示" message:@"注册成功" preferredStyle:UIAlertControllerStyleAlert];
                    UIAlertAction *comfirmAc = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                        NSString *userID = [msg stringByReplacingOccurrencesOfString:@"Succeed" withString:@""];
                        usernameTextField.text = userID;
                        passwordTextField.text = @"";
                        [self OpenLoginPage];
                    }];
                    [alertVC addAction:comfirmAc];
                    [self presentViewController:alertVC animated:YES completion:nil];
                }
            }
            else
            {
                 [self alertTitle:@"提示" Msg:@"注册出现错误" ];
            }
            [OrayTalkLoginUtility.sharedInstance.socketEngineForRegister closeConnection];
        }];
    });
    
}

-(void)setNameView4Register
{
    nameView4Register = [[UIView alloc] init];
    UIImageView *nameImageView = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"name_icon-1"]];
    [nameView4Register addSubview:nameImageView];
    [nameImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(nameView4Register.mas_left).offset(25);
        make.width.height.mas_equalTo(30);
        make.centerY.equalTo(nameView4Register.mas_centerY);
    }];
    
    UILabel *title = [[UILabel alloc]init];
    title.text = @"昵称:";
    title.font = [UIFont systemFontOfSize:14];
    [nameView4Register addSubview:title];
    [title mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(40);
        make.width.mas_equalTo(35);
        make.centerY.equalTo(nameView4Register.mas_centerY);
        make.left.mas_equalTo(nameImageView.mas_right).offset(10);
    }];
    usernameTextField4Register = [[UITextField alloc]init];
    usernameTextField4Register.backgroundColor = UIColor.whiteColor;
    [nameView4Register addSubview:usernameTextField4Register];
    [usernameTextField4Register mas_makeConstraints:^(MASConstraintMaker* make){
        make.height.mas_equalTo(40);
        make.centerY.equalTo(nameView4Register.mas_centerY);
        make.left.mas_equalTo(title.mas_right).offset(5);
        make.right.mas_equalTo(nameView4Register.mas_right).offset(-25);
    }];
    UIView *underLine = [[UIView alloc]init];
    underLine.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];
    [nameView4Register addSubview:underLine];
    [underLine mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(title.mas_left);
        maker.right.mas_equalTo(usernameTextField4Register.mas_right);
        maker.top.mas_equalTo(usernameTextField4Register.mas_bottom);
        maker.height.mas_equalTo(1);
    }];

    [self.view addSubview:nameView4Register];
      [nameView4Register mas_makeConstraints:^(MASConstraintMaker *make) {
          make.top.mas_equalTo(headView.mas_bottom).offset(20);
          make.centerX.mas_equalTo(self.view.mas_centerX);
          make.left.mas_equalTo(self.view.mas_left).offset(10);
          make.height.mas_equalTo(50);
      }];
}

-(void)setPwdView4Register
{
    pwdView4Register = [[UIView alloc] init];
    UIImageView *imageView = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"pass_icon"]];
    [pwdView4Register addSubview:imageView];
    [imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(pwdView4Register.mas_left).offset(25);
        make.width.height.mas_equalTo(30);
        make.centerY.equalTo(pwdView4Register.mas_centerY);
    }];
    
    UILabel *title = [[UILabel alloc]init];
    title.text = @"密码:";
    title.font = [UIFont systemFontOfSize:14];
    [pwdView4Register addSubview:title];
    [title mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(40);
        make.width.mas_equalTo(35);
        make.centerY.equalTo(pwdView4Register.mas_centerY);
        make.left.mas_equalTo(imageView.mas_right).offset(10);
    }];
    passwordTextField4Register = [[UITextField alloc]init];
    passwordTextField4Register.backgroundColor = UIColor.whiteColor;
     passwordTextField4Register.secureTextEntry = YES;
    [pwdView4Register addSubview:passwordTextField4Register];
    [passwordTextField4Register mas_makeConstraints:^(MASConstraintMaker* make){
        make.height.mas_equalTo(40);
        make.centerY.equalTo(pwdView4Register.mas_centerY);
        make.left.mas_equalTo(title.mas_right).offset(5);
        make.right.mas_equalTo(pwdView4Register.mas_right).offset(-25);
    }];
    
    UIView *underLine = [[UIView alloc]init];
    underLine.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];
    [pwdView4Register addSubview:underLine];
    [underLine mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(title.mas_left);
        maker.right.mas_equalTo(passwordTextField4Register.mas_right);
        maker.top.mas_equalTo(passwordTextField4Register.mas_bottom);
        maker.height.mas_equalTo(1);
    }];

    [self.view addSubview:pwdView4Register];
      [pwdView4Register mas_makeConstraints:^(MASConstraintMaker *make) {
          make.top.mas_equalTo(nameView4Register.mas_bottom).offset(15);
          make.centerX.mas_equalTo(self.view.mas_centerX);
          make.left.mas_equalTo(self.view.mas_left).offset(10);
          make.height.mas_equalTo(50);
      }];
}

-(void)setPhoneView4Register
{
    phoneView4Register = [[UIView alloc] init];
    UIImageView *imageView = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"phone_icon"]];
    [phoneView4Register addSubview:imageView];
    [imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(phoneView4Register.mas_left).offset(25);
        make.width.height.mas_equalTo(30);
        make.centerY.equalTo(phoneView4Register.mas_centerY);
    }];
    
    UILabel *title = [[UILabel alloc]init];
    title.text = @"手机号:";
    title.font = [UIFont systemFontOfSize:14];
    [phoneView4Register addSubview:title];
    [title mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(40);
        make.width.mas_equalTo(55);
        make.centerY.equalTo(phoneView4Register.mas_centerY);
        make.left.mas_equalTo(imageView.mas_right).offset(10);
    }];
    phoneTextField4Register = [[UITextField alloc]init];
    phoneTextField4Register.backgroundColor = UIColor.whiteColor;
    [phoneTextField4Register addTarget:self action:@selector(textField1TextChange:) forControlEvents:UIControlEventEditingChanged];
    [phoneView4Register addSubview:phoneTextField4Register];
    [phoneTextField4Register mas_makeConstraints:^(MASConstraintMaker* make){
        make.height.mas_equalTo(40);
        make.centerY.equalTo(phoneView4Register.mas_centerY);
        make.left.mas_equalTo(title.mas_right).offset(5);
        make.right.mas_equalTo(phoneView4Register.mas_right).offset(-25);
    }];
    UIView *underLine = [[UIView alloc]init];
    underLine.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];
    [phoneView4Register addSubview:underLine];
    [underLine mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(title.mas_left);
        maker.right.mas_equalTo(phoneTextField4Register.mas_right);
        maker.top.mas_equalTo(phoneTextField4Register.mas_bottom);
        maker.height.mas_equalTo(1);
    }];

    [self.view addSubview:phoneView4Register];
      [phoneView4Register mas_makeConstraints:^(MASConstraintMaker *make) {
          make.top.mas_equalTo(pwdView4Register.mas_bottom).offset(15);
          make.centerX.mas_equalTo(self.view.mas_centerX);
          make.left.mas_equalTo(self.view.mas_left).offset(10);
          make.height.mas_equalTo(50);
      }];
}

-(void)textField1TextChange:(UITextField *)textField{
//    NSLog(@"textField1 - 输入框内容改变,当前内容为: %@",phoneTextField4Register.text);
}

-(void)setCodeView4Register
{
    codeView4Register = [[UIView alloc] init];
    UIImageView *imageView = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"vc_icon"]];
    [codeView4Register addSubview:imageView];
    [imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(codeView4Register.mas_left).offset(25);
        make.width.height.mas_equalTo(30);
        make.centerY.equalTo(codeView4Register.mas_centerY);
    }];
    
    UILabel *title = [[UILabel alloc]init];
    title.text = @"验证码:";
    title.font = [UIFont systemFontOfSize:14];
    [codeView4Register addSubview:title];
    [title mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(40);
        make.width.mas_equalTo(55);
        make.centerY.equalTo(codeView4Register.mas_centerY);
        make.left.mas_equalTo(imageView.mas_right).offset(10);
    }];
    codeTextField4Register = [[UITextField alloc]init];
    codeTextField4Register.backgroundColor = UIColor.whiteColor;
    [codeView4Register addSubview:codeTextField4Register];
//    codeTextField4Register.backgroundColor = UIColor.redColor;
    [codeTextField4Register mas_makeConstraints:^(MASConstraintMaker* make){
        make.height.mas_equalTo(40);
        make.centerY.equalTo(codeView4Register.mas_centerY);
        make.left.mas_equalTo(title.mas_right).offset(5);
        make.width.mas_equalTo(80);
//        make.right.mas_equalTo(codeView4Register.mas_right).offset(-25);
    }];
    codeTextField4Register.textContentType = UITextContentTypeOneTimeCode;
    
    codeTitle = [[UILabel alloc]init];
    codeTitle.textColor = UIColor.blueColor;
    codeTitle.text = @"获取短信验证码";
    codeTitle.font = [UIFont systemFontOfSize:14];
    [codeView4Register addSubview:codeTitle];
    [codeTitle mas_makeConstraints:^(MASConstraintMaker* maker){
//        maker.left.mas_equalTo(codeTextField4Register.mas_right);
        maker.right.mas_equalTo(codeView4Register.mas_right).offset(-25);
        maker.centerY.equalTo(codeView4Register.mas_centerY);
        maker.height.mas_equalTo(title.mas_height);
    }];
    codeTitle.userInteractionEnabled=YES;
    UITapGestureRecognizer *labelTapGestureRecognizer = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(codeTitleTouchUpInside:)];
    [codeTitle addGestureRecognizer:labelTapGestureRecognizer];
    
    UIView *underLine = [[UIView alloc]init];
    underLine.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];
    [codeView4Register addSubview:underLine];
    [underLine mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(title.mas_left);
        maker.right.mas_equalTo(codeTitle.mas_right);
        maker.top.mas_equalTo(codeTextField4Register.mas_bottom);
        maker.height.mas_equalTo(1);
    }];

    [self.view addSubview:codeView4Register];
      [codeView4Register mas_makeConstraints:^(MASConstraintMaker *make) {
          make.top.mas_equalTo(phoneView4Register.mas_bottom).offset(15);
          make.centerX.mas_equalTo(self.view.mas_centerX);
          make.left.mas_equalTo(self.view.mas_left).offset(10);
          make.height.mas_equalTo(50);
      }];
}

-(void)codeTitleTouchUpInside:(UITapGestureRecognizer *)recognizer{
    if(![codeTitle.text isEqualToString:@"获取短信验证码"])
    {
        return;
    }
    NSString *code = phoneTextField4Register.text;
    if([code isEqualToString:@""]){
        [self alertTitle:@"提示" Msg:@"手机号码不能为空" ];
        return;
    }
    if(code.length != 11)
    {
        [self alertTitle:@"提示" Msg:@"手机号码不正确" ];
        return;
    }
    codeTitle.textColor = UIColor.grayColor;
    codeTitle.userInteractionEnabled = false;
    NSString *token = [[NSString alloc]initWithFormat:@"#GetRegCode:%@", phoneTextField4Register.text];
    NSString* serverAddress = serverAddressTextField.text;
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        // 耗时的操作
        LogonResponse* response = [OrayTalkLoginUtility.sharedInstance.socketEngineForRegister initializeWithUserID:@"code" withPassword:token toServer:serverAddress toPort:_portRapidEngine withCustomizeHanlder:nil];
        [OrayTalkLoginUtility executeToUpdateUI:^{
            if(response && response.logonResult == Failed)
            {
                if([response.failureCause isEqualToString:@"Succeed"])
                {
                    codeStartDate = [NSDate date];
                    [self doCodeTimer];
                    if(codeTimer != nil)
                    {
                        return;
                    }
                    codeTimer = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(doCodeTimer) userInfo:nil repeats:YES];
                }
                else
                {
                    [self closeTimer];
                    [self alertTitle:@"提示" Msg:@"验证码发送失败，请检查手机号码稍后再试！" ];
                }
            }
            else
            {
                [self closeTimer];
                [self alertTitle:@"提示" Msg:@"验证码发送失败" ];
            }
            [OrayTalkLoginUtility.sharedInstance.socketEngineForRegister closeConnection];
        }];
    });
}

-(void)doCodeTimer
{
    NSDate* endDate = [NSDate date];
    int time =  (int)[endDate timeIntervalSinceDate:codeStartDate];
    if(time >= codeTime)
    {
        codeTitle.userInteractionEnabled = YES;
        codeTitle.textColor = [UIColor blueColor];
        codeTitle.text =@"获取短信验证码" ;
         [self closeTimer];
    }
    else
    {
        codeTitle.userInteractionEnabled = NO;
        codeTitle.textColor = [UIColor lightGrayColor];
        codeTitle.text =[NSString stringWithFormat:@"%ld秒",(codeTime - time)];
    }
}

/**
 *  关闭定时器
 */
-(void)closeTimer
{
    codeTitle.userInteractionEnabled = YES;
    codeTitle.textColor = [UIColor blueColor];
    codeTitle.text =@"获取短信验证码" ;
    codeTime = 90;
    if(codeTimer != nil)
    {
        [codeTimer invalidate];
        codeTimer = nil;
    }
    
}

- (void)dealloc {
    [self closeTimer];
}

-(void)alertTitle:(NSString *)title Msg:(NSString *)msg
{
    UIAlertController *alertVC = [UIAlertController alertControllerWithTitle:title message:msg preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *comfirmAc = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        //点击确定要执行的代码
    }];
    [alertVC addAction:comfirmAc];
    [self presentViewController:alertVC animated:YES completion:nil];
}

-(BOOL)validateInput
{
    if(usernameTextField.text.trim.length == 0)
    {
        [self showValidationMSG:@"请输入用户名"];
        return NO;
    }
    
    if(passwordTextField.text.trim.length == 0)
    {
        [self showValidationMSG:@"请输入密码"];
        
        return NO;
    }
    
    if(serverAddressTextField.text.trim.length == 0)
    {
        [self showValidationMSG:@"服务器地址"];
        
        return NO;

    }
    
    return YES;
}

-(void)loginToServer:(NSString*)userName password:(NSString*)password serverAddress:(NSString*)serverAddress
{
    AppDelegate* appDel = (AppDelegate*)[[UIApplication sharedApplication] delegate];
    [self showProcessingView];
    __weak RootViewController* weakSelf = self;
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        [OrayTalkLoginUtility.sharedInstance loginToServer:userName password:password serverAddr:serverAddress withRootWindow:appDel.window withSavedUserList:_logonUserList loginResultCallback:^(BOOL success, NSString* error){
            [weakSelf hideProcessingView];
            if(!success)
            {
                [weakSelf showDetailedMsg:error title:@"登录失败"];
            }
        }];
    });
    
}

@end
