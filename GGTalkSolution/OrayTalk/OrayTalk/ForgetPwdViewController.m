//
//  ForgetPwdViewController.m
//  OrayTalk
//
//  Created by ty on 2019/11/13.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "ForgetPwdViewController.h"
#import <Masonry/Masonry.h>
#import "OrayTalkLoginUtility.h"
#import "OrayTalkLoginUtility.h"
#import "Event2ChatFormBridge.h"
#import "Event2ListViewBridge.h"
//#import "EventChatListBridge.h"
@interface ForgetPwdViewController ()
@property(nonatomic, strong) NSString* addressRapidEngine;
@property(nonatomic, assign) uint portRapidEngine;
@property(nonatomic, strong) UIView *headView;
@property(nonatomic, strong) UIView *pwdView4Register;
@property(nonatomic, strong) UIView *userIDView4Register;
@property(nonatomic, strong) UIView *codeView4Register;
@property(nonatomic, strong) UITextField *passwordTextField4Register;
@property(nonatomic, strong) UITextField *userIDTextField4Register;
@property(nonatomic, strong) UITextField *codeTextField4Register;
@property(nonatomic, strong) UILabel *codeTitle;
@property(nonatomic, strong) NSTimer *codeTimer;
@property(nonatomic, assign) NSInteger codeTime;
@property(nonatomic, copy) NSString *userID;
@property(nonatomic, copy) NSDate* codeStartDate;
@property(nonatomic, copy)NSString* phone;
@end

@implementation ForgetPwdViewController
@synthesize phone;
@synthesize pwdView4Register;
@synthesize userIDView4Register;
@synthesize codeView4Register;
@synthesize passwordTextField4Register;
@synthesize userIDTextField4Register;
@synthesize codeTextField4Register;
@synthesize codeTitle;
@synthesize headView;
@synthesize codeTimer;
@synthesize codeTime;
@synthesize codeStartDate;

-(id)initWithUserID:(NSString *)userID
{
    if(self = [super init])
    {
        _userID = userID;
    }
    
    return self;
}

