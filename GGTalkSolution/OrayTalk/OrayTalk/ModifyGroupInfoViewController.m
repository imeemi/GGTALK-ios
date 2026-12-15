//
//  ModifyGroupInfoViewController.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 2018/10/15.
//  Copyright © 2018 Ping Zhang. All rights reserved.
//

#import "ModifyGroupInfoViewController.h"
#import <Masonry/Masonry.h>
#import "OrayTalkLoginUtility.h"
@interface ModifyGroupInfoViewController ()
{
    UITextField* textGroupName;
    UITextView* txtAnnouce;
}
@end

@implementation ModifyGroupInfoViewController

-(void)orayTalkViewDidLoad
{
    self.view.backgroundColor = UIColor.whiteColor;
}

-(void)initComponents
{
    UILabel *groupIdLabel = [[UILabel alloc]init];
    [self.view addSubview:groupIdLabel];
    groupIdLabel.text = @"组ID:";
    groupIdLabel.font = [UIFont systemFontOfSize:12];
    groupIdLabel.textAlignment = NSTextAlignmentLeft;
    [groupIdLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f)
        {
            maker.top.mas_equalTo(self.mas_topLayoutGuide).offset(5);
        }
        else
        {
            maker.top.mas_equalTo(self.view).offset(70);
        }
        maker.left.mas_equalTo(self.view.mas_left).offset(10);
        maker.right.mas_equalTo(self.view.mas_centerX);
        maker.height.mas_equalTo(30);
    }];
    
    UILabel *groupIdValue = [[UILabel alloc]init];
    [self.view addSubview:groupIdValue];
    groupIdValue.text = self.group.ID;
    groupIdValue.font = [UIFont systemFontOfSize:12];
    [groupIdValue mas_makeConstraints:^(MASConstraintMaker *maker){
        if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f)
        {
            maker.top.mas_equalTo(self.mas_topLayoutGuide).offset(5);
        }
        else
        {
            maker.top.mas_equalTo(self.view).offset(5);
        }
        maker.left.mas_equalTo(self.view.mas_centerX);
        maker.right.mas_equalTo(self.view.mas_right).offset(-10);
        maker.height.mas_equalTo(30);
    }];
    
    UILabel* groupNameLabel = [[UILabel alloc]init];
    [self.view addSubview:groupNameLabel];
    groupNameLabel.font = [UIFont systemFontOfSize:12];
    groupNameLabel.text = @"组名称:";
    
    [groupNameLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(groupIdValue.mas_bottom).offset(5);
        maker.left.mas_equalTo(self.view.mas_left).offset(10);
        maker.right.mas_equalTo(self.view.mas_right).offset(-10);
        maker.height.mas_equalTo(30);
    }];
    
    textGroupName = [[UITextField alloc]init];
    textGroupName.placeholder = @"组名称";
    textGroupName.text = self.group.name;
    textGroupName.borderStyle = UITextBorderStyleRoundedRect;
    [self.view addSubview:textGroupName];
    
    [textGroupName mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(groupNameLabel.mas_bottom).offset(5);
        maker.left.mas_equalTo(self.view.mas_left).offset(10);
        maker.right.mas_equalTo(self.view.mas_right).offset(-10);
        maker.height.mas_equalTo(30);
    }];
    
    UILabel *groupAnnouceLabel = [[UILabel alloc]init];
    [self.view addSubview:groupAnnouceLabel];
    groupAnnouceLabel.font = [UIFont systemFontOfSize:12];
    groupAnnouceLabel.text = @"群公告:";
    
    [groupAnnouceLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(textGroupName.mas_bottom).offset(5);
        maker.left.mas_equalTo(self.view.mas_left).offset(10);
        maker.right.mas_equalTo(self.view.mas_right).offset(-10);
        maker.height.mas_equalTo(30);
    }];
    
    txtAnnouce = [[UITextView alloc]init];
    txtAnnouce.layer.borderColor = [UIColor colorWithRed:229.0/255 green:229.0/255 blue:229.0/255 alpha:1].CGColor;
    txtAnnouce.layer.borderWidth =1.0;
    txtAnnouce.layer.cornerRadius =5.0;
    txtAnnouce.scrollEnabled = YES;
    txtAnnouce.text = self.group.announce;
    //txtAnnouce.delegate = self;
    [self.view addSubview:txtAnnouce];
    [txtAnnouce mas_makeConstraints:^(MASConstraintMaker *maker){
        maker.left.mas_equalTo(self.view.mas_left).offset(10);
        maker.right.mas_equalTo(self.view.mas_right).offset(-10);
        maker.top.mas_equalTo(groupAnnouceLabel.mas_bottom).offset(5);
        maker.height.mas_equalTo(80);
    }];
    
    UIButton* saveButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [saveButton setTitle:@"保     存" forState:UIControlStateNormal];
    [saveButton setBackgroundColor:[UIColor colorWithRed:90.0f/255 green:142.0f/255 blue:203.0f/255 alpha:1]];
    saveButton.layer.cornerRadius = 5;
    saveButton.layer.masksToBounds = YES;
    [saveButton setTitleColor:[UIColor greenColor] forState:UIControlStateHighlighted];
    [self.view addSubview:saveButton];
    [saveButton addTarget:self action:@selector(saveButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    [saveButton mas_makeConstraints:^(MASConstraintMaker *maker){
        maker.top.mas_equalTo(txtAnnouce.mas_bottom).offset(10);
        maker.left.mas_equalTo(self.view.mas_left).offset(10);
        maker.right.mas_equalTo(self.view.mas_right).offset(-10);
        maker.height.mas_equalTo(40);
    }];
}

-(void)saveButtonTouched:(id)sender
{
    if(textGroupName.text.trim.length == 0)
    {
        [self showValidationMSG:@"组名称不能为空"];
        return;
    }
    
    [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter changeGroupInfo:self.group.ID withName:textGroupName.text withAnnounce:txtAnnouce.text];
    [self showDetailedMsg:@"修改成功" title:@""];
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
