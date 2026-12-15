//
//  DEMOMenuViewController.m
//  RESideMenuExample
//
//  Created by Roman Efimov on 10/10/13.
//  Copyright (c) 2013 Roman Efimov. All rights reserved.
//

#import "LeftMenuViewController.h"
#import "OrayTalkLoginUtility.h"
#import "RootViewController.h"
#import "ModifyPasswordViewController.h"
#import "CreateGroupViewController.h"
#import "SearchViewController.h"
#import <Masonry/Masonry.h>
#import "UpdateNameViewController.h"
#import "UpdateSignNameViewController.h"
#import "ImagePickerController.h"
#import "ForgetPwdViewController.h"
#import "ChangePhoneViewController.h"
#import "OrayTalkLoginUtility.h"

@interface LeftMenuViewController() <BaseGlobalCacheDelegate, UIGestureRecognizerDelegate, ImagePickerControllerDelgate, UINavigationControllerDelegate,UIImagePickerControllerDelegate>

@property (strong, readwrite, nonatomic) UITableView *tableView;
@property (strong, readwrite, nonatomic) UITableView *bottomTableView;
@property(strong, nonatomic)UIView* headView;

@property (nonatomic, strong) UILabel *userNameLabel;
//@property (nonatomic, strong) UILabel *signatureLabel;
@property (nonatomic, strong) UIImageView* currentUserImageHead;

@end

@implementation LeftMenuViewController
@synthesize headView;
@synthesize currentUserImageHead;
-(void)viewDidLoad
{
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.whiteColor;
    self.headView = [[UIView alloc]init];
    [self.view addSubview: self.headView];
    self.headView.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0];
    [self.headView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.right.mas_equalTo(self.view);
        if(UIDevice.currentDevice.systemVersion.floatValue >= 11.0f)
        {
            maker.top.mas_equalTo(self.mas_topLayoutGuideBottom);
        }
        else
        {
            maker.top.mas_equalTo(self.view).offset(65);
        }
        maker.height.mas_equalTo(118);
    }];
    
    currentUserImageHead = [[UIImageView alloc]init];
    [headView addSubview:currentUserImageHead];
    
    currentUserImageHead.image = [GlobalResourceManager getHeadImageByUser:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser];
    [currentUserImageHead mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.centerY.mas_equalTo(headView.mas_centerY);
        maker.left.mas_equalTo(headView.mas_left).mas_offset(15);
        maker.height.width.mas_equalTo(63);
    }];
    
    currentUserImageHead.layer.cornerRadius = 32;
    currentUserImageHead.layer.masksToBounds = YES;
       // 允许用户交互
    currentUserImageHead.userInteractionEnabled = YES;
    [currentUserImageHead addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(changeHeaderImage:)]];
    UILabel* userNameLabel = [[UILabel alloc]init];
    userNameLabel.text = OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.name;
    userNameLabel.font = [UIFont systemFontOfSize:16];
    [headView addSubview:userNameLabel];
    _userNameLabel = userNameLabel;
    
    [userNameLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(currentUserImageHead.mas_right).mas_offset(15);
        maker.top.mas_equalTo(headView.mas_top).mas_offset(40);
        maker.height.mas_equalTo(16);
    }];
    userNameLabel.preferredMaxLayoutWidth = 100;
    [userNameLabel setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    
    UIImageView* genderImageView = [[UIImageView alloc]init];
    
    
    genderImageView.image = [UIImage imageNamed:@"male_icon"];
    [headView addSubview:genderImageView];
    [genderImageView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(userNameLabel.mas_right).mas_offset(10);
        maker.centerY.mas_equalTo(userNameLabel.mas_centerY);
        maker.height.width.mas_equalTo(16);
    }];
    
    UILabel *accountNumberLabel = [[UILabel alloc]init];
    accountNumberLabel.text = [NSString stringWithFormat:@"账号：%@", OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID];
    accountNumberLabel.textColor =[UIColor colorWithRed:145/255.0 green:146/255.0 blue:152/255.0 alpha:1.0];
    accountNumberLabel.font = [UIFont systemFontOfSize:13];
    [headView addSubview:accountNumberLabel];
    [accountNumberLabel mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(currentUserImageHead.mas_right).mas_offset(16);
        maker.bottom.mas_equalTo(headView.mas_bottom).mas_offset(-39);
        maker.height.mas_equalTo(14);
    }];
    accountNumberLabel.preferredMaxLayoutWidth = 200;
    [accountNumberLabel setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
//    _signatureLabel = signatureLabel;
    
    
    UIView *splitView = [[UIView alloc]init];
    splitView.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];
    [self.view addSubview:splitView];
    [splitView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.width.mas_equalTo(self.view);
        maker.top.mas_equalTo(headView.mas_bottom);
        maker.height.mas_equalTo(15);
    }];
    
    UIButton* logoutButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [logoutButton setTitle:@"退出登录" forState:UIControlStateNormal];
    logoutButton.layer.cornerRadius = 4;
    logoutButton.layer.masksToBounds = YES;
    [logoutButton setBackgroundColor: [UIColor colorWithRed:244/255.0 green:67/255.0 blue:54/255.0 alpha:1.0]];
    [logoutButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    logoutButton.titleLabel.font = [UIFont systemFontOfSize:14];
    [self.view addSubview:logoutButton];
    [logoutButton mas_makeConstraints:^(MASConstraintMaker* maker)
     {
         maker.left.mas_equalTo(self.view.mas_left).mas_offset(15);
         maker.right.mas_equalTo(self.view.mas_right).mas_offset(-15);
         maker.bottom.mas_equalTo(self.mas_bottomLayoutGuideTop).mas_offset(-15);
         maker.height.mas_equalTo(45);
     }];
    
    [logoutButton addTarget:self action:@selector(logoutButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    
    self.tableView = ({
        UITableView *tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        tableView.delegate = self;
        tableView.dataSource = self;
        tableView.opaque = NO;
        tableView.bounces = NO;
        tableView;
    });
    
    
    [self.view addSubview:self.tableView];
    
    [self.tableView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(splitView.mas_bottom);
        maker.left.right.mas_equalTo(self.view);
        maker.height.mas_equalTo(165);
    }];
    self.tableView.tableFooterView = [[UIView alloc]init];
    self.tableView.separatorInset = UIEdgeInsetsMake(0, 0, 0, 0);
    [self.tableView reloadData];
    [OrayTalkLoginUtility.sharedInstance.clientClobalCache.baseGlobalCacheDelegates addObject:self];
    
    UIView *splitView1 = [[UIView alloc]init];
    splitView1.backgroundColor = [UIColor colorWithRed:246/255.f green:247/255.f blue:248/255.f alpha:1.f];
    [self.view addSubview:splitView1];
    [splitView1 mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.width.mas_equalTo(self.view);
        maker.top.mas_equalTo(self.tableView.mas_bottom);
        maker.height.mas_equalTo(15);
    }];
    
    self.bottomTableView = ({
        UITableView *tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        //tableView.autoresizingMask = UIViewAutoresizingFlexibleTopMargin | UIViewAutoresizingFlexibleBottomMargin | UIViewAutoresizingFlexibleWidth;
        tableView.delegate = self;
        tableView.dataSource = self;
        tableView.opaque = NO;
        //tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        tableView.bounces = NO;
        tableView;
    });
    
    
    [self.view addSubview:self.bottomTableView];
    
    [self.bottomTableView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(splitView1.mas_bottom);
        maker.left.right.mas_equalTo(self.view);
        maker.bottom.mas_equalTo(logoutButton.mas_top);
    }];
    self.bottomTableView.tableFooterView = [[UIView alloc]init];
    self.bottomTableView.separatorInset = UIEdgeInsetsMake(0, 0, 0, 0);
    [self.bottomTableView reloadData];
}

