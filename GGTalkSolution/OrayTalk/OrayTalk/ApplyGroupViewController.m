//
//  ApplyGroupViewController.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 2020/12/5.
//  Copyright © 2020 Ping Zhang. All rights reserved.
//

#import "ApplyGroupViewController.h"
#import <Toast/Toast.h>


@implementation ApplyGroupViewController
-(void)orayTalkViewDidLoad {
    self.view.backgroundColor = [UIColor colorWithRed:247/255.f green:247/255.f blue:247/255.f alpha:1.f];
    UIView *headView = [[UIView alloc]init];
    headView.backgroundColor = UIColor.whiteColor;
    [self.view addSubview:headView];
    [headView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f)
        {
            maker.top.mas_equalTo(self.mas_topLayoutGuideBottom).mas_offset(10);
        }
        else
        {
            maker.top.mas_equalTo(self.view).mas_offset(75);
        }
        maker.height.mas_equalTo(120);
    }];
    
    UIImageView* unitHeaderImage = [[UIImageView alloc]init];
    [headView addSubview:unitHeaderImage];
    unitHeaderImage.image = [GlobalResourceManager getHeadImageByUnit:self.group];
    [unitHeaderImage mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(headView.mas_left).mas_offset(15);
        maker.centerY.mas_equalTo(headView.mas_centerY);
        maker.height.width.mas_equalTo(80);
    }];
    
    unitHeaderImage.layer.cornerRadius = 40;
    unitHeaderImage.layer.masksToBounds = YES;
    UILabel* displayNameLabel = [[UILabel alloc]init];
    [headView addSubview:displayNameLabel];
    displayNameLabel.text = self.group.displayName;
    displayNameLabel.font = [UIFont systemFontOfSize:16];
    displayNameLabel.textColor = [UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0];
    displayNameLabel.textAlignment = NSTextAlignmentLeft;
    displayNameLabel.lineBreakMode = NSLineBreakByWordWrapping;
    displayNameLabel.numberOfLines = 0;
    [displayNameLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(unitHeaderImage.mas_right).mas_offset(16);
        maker.top.mas_equalTo(headView.mas_top).mas_offset(21);
        maker.height.mas_greaterThanOrEqualTo(16);
        maker.right.mas_equalTo(headView.mas_right).mas_offset(-16);
    }];
    displayNameLabel.preferredMaxLayoutWidth = 200;
    
    UILabel* accountNumberLable = [[UILabel alloc]init];
    [headView addSubview:accountNumberLable];
    NSString *accountNumberText = [NSString stringWithFormat:@"群号：%@", self.group.ID];
    accountNumberLable.text = accountNumberText;
    accountNumberLable.textColor = [UIColor colorWithRed:145/255.0 green:146/255.0 blue:152/255.0 alpha:1.0];
    accountNumberLable.font = [UIFont systemFontOfSize:13];
    [accountNumberLable mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(displayNameLabel.mas_left);
        maker.top.mas_equalTo(displayNameLabel.mas_bottom).mas_offset(12);
        maker.height.mas_equalTo(14);
        maker.right.mas_equalTo(headView.mas_right).mas_offset(-16);
    }];
    accountNumberLable.preferredMaxLayoutWidth = 300;
    
    
    UILabel* nameLabel = [[UILabel alloc]init];
    [headView addSubview:nameLabel];
    NSString *nameText = [NSString stringWithFormat:@"群名：%@", self.group.name];
    nameLabel.text = nameText;
    nameLabel.textColor = [UIColor colorWithRed:145/255.0 green:146/255.0 blue:152/255.0 alpha:1.0];
    nameLabel.font = [UIFont systemFontOfSize:13];
    nameLabel.textAlignment = NSTextAlignmentLeft;
    nameLabel.lineBreakMode = NSLineBreakByWordWrapping;
    nameLabel.numberOfLines = 0;
    [nameLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(displayNameLabel.mas_left);
        maker.top.mas_equalTo(accountNumberLable.mas_bottom).mas_offset(3);
        maker.height.mas_greaterThanOrEqualTo(14);
        maker.right.mas_equalTo(headView.mas_right).mas_offset(-16);
    }];
    nameLabel.preferredMaxLayoutWidth = 300;
    
    
    UILabel* groupAnnouncement = [[UILabel alloc]init];
    [headView addSubview:groupAnnouncement];
    NSString *announcement = [NSString stringWithFormat:@"群公告: %@", self.group.announce];
    groupAnnouncement.text = announcement;
    groupAnnouncement.textColor = [UIColor colorWithRed:145/255.0 green:146/255.0 blue:152/255.0 alpha:1.0];
    groupAnnouncement.font = [UIFont systemFontOfSize:13];
    groupAnnouncement.textAlignment = NSTextAlignmentLeft;
    groupAnnouncement.lineBreakMode = NSLineBreakByWordWrapping;
    groupAnnouncement.numberOfLines = 0;
    [groupAnnouncement mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(displayNameLabel.mas_left);
        maker.top.mas_equalTo(nameLabel.mas_bottom).mas_offset(3);
        maker.height.mas_greaterThanOrEqualTo(14);
        maker.right.mas_equalTo(headView.mas_right).mas_offset(-16);
    }];
    [headView mas_remakeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f)
        {
            maker.top.mas_equalTo(self.mas_topLayoutGuideBottom).mas_offset(10);
        }
        else
        {
            maker.top.mas_equalTo(self.view).mas_offset(75);
        }
        maker.bottom.mas_equalTo(groupAnnouncement.mas_bottom).mas_offset(20);
    }];
    
    UIView *splitView = [[UIView alloc]init];
    splitView.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];
    [self.view addSubview:splitView];
    [splitView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        maker.top.mas_equalTo(headView.mas_bottom);
        maker.height.mas_equalTo(10);
    }];
    
    commentField = [[UITextView alloc]init];
    [self.view addSubview:commentField];
    commentField.editable = YES;
    [self.view addSubview:commentField];
    commentField.text = @"申请加入备注";
    commentField.textColor = [UIColor colorWithRed:145/255.0 green:146/255.0 blue:152/255.0 alpha:1.0];
    [commentField mas_makeConstraints:^(MASConstraintMaker* maker) {
        maker.left.right.mas_equalTo(self.view);
        maker.top.mas_equalTo(splitView.mas_bottom);
        maker.height.mas_equalTo(50);
    }];
    commentField.delegate = self;
    
    UIButton* applyButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.view addSubview:applyButton];
    
    applyButton.backgroundColor = UIColor.whiteColor;
    
    [applyButton setTitleColor:[UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0] forState:UIControlStateNormal];
    [applyButton setTitle:@"申请加入" forState:UIControlStateNormal];
    applyButton.titleLabel.font = [UIFont systemFontOfSize:14];
    [applyButton mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        maker.top.mas_equalTo(commentField.mas_bottom).mas_offset(10);
        maker.height.mas_equalTo(40);
    }];
    [applyButton addTarget:self action:@selector(applyButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    
    UIView* splitView1 = [[UIView alloc]init];
    splitView1.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];;
    
    [self.view addSubview:splitView1];
    [splitView1 mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        maker.top.mas_equalTo(applyButton.mas_bottom);
        maker.bottom.mas_equalTo(self.view.mas_bottom);
    }];

}