-(id)initWithAddress:(NSString *)serverAddress withPortRapidEngine:(uint)portRapidEngine
{
    if(self = [super init])
    {
        _addressRapidEngine = serverAddress;
        _portRapidEngine = portRapidEngine;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"修改密码";
    
    self.view.backgroundColor = UIColor.whiteColor;
    headView = [[UIView alloc] init];
    //headView.backgroundColor = UIColor.redColor;
    [self.view addSubview:headView];
    [headView mas_makeConstraints:^(MASConstraintMaker *maker) {
        maker.left.right.mas_equalTo(self.view);
        maker.top.mas_equalTo(self.view);
        maker.height.mas_equalTo(80);
    }];
    codeTime = 90;
     [self setPhoneView4Register];
     [self setCodeView4Register];
     [self setPwdView4Register];
    if(self.addressRapidEngine != nil)
    {
        UIImageView* backgroudImageView = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"image-1"]];
        [headView addSubview:backgroudImageView];
        [backgroudImageView mas_makeConstraints:^(MASConstraintMaker* make){
            make.height.mas_equalTo(headView.mas_height);
            make.top.equalTo(self.view.mas_top);
            make.width.mas_equalTo(headView.mas_width);
        }];
        UIButton *backButton = [UIButton buttonWithType:UIButtonTypeCustom];
        //    backButton.backgroundColor = UIColor.redColor;
            [backButton setTitle:@"忘记密码" forState:UIControlStateNormal];
            [backButton setImage:[UIImage imageNamed:@"return_btn"] forState:UIControlStateNormal];
            [headView addSubview:backButton];
            [backButton mas_makeConstraints:^(MASConstraintMaker *make) {
                make.height.mas_equalTo(50);
                if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f)
                {
                    make.top.equalTo(self.mas_topLayoutGuideBottom);
                }
                else
                {
                    make.top.equalTo(self.view);
                }
                make.left.equalTo(self.view.mas_left).offset(12);
        //        make.width.mas_equalTo(headView.mas_width);
            }];
           [backButton addTarget:self action:@selector(backButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    }
    else
    {
        dispatch_async(dispatch_get_global_queue(0, 0), ^{
            phone = [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter getUserPhone:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID];
            [OrayTalkLoginUtility executeToUpdateUI:^{
                self.userIDTextField4Register.text = [NSString stringWithFormat:@"%@****%@", [phone substringWithRange:NSMakeRange(0,3)], [phone substringWithRange:NSMakeRange(7,4)]];;
                self.userIDTextField4Register.enabled = false;
            }];
        });
        
    }
    
    UIButton *updatePwdButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.view addSubview:updatePwdButton];
    
    updatePwdButton.backgroundColor = RGBCOLOR(109, 152, 250);
    [updatePwdButton setTitle:@"修改密码" forState:UIControlStateNormal];
    updatePwdButton.layer.cornerRadius = 5;
    updatePwdButton.layer.masksToBounds = YES;
    [updatePwdButton mas_makeConstraints:^(MASConstraintMaker *make){
        make.height.mas_equalTo(40);
        make.top.equalTo(passwordTextField4Register.mas_bottom).with.offset(20);
        make.left.mas_equalTo(25);
        make.right.mas_equalTo(-25);
    }];
    [updatePwdButton addTarget:self action:@selector(updatePwdButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
}

-(void)updatePwdButtonTouched:(UIButton *)button
{
    NSString *code = codeTextField4Register.text;
    if([code isEqualToString:@""]){
        [self alertTitle:@"提示" Msg:@"验证码不能为空" callback: nil];
        return;
    }
    NSString *pwd = passwordTextField4Register.text;
    if([pwd isEqualToString:@""]){
        [self alertTitle:@"提示" Msg:@"新的密码不能为空" callback: nil];
        return;
    }
    
    NSRegularExpression *tNumRegularExpression = [NSRegularExpression regularExpressionWithPattern:@"[0-9]" options:NSRegularExpressionCaseInsensitive error:nil];
    //符合数字条件的有几个字节
    NSUInteger tNumMatchCount = [tNumRegularExpression numberOfMatchesInString:pwd options:NSMatchingReportProgress range:NSMakeRange(0, pwd.length)];
     //英文字条件
     NSRegularExpression *tLetterRegularExpression = [NSRegularExpression regularExpressionWithPattern:@"[A-Za-z]" options:NSRegularExpressionCaseInsensitive error:nil];
     //符合英文字条件的有几个字节
     NSUInteger tLetterMatchCount = [tLetterRegularExpression numberOfMatchesInString:pwd options:NSMatchingReportProgress range:NSMakeRange(0, pwd.length)];

    if(pwd.length < 6 || pwd.length > 18 || tNumMatchCount == 0 || tLetterMatchCount == 0)
    {
        [self alertTitle:@"提示" Msg:@"密码必须为 6-18 字符，且包含数字、字母！" callback: nil];
        return;
    }
    if(self.addressRapidEngine != nil)
    {
        NSString *userID = userIDTextField4Register.text;
        if([userID isEqualToString:@""]){
            [self alertTitle:@"提示" Msg:@"账号不能为空" callback: nil];
            return;
        }
        NSString *token = [[NSString alloc]initWithFormat:@"#ResetPassword:%@;%@;%@", userID, pwd.MD5, code];
        
        RapidPassiveEngine* engine = [[RapidPassiveEngine alloc]init];
        dispatch_async(dispatch_get_global_queue(0, 0), ^{
            LogonResponse *response = [engine initializeWithUserID:@"register" withPassword:token toServer:_addressRapidEngine toPort:_portRapidEngine withCustomizeHanlder:nil];
            
            [OrayTalkLoginUtility executeToUpdateUI:^{
                if(response && response.logonResult == Failed)
                {
                    NSString *msg = response.failureCause;
                    if([msg isEqualToString:@"-1"])
                    {
                        [self alertTitle:@"提示" Msg:@"修改密码失败" callback: nil];
                    }
                    else if([msg isEqualToString:@"0"])
                    {
                        [self alertTitle:@"提示" Msg:@"内部出现错误" callback: nil];
                    }
                    else if([msg isEqualToString:@"1"])
                    {
                        [self alertTitle:@"提示" Msg:@"修改成功！" callback: ^{
                            [self.navigationController popViewControllerAnimated:YES];
                            [engine closeConnection];
                        }];
                    }
                    else if([msg isEqualToString:@"2"])
                    {
                        [self alertTitle:@"提示" Msg:@"用户不存在！" callback: nil];
                    }
                    else if([msg isEqualToString:@"3"])
                    {
                        [self alertTitle:@"提示" Msg:@"验证码错误！" callback: nil];
                    }
                    else if([msg containsString:@"4"])
                    {
                        [self alertTitle:@"提示" Msg:@"验证码不存在或已过期！" callback: nil];
                    }
                }
                else
                {
                     [self alertTitle:@"提示" Msg:@"注册出现错误" callback: nil];
                }
                [engine closeConnection];
            }]; 
        });
    }
    else
    {
        ResetPasswordContract *contract = [[ResetPasswordContract alloc]init];
        contract.phone = phone;
        contract.newPasswordMD5 = pwd.MD5;
        contract.smsCode = code;
        int result = (int)[OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter resetPassword:contract];
        if(result == 0)
        {
            [self alertTitle:@"提示" Msg:@"内部出现错误！" callback: nil];
        }
        else if(result == 1)
        {
            UIAlertController *alertVC = [UIAlertController alertControllerWithTitle:@"提示" message:@"修改成功！" preferredStyle:UIAlertControllerStyleAlert];
            UIAlertAction *comfirmAc = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                [self.navigationController popViewControllerAnimated:YES];
            }];
            [alertVC addAction:comfirmAc];
            [self presentViewController:alertVC animated:YES completion:^{
                NSError *error;
                
                //[DBManagedObject.container.viewContext save:&error];
                
                if(error) NSLog(@"error is %@", error.description);
                
                //need to fix defect
                if(OrayTalkLoginUtility.sharedInstance.eventChatListBridge && OrayTalkLoginUtility.sharedInstance.eventChatListBridge.recentListBox)
                       [OrayTalkLoginUtility.sharedInstance.clientClobalCache saveUserLocalCache];
                LogonUsersList* logonUsers = UserLocalPersistence.logonUserList;
                
                [logonUsers setAllNotAutoLogon];
                [OrayTalkLoginUtility.sharedInstance.socketEngine closeConnection];
                
                //need to fix defect

                UINavigationController* navigationController = [OrayTalkLoginUtility.sharedInstance getNavigationViewController];
                [navigationController setNavigationBarHidden:YES];
                UIApplication.sharedApplication.keyWindow.rootViewController = navigationController;
            }];
        }
        else if(result == 2)
        {
            [self alertTitle:@"提示" Msg:@"用户不存在！" callback: nil];
        }
        else if(result == 3)
        {
            [self alertTitle:@"提示" Msg:@"验证码错误！" callback: nil];
        }
        else if(result == 4)
        {
            [self alertTitle:@"提示" Msg:@"验证码不存在或已过期！" callback: nil];
        }
    }
    
}

