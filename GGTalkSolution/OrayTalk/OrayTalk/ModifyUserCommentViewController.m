//
//  ModifyUserCommentViewController.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 2018/5/1.
//  Copyright © 2018 Ping Zhang. All rights reserved.
//

#import "ModifyUserCommentViewController.h"
#import <Masonry/Masonry.h>
@interface ModifyUserCommentViewController ()<UITextFieldDelegate>
{
    
    
}
@end

@implementation ModifyUserCommentViewController
@synthesize unitInfo;
@synthesize modifyUserCommentDelegate;
@synthesize text;
- (BOOL)textFieldShouldReturn:(UITextField *)textField{
    
    [textField resignFirstResponder];
    
    return YES;
    
}


- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    [super touchesBegan:touches withEvent:event];
    [self.view endEditing:YES];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    text = [[UITextField alloc]init];
    [self.view addSubview:text];
    text.delegate = self;
    text.returnKeyType = UIReturnKeyDone;
    
    if(unitInfo.commentName != nil && ![unitInfo.commentName isEqualToString:@""])
    {
        text.text = unitInfo.commentName;
    }
    else
    {
        text.placeholder = @"输入备注";
    }
    
    text.backgroundColor = UIColor.whiteColor;
    text.borderStyle = UITextBorderStyleRoundedRect;
    text.font = [UIFont systemFontOfSize:15];
    [text mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(10);
        maker.right.mas_equalTo(-10);
        maker.top.mas_equalTo(10);
        maker.height.mas_equalTo(35);
    }];
    
    UIButton* confirmButton = [UIButton buttonWithType:UIButtonTypeRoundedRect];
    [confirmButton setTitle:@"确定" forState:UIControlStateNormal];
    [self.view addSubview:confirmButton];
    [confirmButton mas_makeConstraints:^(MASConstraintMaker *maker){
        maker.top.mas_equalTo(self->text.mas_bottom).offset(8);
    }];
    
    [confirmButton addTarget:self action:@selector(confirmModify:) forControlEvents:UIControlEventTouchUpInside];
   
    UIButton* cancelButton = [UIButton buttonWithType:UIButtonTypeRoundedRect];
    [cancelButton setTitle:@"取消" forState:UIControlStateNormal];
    [self.view addSubview:cancelButton];
    [cancelButton mas_makeConstraints:^(MASConstraintMaker *maker){
        maker.top.mas_equalTo(self->text.mas_bottom).offset(8);
    }];
    [cancelButton addTarget:self action:@selector(cancelModify:) forControlEvents:UIControlEventTouchUpInside];
    NSArray* buttonArray = @[confirmButton, cancelButton];
    [buttonArray mas_distributeViewsAlongAxis:MASAxisTypeHorizontal withFixedSpacing:5 leadSpacing:5 tailSpacing:5];
    
    // Do any additional setup after loading the view.
}

-(void)confirmModify:(id)sender
{
    if ([text.text containsString:@":"] || [text.text containsString:@";"]) {
        UIAlertController* alert = [UIAlertController alertControllerWithTitle:@"警告" message:@"名称中不能包含特殊字符" preferredStyle:UIAlertControllerStyleAlert];
        [self presentViewController:alert animated:YES completion:^{
            [NSThread sleepForTimeInterval:2];
            [self dismissViewControllerAnimated:YES completion:^{
                
            }];
        }];
        
        return;
    }
    if(self.unitInfo.commentName != nil && [self.unitInfo.commentName isEqualToString:text.text])
    {
        return;

    }
    
    if(self.modifyUserCommentDelegate != nil && [self.modifyUserCommentDelegate respondsToSelector:@selector(confirmOrCancelButtonTouched:confirmed:commentName:)])
    {
        [self.modifyUserCommentDelegate confirmOrCancelButtonTouched:sender confirmed:YES commentName:text.text];
    }
}

-(void)cancelModify:(id)sender
{
    if(self.modifyUserCommentDelegate != nil && [self.modifyUserCommentDelegate respondsToSelector:@selector(confirmOrCancelButtonTouched:confirmed:commentName:)])
    {
        [self.modifyUserCommentDelegate confirmOrCancelButtonTouched:sender confirmed:NO commentName:nil];
    }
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