- (void)textViewDidBeginEditing:(UITextView *)textView {
    if ([textView.text isEqualToString:@"申请加入备注"] && textView.isFirstResponder) {
        textView.text = @"";
    }
    else if([textView.text isEqualToString:@""] && !textView.isFirstResponder) {
        textView.text = @"申请加入备注";
    }
}

-(void)textViewDidEndEditing:(UITextView *)textView {
    if([textView.text isEqualToString:@""]) {
        textView.text = @"申请加入备注";
    }
}
-(void)applyButtonTouched:(UIButton*)button {
    if(OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.userStatus == OrayTalkUserStatusOffline || !OrayTalkLoginUtility.sharedInstance.socketEngine.connected) {
        [self.view makeToast:@"你已经离线，申请群组" duration:3 position:CSToastPositionCenter];
        return;
    }
    
    __block NSString* comment = [commentField.text isEqualToString:@"申请加入备注"] ? @"" : commentField.text;
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter requestAddGroup:self.group.ID comment:comment];
        [OrayTalkLoginUtility executeToUpdateUI:^{
            [self.view makeToast:@"申请已经发送" duration:3 position:CSToastPositionCenter title:nil image:nil style:nil completion:^(BOOL tap){
                [self.navigationController popToRootViewControllerAnimated:YES];
            }];
            
        }];
    });
    
}

-(void)orayTalkViewWillAppear:(BOOL)animated {
    self.navigationItem.title = @"申请讨论组";
}
@end
