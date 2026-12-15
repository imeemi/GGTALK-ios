//
//  OrayTalkBaseViewController.m
//  OrayTalk
//
//  Created by Ping Zhang on 14/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "OrayTalkBaseViewController.h"

@interface OrayTalkBaseViewController ()<UITextFieldDelegate, MBProgressHUDDelegate>
{
    @protected
    
    CGFloat keyboardHeight;
    UITextField *activeTextField;
}
@end

@implementation OrayTalkBaseViewController
- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    [super touchesBegan:touches withEvent:event];
    [self.view endEditing:YES];
}


-(void)orayTalkViewWillAppear:(BOOL)animated
{
    
}
-(void)orayTalkViewDidLoad
{
    
}
-(void)orayTalkViewWillDisappear:(BOOL)animated
{
}
-(void)initComponents
{
}

-(void)viewWillAppear:(BOOL)animated
{
    for (id uiObj in self.view.subviews) {
        if([uiObj isKindOfClass:[UITextField class]])
        {
            ((UITextField*)uiObj).delegate = self;
        }
    }
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShowNotification:) name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHideNotification:) name:UIKeyboardWillHideNotification object:nil];
    
    [self orayTalkViewWillAppear:animated];
}


-(void)viewWillDisappear:(BOOL)animated
{
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillHideNotification object:nil];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillShowNotification object:nil];
    
    [self orayTalkViewWillDisappear:animated];
}

-(void)keyboardWillShowNotification:(NSNotification*)notification
{
    NSDictionary *userInfo = [notification userInfo];
    CGRect rect = [userInfo[UIKeyboardFrameBeginUserInfoKey] CGRectValue];
    keyboardHeight = CGRectGetHeight(rect)-(CGRectGetHeight(self.view.frame)-activeTextField.frame.origin.y-CGRectGetHeight(activeTextField.frame));
    CGFloat keyboardDuration = [userInfo[UIKeyboardAnimationDurationUserInfoKey] doubleValue];
    //判断视图是否被键盘遮挡住了
    if (keyboardHeight>0) {
        
        [UIView animateWithDuration:keyboardDuration animations:^{
            [self.view mas_updateConstraints:^(MASConstraintMaker *make){
                
                make.edges.mas_equalTo(UIEdgeInsetsMake(-keyboardHeight, 0, -keyboardHeight, 0 ));
                
            }];
            [self.view layoutIfNeeded];
        }];
    }
}

- (void)keyboardWillHideNotification:(NSNotification *)notification
{
    if(keyboardHeight > 0)
    {
        double duration = [[notification.userInfo objectForKey:UIKeyboardAnimationDurationUserInfoKey] doubleValue];
        //视图下沉恢复原状
        [UIView animateWithDuration:duration animations:^{
            [self.view mas_updateConstraints:^(MASConstraintMaker *make){
                make.edges.mas_equalTo(UIEdgeInsetsMake(0, 0, 0, 0 ));
            }];
            
            [self.view layoutIfNeeded];
            
        }];
    }
    
    keyboardHeight = 0;
    
}

-(void)hideProcessingView
{
    [OrayTalkLoginUtility executeToUpdateUI:^{
        [viewForProcessing hideAnimated:YES];
    }];
}


-(void)textFieldDidBeginEditing:(UITextField *)textField
{
    activeTextField = textField;
}

- (UIImage *)imageWithColor:(UIColor *)color {
    CGRect rect = CGRectMake(0.0f, 0.0f, 1.0f, 1.0f);
    UIGraphicsBeginImageContext(rect.size);
    CGContextRef context = UIGraphicsGetCurrentContext();
    
    CGContextSetFillColorWithColor(context, [color CGColor]);
    CGContextFillRect(context, rect);
    
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    
    return image;
}


-(void)viewDidLoad
{
    [self initComponents];
    
    
    self.view.backgroundColor = UIColor.whiteColor;
    [self orayTalkViewDidLoad];
}

-(MBProgressHUD *)creatProcessView
{
    MBProgressHUD *processingView = [[MBProgressHUD alloc]initWithView:self.view];
    processingView.removeFromSuperViewOnHide = YES;
    processingView.bezelView.style = MBProgressHUDBackgroundStyleBlur;
    
    
    processingView.bezelView.alpha = 0.1f;
    processingView.bezelView.color = UIColor.blackColor;
    
    [self.view addSubview:processingView];
    
    [self.view bringSubviewToFront:processingView];
    return processingView;
}

-(void)showValidationMSG:(NSString *)msg
{
    [OrayTalkLoginUtility executeToUpdateUI:^{
        MBProgressHUD* processingView = [self creatProcessView];
        
        processingView.label.text = msg;
        processingView.mode = MBProgressHUDModeText;
        processingView.label.textColor = UIColor.whiteColor;
        
        [processingView showAnimated:YES];
        [processingView hideAnimated:YES afterDelay:2];
    }];
    
}

-(void)showDetailedMsg:(NSString*)detailedMessage title:(NSString*)titleMsg
{
    [OrayTalkLoginUtility executeToUpdateUI:^{
        MBProgressHUD* processingView = [self creatProcessView];
        processingView.mode = MBProgressHUDModeText;
        processingView.label.textColor = UIColor.whiteColor;
        processingView.detailsLabel.textColor = UIColor.whiteColor;
        
        processingView.label.text = titleMsg;
        processingView.detailsLabel.text = detailedMessage;
        
        [processingView showAnimated:YES];
        [processingView hideAnimated:YES afterDelay:2];

    }];
}

-(void)showDetailedMsg:(NSString*)detailedMessage title:(NSString*)titleMsg finished:(MBProgressHUDCompletionBlock)block
{
    [OrayTalkLoginUtility executeToUpdateUI:^{
        MBProgressHUD* processingView =  [self creatProcessView];
        processingView.mode = MBProgressHUDModeText;
        processingView.label.textColor = UIColor.whiteColor;
        processingView.detailsLabel.textColor = UIColor.whiteColor;
        
        processingView.label.text = titleMsg;
        processingView.detailsLabel.text = detailedMessage;
        
        if(block) processingView.completionBlock = block;
        [processingView showAnimated:YES];
        [processingView hideAnimated:YES afterDelay:2];
    }];
}

-(void)showProcessingView
{
    [OrayTalkLoginUtility executeToUpdateUI:^{
        viewForProcessing = [self creatProcessView];
        viewForProcessing.mode = MBProgressHUDModeIndeterminate;
        viewForProcessing.label.text = @"";
        viewForProcessing.detailsLabel.text = @"";
        [viewForProcessing showAnimated:YES];
    }];
}
@end
