//
//  ChangePhoneViewController.m
//  OrayTalk
//
//  Created by ty on 2019/11/20.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "ChangePhoneViewController.h"
#import <Masonry/Masonry.h>
#import "OrayTalkLoginUtility.h"
#import "OrayTalkLoginUtility.h"
@interface ChangePhoneViewController ()
@property(nonatomic, strong) UIView *phoneView4Register;
@property(nonatomic, strong) UIView *codeView4Register;
@property(nonatomic, strong) UITextField *phoneTextField4Register;
@property(nonatomic, strong) UITextField *codeTextField4Register;
@property(nonatomic, strong) UILabel *codeTitle;
@property(nonatomic, strong) NSTimer *codeTimer;
@property(nonatomic, assign) NSInteger codeTime;
@property(nonatomic, copy) NSDate* codeStartDate;
@property(nonatomic, strong) UIButton *button;

@property(nonatomic, copy) NSString *phone;
@property(nonatomic, assign) BOOL isWritePhone;
@end

@implementation ChangePhoneViewController
@synthesize phoneView4Register;
@synthesize codeView4Register;
@synthesize phoneTextField4Register;
@synthesize codeTextField4Register;
@synthesize codeTitle;
@synthesize codeTimer;
@synthesize codeTime;
@synthesize codeStartDate;


- (void)viewDidLoad {
    [super viewDidLoad];
    _isWritePhone = false;
    self.view.backgroundColor = UIColor.whiteColor;
    codeTime = 90;
     [self setPhoneView4Register];
     [self setCodeView4Register];
    
    _button = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.view addSubview:_button];
    [_button setBackgroundImage:[UIImage imageNamed:@"nextstep_btn_nor"] forState:UIControlStateNormal];
     [_button setBackgroundImage:[UIImage imageNamed:@"nextstep_btn_pre"] forState:UIControlStateHighlighted];
    [_button mas_makeConstraints:^(MASConstraintMaker *make){
        make.height.mas_equalTo(40);
        make.top.equalTo(codeTextField4Register.mas_bottom).with.offset(20);
        make.left.mas_equalTo(25);
        make.right.mas_equalTo(-25);
    }];
    [_button addTarget:self action:@selector(buttonTouched:) forControlEvents:UIControlEventTouchUpInside];
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        _phone = [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter getUserPhone:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID];
        [OrayTalkLoginUtility executeToUpdateUI:^{
            NSString *showPhone = @"";
            if(_phone != nil && _phone.length == 11)
            {
                showPhone = [NSString stringWithFormat:@"%@****%@", [_phone substringWithRange:NSMakeRange(0,3)], [_phone substringWithRange:NSMakeRange(7,4)]];
            }
            
            self.phoneTextField4Register.text = showPhone;
            self.phoneTextField4Register.enabled = false;
        }];
    });
    
    self.navigationItem.title = @"更换手机号";
    UIColor * color = [UIColor whiteColor];
    //这里我们设置的是颜色，
    NSDictionary * dict = [NSDictionary dictionaryWithObject:color forKey:NSForegroundColorAttributeName];
    //大功告成
    self.navigationController.navigationBar.titleTextAttributes = dict;
}