-(void)reloadSecondTableView {
    [self.bottomTableView reloadData];
}

-(void)viewWillAppear:(BOOL)animated
{
//    [self.navigationController setNavigationBarHidden:false];
    self.tabBarController.navigationItem.rightBarButtonItem = nil;
    self.tabBarController.navigationItem.title = @"设置";
    UIColor * color = [UIColor whiteColor];
       //这里我们设置的是颜色，
       NSDictionary * dict = [NSDictionary dictionaryWithObject:color forKey:NSForegroundColorAttributeName];
       //大功告成
       self.navigationController.navigationBar.titleTextAttributes = dict;
}

#pragma mark 头像点击事件
-(void)changeHeaderImage:(UITapGestureRecognizer *)gestureRecognizer
{

    ImagePickerController *alubmPicker = [[ImagePickerController alloc] initWithDelegate:self];
    alubmPicker.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:alubmPicker animated:YES completion:nil];
}

// 压缩图片
- (UIImage*)imageWithImage:(UIImage*)image scaledToSize:(CGSize)newSize
{
    // Create a graphics image context
    UIGraphicsBeginImageContext(newSize);
    
    // Tell the old image to draw in this new context, with the desired
    // new size
    [image drawInRect:CGRectMake(0,0,newSize.width,newSize.height)];
    
    // Get the new image from the context
    UIImage* newImage = UIGraphicsGetImageFromCurrentImageContext();
    
    // End the context
    UIGraphicsEndImageContext();
    
    // Return the new image.
    return newImage;
}