-(void)setPwdView4Register
{
    pwdView4Register = [[UIView alloc] init];
    UIImageView *imageView = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"pass_icon"]];
    [pwdView4Register addSubview:imageView];
    [imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(pwdView4Register.mas_left).offset(10);
        make.width.height.mas_equalTo(30);
        make.centerY.equalTo(pwdView4Register.mas_centerY);
    }];
    
    UILabel *title = [[UILabel alloc]init];
    title.text = @"新密码:";
    title.font = [UIFont systemFontOfSize:14];
    [pwdView4Register addSubview:title];
    [title mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(40);
        make.width.mas_equalTo(55);
        make.centerY.equalTo(pwdView4Register.mas_centerY);
        make.left.mas_equalTo(imageView.mas_right).offset(10);
    }];
    passwordTextField4Register = [[UITextField alloc]init];
    passwordTextField4Register.backgroundColor = UIColor.whiteColor;
     passwordTextField4Register.secureTextEntry = YES;
    passwordTextField4Register.placeholder = @"请输入新密码";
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
          make.top.mas_equalTo(codeView4Register.mas_bottom).offset(15);
          make.centerX.mas_equalTo(self.view.mas_centerX);
          make.left.mas_equalTo(self.view.mas_left).offset(10);
          make.height.mas_equalTo(50);
      }];
}

