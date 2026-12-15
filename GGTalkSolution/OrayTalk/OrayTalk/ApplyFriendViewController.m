//
//  ApplyFriendViewController.m
//  OrayTalk
//
//  Created by ty on 2019/11/9.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "ApplyFriendViewController.h"
#import "AddFriendRequestViewController.h"
@interface ApplyFriendViewController ()

@end

@implementation ApplyFriendViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.navigationItem.title = @"添加好友";
    UIColor * color = [UIColor blackColor];
    
    NSDictionary * dict = [NSDictionary dictionaryWithObject:color forKey:NSForegroundColorAttributeName];
    self.navigationController.navigationBar.titleTextAttributes = dict;
    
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
    
    UIImageView* userHeaderImage = [[UIImageView alloc]init];
    [headView addSubview:userHeaderImage];
    userHeaderImage.image = [GlobalResourceManager getHeadImageOnlineByUser:self.selectedUser];
    [userHeaderImage mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(headView.mas_left).mas_offset(15);
        maker.centerY.mas_equalTo(headView.mas_centerY);
        maker.height.width.mas_equalTo(80);
    }];
    userHeaderImage.layer.cornerRadius = 40;
    userHeaderImage.layer.masksToBounds = YES;
    
    UILabel* displayNameLabel = [[UILabel alloc]init];
    [headView addSubview:displayNameLabel];
    displayNameLabel.text = self.selectedUser.displayName;
    displayNameLabel.font = [UIFont systemFontOfSize:16];
    displayNameLabel.textColor = [UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0];
    [displayNameLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(userHeaderImage.mas_right).mas_offset(16);
        maker.top.mas_equalTo(headView.mas_top).mas_offset(21);
        maker.height.mas_equalTo(16);
    }];
    displayNameLabel.preferredMaxLayoutWidth = 200;
    
    UIImageView* genderFlag = [[UIImageView alloc]initWithImage:[UIImage imageNamed:@"male_icon"]];
    [headView addSubview:genderFlag];
    [genderFlag mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(displayNameLabel.mas_right).mas_offset(10);
        maker.top.mas_equalTo(headView.mas_top).mas_equalTo(22);
        maker.height.width.mas_equalTo(16);
    }];
    
    UILabel* accountNumberLable = [[UILabel alloc]init];
    [headView addSubview:accountNumberLable];
    NSString *accountNumberText = [NSString stringWithFormat:@"账号：%@", self.selectedUser.ID];
    accountNumberLable.text = accountNumberText;
    accountNumberLable.textColor = [UIColor colorWithRed:145/255.0 green:146/255.0 blue:152/255.0 alpha:1.0];
    accountNumberLable.font = [UIFont systemFontOfSize:13];
    [accountNumberLable mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(displayNameLabel.mas_left);
        maker.top.mas_equalTo(displayNameLabel.mas_bottom).mas_offset(12);
        maker.height.mas_equalTo(14);
    }];
    accountNumberLable.preferredMaxLayoutWidth = 300;
    
    UILabel* nameLabel = [[UILabel alloc]init];
    [headView addSubview:nameLabel];
    NSString *nameText = [NSString stringWithFormat:@"昵称：%@", self.selectedUser.name];
    nameLabel.text = nameText;
    nameLabel.textColor = [UIColor colorWithRed:145/255.0 green:146/255.0 blue:152/255.0 alpha:1.0];
    nameLabel.font = [UIFont systemFontOfSize:13];
    [nameLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(accountNumberLable.mas_left);
        maker.top.mas_equalTo(accountNumberLable.mas_bottom).mas_offset(3);
        maker.height.mas_equalTo(14);
    }];
    nameLabel.preferredMaxLayoutWidth = 300;
    
    UILabel* signatureLable = [[UILabel alloc]init];
    [headView addSubview:signatureLable];
    NSString *signText = [NSString stringWithFormat:@"签名：%@", self.selectedUser.signature];
    signatureLable.text = signText;
    signatureLable.textColor = [UIColor colorWithRed:145/255.0 green:146/255.0 blue:152/255.0 alpha:1.0];
    signatureLable.font = [UIFont systemFontOfSize:13];
    [signatureLable mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(nameLabel.mas_left);
        maker.top.mas_equalTo(nameLabel.mas_bottom).mas_offset(3);
        maker.height.mas_equalTo(14);
    }];
    signatureLable.preferredMaxLayoutWidth = 300;
    
    UIView *splitView = [[UIView alloc]init];
    splitView.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];
    [self.view addSubview:splitView];
    [splitView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.width.mas_equalTo(self.view);
        maker.top.mas_equalTo(signatureLable.mas_bottom).mas_offset(10);;
        maker.height.mas_equalTo(15);
    }];
    
    UIButton* addButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.view addSubview:addButton];
    
    addButton.backgroundColor = UIColor.whiteColor;
    
    [addButton setTitleColor:[UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0] forState:UIControlStateNormal];
    [addButton setTitle:@"加好友" forState:UIControlStateNormal];
    addButton.titleLabel.font = [UIFont systemFontOfSize:14];
    [addButton mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        maker.top.mas_equalTo(headView.mas_bottom).mas_offset(10);
        maker.height.mas_equalTo(25);
    }];
    [addButton addTarget:self action:@selector(addButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    
    UIView* splitView1 = [[UIView alloc]init];
    splitView1.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];;
    
    [self.view addSubview:splitView1];
    [splitView1 mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        maker.top.mas_equalTo(addButton.mas_bottom).mas_offset(15);
        maker.height.mas_equalTo(self.view.mas_height);
    }];
}

-(void)addButtonTouched:(id)sender
{
    AddFriendRequestViewController* vc = [[AddFriendRequestViewController alloc]init];
    vc.targetUser = _selectedUser;
    [self.navigationController pushViewController:vc animated:YES];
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