- (void)imagePickerController:(PhotoPickerController *)imagePickerController didFinished:(UIImage *)editedImage {
    editedImage = [self imageWithImage:editedImage scaledToSize:CGSizeMake(300, 300)];
    NSData* newHead = UIImagePNGRepresentation(editedImage);
    [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter changeMyHeadImage:-1 image:newHead callback:^(BOOL acked, id tag){
        [OrayTalkLoginUtility executeToUpdateUI:^{
            if(acked)
            {
                currentUserImageHead.image = editedImage;
                [imagePickerController dismissViewControllerAnimated:YES completion:nil];
            }
            else
            {
                return;
            }
        }];
        
    }];
}

#pragma mark -
#pragma mark UITableView Delegate
-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [self.navigationController setNavigationBarHidden:false];
    if ([tableView isEqual:self.tableView]) {
        switch (indexPath.row) {
            case 0:
            {
                UpdateNameViewController* vc = [[UpdateNameViewController alloc]init];
                [self.navigationController pushViewController:vc animated:YES];
            }
            break;
            case 1:
            {
                UpdateSignNameViewController* vc = [[UpdateSignNameViewController alloc]init];
                [self.navigationController pushViewController:vc animated:YES];
            }
            break;
            default:
                break;
        }
    }
    else
    {
        switch (indexPath.row) {
            case 0:
            {
                ForgetPwdViewController* vc = [[ForgetPwdViewController alloc]initWithUserID:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID];
//                [self.navigationController setNavigationBarHidden:true];
                [self.navigationController pushViewController:vc animated:YES];
            }
            break;
            case 1:
            {
                ChangePhoneViewController* vc = [[ChangePhoneViewController alloc]init];
                vc.leftMenuVC = self;
                [self.navigationController pushViewController:vc animated:YES];
            }
            break;
            default:
                break;
        }
    }
}

-(void)logoutButtonTouched:(id)sender
{
    UIAlertController* alert = [UIAlertController alertControllerWithTitle:@"提示" message:@"确定退出么?" preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction* cancleAction = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil];
    UIAlertAction* confirmAction = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:
                                    ^(UIAlertAction* action){
                                        NSError *error;
                                        
                                        //[DBManagedObject.container.viewContext save:&error];
                                        
                                        if(error) NSLog(@"error is %@", error.description);
                                        
                                        //need to fix defect
                                        if(OrayTalkLoginUtility.sharedInstance.eventChatListBridge && OrayTalkLoginUtility.sharedInstance.eventChatListBridge.recentListBox)
                                               [OrayTalkLoginUtility.sharedInstance.clientClobalCache saveUserLocalCache];
                                        LogonUsersList* logonUsers = UserLocalPersistence.logonUserList;
                                        //LogonUsersList* loginUsers = [UserLocalPersistence loadLogonUserList];
                                        [logonUsers setAllNotAutoLogon];
                                        [OrayTalkLoginUtility.sharedInstance closeConnectionForESOMCS];
                                        
                                        //[OrayTalkUtilities.socketEngine close];
                                        
                                        //need to fix defect
        
                                        UINavigationController* navigationController = [OrayTalkLoginUtility.sharedInstance getNavigationViewController];
                                        [navigationController setNavigationBarHidden:YES];
                                        UIApplication.sharedApplication.keyWindow.rootViewController = navigationController;
                                    }];
    [alert addAction:cancleAction];
    [alert addAction:confirmAction];
    [self presentViewController:alert animated:YES completion:nil];
}

#pragma mark -
#pragma mark UITableView Datasource

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 54;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)sectionIndex
{
    if(tableView == self.tableView) {
        return 3;
    }
    return 2;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *cellIdentifier = @"settingCell";
    
    UISettingsTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil) {
        cell = [[UISettingsTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIdentifier];
    }
    if ([tableView isEqual:self.tableView]) {
        BOOL showArrowFlag = true;
        if (indexPath.row == 2) {
            showArrowFlag = false;
        }
        [cell setDataModel:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser index:indexPath.row firstTableView:YES showArrow:showArrowFlag];
    }
    else
    {
        [cell setDataModel:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser index:indexPath.row firstTableView:NO showArrow:YES];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}

#pragma mark 实现BaseGlobalCacheDelegate
-(void)myBaseInfoChanged{
    
    [OrayTalkLoginUtility executeToUpdateUI:^{
        self.userNameLabel.text = OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.name;
          [self.tableView reloadData];
    }];
}

@end


@interface UISettingsTableViewCell()
{
    UIImageView* settingImageView;
    UILabel* titleLabel;
    UILabel* contentLabel;
    UIImageView* arrowImg;
}
@end
@implementation UISettingsTableViewCell
-(id)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    if(self = [super initWithStyle:style reuseIdentifier:reuseIdentifier])
    {
        settingImageView = [[UIImageView alloc]init];
        titleLabel = [[UILabel alloc]init];
        titleLabel.textAlignment = NSTextAlignmentLeft;
        titleLabel.font = [UIFont systemFontOfSize:14];
        titleLabel.textColor = [UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0];
        contentLabel = [[UILabel alloc]init];
        contentLabel.textAlignment = NSTextAlignmentRight;
        contentLabel.font = [UIFont systemFontOfSize:14];
        contentLabel.textColor = [UIColor colorWithRed:145/255.0 green:146/255.0 blue:152/255.0 alpha:1.0];
        arrowImg = [[UIImageView alloc]init];
        arrowImg.image = [UIImage imageNamed:@"point_icon"];
        
        [self.contentView addSubview: settingImageView];
        [self.contentView addSubview:titleLabel];
        [self.contentView addSubview:contentLabel];
        [self.contentView addSubview:arrowImg];
    }
    return self;
}