-(void)buttonTouched:(UIButton *)button
{
    if([self.codeTextField4Register.text isEqualToString:@""]){
        [self alertTitle:@"提示" Msg:@"验证码不能为空" ];
        return;
    }
    if(!self.isWritePhone)
    {
        NSString *code = [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter getSmsCode:_phone];
        if (code != self.codeTextField4Register.text) {
            [self alertTitle:@"提示" Msg:@"验证码不正确"];
            return;
        }
        _isWritePhone = true;
        self.phoneTextField4Register.text = @"";
        self.phoneTextField4Register.placeholder = @"请输入新的手机号码";
        self.phoneTextField4Register.enabled = true;
        self.codeTextField4Register.text = @"";
        [self closeTimer];
        [_button setBackgroundImage:[UIImage imageNamed:@"determine_btn_nor"] forState:UIControlStateNormal];
        [_button setBackgroundImage:[UIImage imageNamed:@"determine_btn_pre"] forState:UIControlStateHighlighted];
    }
    else
    {
        NSString *phone = self.phoneTextField4Register.text;
        NSString *code = [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter getSmsCode:phone];
        if (code != self.codeTextField4Register.text) {
            [self alertTitle:@"提示" Msg:@"验证码不正确"];
            return;
        }
        ChangeMyPhoneResult result = [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter changeMyPhone:phone];;
        if (result == ChangeMyPhoneResultSucceed) {
            UIAlertController *alertVC = [UIAlertController alertControllerWithTitle:@"提示" message:@"修改成功！" preferredStyle:UIAlertControllerStyleAlert];
            UIAlertAction *comfirmAc = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                [self.navigationController popViewControllerAnimated:YES];
            }];
            [alertVC addAction:comfirmAc];
            [self presentViewController:alertVC animated:YES completion:^{
                [self.leftMenuVC reloadSecondTableView];
            }];
        }
        
        else if(result == ChangeMyPhoneResultPhoneExisted)
        {
            [self alertTitle:@"提示" Msg:@"手机号码已存在"];
        }
        else if(result == ChangeMyPhoneResultUserNotExist)
        {
            [self alertTitle:@"提示" Msg:@"用户不存在"];
        }
        else if(result == ChangeMyPhoneResultError)
        {
            [self alertTitle:@"提示" Msg:@"服务端发生异常"];
        }
        else if(result == ChangeMyPhoneResultExceedMaxNumber)
        {
            [self alertTitle:@"提示" Msg:@"手机号绑定超过最大数量！" ];
        }
    }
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
          if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f)
          {
              make.top.mas_equalTo(self.mas_topLayoutGuideBottom).offset(15);
          }
          else
          {
              make.top.mas_equalTo(self.view).offset(80);
          }
          make.centerX.mas_equalTo(self.view.mas_centerX);
          make.left.mas_equalTo(self.view.mas_left).offset(10);
          make.height.mas_equalTo(50);
      }];
    
}

-(void)textField1TextChange:(UITextField *)textField{
    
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
    codeTextField4Register.textContentType = UITextContentTypeOneTimeCode;
    [codeView4Register addSubview:codeTextField4Register];
//    codeTextField4Register.backgroundColor = UIColor.redColor;
    [codeTextField4Register mas_makeConstraints:^(MASConstraintMaker* make){
        make.height.mas_equalTo(40);
        make.centerY.equalTo(codeView4Register.mas_centerY);
        make.left.mas_equalTo(title.mas_right).offset(5);
        make.width.mas_equalTo(80);
//        make.right.mas_equalTo(codeView4Register.mas_right).offset(-25);
    }];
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

-(void) codeTitleTouchUpInside:(UITapGestureRecognizer *)recognizer{
    if(![codeTitle.text isEqualToString:@"获取短信验证码"])
    {
        return;
    }
    NSString *phone = _phone;
    if(self.isWritePhone)
    {
        phone = self.phoneTextField4Register.text;
    }
    codeTitle.textColor = UIColor.grayColor;
    codeTitle.userInteractionEnabled = false;
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        // 耗时的操作
        BOOL result = [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter sendSmsCode:phone smsCodeType:SmsCodeCommandChangePhone];
        [OrayTalkLoginUtility executeToUpdateUI:^{
            if(!result)
            {
                [self closeTimer];
                 [self alertTitle:@"提示" Msg:@"验证码发送失败" ];
            }
            else
            {
                codeStartDate = [NSDate date];
                 [self doCodeTimer];
                if(codeTimer != nil)
                {
                    return;
                }
                 codeTimer = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(doCodeTimer) userInfo:nil repeats:YES];
            }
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

-(void)alertTitle:(NSString *)title Msg:(NSString *)msg
{
    UIAlertController *alertVC = [UIAlertController alertControllerWithTitle:title message:msg preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *comfirmAc = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        //点击确定要执行的代码
    }];
    [alertVC addAction:comfirmAc];
    [self presentViewController:alertVC animated:YES completion:nil];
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