-(void)setPhoneView4Register
{
    userIDView4Register = [[UIView alloc] init];
    UIImageView *imageView = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"phone_icon"]];
    [userIDView4Register addSubview:imageView];
    [imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(userIDView4Register.mas_left).offset(10);
        make.width.height.mas_equalTo(30);
        make.centerY.equalTo(userIDView4Register.mas_centerY);
    }];
    
    UILabel *title = [[UILabel alloc]init];
    title.text = @"手机号码:";
    title.font = [UIFont systemFontOfSize:14];
    [userIDView4Register addSubview:title];
    [title mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(40);
        make.width.mas_equalTo(70);
        make.centerY.equalTo(userIDView4Register.mas_centerY);
        make.left.mas_equalTo(imageView.mas_right).offset(10);
    }];
    userIDTextField4Register = [[UITextField alloc]init];
    userIDTextField4Register.backgroundColor = UIColor.whiteColor;
    userIDTextField4Register.placeholder = @"请输入手机号码";
    [userIDTextField4Register addTarget:self action:@selector(textField1TextChange:) forControlEvents:UIControlEventEditingChanged];
    [userIDView4Register addSubview:userIDTextField4Register];
    [userIDTextField4Register mas_makeConstraints:^(MASConstraintMaker* make){
        make.height.mas_equalTo(40);
        make.centerY.equalTo(userIDView4Register.mas_centerY);
        make.left.mas_equalTo(title.mas_right).offset(5);
        make.right.mas_equalTo(userIDView4Register.mas_right).offset(-25);
    }];
    UIView *underLine = [[UIView alloc]init];
    underLine.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];
    [userIDView4Register addSubview:underLine];
    [underLine mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(title.mas_left);
        maker.right.mas_equalTo(userIDTextField4Register.mas_right);
        maker.top.mas_equalTo(userIDTextField4Register.mas_bottom);
        maker.height.mas_equalTo(1);
    }];

    [self.view addSubview:userIDView4Register];
      [userIDView4Register mas_makeConstraints:^(MASConstraintMaker *make) {
          make.top.mas_equalTo(headView.mas_bottom).offset(15);
          make.centerX.mas_equalTo(self.view.mas_centerX);
          make.left.mas_equalTo(self.view.mas_left).offset(10);
          make.height.mas_equalTo(50);
      }];
    
    
    if(self.addressRapidEngine != nil)
    {
        UILabel *loginPageLabe = [[UILabel alloc]init];
        loginPageLabe.textColor = UIColor.blueColor;
        loginPageLabe.text = @"登录";
        [self.view addSubview:loginPageLabe];
        [loginPageLabe mas_makeConstraints:^(MASConstraintMaker *make){
            make.height.mas_equalTo(20);
            make.bottom.equalTo(self.view.mas_bottom).offset(-20);
            make.centerX.equalTo(self.view.mas_centerX).offset(-30);
        }];
        loginPageLabe.userInteractionEnabled=YES;
        UITapGestureRecognizer *labelTapGestureRecognizer = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(loginPageLabeTouchUpInside:)];
        [loginPageLabe addGestureRecognizer:labelTapGestureRecognizer];
      
        UILabel *registerPageLabe = [[UILabel alloc]init];
        registerPageLabe.textColor = UIColor.blueColor;
        registerPageLabe.text = @"注册";
        [self.view addSubview:registerPageLabe];
        [registerPageLabe mas_makeConstraints:^(MASConstraintMaker *make){
            make.height.mas_equalTo(20);
            make.bottom.equalTo(self.view.mas_bottom).offset(-20);
            make.centerX.equalTo(self.view.mas_centerX).offset(30);
        }];
        registerPageLabe.userInteractionEnabled=YES;
        [registerPageLabe addGestureRecognizer:[[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(registerPageLabeTouchUpInside:)]];
    }
}

-(void) loginPageLabeTouchUpInside:(UITapGestureRecognizer *)recognizer{
    [self.navigationController popViewControllerAnimated:YES];
    if ([self.delegate respondsToSelector:@selector(jumpLogin)]) {
        [self.delegate jumpLogin];
    }
}

-(void) registerPageLabeTouchUpInside:(UITapGestureRecognizer *)recognizer{
//    [self OpenLoginPage];
    [self.navigationController popViewControllerAnimated:YES];
    if ([self.delegate respondsToSelector:@selector(jumpRegister)]) {
        [self.delegate jumpRegister];  
    }
}

-(void)textField1TextChange:(UITextField *)textField{
    
}