-(void)setDataModel:(id<IOrayTalkUser>)user index:(NSUInteger)index  firstTableView:(BOOL)firstTableViewFlag showArrow:(BOOL)flag
{
    arrowImg.hidden = !flag;
    
    [arrowImg mas_remakeConstraints:^(MASConstraintMaker* maker){
        maker.right.mas_equalTo(self.contentView.mas_right).mas_offset(-15);
        maker.centerY.mas_equalTo(self.contentView.mas_centerY);
        maker.width.mas_equalTo(16);
        maker.height.mas_equalTo(16);
    }];
    if (firstTableViewFlag) {
        [settingImageView mas_remakeConstraints:^(MASConstraintMaker* maker){
            maker.left.mas_equalTo(self.contentView.mas_left).mas_offset(15);
            maker.centerY.mas_equalTo(self.contentView.mas_centerY);
            maker.height.width.mas_equalTo(22);
        }];

        [titleLabel mas_remakeConstraints:^(MASConstraintMaker *maker){
            maker.left.mas_equalTo(settingImageView.mas_right).mas_offset(14);
            maker.centerY.mas_equalTo(self.contentView.mas_centerY);
            maker.height.mas_equalTo(20);
            maker.width.mas_equalTo(70);
        }];
        [contentLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
            maker.left.mas_equalTo(titleLabel.mas_right).mas_offset(10);
            maker.right.mas_equalTo(arrowImg.mas_left).mas_offset(-15);
            maker.height.mas_equalTo(14);
            maker.centerY.mas_equalTo(self.contentView.mas_centerY);
        }];
        contentLabel.preferredMaxLayoutWidth = self.contentView.frame.size.width - 15 * 4 -22 - 30 - 16;
        switch (index) {
            case 0:
                titleLabel.text = @"昵称";
                settingImageView.image = [UIImage imageNamed:@"name_icon"];
                contentLabel.text = user.name;
                break;
            case 1:
                titleLabel.text = @"签名";
                settingImageView.image = [UIImage imageNamed:@"autograph_icon"];
                contentLabel.text = user.signature;
                contentLabel.lineBreakMode = NSLineBreakByTruncatingTail;
                contentLabel.numberOfLines = 0;
                break;
            case 2:
                titleLabel.text = @"部门";
                settingImageView.image = [UIImage imageNamed:@"organization_icon"];
                contentLabel.text = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUnitByID:user.orgId].name;
            default:
                break;
        }
    }
    else
    {
        [settingImageView mas_remakeConstraints:^(MASConstraintMaker* maker){
            maker.left.mas_equalTo(self.contentView.mas_left).mas_offset(15);
            maker.centerY.mas_equalTo(self.contentView.mas_centerY);
            maker.height.width.mas_equalTo(22);
        }];
        [titleLabel mas_remakeConstraints:^(MASConstraintMaker *maker){
            maker.left.mas_equalTo(settingImageView.mas_right).mas_offset(14);
            maker.centerY.mas_equalTo(self.contentView.mas_centerY);
            maker.height.mas_equalTo(20);
            maker.width.mas_equalTo(100);
        }];
        [contentLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
            maker.right.mas_equalTo(arrowImg.mas_left).mas_offset(-15);
            maker.height.mas_equalTo(14);
            maker.centerY.mas_equalTo(self.contentView.mas_centerY);
        }];
        contentLabel.preferredMaxLayoutWidth = self.contentView.frame.size.width - 15 * 4 -22 - 30 - 16;
        switch (index) {
            case 0:
                titleLabel.text = @"修改密码";
                settingImageView.image = [UIImage imageNamed:@"update_password"];
                break;
            case 1:
            {
                settingImageView.image = [UIImage imageNamed:@"update_phone"];
                titleLabel.text = @"更换手机号";
                dispatch_async(dispatch_get_global_queue(0, 0), ^{
                    NSString* phone = [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter getUserPhone:user.ID];
                    [OrayTalkLoginUtility executeToUpdateUI:^{
                        contentLabel.text = phone;
                    }];
                });
                break;
            }
            default:
                break;
        }
    }
}
@end