-(void)setCodeView4Register
{
    codeView4Register = [[UIView alloc] init];
    UIImageView *imageView = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"vc_icon"]];
    [codeView4Register addSubview:imageView];
    [imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(codeView4Register.mas_left).offset(10);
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
    
    codeTitle = [[UILabel alloc]init];
    codeTitle.textColor = UIColor.blueColor;
    codeTitle.text = @"获取短信验证码";
    codeTitle.font = [UIFont systemFontOfSize:14];
    [codeView4Register addSubview:codeTitle];
    [codeTitle mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.right.mas_equalTo(codeView4Register.mas_right).offset(-10);
        maker.centerY.equalTo(codeView4Register.mas_centerY);
        maker.height.mas_equalTo(title.mas_height);
        maker.width.mas_equalTo(110);
    }];
    
    codeTextField4Register = [[UITextField alloc]init];
    codeTextField4Register.backgroundColor = UIColor.whiteColor;
    [codeView4Register addSubview:codeTextField4Register];
    codeTextField4Register.placeholder = @"请输入验证码";
    [codeTextField4Register mas_makeConstraints:^(MASConstraintMaker* make){
            make.height.mas_equalTo(40);
            make.centerY.equalTo(codeView4Register.mas_centerY);
            make.left.mas_equalTo(title.mas_right).offset(5);
            make.right.mas_equalTo(codeTitle.mas_left).offset(-5);
    }];
    codeTextField4Register.textContentType = UITextContentTypeOneTimeCode;
    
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
          make.top.mas_equalTo(userIDView4Register.mas_bottom).offset(15);
          make.centerX.mas_equalTo(self.view.mas_centerX);
          make.left.mas_equalTo(self.view.mas_left).offset(10);
          make.height.mas_equalTo(50);
      }];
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
- (BOOL)isPhoneNumber:(NSString *)str {
    NSString * MOBILE = @"^1(3[0-9]|5[0-35-9]|8[025-9])\\d{8}$";
    NSString * CM = @"^1(34[0-8]|(3[5-9]|5[017-9]|8[278])\\d)\\d{7}$";
    NSString * CU = @"^1(3[0-2]|5[256]|8[156])\\d{8}$";
    NSString * CT = @"^1((33|53|8|7[09])[0-9]|349)\\d{7}$";

    NSPredicate *regextestmobile = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", MOBILE];
    NSPredicate *regextestcm = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", CM];
    NSPredicate *regextestcu = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", CU];
    NSPredicate *regextestct = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", CT];
    BOOL res1 = [regextestmobile evaluateWithObject:str];
    BOOL res2 = [regextestcm evaluateWithObject:str];
    BOOL res3 = [regextestcu evaluateWithObject:str];
    BOOL res4 = [regextestct evaluateWithObject:str];

    if (res1 || res2 || res3 || res4 ) {
        return YES;
    } else {
        return NO;
    }
}

-(void) codeTitleTouchUpInside:(UITapGestureRecognizer *)recognizer{
    if(![codeTitle.text isEqualToString:@"获取短信验证码"])
    {
        return;
    }
    NSString *userID = userIDTextField4Register.text;
    if([userID isEqualToString:@""]){
        [self alertTitle:@"提示" Msg:@"手机号码不能为空" callback: nil];
        return;
    }
    
    if (![self isPhoneNumber:userID]) {
        [self alertTitle:@"提示" Msg:@"无效的手机号" callback:nil];
        return;
    }
    codeTitle.textColor = UIColor.grayColor;
    codeTitle.userInteractionEnabled = false;
    codeStartDate = [NSDate date];
    [self doCodeTimer];
    if(codeTimer != nil)
    {
        return;
    }
    codeTimer = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(doCodeTimer) userInfo:nil repeats:YES];
    dispatch_async(dispatch_get_global_queue(0,0), ^{
        NSString *token = [[NSString alloc]initWithFormat:@"#GetResetPasswordCode:%@", userID];
        LogonResponse* response = [OrayTalkLoginUtility.sharedInstance.socketEngineForRegister initializeWithUserID:userID withPassword:token toServer:_addressRapidEngine toPort:_portRapidEngine withCustomizeHanlder:nil];
        [OrayTalkLoginUtility executeToUpdateUI:^{
            if(response && response.logonResult == Failed && [response.failureCause isEqualToString:@"Succeed"])
            {
                [self alertTitle:@"提示" Msg:@"验证码已经发送！" callback: nil];
               
            }
            else
            {
                [OrayTalkLoginUtility executeToUpdateUI:^{
                    //[self closeTimer];
                    [self alertTitle:@"提示" Msg:[NSString stringWithFormat:@"验证码发送失败，原因为%@", response.failureCause] callback: nil];
                }];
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

-(void)alertTitle:(NSString *)title Msg:(NSString *)msg callback:(void(^)(void))callback
{
    UIAlertController *alertVC = [UIAlertController alertControllerWithTitle:title message:msg preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *comfirmAc = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        if(callback) {
            callback();
        }
    }];
    [alertVC addAction:comfirmAc];
    [self presentViewController:alertVC animated:YES completion:nil];
}

-(void)backButtonTouched:(UIButton *)button
{
    [self.navigationController popViewControllerAnimated:YES];
}


-(void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event{
    [self.view endEditing:YES];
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
